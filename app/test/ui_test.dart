import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_music/core/music_controller.dart';
import 'package:pocket_music/player_app.dart';
import 'core/music_controller_test.dart' as fixtures;

/// Lets a test hold the disk write open, like a slow phone saving a big library.
class GatedStore extends fixtures.MemoryStore {
  Completer<void>? gate;
  @override
  Future<void> write(Map<String, dynamic> value) async {
    await gate?.future;
    await super.write(value);
  }
}

Finder inResults(Finder finder) => find.descendant(
  of: find.byKey(const Key('search-results')),
  matching: finder,
);

void main() {
  late MusicController controller;
  late fixtures.FakeLibrary library;
  setUp(() {
    library = fixtures.FakeLibrary();
    controller = MusicController(
      library: library,
      playback: fixtures.FakePlayback(),
      store: fixtures.MemoryStore(),
    );
  });
  tearDown(() => controller.dispose());

  testWidgets('album and artist groups open their own song collections', (
    tester,
  ) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Album'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('song-a')), findsOneWidget);
    expect(find.byKey(const Key('song-b')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Artists'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Artist a'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('song-a')), findsOneWidget);
    expect(find.byKey(const Key('song-b')), findsNothing);
  });
  testWidgets(
    'populated denied library still opens system permission settings',
    (tester) async {
      library.denied = true;
      await controller.initialize();
      await tester.pumpWidget(PocketMusicApp(controller: controller));
      await tester.tap(find.byTooltip('Library options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open app settings'));
      await tester.pumpAndSettle();
      expect(library.settingsCalls, 1);
    },
  );
  testWidgets(
    'song menus add and remove playlist membership and support rename and delete',
    (tester) async {
      await controller.initialize();
      await controller.createPlaylist('Evening');
      await tester.pumpWidget(PocketMusicApp(controller: controller));
      await tester.tap(find.byTooltip('More options for Song a'));
      await tester.pumpAndSettle();
      expect(find.text('Play next'), findsOneWidget);
      expect(find.textContaining('Up next'), findsNothing);
      await tester.tap(find.text('Add to playlist'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();
      expect(find.text('Add to playlists'), findsOneWidget);
      await tester.tap(find.byKey(const Key('playlist-choice-done')));
      await tester.pumpAndSettle();
      expect(controller.playlists.single.songIds, ['a']);
      await tester.tap(find.byKey(const Key('nav-playlists')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Playlist options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename playlist'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('playlist-name')),
        'Night walk',
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(controller.playlists.single.name, 'Night walk');
      await tester.tap(find.byTooltip('More options for Song a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove from playlist'));
      await tester.pumpAndSettle();
      expect(controller.playlists.single.songIds, isEmpty);
      await tester.tap(find.byTooltip('Playlist options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete playlist'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(controller.playlists, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('queue removal and drag reorder preserve the selected track', (
    tester,
  ) async {
    library.songs.add(fixtures.song('d'));
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('song-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mini-player')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Show queue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show queue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Song a from queue'));
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'b');
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle_rounded).last),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await drag.moveBy(const Offset(0, -20));
    await tester.pump(const Duration(milliseconds: 500));
    await drag.moveBy(const Offset(0, -220));
    await tester.pump(const Duration(milliseconds: 400));
    await drag.up();
    await tester.pumpAndSettle();
    expect(controller.queue.map((song) => song.id), ['b', 'd', 'c']);
    expect(controller.currentSong?.id, 'b');
    final downward = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle_rounded).first),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await downward.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 500));
    await downward.moveBy(const Offset(0, 220));
    await tester.pump(const Duration(milliseconds: 400));
    await downward.up();
    await tester.pumpAndSettle();
    expect(controller.queue.map((song) => song.id), ['b', 'c', 'd']);
    expect(controller.currentSong?.id, 'b');
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'queue sheet pins the playing song above upcoming and played songs',
    (tester) async {
      await controller.initialize();
      await tester.runAsync(() async {
        await controller.playQueue(library.songs);
        await controller.next();
      });
      await tester.pumpWidget(PocketMusicApp(controller: controller));
      await tester.tap(find.byKey(const Key('mini-player')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Show queue').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Show queue').last);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      final current = find.descendant(of: sheet, matching: find.text('Song b'));
      final upcoming = find.descendant(
        of: sheet,
        matching: find.text('Song c'),
      );
      final played = find.descendant(of: sheet, matching: find.text('Song a'));
      expect(
        tester.getTopLeft(current).dy,
        lessThan(tester.getTopLeft(upcoming).dy),
      );
      expect(
        tester.getTopLeft(upcoming).dy,
        lessThan(tester.getTopLeft(played).dy),
      );
      expect(
        find.descendant(
          of: sheet,
          matching: find.textContaining('Playing now'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('empty library explains local access and offers file import', (
    tester,
  ) async {
    library.songs = [];
    library.denied = true;
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    expect(find.text('Your music, on your phone.'), findsOneWidget);
    expect(find.text('Import files'), findsWidgets);
    expect(find.text('Allow audio access'), findsOneWidget);
    expect(find.text('Pocket Music'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('search overlays artist matches without filtering the list', (
    tester,
  ) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.enterText(find.byType(TextField).first, 'Artist b');
    await tester.pumpAndSettle();
    expect(inResults(find.byKey(const Key('song-b'))), findsOneWidget);
    expect(inResults(find.byKey(const Key('song-a'))), findsNothing);
    // The library underneath keeps every song.
    expect(find.byKey(const Key('song-a')), findsOneWidget);
  });
  testWidgets('a song can be added to several playlists in one sheet', (
    tester,
  ) async {
    await controller.initialize();
    await controller.createPlaylist('Evening');
    await controller.createPlaylist('Gym');
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byTooltip('More options for Song a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evening'));
    await tester.pump();
    await tester.tap(find.text('Gym'));
    await tester.pump();
    await tester.tap(find.text('Evening'));
    await tester.pump();
    await tester.tap(find.text('Evening'));
    await tester.pumpAndSettle();
    // Still open after three taps; nothing saved until it closes.
    expect(find.text('Add to playlists'), findsOneWidget);
    expect(controller.playlists.every((p) => p.songIds.isEmpty), isTrue);
    await tester.tap(find.byKey(const Key('playlist-choice-done')));
    await tester.pumpAndSettle();
    expect(controller.playlists.map((p) => p.songIds), [
      ['a'],
      ['a'],
    ]);
    expect(find.text('Added to 2 playlists'), findsOneWidget);
  });
  testWidgets('swiping the mini player changes track both ways', (
    tester,
  ) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('song-a')));
    await tester.pumpAndSettle();
    final track = find.byKey(const Key('mini-player-track'));
    await tester.drag(track, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'b');
    await tester.drag(track, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'a');
    // A short nudge springs back without skipping.
    await tester.drag(track, const Offset(-20, 0));
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'a');
    expect(tester.getTopLeft(track).dx, lessThan(40));
  });
  testWidgets('a tap during the swipe animation leaves swiping working', (
    tester,
  ) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('song-a')));
    await tester.pumpAndSettle();
    final track = find.byKey(const Key('mini-player-track'));
    await tester.drag(track, const Offset(-200, 0));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.byTooltip(controller.isPlaying ? 'Pause' : 'Play'));
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'b');
    await tester.drag(track, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'c');
  });
  testWidgets('removing a just-dropped row removes that song', (tester) async {
    final store = GatedStore();
    controller = MusicController(
      library: library..songs.add(fixtures.song('d')),
      playback: fixtures.FakePlayback(),
      store: store,
    );
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('song-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show queue'));
    await tester.pumpAndSettle();
    store.gate = Completer<void>();
    unawaited(controller.saveState());
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle_rounded).last),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await drag.moveBy(const Offset(0, -20));
    await tester.pump(const Duration(milliseconds: 500));
    await drag.moveBy(const Offset(0, -220));
    await tester.pump(const Duration(milliseconds: 400));
    await drag.up();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Remove Song d from queue'));
    await tester.pump();
    store.gate!.complete();
    await tester.pumpAndSettle();
    expect(controller.queue.map((song) => song.id), ['a', 'b', 'c']);
  });
  testWidgets('a dropped queue row stays put while the save is still running', (
    tester,
  ) async {
    final store = GatedStore();
    controller = MusicController(
      library: library..songs.add(fixtures.song('d')),
      playback: fixtures.FakePlayback(),
      store: store,
    );
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('song-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show queue'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    double y(String title) => tester
        .getTopLeft(find.descendant(of: sheet, matching: find.text(title)))
        .dy;
    expect(y('Song b'), lessThan(y('Song d')));
    store.gate = Completer<void>();
    // During playback a position save is often still running when you drop.
    unawaited(controller.saveState());
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle_rounded).last),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await drag.moveBy(const Offset(0, -20));
    await tester.pump(const Duration(milliseconds: 500));
    await drag.moveBy(const Offset(0, -220));
    await tester.pump(const Duration(milliseconds: 400));
    await drag.up();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      // Song d must never jump back below Song b while the write is held.
      if (i > 20) expect(y('Song d'), lessThan(y('Song b')));
    }
    store.gate!.complete();
    await tester.pumpAndSettle();
    expect(controller.queue.map((song) => song.id), ['a', 'd', 'b', 'c']);
    expect(y('Song d'), lessThan(y('Song b')));
    expect(tester.takeException(), isNull);
  });
  testWidgets('library search stays visible while browsing songs', (
    tester,
  ) async {
    library.songs.addAll([
      for (var i = 0; i < 35; i++) fixtures.song('extra-$i'),
    ]);
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.drag(
      find.byKey(const Key('library-song-scroll')),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    final searchField = find.byKey(const Key('library-search'));
    expect(searchField, findsOneWidget);
    expect(tester.getTopLeft(searchField).dy, lessThan(230));
  });
  testWidgets(
    'song opens a mini-player and a full player with queue controls',
    (tester) async {
      await controller.initialize();
      await tester.pumpWidget(PocketMusicApp(controller: controller));
      await tester.tap(find.byKey(const Key('song-a')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mini-player')), findsOneWidget);
      await tester.tap(find.byKey(const Key('mini-player')));
      await tester.pumpAndSettle();
      expect(find.text('Now playing'), findsOneWidget);
      expect(find.byTooltip('Next track'), findsWidgets);
      expect(find.byTooltip('Shuffle'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Show queue').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Show queue').last);
      await tester.pumpAndSettle();
      expect(find.text('Play queue'), findsOneWidget);
      expect(find.textContaining('Up next'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('favorites is a usable destination', (tester) async {
    await controller.initialize();
    await controller.toggleFavorite(library.songs.first);
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('nav-favorites')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('song-a')), findsOneWidget);
    expect(find.byKey(const Key('song-b')), findsNothing);
  });
  testWidgets('creates a named playlist from the playlist destination', (
    tester,
  ) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('nav-playlists')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Create playlist'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('playlist-name')),
      'Evening walk',
    );
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Evening walk'), findsOneWidget);
    expect(controller.playlists.single.name, 'Evening walk');
  });
  testWidgets('playlist picker keeps batch selections across searches', (
    tester,
  ) async {
    await controller.initialize();
    await controller.createPlaylist('Mix');
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('nav-playlists')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add songs'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('playlist-select-a')), findsOneWidget);
    await tester.tap(find.byKey(const Key('playlist-select-a')));
    await tester.enterText(
      find.byKey(const Key('playlist-song-search')),
      'Song b',
    );
    await tester.pumpAndSettle();
    await tester.tap(inResults(find.byKey(const Key('playlist-select-b'))));
    await tester.enterText(find.byKey(const Key('playlist-song-search')), '');
    await tester.pumpAndSettle();
    expect(find.text('Add 2 to playlist'), findsOneWidget);
    await tester.tap(find.text('Add 2 to playlist'));
    await tester.pumpAndSettle();
    expect(controller.playlists.single.songIds, ['a', 'b']);
  });
  testWidgets('playlist create button shares the title row', (tester) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('nav-playlists')));
    await tester.pumpAndSettle();
    final title = tester.getRect(find.text('Your playlists'));
    final add = tester.getRect(find.byTooltip('Create playlist'));
    expect((title.center.dy - add.center.dy).abs(), lessThan(30));
  });
  testWidgets('mini player exposes shuffle, playback, next, and queue', (
    tester,
  ) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.tap(find.byKey(const Key('song-a')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Ordered playback'), findsOneWidget);
    await tester.tap(find.byTooltip('Ordered playback'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Shuffle on'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.byTooltip('Next track'), findsOneWidget);
    expect(find.byTooltip('Show queue'), findsOneWidget);
    await tester.tap(find.byTooltip('Show queue'));
    await tester.pumpAndSettle();
    expect(find.text('Play queue'), findsOneWidget);
  });
  testWidgets('left swipe adds to Up next or plays when idle', (tester) async {
    await controller.initialize();
    await tester.pumpWidget(PocketMusicApp(controller: controller));
    await tester.ensureVisible(find.byKey(const Key('song-b')));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const Key('song-b')), const Offset(-350, 0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 20));
    expect(controller.currentSong?.id, 'b');
    expect(controller.isPlaying, isTrue);
    await tester.scrollUntilVisible(
      find.byKey(const Key('song-c')),
      150,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('library-song-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(
      find.byKey(const Key('library-song-scroll')),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const Key('song-c')), const Offset(-350, 0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 20));
    expect(controller.upNext.map((song) => song.id), ['c']);
    expect(controller.queue.map((song) => song.id), ['b']);
    expect(controller.currentSong?.id, 'b');
    await tester.tap(find.byTooltip('Show queue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Up next · 1 waiting'), findsOneWidget);
    expect(find.byKey(const Key('queue-current-song')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('queue-current-song'))).dy,
      lessThan(tester.getTopLeft(find.text('Up next · 1 waiting')).dy),
    );
    expect(find.textContaining('0 waiting'), findsNothing);
    expect(find.textContaining('Normal queue'), findsNothing);
    await tester.runAsync(() => controller.next());
    await tester.pumpAndSettle();
    expect(controller.currentSong?.id, 'c');
    expect(find.text('Up next · 0 waiting'), findsNothing);
    expect(find.text('Playing from Up next · Artist c'), findsOneWidget);
    expect(find.textContaining('Normal queue'), findsOneWidget);
    await tester.runAsync(() => controller.playQueue([library.songs[1]]));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.textContaining('Up next'),
      ),
      findsNothing,
    );
  });
}
