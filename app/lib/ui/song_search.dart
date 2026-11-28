import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../core/music_controller.dart';
import 'indexed_song_list.dart' show searchKey;
import 'library_screen.dart' show CollectionPage;
import 'music_theme.dart';
import 'song_widgets.dart';

typedef _Keys = ({String all, String title, String artist, String album});
final _keyCache = Expando<_Keys>('song-search-keys');

_Keys _keysOf(Song song) => _keyCache[song] ??= (
  all: searchKey('${song.title} ${song.artist} ${song.album}'),
  title: searchKey(song.title),
  artist: searchKey(song.artist),
  album: searchKey(song.album),
);

bool _matches(String text, String query, List<String> words) =>
    text.contains(query) ||
    words.every((w) => text.startsWith(w) || text.contains(' $w'));

int _rank(String field, String query) => field.startsWith(query)
    ? 3
    : field.contains(' $query')
    ? 2
    : field.contains(query)
    ? 1
    : 0;

List<String> _words(String query) =>
    query.split(' ').where((w) => w.isNotEmpty).toList();

Object? _lastPool;
String? _lastQuery;
List<Song> _lastResult = const [];

/// Songs in [pool] matching [query] (case and accent insensitive), best
/// first: title over artist over album, prefix over word start over substring.
/// Ties keep [pool] order.
List<Song> searchSongs(List<Song> pool, String query) {
  final q = searchKey(query).trim();
  if (q.isEmpty) return const [];
  // Position updates rebuild the screen often; skip re-ranking the same query.
  if (identical(pool, _lastPool) && q == _lastQuery) return _lastResult;
  final words = _words(q);
  final scored = <({Song song, int score, int order})>[];
  for (var i = 0; i < pool.length; i++) {
    final keys = _keysOf(pool[i]);
    if (!_matches(keys.all, q, words)) continue;
    scored.add((
      song: pool[i],
      score:
          _rank(keys.title, q) * 100 +
          _rank(keys.artist, q) * 10 +
          _rank(keys.album, q),
      order: i,
    ));
  }
  scored.sort(
    (a, b) => a.score != b.score ? b.score - a.score : a.order - b.order,
  );
  _lastPool = pool;
  _lastQuery = q;
  return _lastResult = List.unmodifiable([for (final s in scored) s.song]);
}

/// Names (artists or albums) matching [query], best first, with their songs.
List<MapEntry<String, List<Song>>> searchGroups(
  List<Song> pool,
  String Function(Song) name,
  String query,
) {
  final q = searchKey(query).trim();
  if (q.isEmpty) return const [];
  final words = _words(q);
  final groups = <String, List<Song>>{};
  for (final song in pool) {
    (groups[name(song)] ??= []).add(song);
  }
  final hits = [
    for (final entry in groups.entries)
      if (_matches(searchKey(entry.key), q, words)) entry,
  ];
  hits.sort((a, b) => _rank(searchKey(b.key), q) - _rank(searchKey(a.key), q));
  return hits;
}

/// A search field whose results float over [child] instead of filtering it.
/// The panel opens while the field is focused or holds text; Back, the
/// clear button, or tapping the empty panel closes it.
class SearchArea extends StatefulWidget {
  const SearchArea({
    super.key,
    required this.fieldKey,
    required this.hintText,
    required this.results,
    required this.child,
  });
  final Key fieldKey;
  final String hintText;

  /// Result slivers for a non-empty query.
  final List<Widget> Function(BuildContext context, String query) results;
  final Widget child;

  @override
  State<SearchArea> createState() => _SearchAreaState();
}

class _SearchAreaState extends State<SearchArea> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String _query = '';

  bool get _open => _focus.hasFocus || _query.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _close() {
    _text.clear();
    _focus.unfocus();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final query = _query.trim();
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 10),
            child: TextField(
              key: widget.fieldKey,
              controller: _text,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              onSubmitted: (_) => _focus.unfocus(),
              decoration: InputDecoration(
                hintText: widget.hintText,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _open
                    ? IconButton(
                        tooltip: 'Close search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _close,
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                widget.child,
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: still ? 0 : 200),
                    reverseDuration: Duration(milliseconds: still ? 0 : 140),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, -.012),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _open
                        ? _SearchPanel(
                            key: const ValueKey('search-panel'),
                            empty: query.isEmpty,
                            onDismiss: _close,
                            slivers: query.isEmpty
                                ? const []
                                : widget.results(context, query),
                          )
                        : const SizedBox.shrink(key: ValueKey('closed')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    super.key,
    required this.empty,
    required this.onDismiss,
    required this.slivers,
  });
  final bool empty;
  final VoidCallback onDismiss;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ink.withValues(alpha: .9), ink.withValues(alpha: .74)],
          ),
        ),
        child: empty
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDismiss,
                child: const Align(
                  alignment: Alignment(0, -.6),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Find a song by its title, artist, or album.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  ),
                ),
              )
            : CustomScrollView(
                key: const Key('search-results'),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  ...slivers,
                  const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
                ],
              ),
      ),
    ),
  );
}

