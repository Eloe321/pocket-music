# Pocket Music — guide for AI sessions

Private, offline MP3 player for Android and iPhone, built with Flutter. No network, accounts or analytics.

## Map

| Path | What it is |
|---|---|
| `app/` | **The app.** Flutter project `pocket_music`. Start here. |
| `app/lib/core/music_controller.dart` | All app state: library, queue, Up next, shuffle, playlists, favorites, persistence. A `ChangeNotifier`; commands are serialized through `_run`. |
| `app/lib/core/assets_playback.dart`, `ports.dart` | Adapter from the controller to the native player (`PlaybackPort`), plus remote/media-button bindings. |
| `app/lib/core/platform_library.dart` | Method channel `pocket_music/library` (scan, import, settings). |
| `app/lib/ui/library_screen.dart` | Home (Library / Favorites / Playlists tabs) and `CollectionPage` (album, artist, playlist). |
| `app/lib/ui/song_search.dart` | `SearchArea`: every search bar. Results float over the page (blurred panel) instead of filtering it; ranking in `searchSongs`. |
| `app/lib/ui/now_playing.dart` | `MiniPlayer` (swipe left/right = next/previous), full `NowPlaying` screen, queue sheet (optimistic reorder). |
| `app/lib/ui/song_widgets.dart` | `SongTile` (swipe = Play next), `SongMenu`, cover art, multi-playlist picker sheet. |
| `app/lib/ui/indexed_song_list.dart` | Fixed-extent song list with `#`/A–Z rail. |
| `app/android/app/src/main/kotlin/local/eloe/pocket_music/` | `MainActivity` (library channel), `MusicLibrary` (MediaStore scan/import), `PocketMusicApplication` (engine kept alive for background playback). |
| `lib/`, `android/`, `ios/`, `macos/`, `darwin/` | Local fork of the `assets_audio_player` plugin: native playback, foreground service, notification, lock screen. Notification code lives in `android/src/main/kotlin/.../notification/`. |
| `example/` | Upstream plugin demos. **Not** part of the app; ignore unless working on the plugin. |
| `docs/qa/` | Device QA write-ups with root causes and fixes. |
| `docs/brand/` | App icon master (`icon.svg`) and concepts. Android vectors and iOS PNGs are generated from it. |

## Build, test, install

```sh
cd app && flutter test && flutter analyze      # Dart tests + lints
./scripts/build-android-release.sh             # APK → app/build/app/outputs/flutter-apk/app-release.apk
./scripts/install-android.sh                   # needs ANDROID_SDK_ROOT, one phone over adb
```

Release builds use the Mac's debug key for sideloading; keep the same machine so updates keep the user's library.

## Conventions

- Queue order is owned in Dart; the native player only plays one file at a time.
- UI reads controller state via `ListenableBuilder`; never mutate controller lists from widgets.
- Keep tests green: `app/test/` covers controller logic, adapters, navigation and layout.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost), and commit `graphify-out/` with the change.
- No graphify installed? `uv tool install graphifyy` (or `pip install graphifyy`).
