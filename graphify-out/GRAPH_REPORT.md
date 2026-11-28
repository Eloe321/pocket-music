# Graph Report - pocket-music  (2026-11-28)

## Corpus Check
- 163 files · ~142,461 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 2159 nodes · 3142 edges · 148 communities (102 shown, 31 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 22 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e5c19376`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- src/assets_audio_player.dart
- music_controller.dart
- Player
- playable.dart
- Player
- player_group.dart
- audio_widget.dart
- Player
- main_update_playlist.dart
- cache_downloader.dart
- MainActivity
- indexed_song_list.dart
- notification.dart
- playing.dart
- music_controller_test.dart
- PocketMusicLibrary
- Music
- player_builders.dart
- library_screen.dart
- NotificationService
- ports.dart
- main_record.dart
- PlayingControls.dart
- ImageDownloader.kt
- ios/Classes/Music.swift
- example/lib/main.dart
- library_navigation_test.dart
- song_widgets.dart
- assets_playback_test.dart
- StopWhenCall
- assets_playback.dart
- StatefulWidget
- String
- main_media_query.dart
- PlayerImplemMediaPlayer
- PlayerImplemExoPlayer
- models.dart
- Pocket Music
- AssetsAudioPlayer
- main_loop.dart
- PositionSeekWidget.dart
- PlayerImplem
- CHANGELOG.md
- Playback and library update — 0.1.2
- State
- AssetsAudioPlayerPlugin
- PlayerFinder
- StatelessWidget
- Pocket Music
- package:assets_audio_player/assets_audio_player.dart
- old_main.dart
- player_builders_ext.dart
- now_playing.dart
- playlist_song_picker.dart
- SlowMoPlayerItem
- main_streams.dart
- assets_audio_player plugin (3.1.1)
- AssetsAudioPlayer.swift
- main_insert.dart
- song_search.dart
- main_audio_widget.dart
- main_test.dart
- NotificationUpdateGuard
- HeadsetManager
- platform_library.dart
- package:flutter/material.dart
- cache_manager.dart
- asset_audio_player_icons.dart
- main_group.dart
- AssetAudioPlayerThrowable
- MediaButtonsReceiver
- main_local_file.dart
- MusicController
- CMTime
- .url
- main_update_livestream.dart
- lib/assets_audio_player.dart
- PhoneStrategy.dart
- NotificationManager
- Listener
- MediaControlRouterTest
- PlaybackServiceLifecycleTest
- assets_audio_player_example
- Map
- AudioMetas.kt
- CustomMediaButtonReceiver.kt
- NotificationActionReceiver.kt
- NotificationService.kt
- UriResolver
- PocketMusicApplication
- NotificationSettings.kt
- Type
- AudioFocusStrategy
- gradlew
- ForwardRewindSelector.dart
- AssetsAudioPlayerPlugin
- applifecycle.dart
- PlaybackServiceLifecycle
- generated_plugin_registrant.dart
- PlaybackStateCompat
- StateStore
- example/MainActivity.kt
- Audio
- deployWeb.sh
- widget_test.dart
- fix_lint.sh
- format.sh
- publish.sh
- build-android-release.sh
- install-android.sh
- install-ios.sh
- AssetsAudioPlayer
- AudioFocusStrategy?
- bool?
- double?
- int?
- MethodChannel
- NotificationAction?
- NotificationSettings?
- Player
- String?
- ui_test.dart
- cache.dart
- Callback
- Pocket Music — guide for AI sessions
- json_state_store.dart
- AssetsPlayback
- PlaySpeedSelector.dart
- _groups
- _PocketMarkPainter
- app/ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md
- SearchArea
- example/ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md

## God Nodes (most connected - your core abstractions)
1. `Player` - 59 edges
2. `Player` - 59 edges
3. `Player` - 40 edges
4. `NotificationService` - 30 edges
5. `AssetsAudioPlayerPlugin` - 20 edges
6. `AssetsAudioPlayer` - 18 edges
7. `PlayerImplemExoPlayer` - 17 edges
8. `PocketMusicLibrary` - 15 edges
9. `PlayerImplem` - 14 edges
10. `PlayerImplemMediaPlayer` - 14 edges

## Surprising Connections (you probably didn't know these)
- `Publish package step (root)` --references--> `assets_audio_player plugin (3.1.1)`  [INFERRED]
  .github/workflows/publish.yml → pubspec.yaml
- `AssetsAudioPlayer` --calls--> `NotificationManager`  [INFERRED]
  android/src/main/kotlin/com/github/florent37/assets_audio_player/AssetsAudioPlayerPlugin.kt → android/src/main/kotlin/com/github/florent37/assets_audio_player/notification/NotificationManager.kt
- `AssetsAudioPlayer` --calls--> `UriResolver`  [INFERRED]
  android/src/main/kotlin/com/github/florent37/assets_audio_player/AssetsAudioPlayerPlugin.kt → android/src/main/kotlin/com/github/florent37/assets_audio_player/Resolver.kt
- `NotificationService` --calls--> `NotificationUpdateGuard`  [INFERRED]
  android/src/main/kotlin/com/github/florent37/assets_audio_player/notification/NotificationService.kt → android/src/main/kotlin/com/github/florent37/assets_audio_player/notification/NotificationUpdateGuard.kt
- `PlayerFinder` --calls--> `PlayerImplemTesterMediaPlayer`  [INFERRED]
  android/src/main/kotlin/com/github/florent37/assets_audio_player/playerimplem/PlayerFinder.kt → android/src/main/kotlin/com/github/florent37/assets_audio_player/playerimplem/PlayerImplemMediaPlayer.kt

## Import Cycles
- None detected.

## Communities (148 total, 31 thin omitted)

### Community 0 - "src/assets_audio_player.dart"
Cohesion: 0.01
Nodes (175): applifecycle.dart, cache/cache.dart, cache/cache_downloader.dart, cache/cache_manager.dart, errors.dart, _acceptUserOpen, addNotificationOpenAction, allPlayers (+167 more)

### Community 1 - "music_controller.dart"
Cohesion: 0.02
Nodes (83): _activeUpNext, activeUpNextSong, addSongsToPlaylist, addToPlaylist, addToQueue, addToUpNext, albums, artists (+75 more)

### Community 2 - "Player"
Cohesion: 0.05
Nodes (27): HeadsetStrategy, none, pauseOnUnplug, pauseOnUnplugPlayOnPlug, Action, NEXT, PAUSE, PLAY (+19 more)

### Community 3 - "playable.dart"
Cohesion: 0.04
Nodes (50): add, addAll, album, artist, asset, audios, AudioType, audioTypeDescription (+42 more)

### Community 4 - "Player"
Cohesion: 0.11
Nodes (18): AVAudioPlayerDelegate, AVAudioSession, AVQueuePlayer, Any, Double, FlutterResult, Int, Equatable (+10 more)

### Community 5 - "player_group.dart"
Cohesion: 0.05
Nodes (42): BehaviorSubject, add, addAll, _addPlayer, audio, AudioFinished, audios, _audiosWithPlayers (+34 more)

### Community 6 - "audio_widget.dart"
Cohesion: 0.05
Nodes (39): ../assets_audio_player.dart, AssetsAudioPlayerError, AssetsAudioPlayerErrorHandler, AssetsAudioPlayerErrorType, AssetsAudioPlayerGroupErrorHandler, currentPosition, error, ErrorHandler (+31 more)

### Community 7 - "Player"
Cohesion: 0.15
Nodes (9): AudioFocusStrategy, Bool, Float64, AudioMetas, NotificationSettings, Player, .currentTimeMs, .playing (+1 more)

### Community 8 - "main_update_playlist.dart"
Cohesion: 0.13
Nodes (14): build, createState, dio, downloadFileTo, downloadingProgress, _downloadInParallel, initState, main (+6 more)

### Community 9 - "cache_downloader.dart"
Cohesion: 0.13
Nodes (14): CacheDownloader, CacheDownloadInfos, CacheDownloadListener, completer, _dispose, downloadAndSave, downloadInfosListener, _DownloadWaiter (+6 more)

### Community 10 - "MainActivity"
Cohesion: 0.08
Nodes (21): Activity, Context, FlutterActivity, FlutterEngine, Intent, MethodChannel, MainActivity, Uri (+13 more)

### Community 11 - "indexed_song_list.dart"
Cohesion: 0.05
Nodes (37): _activeLetter, alphabetizeSongs, build, collection, _combiningMarks, controller, createState, didUpdateWidget (+29 more)

### Community 12 - "notification.dart"
Cohesion: 0.06
Nodes (33): Hide, AudioMetas, NotificationSettings, Serializable, NotificationAction, Show, AndroidResDrawable, audioId (+25 more)

### Community 13 - "playing.dart"
Cohesion: 0.06
Nodes (33): @immutable, LocalPlaylist, Song, Audio get, NotificationSettings, MetasImage, assetAudioPath, audio (+25 more)

### Community 14 - "music_controller_test.dart"
Cohesion: 0.06
Nodes (33): active, changes, controller, denied, dispose, emitZeroOnOpen, events, fail (+25 more)

### Community 15 - "PocketMusicLibrary"
Cohesion: 0.06
Nodes (32): AppDelegate, PocketMusicLibrary, .musicDirectory, Any, Bool, FlutterBinaryMessenger, FlutterMethodChannel, FlutterResult (+24 more)

### Community 16 - "Music"
Cohesion: 0.10
Nodes (19): FlutterBinaryMessenger, FlutterMethodChannel, FlutterPluginRegistrar, FlutterPlugin, FlutterMethodCall, FlutterPluginRegistrar, FlutterResult, SwiftAssetsAudioPlayerPlugin (+11 more)

### Community 17 - "player_builders.dart"
Cohesion: 0.07
Nodes (30): build, builder, builderType, createState, current, currentPosition, CurrentWidgetBuilder, forwardRewindSpeed (+22 more)

### Community 18 - "library_screen.dart"
Cohesion: 0.08
Nodes (25): build, c, category, CollectionPage, _CollectionPageState, controller, createState, destination (+17 more)

### Community 19 - "NotificationService"
Cohesion: 0.22
Nodes (4): Bitmap, Context, NotificationAction, NotificationService

### Community 20 - "ports.dart"
Cohesion: 0.08
Nodes (23): bindRemoteControls, changes, completed, dispose, duration, error, failedCount, importFiles (+15 more)

### Community 21 - "main_record.dart"
Cohesion: 0.08
Nodes (25): build, _buildText, createState, _current, _currentStatus, _init, initState, localFileSystem (+17 more)

### Community 22 - "PlayingControls.dart"
Cohesion: 0.14
Nodes (12): ../asset_audio_player_icons.dart, build, isPlaying, isPlaylist, _loopIcon, loopMode, PlayingControls, build (+4 more)

### Community 23 - "ImageDownloader.kt"
Cohesion: 0.17
Nodes (11): ImageDownloader, CustomTarget, CustomTarget, CustomTarget, Bitmap, Context, PartialImportException, CustomTarget (+3 more)

### Community 24 - "ios/Classes/Music.swift"
Cohesion: 0.13
Nodes (10): AssetAudioPlayerError, fetchAudioMetas(), Notification, NSDictionary, AssetAudioPlayerError, AudioFocusStrategy, fetchAudioMetas(), NetworkError (+2 more)

### Community 25 - "example/lib/main.dart"
Cohesion: 0.06
Nodes (31): _assetsAudioPlayer, audios, build, _assetsAudioPlayer, audios, build, createState, dispose (+23 more)

### Community 26 - "library_navigation_test.dart"
Cohesion: 0.14
Nodes (13): controller, inResults, largeLibrary, library, main, openLibrary, main, core/music_controller_test.dart (+5 more)

### Community 27 - "song_widgets.dart"
Cohesion: 0.06
Nodes (32): added, before, build, choosePlaylist, collection, color, controller, count (+24 more)

### Community 28 - "assets_playback_test.dart"
Cohesion: 0.11
Nodes (19): channel, main, adapter, calls, channel, local, main, native (+11 more)

### Community 29 - "StopWhenCall"
Cohesion: 0.14
Nodes (10): AudioState, AUTHORIZED_TO_PLAY, FORBIDDEN, REDUCE_VOLUME, AudioFocusStrategy, Listener, StopWhenCall, AudioFocusStrategy (+2 more)

### Community 30 - "assets_playback.dart"
Cohesion: 0.10
Nodes (20): bindRemoteControls, changes, dispose, _disposed, _emit, _events, open, _openingError (+12 more)

### Community 31 - "StatefulWidget"
Cohesion: 0.10
Nodes (20): MyApp, build, createState, downloadedFilePath, downloadingProgress, _init, initState, main (+12 more)

### Community 32 - "String"
Cohesion: 0.15
Nodes (7): String, URL, AssetAudioPlayerError, AudioFocusStrategy, NetworkError, parseAudioFocusStrategy(), PlayerError

### Community 33 - "main_media_query.dart"
Cohesion: 0.15
Nodes (12): AssetsAudioPlayer get, _assetsAudioPlayer, audios, build, createState, dispose, fetchAudios, find (+4 more)

### Community 34 - "PlayerImplemMediaPlayer"
Cohesion: 0.13
Nodes (7): Context, DurationMS, FlutterPlugin, PlayerImplemMediaPlayer, PlayerImplemTesterMediaPlayer, toMapString(), MediaPlayer

### Community 35 - "PlayerImplemExoPlayer"
Cohesion: 0.14
Nodes (7): Context, FlutterPlugin, PlayerImplemExoPlayer, Listener, ExoPlayer, MediaSource, PlaybackException

### Community 36 - "models.dart"
Cohesion: 0.11
Nodes (16): artworkPath, copyWith, duration, fromJson, hashCode, name, operator, RepeatMode (+8 more)

### Community 37 - "Pocket Music"
Cohesion: 0.20
Nodes (9): Credits and license, Install or update Android, Install or update iPhone, Pocket Music, Privacy, Requirements, Run while developing, Verification (+1 more)

### Community 38 - "AssetsAudioPlayer"
Cohesion: 0.20
Nodes (5): AssetsAudioPlayer, FlutterPlugin, MethodChannel, Player, MethodCall

### Community 39 - "main_loop.dart"
Cohesion: 0.25
Nodes (7): _assetsAudioPlayer, build, createState, initState, main, MyApp, _MyAppState

### Community 40 - "PositionSeekWidget.dart"
Cohesion: 0.12
Nodes (16): double get, build, createState, currentPosition, didUpdateWidget, duration, durationToString, initState (+8 more)

### Community 41 - "PlayerImplem"
Cohesion: 0.13
Nodes (5): Context, DurationMS, FlutterPlugin, PlayerImplem, FlutterPlugin

### Community 42 - "CHANGELOG.md"
Cohesion: 0.02
Nodes (86): 0.0.1, 1.2.0, 1.2.1, 1.2.3, 1.2.4, 1.2.5, 1.2.6, 1.2.7 (+78 more)

### Community 43 - "Playback and library update — 0.1.2"
Cohesion: 0.33
Nodes (5): Automated validation, Device validation, Evidence and fixes, Playback and library update — 0.1.2, Reported behavior

### Community 44 - "State"
Cohesion: 0.23
Nodes (15): _MyAppState, _MyHomePageState, _MyAppState, _MyHomePageState, _MyHomePageState, _MyAppState, _MyAppState, _MyAppState (+7 more)

### Community 45 - "AssetsAudioPlayerPlugin"
Cohesion: 0.21
Nodes (7): ActivityAware, ActivityPluginBinding, AssetsAudioPlayerPlugin, AssetsAudioPlayer, Intent, MethodCallHandler, NewIntentListener

### Community 46 - "PlayerFinder"
Cohesion: 0.23
Nodes (10): Throwable, NoPlayerFoundException, PlayerFinder, PlayerFinderConfiguration, PlayerImplemTester, PlayerWithDuration, IncompatibleException, Throwable (+2 more)

### Community 47 - "StatelessWidget"
Cohesion: 0.18
Nodes (11): _SearchPanel, _Shelf, _TopResult, CoverArt, _PlaylistChoice, PocketMark, SongMenu, SongTile (+3 more)

### Community 48 - "Pocket Music"
Cohesion: 0.40
Nodes (4): Local development, Pocket Music, Privacy, Verification limits

### Community 49 - "package:assets_audio_player/assets_audio_player.dart"
Cohesion: 0.10
Nodes (19): _assetsAudioPlayer, audios, build, createState, dispose, find, initState, main (+11 more)

### Community 50 - "old_main.dart"
Cohesion: 0.13
Nodes (14): _assetsAudioPlayer, audios, build, createState, dispose, durationToString, initState, loopModeText (+6 more)

### Community 51 - "player_builders_ext.dart"
Cohesion: 0.14
Nodes (13): AssetAudioPlayerBuilder, AssetAudioPlayerGroupBuilder, builderCurrent, builderCurrentPosition, builderForwardRewindSpeed, builderIsBuffering, builderIsPlaying, builderLoopMode (+5 more)

### Community 52 - "now_playing.dart"
Cohesion: 0.06
Nodes (33): build, c, _changeTrack, _changing, controller, createState, dispose, dragging (+25 more)

### Community 53 - "playlist_song_picker.dart"
Cohesion: 0.17
Nodes (12): build, _choice, controller, createState, playlistId, PlaylistSongPicker, _PlaylistSongPickerState, saving (+4 more)

### Community 54 - "SlowMoPlayerItem"
Cohesion: 0.15
Nodes (13): AVPlayerItem, SlowMoPlayerItem, .canPlayFastForward, .canPlayFastReverse, .canPlayReverse, .canPlaySlowForward, .canPlaySlowReverse, SlowMoPlayerItem (+5 more)

### Community 55 - "main_streams.dart"
Cohesion: 0.15
Nodes (12): _assetsAudioPlayer, audios, build, createState, dispose, find, initState, main (+4 more)

### Community 56 - "assets_audio_player plugin (3.1.1)"
Cohesion: 0.33
Nodes (7): Publish package step (root), Publish web step (assets_audio_player_web), Publish workflow (push to master), path_provider_android/foundation dependency overrides, pocket_music package (0.1.2+3), assets_audio_player plugin (3.1.1), AssetsAudioPlayerPlugin

### Community 57 - "AssetsAudioPlayer.swift"
Cohesion: 0.11
Nodes (15): Cocoa, build, createState, downloadingProgress, initState, main, mp3Url, MyApp (+7 more)

### Community 58 - "main_insert.dart"
Cohesion: 0.17
Nodes (11): _assetsAudioPlayer, build, country, createState, initState, main, MyApp, _MyAppState (+3 more)

### Community 59 - "song_search.dart"
Cohesion: 0.04
Nodes (46): albums, artists, build, child, _close, createState, dispose, empty (+38 more)

### Community 60 - "main_audio_widget.dart"
Cohesion: 0.20
Nodes (10): build, createState, _currentPosition, main, MyApp, MyHomePage, MyPageWithAudio, _MyPageWithAudioState (+2 more)

### Community 61 - "main_test.dart"
Cohesion: 0.20
Nodes (10): assetsAudioPlayer, build, count, createState, currentAudio, Home, HomeState, initState (+2 more)

### Community 63 - "HeadsetManager"
Cohesion: 0.31
Nodes (5): HeadsetManager, BroadcastReceiver, Context, Intent, MusicIntentReceiver

### Community 64 - "platform_library.dart"
Cohesion: 0.15
Nodes (12): _channel, importFiles, isLocalMediaPath, openSettings, PlatformLibrary, scan, _songs, uri (+4 more)

### Community 65 - "package:flutter/material.dart"
Cohesion: 0.11
Nodes (16): controller, main, colors, copper, ink, musicTheme, muted, panel (+8 more)

### Community 66 - "cache_manager.dart"
Cohesion: 0.20
Nodes (9): cache.dart, cache_downloader.dart, AssetsAudioPlayerCacheManager, _download, _downloadingElements, _fileExists, _instance, transform (+1 more)

### Community 67 - "asset_audio_player_icons.dart"
Cohesion: 0.20
Nodes (9): AssetAudioPlayerIcons, _kFontFam, pause, play, stop, to_end, to_start, static const (+1 more)

### Community 68 - "main_group.dart"
Cohesion: 0.18
Nodes (10): _assetsAudioPlayerGroup, audios, build, createState, dispose, find, initState, main (+2 more)

### Community 69 - "AssetAudioPlayerThrowable"
Cohesion: 0.33
Nodes (5): AssetAudioPlayerThrowable, Throwable, NetworkError, PlayerError, UnreachableException

### Community 70 - "MediaButtonsReceiver"
Cohesion: 0.39
Nodes (4): Context, Intent, MediaButtonsReceiver, MediaSessionCompat

### Community 71 - "main_local_file.dart"
Cohesion: 0.14
Nodes (13): build, createState, dio, _downloadButton, downloadedFilePath, downloadFileTo, downloadingProgress, initState (+5 more)

### Community 72 - "MusicController"
Cohesion: 0.22
Nodes (8): MusicController, build, controller, PocketMusicApp, ChangeNotifier, ../core/music_controller.dart, ui/library_screen.dart, ui/music_theme.dart

### Community 74 - ".url"
Cohesion: 0.22
Nodes (5): String, URL, Foundation, ArtworkSource, ArtworkSourceTest

### Community 75 - "main_update_livestream.dart"
Cohesion: 0.22
Nodes (8): _assetsAudioPlayer, audio, build, createState, initState, main, MyApp, _MyAppState

### Community 76 - "lib/assets_audio_player.dart"
Cohesion: 0.15
Nodes (12): assets_audio_player, library, package:assets_audio_player/src/assets_audio_player.dart, package:assets_audio_player/src/builders/player_builders.dart, package:assets_audio_player/src/builders/player_builders_ext.dart, package:assets_audio_player/src/cache/cache.dart, package:assets_audio_player/src/errors.dart, package:assets_audio_player/src/loop.dart (+4 more)

### Community 77 - "PhoneStrategy.dart"
Cohesion: 0.25
Nodes (7): AudioFocusStrategy, describeAudioFocusStrategy, describeHeadPhoneStrategy, HeadPhoneStrategy, request, resumeAfterInterruption, resumeOthersPlayersAfterDone

### Community 78 - "NotificationManager"
Cohesion: 0.33
Nodes (3): AudioMetas, NotificationSettings, NotificationManager

### Community 83 - "Map"
Cohesion: 0.29
Nodes (5): defaultHeaders, NetworkSettings, addIfNotNull, MapUtils, Map

### Community 84 - "AudioMetas.kt"
Cohesion: 0.67
Nodes (5): AudioMetas, fetchAudioMetas(), fetchImageMetas(), ImageMetas, Serializable

### Community 85 - "CustomMediaButtonReceiver.kt"
Cohesion: 0.53
Nodes (4): CustomMediaButtonReceiver, Context, Intent, MediaButtonReceiver

### Community 86 - "NotificationActionReceiver.kt"
Cohesion: 0.53
Nodes (4): BroadcastReceiver, Context, Intent, NotificationActionReceiver

### Community 87 - "NotificationService.kt"
Cohesion: 0.18
Nodes (7): AudioMetas, Intent, IBinder, Job, MediaMetadataCompat, PendingIntent, Service

### Community 89 - "PocketMusicApplication"
Cohesion: 0.60
Nodes (3): FlutterEngine, PocketMusicApplication, Application

### Community 90 - "NotificationSettings.kt"
Cohesion: 0.60
Nodes (3): fetchNotificationSettings(), Serializable, NotificationSettings

### Community 91 - "Type"
Cohesion: 0.40
Nodes (5): Type, DASH, Default, HLS, SmoothStreaming

### Community 92 - "AudioFocusStrategy"
Cohesion: 0.40
Nodes (3): AudioFocusStrategy, None, Request

### Community 93 - "gradlew"
Cohesion: 0.60
Nodes (3): gradlew script, die(), warn()

### Community 94 - "ForwardRewindSelector.dart"
Cohesion: 0.40
Nodes (4): build, _button, ForwardRewindSelector, speed

### Community 95 - "AssetsAudioPlayerPlugin"
Cohesion: 0.50
Nodes (3): AssetsAudioPlayerPlugin, +registerWithRegistrar, NSObject

### Community 96 - "applifecycle.dart"
Cohesion: 0.29
Nodes (6): AppLifecycleObserver, didChangeAppLifecycleState, isActive, PlayInBackground, package:flutter/widgets.dart, WidgetsBindingObserver

### Community 98 - "generated_plugin_registrant.dart"
Cohesion: 0.50
Nodes (3): registerPlugins, package:assets_audio_player_web/web/assets_audio_player_web.dart, package:flutter_web_plugins/flutter_web_plugins.dart

### Community 99 - "PlaybackStateCompat"
Cohesion: 0.29
Nodes (3): NotificationPlaybackActions, NotificationPlaybackActionsTest, PlaybackStateCompat

### Community 100 - "StateStore"
Cohesion: 0.67
Nodes (3): JsonStateStore, StateStore, MemoryStore

### Community 102 - "Audio"
Cohesion: 0.67
Nodes (3): Audio, Playable, Playlist

### Community 134 - "ui_test.dart"
Cohesion: 0.18
Nodes (10): controller, gate, GatedStore, inResults, library, main, write, Completer (+2 more)

### Community 135 - "cache.dart"
Cohesion: 0.20
Nodes (9): AssetsAudioPlayerCache, AudioKeyTransformer, CachePathProvider, defaultAssetsAudioPlayerCache, from, removeHttpSpecialCharsFromStrings, package:assets_audio_player/src/playable.dart, return (+1 more)

### Community 137 - "Pocket Music — guide for AI sessions"
Cohesion: 0.25
Nodes (6): Agent guide, Build, test, install, Conventions, graphify, Map, Pocket Music — guide for AI sessions

### Community 138 - "json_state_store.dart"
Cohesion: 0.25
Nodes (7): _directory, _file, read, write, dart:convert, Directory?, package:path_provider/path_provider.dart

### Community 139 - "AssetsPlayback"
Cohesion: 0.40
Nodes (5): AssetsPlayback, PlaybackPort, RemotePlaybackPort, FakePlayback, ZeroOnOpen

### Community 140 - "PlaySpeedSelector.dart"
Cohesion: 0.40
Nodes (4): build, _button, playSpeed, PlaySpeedSelector

### Community 141 - "_groups"
Cohesion: 0.67
Nodes (3): _groups, showPlayer, MaterialPageRoute

### Community 142 - "_PocketMarkPainter"
Cohesion: 0.67
Nodes (3): _PocketMarkPainter, _RecordPainter, CustomPainter

## Knowledge Gaps
- **1122 isolated node(s):** `NetworkError`, `UnreachableException`, `PlayerError`, `none`, `pauseOnUnplug` (+1117 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1375 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **31 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `FlutterMacOS` connect `AssetsAudioPlayer.swift` to `ios/Classes/Music.swift`, `String`?**
  _High betweenness centrality (0.096) - this node is a cross-community bridge._
- **Why does `Player` connect `Player` to `String`, `Player`, `CMTime`, `Music`, `SlowMoPlayerItem`, `ios/Classes/Music.swift`?**
  _High betweenness centrality (0.060) - this node is a cross-community bridge._
- **Why does `NotificationService` connect `NotificationService` to `Player`, `PlaybackStateCompat`, `AudioMetas.kt`, `NotificationService.kt`, `NotificationUpdateGuard`?**
  _High betweenness centrality (0.056) - this node is a cross-community bridge._
- **What connects `NetworkError`, `UnreachableException`, `PlayerError` to the rest of the system?**
  _1122 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `src/assets_audio_player.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.011363636363636364 - nodes in this community are weakly interconnected._
- **Should `music_controller.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.023809523809523808 - nodes in this community are weakly interconnected._
- **Should `Player` be split into smaller, more focused modules?**
  _Cohesion score 0.051106639839034206 - nodes in this community are weakly interconnected._