Widget _heading(BuildContext context, String text) => SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  ),
);

List<Widget> noResults(BuildContext context, String query) => [
  SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 0),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, color: muted, size: 40),
          const SizedBox(height: 14),
          Text(
            'Nothing matches “$query”',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          const Text(
            'Check the spelling, or try an artist or album.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
        ],
      ),
    ),
  ),
];

/// Song rows for a scoped search (favorites, an album, a playlist).
/// Playing a row keeps the whole [collection] as the queue.
List<Widget> songResults(
  BuildContext context, {
  required MusicController controller,
  required List<Song> pool,
  required List<Song> collection,
  required String query,
  void Function(Song)? onRemove,
}) {
  final songs = searchSongs(pool, query);
  if (songs.isEmpty) return noResults(context, query);
  return [
    _heading(context, songs.length == 1 ? '1 song' : '${songs.length} songs'),
    _songList(controller, songs, collection, onRemove),
  ];
}

Widget _songList(
  MusicController controller,
  List<Song> songs,
  List<Song> collection,
  void Function(Song)? onRemove,
) => SliverList.builder(
  itemCount: songs.length,
  itemBuilder: (context, index) => SongTile(
    song: songs[index],
    controller: controller,
    collection: collection,
    onRemove: onRemove == null ? null : () => onRemove(songs[index]),
  ),
);

/// Whole-library search: a top result, songs, artists, albums, playlists.
List<Widget> libraryResults(
  BuildContext context, {
  required MusicController controller,
  required List<Song> pool,
  required String query,
}) {
  final songs = searchSongs(pool, query);
  final artists = searchGroups(pool, (s) => s.artist, query);
  final albums = searchGroups(pool, (s) => s.album, query);
  final q = searchKey(query).trim();
  final playlists = [
    for (final list in controller.playlists)
      if (_matches(searchKey(list.name), q, _words(q))) list,
  ];
  if (songs.isEmpty && artists.isEmpty && albums.isEmpty && playlists.isEmpty) {
    return noResults(context, query);
  }
  void open(String title, {List<Song> songs = const [], String? playlistId}) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => CollectionPage(
            controller: controller,
            title: title,
            songs: songs,
            playlistId: playlistId,
          ),
        ),
      );
  const firstSongs = 4;
  return [
    if (songs.isNotEmpty) ...[
      _heading(context, 'Top result'),
      SliverToBoxAdapter(
        child: _TopResult(
          song: songs.first,
          onPlay: () => controller.playSong(songs.first, from: pool),
        ),
      ),
      _heading(context, 'Songs'),
      _songList(controller, songs.take(firstSongs).toList(), pool, null),
    ],
    if (artists.isNotEmpty) ...[
      _heading(context, 'Artists'),
      _Shelf(
        items: [
          for (final a in artists)
            (
              cover: a.value.first,
              title: a.key,
              detail: a.value.length == 1
                  ? '1 song'
                  : '${a.value.length} songs',
              round: true,
              onTap: () => open(a.key, songs: a.value),
            ),
        ],
      ),
    ],
    if (albums.isNotEmpty) ...[
      _heading(context, 'Albums'),
      _Shelf(
        items: [
          for (final a in albums)
            (
              cover: a.value.first,
              title: a.key,
              detail: a.value.first.artist,
              round: false,
              onTap: () => open(a.key, songs: a.value),
            ),
        ],
      ),
    ],
    if (playlists.isNotEmpty) ...[
      _heading(context, 'Playlists'),
      _Shelf(
        items: [
          for (final list in playlists)
            (
              cover: controller.songsForPlaylist(list.id).firstOrNull,
              title: list.name,
              detail: list.songIds.length == 1
                  ? '1 song'
                  : '${list.songIds.length} songs',
              round: false,
              onTap: () => open(list.name, playlistId: list.id),
            ),
        ],
      ),
    ],
    if (songs.length > firstSongs) ...[
      _heading(context, 'More songs'),
      _songList(controller, songs.skip(firstSongs).toList(), pool, null),
    ],
  ];
}

class _TopResult extends StatelessWidget {
  const _TopResult({required this.song, required this.onPlay});
  final Song song;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Material(
      color: panel.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('top-result-${song.id}'),
        onTap: onPlay,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CoverArt(song: song, size: 84),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      song.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: copper,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: ink,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

typedef _ShelfItem = ({
  Song? cover,
  String title,
  String detail,
  bool round,
  VoidCallback onTap,
});

/// A horizontal row of covers: artists (round) or albums and playlists.
class _Shelf extends StatelessWidget {
  const _Shelf({required this.items});
  final List<_ShelfItem> items;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 118 + 46 * scale,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) {
            final item = items[index];
            return SizedBox(
              width: 112,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: item.onTap,
                child: Column(
                  crossAxisAlignment: item.round
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    CoverArt(song: item.cover, size: 104, round: item.round),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      item.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
