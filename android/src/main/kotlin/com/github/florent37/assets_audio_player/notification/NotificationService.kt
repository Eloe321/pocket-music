package com.github.florent37.assets_audio_player.notification

import android.app.Notification
import android.app.NotificationChannel
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.media.MediaMetadata
import android.os.Build
import android.os.IBinder
import android.util.Log
import android.support.v4.media.MediaMetadataCompat
import android.support.v4.media.session.PlaybackStateCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.media.session.MediaButtonReceiver
import com.google.android.exoplayer2.C
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlin.math.abs
import android.app.PendingIntent.FLAG_UPDATE_CURRENT
import android.app.PendingIntent.FLAG_IMMUTABLE
import android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
import android.support.v4.media.session.MediaSessionCompat
import androidx.annotation.RequiresApi
import com.github.florent37.assets_audio_player.AssetsAudioPlayerPlugin
import com.github.florent37.assets_audio_player.R

class NotificationService : Service() {
    private val notificationScope = MainScope()
    private val updateGuard = NotificationUpdateGuard()
    private var artworkJob: Job? = null
    private var isForeground = false
    private var currentArtwork: ImageMetas? = null
    private var currentBitmap: Bitmap? = null

    companion object {
        const val NOTIFICATION_ID = 1
        const val CHANNEL_ID = "assets_audio_player"
        const val MEDIA_SESSION_TAG = "assets_audio_player"

        const val EXTRA_PLAYER_ID = "playerId"
        const val EXTRA_NOTIFICATION_ACTION = "notificationAction"
        const val TRACK_ID = "trackID";

        const val manifestIcon = "assets.audio.player.notification.icon"
        const val manifestIconPlay = "assets.audio.player.notification.icon.play"
        const val manifestIconPause = "assets.audio.player.notification.icon.pause"
        const val manifestIconPrev = "assets.audio.player.notification.icon.prev"
        const val manifestIconNext = "assets.audio.player.notification.icon.next"
        const val manifestIconStop = "assets.audio.player.notification.icon.stop"

        private var stateCompat : PlaybackStateCompat? = null

        fun timeDiffer(old: PlaybackStateCompat?, new: PlaybackStateCompat, minDifferenceMS: Long) : Boolean {
            if(old == null){
                return true
            }

            val currentPos = old.position
            return abs(new.position - currentPos) > minDifferenceMS
        }

        fun updatePosition(context: Context, isPlaying: Boolean, currentPositionMs: Long, speed: Float) {
            MediaButtonsReceiver.getMediaSessionCompat(context).let { mediaSession ->
                val state = if (isPlaying) PlaybackStateCompat.STATE_PLAYING else PlaybackStateCompat.STATE_PAUSED
                val newState = PlaybackStateCompat.Builder()
                        .setActions(NotificationPlaybackActions.flags)
                        .setState(state, currentPositionMs, if (isPlaying) speed else 0f)
                        .build()

                if(
                        //pause -> play, play-> pause
                        stateCompat?.state != newState.state ||
                        //speed changed
                        stateCompat?.playbackSpeed != speed ||
                        //seek
                        timeDiffer(stateCompat, newState, 2000)
                ){
                    stateCompat = newState
                    mediaSession.setPlaybackState(stateCompat)
                }

            }
        }


        private fun MediaMetadataCompat.Builder.putStringIfNotNull(key: String, value: String?) : MediaMetadataCompat.Builder {
            return if(value != null)
                this.putString(key, value)
            else
                this
        }

        fun updateNotifMetaData(context: Context, display: Boolean,
                                durationMs: Long,
                                title: String? = null,
                                artist: String? = null,
                                album: String? = null,
                                artwork: Bitmap? = null
        ) {
            val mediaSession = MediaButtonsReceiver.getMediaSessionCompat(context)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                val builder = MediaMetadataCompat.Builder()
                        //for samsung devices https://github.com/florent37/Flutter-AssetsAudioPlayer/issues/205
                        .putStringIfNotNull(MediaMetadata.METADATA_KEY_TITLE, title)
                        .putStringIfNotNull(MediaMetadata.METADATA_KEY_ARTIST, artist)
                        .putStringIfNotNull(MediaMetadata.METADATA_KEY_ALBUM, album)

                if (!display || durationMs == 0L /* livestream */) {
                    builder.putLong(MediaMetadata.METADATA_KEY_DURATION, C.TIME_UNSET)
                } else {
                    builder.putLong(MediaMetadata.METADATA_KEY_DURATION, durationMs)
                }

                if (artwork != null) {
                    builder.putBitmap(MediaMetadataCompat.METADATA_KEY_ART, artwork)
                    builder.putBitmap(MediaMetadataCompat.METADATA_KEY_ALBUM_ART, artwork)
                }

                mediaSession.setMetadata(builder.build())
            }
        }
    }

    @RequiresApi(Build.VERSION_CODES.ECLAIR)
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null) return START_NOT_STICKY
        if (intent.action == Intent.ACTION_MEDIA_BUTTON) {
            if (AssetsAudioPlayerPlugin.instance?.assetsAudioPlayer?.hasNotificationPlayer() != true) {
                stopSelf()
                return START_NOT_STICKY
            }
            MediaButtonsReceiver.getMediaSessionCompat(applicationContext).let {
                MediaButtonReceiver.handleIntent(it, intent)
            }
        }
        when (val notificationAction = intent.getSerializableExtra(EXTRA_NOTIFICATION_ACTION)) {
            is NotificationAction.Show -> {
                displayNotification(notificationAction)
            }
            is NotificationAction.Hide -> {
                hideNotif()
            }
        }
        return START_NOT_STICKY
    }

    /**
     * Tapping the notification body opens the app directly. Android 12+ blocks
     * activities started from a broadcast receiver behind a notification tap
     * (the "trampoline" restriction), so this must be an activity intent.
     */
    private fun createContentIntent(playerId: String, audioMetas: AudioMetas): PendingIntent? {
        val activity = packageManager.getLaunchIntentForPackage(packageName)?.component ?: return null
        // Same shape as the launcher's intent (MAIN + LAUNCHER + component, no
        // package), so Android brings the existing task forward. A mismatch
        // could start a second MainActivity on top of a picker or Settings,
        // and two activities would fight over the shared Flutter engine.
        val launch = Intent.makeMainActivity(activity)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(EXTRA_PLAYER_ID, playerId)
                .putExtra(TRACK_ID, audioMetas.trackID)
        return PendingIntent.getActivity(this, 0, launch, FLAG_IMMUTABLE or FLAG_UPDATE_CURRENT)
    }

    private fun createReturnIntent(forAction: String, forPlayer: String, audioMetas: AudioMetas): Intent {
        return Intent(this, NotificationActionReceiver::class.java)
                .setAction(forAction)
                .putExtra(EXTRA_PLAYER_ID, forPlayer)
                .putExtra(TRACK_ID, audioMetas.trackID)
    }

    @RequiresApi(Build.VERSION_CODES.ECLAIR)
    private fun displayNotification(action: NotificationAction.Show) {
        if (AssetsAudioPlayerPlugin.instance?.assetsAudioPlayer?.getPlayer(action.playerId) == null) {
            hideNotif()
            return
        }
        val revision = updateGuard.next()
        artworkJob?.cancel()
        if (currentArtwork != action.audioMetas.image) {
            currentArtwork = action.audioMetas.image
            currentBitmap = null
        }
        // State and lifecycle update synchronously. Decoding artwork can only
        // enhance this same revision, never replay an old pause or old track.
        displayNotification(action, currentBitmap, updateLifecycle = true)
        if (currentBitmap != null) return
        if (action.audioMetas.image == null && action.audioMetas.imageOnLoadError == null) return
        artworkJob = notificationScope.launch {
            val image = ImageDownloader.loadBitmap(context = applicationContext, imageMetas = action.audioMetas.image)
            val bitmap = image ?: ImageDownloader.loadBitmap(context = applicationContext, imageMetas = action.audioMetas.imageOnLoadError)
            if (bitmap != null && updateGuard.isCurrent(revision)) {
                currentBitmap = bitmap
                displayNotification(action, bitmap, updateLifecycle = false)
            }
        }
    }

    /**
     * Status bar icons must be a white silhouette; a full-colour launcher icon
     * renders as a solid square. Apps provide `drawable/ic_stat_pocket_music`.
     */
    private fun getSmallIcon(context: Context): Int {
        val statusIcon = context.resources.getIdentifier("ic_stat_pocket_music", "drawable", context.packageName)
        return statusIcon.takeIf { it != 0 }
                ?: context.applicationInfo.icon.takeIf { it != 0 }
                ?: android.R.drawable.ic_media_play
    }
    
    private fun getPlayIcon(context: Context, resourceName: String?): Int {
        return android.R.drawable.ic_media_play
    }
    
    private fun getPauseIcon(context: Context, resourceName: String?): Int {
        return android.R.drawable.ic_media_pause
    }
    
    private fun getNextIcon(context: Context, resourceName: String?): Int {
        return android.R.drawable.ic_media_next
    }
    
    private fun getPrevIcon(context: Context, resourceName: String?): Int {
        return android.R.drawable.ic_media_previous
    }
    
    private fun getStopIcon(context: Context, resourceName: String?): Int {
        return android.R.drawable.ic_media_pause
    }

    private fun getCustomIconOrDefault(context: Context, manifestName: String, resourceName: String?, defaultIcon: Int): Int {
        try {
            // by resource name
            val customIconFromName = getResourceID(resourceName)
            if (customIconFromName != null) {
                return customIconFromName
            }

            //by manifest
            val appInfos = context.packageManager.getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
            val customIconFromManifest = appInfos.metaData.get(manifestName) as? Int
            if (customIconFromManifest != null) {
                return customIconFromManifest
            }
        } catch (t: Throwable) {
            //print(t)
        }

        //if customIconFromName is null or customIconFromManifest is null
        return defaultIcon
    }

    private fun getResourceID(iconName: String?): Int? {
        return iconName?.let { name ->
            resources.getIdentifier(name, "drawable", applicationContext.packageName)
        }
    }

    @RequiresApi(Build.VERSION_CODES.ECLAIR)
    private fun displayNotification(action: NotificationAction.Show, bitmap: Bitmap?, updateLifecycle: Boolean) {
        createNotificationChannel()
        val mediaSession = MediaButtonsReceiver.getMediaSessionCompat(applicationContext)

        val notificationSettings = action.notificationSettings

        updateNotifMetaData(
                context = applicationContext,
                display = notificationSettings.seekBarEnabled,
                title = action.audioMetas.title,
                artist = action.audioMetas.artist,
                album = action.audioMetas.album,
                durationMs = action.durationMs,
                artwork = bitmap
        )

        val contentIntent = createContentIntent(action.playerId, action.audioMetas)
        // Lock screen, Bluetooth and system media surfaces open the app the same way.
        contentIntent?.let { mediaSession.setSessionActivity(it) }

        val toggleIntent = createReturnIntent(forAction = NotificationAction.ACTION_TOGGLE, forPlayer = action.playerId, audioMetas = action.audioMetas)
                .putExtra(EXTRA_NOTIFICATION_ACTION, action.copyWith(
                        isPlaying = !action.isPlaying
                ))
        val pendingToggleIntent = PendingIntent.getBroadcast(this, 0, toggleIntent, FLAG_IMMUTABLE or FLAG_UPDATE_CURRENT)
        MediaButtonReceiver.handleIntent(mediaSession, toggleIntent)

        val context = this

        val player = AssetsAudioPlayerPlugin.instance?.assetsAudioPlayer?.getPlayer(action.playerId) ?: return

        val callback = object: MediaSessionCompat.Callback() {
            override fun onPlay() {
                dispatch(MediaControlRouter.Action.PLAY)
            }

            override fun onPause() {
                dispatch(MediaControlRouter.Action.PAUSE)
            }

            override fun onStop() {
                dispatch(MediaControlRouter.Action.STOP)
            }

            override fun onSkipToPrevious() {
                dispatch(MediaControlRouter.Action.PREVIOUS)
            }

            override fun onSkipToNext() {
                dispatch(MediaControlRouter.Action.NEXT)
            }

            override fun onMediaButtonEvent(mediaButtonEvent: Intent?): Boolean {
                val command = MediaButtonsReceiver.actionFromIntent(mediaButtonEvent)
                    ?: return super.onMediaButtonEvent(mediaButtonEvent)
                dispatch(command)
                return true
            }

            private fun dispatch(command: MediaControlRouter.Action) {
                MediaControlRouter.dispatch(command, player.isPlaying,
                    toggle = player::askPlayOrPause,
                    next = player::next,
                    previous = player::prev,
                    stop = player::askStop,
                    play = player::askPlay,
                    pause = player::askPause)
            }

            override fun onSeekTo(pos: Long) {
                player.seek(pos)
            }

            //override fun onCustomAction(action: String, extras: Bundle?) {
                //when (action) {
                //    CUSTOM_ACTION_1 -> doCustomAction1(extras)
                //    CUSTOM_ACTION_2 -> doCustomAction2(extras)
                //    else -> {
                //        Log.w(TAG, "Unknown custom action $action")
                //    }
                //}
            //}

        }

        mediaSession.setCallback(callback)

        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
                //prev
                .apply {
                    if (notificationSettings.prevEnabled) {
                        addAction(getPrevIcon(context, action.notificationSettings.previousIcon), "Previous",
                                PendingIntent.getBroadcast(context, 0, createReturnIntent(forAction = NotificationAction.ACTION_PREV, forPlayer = action.playerId, audioMetas = action.audioMetas), FLAG_IMMUTABLE or FLAG_UPDATE_CURRENT)
                        )
                    }
                }
                //play/pause
                .apply {
                    if (notificationSettings.playPauseEnabled) {
                        addAction(
                                if (action.isPlaying) getPauseIcon(context, action.notificationSettings.pauseIcon) else getPlayIcon(context, action.notificationSettings.playIcon),
                                if (action.isPlaying) "Pause" else "Play",
                                pendingToggleIntent
                        )
                    }
                }
                //next
                .apply {
                    if (notificationSettings.nextEnabled) {
                        addAction(getNextIcon(context, action.notificationSettings.nextIcon), "Next", PendingIntent.getBroadcast(context, 0,
                                createReturnIntent(forAction = NotificationAction.ACTION_NEXT, forPlayer = action.playerId, audioMetas = action.audioMetas), FLAG_IMMUTABLE or FLAG_UPDATE_CURRENT)
                        )
                    }
                }
                //stop
                .apply {
                    if (notificationSettings.stopEnabled) {
                        addAction(getStopIcon(context, action.notificationSettings.stopIcon), "Stop", PendingIntent.getBroadcast(context, 0,
                                createReturnIntent(forAction = NotificationAction.ACTION_STOP, forPlayer = action.playerId, audioMetas = action.audioMetas), FLAG_IMMUTABLE or FLAG_UPDATE_CURRENT)
                        )
                    }
                }
                .setStyle(androidx.media.app.NotificationCompat.MediaStyle()
                        .also {
                            when (notificationSettings.numberEnabled()) {
                                1 -> it.setShowActionsInCompactView(0)
                                2 -> it.setShowActionsInCompactView(0, 1)
                                3 -> it.setShowActionsInCompactView(0, 1, 2)
                                4 -> it.setShowActionsInCompactView(0, 1, 2)
                                else -> it.setShowActionsInCompactView()
                            }
                        }
                        .setShowCancelButton(true)
                        .setMediaSession(mediaSession.sessionToken)
                )
                .setSmallIcon(getSmallIcon(context))
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setPriority(NotificationCompat.PRIORITY_MAX)
                .setContentTitle(action.audioMetas.title)
                .setContentText(action.audioMetas.artist)
                .setOnlyAlertOnce(true)
                .setOngoing(action.isPlaying)
                .also {
                    if (!action.audioMetas.album.isNullOrEmpty()) {
                        it.setSubText(action.audioMetas.album)
                    }
                }
                .setContentIntent(contentIntent)
                .also {
                    if (bitmap != null) {
                        it.setLargeIcon(bitmap)
                    }
                }
                .setShowWhen(false)
                .build()

        val manager = NotificationManagerCompat.from(applicationContext)
        if (!updateLifecycle) {
            manager.notify(NOTIFICATION_ID, notification)
            return
        }
        try {
            isForeground = PlaybackServiceLifecycle.publishNotification(
                isPlaying = action.isPlaying,
                isForeground = isForeground,
                promote = {
                    if (Build.VERSION.SDK_INT >= 29) {
                        startForeground(NOTIFICATION_ID, notification, FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
                    } else {
                        startForeground(NOTIFICATION_ID, notification)
                    }
                },
                notify = { manager.notify(NOTIFICATION_ID, notification) },
                demote = { stopForeground(STOP_FOREGROUND_DETACH) },
            )
        } catch (error: IllegalStateException) {
            // Android can reject a background restart after a system stop.
            // Keep the process and controls recoverable instead of crashing.
            Log.w(MEDIA_SESSION_TAG, "Playback service promotion rejected", error)
            manager.notify(NOTIFICATION_ID, notification)
            // Also discharge startForegroundService's promotion deadline.
            stopSelf()
            player.pause()
        }

    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                    CHANNEL_ID,
                    "Foreground Service Channel",
                    android.app.NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "assets_audio_player"
                setShowBadge(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }

            NotificationManagerCompat.from(applicationContext).createNotificationChannel(
                    serviceChannel
            )
        }
    }

    @RequiresApi(Build.VERSION_CODES.ECLAIR)
    private fun hideNotif() {
        updateGuard.invalidate()
        artworkJob?.cancel()
        isForeground = false
        NotificationManagerCompat.from(applicationContext).cancel(NOTIFICATION_ID)
        stopForeground(true)
        stopSelf()
    }

    @RequiresApi(Build.VERSION_CODES.ECLAIR)
    override fun onTaskRemoved(rootIntent: Intent) {
        PlaybackServiceLifecycle.onTaskRemoved(
            isPlaying = AssetsAudioPlayerPlugin.instance?.assetsAudioPlayer?.hasOngoingPlayback() == true,
            stopService = ::hideNotif,
        )
    }

    override fun onCreate() {
        super.onCreate()
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onDestroy() {
        updateGuard.invalidate()
        notificationScope.cancel()
        isForeground = false
        super.onDestroy()
    }

}
