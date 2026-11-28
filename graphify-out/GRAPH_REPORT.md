# Graph Report - pocket-music  (2026-11-28)

## Corpus Check
- 277 files · ~135,546 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1997 nodes · 2993 edges · 134 communities (94 shown, 27 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 51 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Plugin Dart Player Core
- App MusicController Queue State
- Android Player.kt Engine
- Playable Audio Playlist Model
- iOS Music.swift Player
- Plugin Player Group
- Audio Widget And Errors
- macOS Music.swift Player
- JSON State Store
- Plugin Cache Downloader
- App Android MainActivity
- App IndexedSongList A-Z Rail
- Notification Metas Settings
- App Song Playlist Models
- MusicController Tests
- App iOS AppDelegate Library
- macOS Plugin Registrar
- Player Builders
- App LibraryScreen
- Android NotificationService
- App Playback Ports
- Example Record Demo
- Example Playing Controls
- Notification Image Downloader
- Swift URL Helpers
- Example Main Demo
- App Library Port Tests
- App Song Widgets Menus
- App Playback Adapter Tests
- Android Stop When Call
- App AssetsPlayback Adapter
- Example Livestream Demo
- macOS Player Errors
- Example Media Query Demo
- Android MediaPlayer Impl
- Android ExoPlayer Impl
- App Song Model
- App Feature Docs
- Android Player Registry
- Example Loop Demo
- Example Seek Widget
- Android PlayerImplem Base
- App iOS Scene Tests
- Changelog Plugin Concepts
- Example App State
- Android Plugin Entry
- Android Player Finder
- App Mini Player Widgets
- QA Verification Docs
- Example Multiples Demo
- Example Old Main
- Player Builder Extensions
- App Now Playing Queue Sheet
- App Playlist Song Picker
- Swift Slow-Mo Player Item
- Example Streams Demo
- Publish Workflow
- Example Cache Demo
- Example Insert Demo
- Android Media Control Router
- Example Audio Widget Demo
- Example Test Demo
- Notification Update Guard
- Android Headset Manager
- App Platform Library Channel
- App Theme Colors
- Plugin Cache Manager
- Example Icon Font
- Example Group Demo
- Android Player Errors
- Android Media Buttons Receiver
- Media Session Callback
- App Root Widget
- Swift CMTime Helpers
- iOS Artwork Source
- Example Update Livestream
- App Entry Point
- Phone Audio Focus Strategy
- Android Notification Manager
- ExoPlayer Session Listener
- Media Control Router Tests
- Service Lifecycle Tests
- Example Null Safety Notes
- Network Settings Utils
- Android Audio Metas
- Custom Media Button Receiver
- Notification Action Receiver
- Notification Return Intents
- Android URI Resolver
- App Android Application Engine
- Android Notification Settings
- ExoPlayer Media Types
- Android Audio Focus Strategy
- Gradle Wrapper Script
- Example Forward Rewind
- iOS ObjC Plugin Shim
- Plugin App Lifecycle
- Playback Service Lifecycle
- Example Plugin Registrant
- Type Ref: NotificationPlaybackActionsTes
- Type Ref: JsonStateStore
- Type Ref: example/MainActivity.kt
- Type Ref: Audio
- Type Ref: deployWeb.sh
- Type Ref: widget_test.dart
- Type Ref: fix_lint.sh
- Type Ref: format.sh
- Type Ref: publish.sh
- Type Ref: build-android-release.sh
- Type Ref: install-android.sh
- Type Ref: install-ios.sh
- Type Ref: AssetsAudioPlayer
- Type Ref: AudioFocusStrategy?
- Type Ref: bool?
- Type Ref: double?
- Type Ref: int?
- Type Ref: MethodChannel
- Type Ref: NotificationAction?
- Type Ref: NotificationSettings?
- Type Ref: Player
- Type Ref: String?

## God Nodes (most connected - your core abstractions)
1. `Player` - 59 edges
2. `Player` - 59 edges
3. `Player` - 40 edges
4. `NotificationService` - 29 edges
5. `AssetsAudioPlayerPlugin` - 20 edges
6. `AssetsAudioPlayer` - 18 edges
7. `PlayerImplemExoPlayer` - 17 edges
8. `PocketMusicLibrary` - 15 edges
9. `Pocket Music` - 15 edges
10. `PlayerImplem` - 14 edges

## Surprising Connections (you probably didn't know these)
- `Playlist (mutable, startIndex, replaceAt)` --semantically_similar_to--> `Dart-owned queue (controller stops at real queue end)`  [INFERRED] [semantically similar]
  CHANGELOG.md → docs/qa/2026-10-25-playback-and-library.md
- `audio.updateMetas` --semantically_similar_to--> `Service-owned artwork decoding with revision checks`  [INFERRED] [semantically similar]
  CHANGELOG.md → docs/qa/2026-10-25-playback-and-library.md
- `_MyAppState` --conceptually_related_to--> `Null safety migration (3.0.0)`  [AMBIGUOUS]
  example/README.md → CHANGELOG.md
- `Publish workflow (push to master)` --conceptually_related_to--> `Maintained local AssetsAudioPlayer fork`  [AMBIGUOUS]
  .github/workflows/publish.yml → README.md
- `ExoPlayer Android backend` --conceptually_related_to--> `Maintained local AssetsAudioPlayer fork`  [INFERRED]
  CHANGELOG.md → README.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Android background playback reliability fixes (0.1.2)** — docs_qa_2026_10_25_playback_and_library_intermediate_stop_opt_out, docs_qa_2026_10_25_playback_and_library_artwork_revision_checks, docs_qa_2026_10_25_playback_and_library_single_cancellable_ticker, docs_qa_2026_10_25_playback_and_library_explicit_play_pause_intent, readme_android_media_foreground_service [EXTRACTED 1.00]
- **Dart-owned queue and play-order model** — docs_qa_2026_10_25_playback_and_library_dart_owned_queue, readme_up_next_list, app_readme_reorderable_queue, readme_collection_scoped_search [INFERRED 0.85]
- **Offline-only privacy guarantees** — readme_privacy_model, app_readme_playback_adapter_remote_url_rejection, app_readme_backup_exclusion, app_readme_ios_document_picker_import [INFERRED 0.85]

## Communities (134 total, 27 thin omitted)

### Community 0 - "Plugin Dart Player Core"
Cohesion: 0.01
Nodes (175): applifecycle.dart, cache/cache.dart, cache/cache_downloader.dart, cache/cache_manager.dart, errors.dart, _acceptUserOpen, addNotificationOpenAction, allPlayers (+167 more)

### Community 1 - "App MusicController Queue State"
Cohesion: 0.02
Nodes (85): _activeUpNext, activeUpNextSong, addSongsToPlaylist, addToPlaylist, addToQueue, addToUpNext, albums, artists (+77 more)

### Community 2 - "Android Player.kt Engine"
Cohesion: 0.06
Nodes (19): HeadsetStrategy, none, pauseOnUnplug, pauseOnUnplugPlayOnPlug, PlaybackPositionTicker, ForwardHandler, AudioFocusStrategy, AudioMetas (+11 more)

### Community 3 - "Playable Audio Playlist Model"
Cohesion: 0.04
Nodes (50): add, addAll, album, artist, asset, audios, AudioType, audioTypeDescription (+42 more)

### Community 4 - "iOS Music.swift Player"
Cohesion: 0.12
Nodes (14): AVAudioPlayerDelegate, AVQueuePlayer, Double, FlutterResult, Int, Equatable, Float, Timer (+6 more)

### Community 5 - "Plugin Player Group"
Cohesion: 0.05
Nodes (42): BehaviorSubject, add, addAll, _addPlayer, audio, AudioFinished, audios, _audiosWithPlayers (+34 more)

### Community 6 - "Audio Widget And Errors"
Cohesion: 0.05
Nodes (39): ../assets_audio_player.dart, AssetsAudioPlayerError, AssetsAudioPlayerErrorHandler, AssetsAudioPlayerErrorType, AssetsAudioPlayerGroupErrorHandler, currentPosition, error, ErrorHandler (+31 more)

### Community 7 - "macOS Music.swift Player"
Cohesion: 0.14
Nodes (13): AVAudioSession, Any, AudioFocusStrategy, Bool, Float64, AudioMetas, NotificationSettings, Player (+5 more)

### Community 8 - "JSON State Store"
Cohesion: 0.05
Nodes (36): _directory, _file, read, write, dart:convert, Directory?, build, createState (+28 more)

### Community 9 - "Plugin Cache Downloader"
Cohesion: 0.05
Nodes (36): Completer, assets_audio_player, AssetsAudioPlayerCache, AudioKeyTransformer, CachePathProvider, defaultAssetsAudioPlayerCache, CacheDownloader, CacheDownloadInfos (+28 more)

### Community 10 - "App Android MainActivity"
Cohesion: 0.08
Nodes (21): Activity, Context, FlutterActivity, FlutterEngine, Intent, MethodChannel, MainActivity, Uri (+13 more)

### Community 11 - "App IndexedSongList A-Z Rail"
Cohesion: 0.06
Nodes (36): _activeLetter, alphabetizeSongs, build, collection, _combiningMarks, controller, createState, didUpdateWidget (+28 more)

### Community 12 - "Notification Metas Settings"
Cohesion: 0.06
Nodes (33): Hide, AudioMetas, NotificationSettings, Serializable, NotificationAction, Show, AndroidResDrawable, audioId (+25 more)

### Community 13 - "App Song Playlist Models"
Cohesion: 0.06
Nodes (33): @immutable, LocalPlaylist, Song, Audio get, NotificationSettings, MetasImage, assetAudioPath, audio (+25 more)

### Community 14 - "MusicController Tests"
Cohesion: 0.06
Nodes (33): active, changes, controller, denied, dispose, emitZeroOnOpen, events, fail (+25 more)

### Community 15 - "App iOS AppDelegate Library"
Cohesion: 0.09
Nodes (23): AppDelegate, PocketMusicLibrary, .musicDirectory, Any, Bool, FlutterBinaryMessenger, FlutterMethodChannel, FlutterResult (+15 more)

### Community 16 - "macOS Plugin Registrar"
Cohesion: 0.10
Nodes (19): FlutterBinaryMessenger, FlutterMethodChannel, FlutterPluginRegistrar, FlutterPlugin, FlutterMethodCall, FlutterPluginRegistrar, FlutterResult, SwiftAssetsAudioPlayerPlugin (+11 more)

### Community 17 - "Player Builders"
Cohesion: 0.07
Nodes (30): build, builder, builderType, createState, current, currentPosition, CurrentWidgetBuilder, forwardRewindSpeed (+22 more)

### Community 18 - "App LibraryScreen"
Cohesion: 0.07
Nodes (29): build, c, category, CollectionPage, _CollectionPageState, controller, createState, destination (+21 more)

### Community 19 - "Android NotificationService"
Cohesion: 0.15
Nodes (9): NotificationPlaybackActions, Bitmap, Context, NotificationAction, NotificationService, Job, MediaMetadataCompat, PlaybackStateCompat (+1 more)

### Community 20 - "App Playback Ports"
Cohesion: 0.07
Nodes (28): AssetsPlayback, bindRemoteControls, changes, completed, dispose, duration, error, failedCount (+20 more)

### Community 21 - "Example Record Demo"
Cohesion: 0.08
Nodes (25): build, _buildText, createState, _current, _currentStatus, _init, initState, localFileSystem (+17 more)

### Community 22 - "Example Playing Controls"
Cohesion: 0.09
Nodes (20): ../asset_audio_player_icons.dart, audio, imageUrl, MyAudio, name, build, isPlaying, isPlaylist (+12 more)

### Community 23 - "Notification Image Downloader"
Cohesion: 0.17
Nodes (11): ImageDownloader, CustomTarget, CustomTarget, CustomTarget, Bitmap, Context, PartialImportException, CustomTarget (+3 more)

### Community 24 - "Swift URL Helpers"
Cohesion: 0.13
Nodes (10): String, URL, fetchAudioMetas(), NSDictionary, AssetAudioPlayerError, AudioFocusStrategy, fetchAudioMetas(), NetworkError (+2 more)

### Community 25 - "Example Main Demo"
Cohesion: 0.09
Nodes (21): _assetsAudioPlayer, audios, build, _assetsAudioPlayer, audios, build, createState, dispose (+13 more)

### Community 26 - "App Library Port Tests"
Cohesion: 0.11
Nodes (19): PlatformLibrary, LibraryPort, FakeLibrary, controller, largeLibrary, library, main, openLibrary (+11 more)

### Community 27 - "App Song Widgets Menus"
Cohesion: 0.10
Nodes (21): build, choosePlaylist, collection, controller, createState, dispose, initial, input (+13 more)

### Community 28 - "App Playback Adapter Tests"
Cohesion: 0.11
Nodes (19): channel, main, adapter, calls, channel, local, main, native (+11 more)

### Community 29 - "Android Stop When Call"
Cohesion: 0.14
Nodes (10): AudioState, AUTHORIZED_TO_PLAY, FORBIDDEN, REDUCE_VOLUME, AudioFocusStrategy, Listener, StopWhenCall, AudioFocusStrategy (+2 more)

### Community 30 - "App AssetsPlayback Adapter"
Cohesion: 0.10
Nodes (20): bindRemoteControls, changes, dispose, _disposed, _emit, _events, open, _openingError (+12 more)

### Community 31 - "Example Livestream Demo"
Cohesion: 0.10
Nodes (20): MyApp, MyApp, build, createState, downloadedFilePath, downloadingProgress, _init, initState (+12 more)

### Community 32 - "macOS Player Errors"
Cohesion: 0.14
Nodes (8): AssetAudioPlayerError, AssetAudioPlayerError, AudioFocusStrategy, NetworkError, parseAudioFocusStrategy(), PlayerError, MediaPlayer, Notification

### Community 33 - "Example Media Query Demo"
Cohesion: 0.10
Nodes (18): AssetsAudioPlayer get, _assetsAudioPlayer, audios, build, createState, dispose, fetchAudios, find (+10 more)

### Community 34 - "Android MediaPlayer Impl"
Cohesion: 0.14
Nodes (6): Context, DurationMS, FlutterPlugin, PlayerImplemMediaPlayer, PlayerImplemTesterMediaPlayer, toMapString()

### Community 35 - "Android ExoPlayer Impl"
Cohesion: 0.16
Nodes (7): IncompatibleException, Context, FlutterPlugin, Throwable, PlayerImplemExoPlayer, ExoPlayer, MediaSource

### Community 36 - "App Song Model"
Cohesion: 0.11
Nodes (16): artworkPath, copyWith, duration, fromJson, hashCode, name, operator, RepeatMode (+8 more)

### Community 37 - "App Feature Docs"
Cohesion: 0.16
Nodes (18): Backup disabled / excluded from backup, iPhone document-picker import to private storage, Library refresh reconciliation, Android MediaStore scan, Playback adapter rejects remote URLs, Pocket Music Flutter app, Reorderable queue pinning current song, Restored sessions start paused (+10 more)

### Community 38 - "Android Player Registry"
Cohesion: 0.20
Nodes (5): AssetsAudioPlayer, FlutterPlugin, MethodChannel, Player, MethodCall

### Community 39 - "Example Loop Demo"
Cohesion: 0.14
Nodes (11): Cocoa, _assetsAudioPlayer, build, createState, initState, main, MyApp, _MyAppState (+3 more)

### Community 40 - "Example Seek Widget"
Cohesion: 0.12
Nodes (16): double get, build, createState, currentPosition, didUpdateWidget, duration, durationToString, initState (+8 more)

### Community 41 - "Android PlayerImplem Base"
Cohesion: 0.13
Nodes (5): Context, DurationMS, FlutterPlugin, PlayerImplem, FlutterPlugin

### Community 42 - "App iOS Scene Tests"
Cohesion: 0.17
Nodes (9): SceneDelegate, RunnerTests, AVFoundation, Flutter, FlutterSceneDelegate, UIKit, UniformTypeIdentifiers, XCTest (+1 more)

### Community 43 - "Changelog Plugin Concepts"
Cohesion: 0.16
Nodes (15): assets_audio_player changelog, audio.updateMetas, AudioFocusStrategy, Bluetooth headset actions, HeadPhoneStrategy, Loop mode (none/single/playlist), showNotification via MPNowPlayingInfoCenter (iOS), RealtimePlayingInfos stream (+7 more)

### Community 44 - "Example App State"
Cohesion: 0.23
Nodes (15): _MyAppState, _MyHomePageState, _MyAppState, _MyHomePageState, _MyHomePageState, _MyAppState, _MyAppState, _MyAppState (+7 more)

### Community 45 - "Android Plugin Entry"
Cohesion: 0.21
Nodes (7): ActivityAware, ActivityPluginBinding, AssetsAudioPlayerPlugin, AssetsAudioPlayer, Intent, MethodCallHandler, NewIntentListener

### Community 46 - "Android Player Finder"
Cohesion: 0.27
Nodes (8): Throwable, NoPlayerFoundException, PlayerFinder, PlayerFinderConfiguration, PlayerImplemTester, PlayerWithDuration, PlayerImplemTesterExoPlayer, T

### Community 47 - "App Mini Player Widgets"
Cohesion: 0.14
Nodes (13): MiniPlayer, CoverArt, SongMenu, SongTile, MyApp, MyApp, MyApp, build (+5 more)

### Community 48 - "QA Verification Docs"
Cohesion: 0.20
Nodes (14): On-device verification (RMX3363 Android 13, iPhone 12 Pro Max iOS 26.5), Automated test verification limits, playInBackground mode, Playlist (mutable, startIndex, replaceAt), Dart-owned queue (controller stops at real queue end), ForegroundServiceStartNotAllowedException, Opt-out of plugin per-track native stop, Playback and library update 0.1.2 (QA) (+6 more)

### Community 49 - "Example Multiples Demo"
Cohesion: 0.15
Nodes (13): _assetsAudioPlayer, audios, build, createState, dispose, find, initState, main (+5 more)

### Community 50 - "Example Old Main"
Cohesion: 0.14
Nodes (13): _assetsAudioPlayer, audios, build, createState, dispose, durationToString, initState, loopModeText (+5 more)

### Community 51 - "Player Builder Extensions"
Cohesion: 0.14
Nodes (13): AssetAudioPlayerBuilder, AssetAudioPlayerGroupBuilder, builderCurrent, builderCurrentPosition, builderForwardRewindSpeed, builderIsBuffering, builderIsPlaying, builderLoopMode (+5 more)

### Community 52 - "App Now Playing Queue Sheet"
Cohesion: 0.17
Nodes (12): _groups, build, controller, createState, dragging, NowPlaying, _NowPlayingState, showPlayer (+4 more)

### Community 53 - "App Playlist Song Picker"
Cohesion: 0.17
Nodes (12): build, controller, createState, dispose, playlistId, PlaylistSongPicker, _PlaylistSongPickerState, query (+4 more)

### Community 54 - "Swift Slow-Mo Player Item"
Cohesion: 0.15
Nodes (13): AVPlayerItem, SlowMoPlayerItem, .canPlayFastForward, .canPlayFastReverse, .canPlayReverse, .canPlaySlowForward, .canPlaySlowReverse, SlowMoPlayerItem (+5 more)

### Community 55 - "Example Streams Demo"
Cohesion: 0.15
Nodes (12): _assetsAudioPlayer, audios, build, createState, dispose, find, initState, main (+4 more)

### Community 56 - "Publish Workflow"
Cohesion: 0.21
Nodes (12): Publish package step (root), Publish web step (assets_audio_player_web), Publish workflow (push to master), path_provider_android/foundation dependency overrides, pocket_music package (0.1.2+3), ExoPlayer Android backend, Web support (assets_audio_player_web), assets_audio_player plugin (3.1.1) (+4 more)

### Community 57 - "Example Cache Demo"
Cohesion: 0.17
Nodes (11): build, createState, downloadingProgress, initState, main, mp3Url, MyApp, MyHomePage (+3 more)

### Community 58 - "Example Insert Demo"
Cohesion: 0.17
Nodes (11): _assetsAudioPlayer, build, country, createState, initState, main, MyApp, _MyAppState (+3 more)

### Community 59 - "Android Media Control Router"
Cohesion: 0.22
Nodes (8): Action, NEXT, PAUSE, PLAY, PREVIOUS, STOP, TOGGLE, MediaControlRouter

### Community 60 - "Example Audio Widget Demo"
Cohesion: 0.20
Nodes (10): build, createState, _currentPosition, main, MyApp, MyHomePage, MyPageWithAudio, _MyPageWithAudioState (+2 more)

### Community 61 - "Example Test Demo"
Cohesion: 0.20
Nodes (10): assetsAudioPlayer, build, count, createState, currentAudio, Home, HomeState, initState (+2 more)

### Community 63 - "Android Headset Manager"
Cohesion: 0.31
Nodes (5): HeadsetManager, BroadcastReceiver, Context, Intent, MusicIntentReceiver

### Community 64 - "App Platform Library Channel"
Cohesion: 0.20
Nodes (9): _channel, importFiles, isLocalMediaPath, openSettings, scan, _songs, uri, models.dart (+1 more)

### Community 65 - "App Theme Colors"
Cohesion: 0.20
Nodes (9): colors, copper, ink, musicTheme, muted, panel, seconds, timeLabel (+1 more)

### Community 66 - "Plugin Cache Manager"
Cohesion: 0.20
Nodes (9): cache.dart, cache_downloader.dart, AssetsAudioPlayerCacheManager, _download, _downloadingElements, _fileExists, _instance, transform (+1 more)

### Community 67 - "Example Icon Font"
Cohesion: 0.20
Nodes (9): AssetAudioPlayerIcons, _kFontFam, pause, play, stop, to_end, to_start, static const (+1 more)

### Community 68 - "Example Group Demo"
Cohesion: 0.20
Nodes (9): _assetsAudioPlayerGroup, audios, build, createState, dispose, find, initState, main (+1 more)

### Community 69 - "Android Player Errors"
Cohesion: 0.22
Nodes (6): AssetAudioPlayerThrowable, Throwable, NetworkError, PlayerError, UnreachableException, PlaybackException

### Community 70 - "Android Media Buttons Receiver"
Cohesion: 0.39
Nodes (4): Context, Intent, MediaButtonsReceiver, MediaSessionCompat

### Community 72 - "App Root Widget"
Cohesion: 0.22
Nodes (8): MusicController, build, controller, PocketMusicApp, ChangeNotifier, ../core/music_controller.dart, ui/library_screen.dart, ui/music_theme.dart

### Community 74 - "iOS Artwork Source"
Cohesion: 0.22
Nodes (5): String, URL, Foundation, ArtworkSource, ArtworkSourceTest

### Community 75 - "Example Update Livestream"
Cohesion: 0.22
Nodes (8): _assetsAudioPlayer, audio, build, createState, initState, main, MyApp, _MyAppState

### Community 76 - "App Entry Point"
Cohesion: 0.25
Nodes (7): controller, main, core/assets_playback.dart, core/json_state_store.dart, core/platform_library.dart, dart:async, player_app.dart

### Community 77 - "Phone Audio Focus Strategy"
Cohesion: 0.25
Nodes (7): AudioFocusStrategy, describeAudioFocusStrategy, describeHeadPhoneStrategy, HeadPhoneStrategy, request, resumeAfterInterruption, resumeOthersPlayersAfterDone

### Community 78 - "Android Notification Manager"
Cohesion: 0.33
Nodes (3): AudioMetas, NotificationSettings, NotificationManager

### Community 79 - "ExoPlayer Session Listener"
Cohesion: 0.29
Nodes (3): Listener, Listener, Listener

### Community 82 - "Example Null Safety Notes"
Cohesion: 0.38
Nodes (7): Null safety migration (3.0.0), assets_audio_player example app, _MyAppState, _MyAppState._next, _MyAppState._open, _MyAppState._playPause, _MyAppState._prev

### Community 83 - "Network Settings Utils"
Cohesion: 0.29
Nodes (5): defaultHeaders, NetworkSettings, addIfNotNull, MapUtils, Map

### Community 84 - "Android Audio Metas"
Cohesion: 0.67
Nodes (5): AudioMetas, fetchAudioMetas(), fetchImageMetas(), ImageMetas, Serializable

### Community 85 - "Custom Media Button Receiver"
Cohesion: 0.53
Nodes (4): CustomMediaButtonReceiver, Context, Intent, MediaButtonReceiver

### Community 86 - "Notification Action Receiver"
Cohesion: 0.53
Nodes (4): BroadcastReceiver, Context, Intent, NotificationActionReceiver

### Community 87 - "Notification Return Intents"
Cohesion: 0.33
Nodes (3): AudioMetas, Intent, IBinder

### Community 89 - "App Android Application Engine"
Cohesion: 0.60
Nodes (3): FlutterEngine, PocketMusicApplication, Application

### Community 90 - "Android Notification Settings"
Cohesion: 0.60
Nodes (3): fetchNotificationSettings(), Serializable, NotificationSettings

### Community 91 - "ExoPlayer Media Types"
Cohesion: 0.40
Nodes (5): Type, DASH, Default, HLS, SmoothStreaming

### Community 92 - "Android Audio Focus Strategy"
Cohesion: 0.40
Nodes (3): AudioFocusStrategy, None, Request

### Community 93 - "Gradle Wrapper Script"
Cohesion: 0.60
Nodes (3): gradlew script, die(), warn()

### Community 94 - "Example Forward Rewind"
Cohesion: 0.40
Nodes (4): build, _button, ForwardRewindSelector, speed

### Community 95 - "iOS ObjC Plugin Shim"
Cohesion: 0.50
Nodes (3): AssetsAudioPlayerPlugin, +registerWithRegistrar, NSObject

### Community 96 - "Plugin App Lifecycle"
Cohesion: 0.40
Nodes (4): didChangeAppLifecycleState, isActive, PlayInBackground, package:flutter/widgets.dart

### Community 98 - "Example Plugin Registrant"
Cohesion: 0.50
Nodes (3): registerPlugins, package:assets_audio_player_web/web/assets_audio_player_web.dart, package:flutter_web_plugins/flutter_web_plugins.dart

### Community 100 - "Type Ref: JsonStateStore"
Cohesion: 0.67
Nodes (3): JsonStateStore, StateStore, MemoryStore

### Community 102 - "Type Ref: Audio"
Cohesion: 0.67
Nodes (3): Audio, Playable, Playlist

## Ambiguous Edges - Review These
- `Maintained local AssetsAudioPlayer fork` → `Publish workflow (push to master)`  [AMBIGUOUS]
  .github/workflows/publish.yml · relation: conceptually_related_to
- `Null safety migration (3.0.0)` → `_MyAppState`  [AMBIGUOUS]
  example/README.md · relation: conceptually_related_to

## Knowledge Gaps
- **944 isolated node(s):** `NetworkError`, `UnreachableException`, `PlayerError`, `none`, `pauseOnUnplug` (+939 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1192 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **27 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What is the exact relationship between `Maintained local AssetsAudioPlayer fork` and `Publish workflow (push to master)`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._
- **What is the exact relationship between `Null safety migration (3.0.0)` and `_MyAppState`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._
- **Why does `NotificationService` connect `Android NotificationService` to `Android Player.kt Engine`, `Android Audio Metas`, `Notification Update Guard`, `Notification Return Intents`?**
  _High betweenness centrality (0.075) - this node is a cross-community bridge._
- **Why does `FlutterMacOS` connect `Example Loop Demo` to `Swift URL Helpers`, `macOS Player Errors`?**
  _High betweenness centrality (0.075) - this node is a cross-community bridge._
- **Why does `Player` connect `Android Player.kt Engine` to `Android PlayerImplem Base`, `Android MediaPlayer Impl`, `Android ExoPlayer Impl`, `Android Player Errors`?**
  _High betweenness centrality (0.068) - this node is a cross-community bridge._
- **What connects `NetworkError`, `UnreachableException`, `PlayerError` to the rest of the system?**
  _944 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Plugin Dart Player Core` be split into smaller, more focused modules?**
  _Cohesion score 0.011363636363636364 - nodes in this community are weakly interconnected._