import 'package:flutter/material.dart';
import '../core/music_controller.dart';
import 'music_theme.dart';
import 'song_search.dart';
import 'song_widgets.dart';

class PlaylistSongPicker extends StatefulWidget {
  const PlaylistSongPicker({
    super.key,
    required this.controller,
    required this.playlistId,
  });
  final MusicController controller;
  final String playlistId;

  @override
  State<PlaylistSongPicker> createState() => _PlaylistSongPickerState();
}

class _PlaylistSongPickerState extends State<PlaylistSongPicker> {
  final selected = <String>{};
  bool saving = false;

  Widget _choice(Song song, Set<String> existing) {
    final alreadyAdded = existing.contains(song.id);
    return CheckboxListTile(
      key: Key('playlist-select-${song.id}'),
      value: alreadyAdded || selected.contains(song.id),
      onChanged: alreadyAdded
          ? null
          : (_) => setState(() {
              if (!selected.add(song.id)) selected.remove(song.id);
            }),
      secondary: CoverArt(song: song, size: 44),
      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        alreadyAdded ? 'Already in playlist' : song.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final controller = widget.controller;
      final playlist = controller.playlists
          .where((list) => list.id == widget.playlistId)
          .firstOrNull;
      final existing = playlist?.songIds.toSet() ?? <String>{};
      final songs = controller.songs;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Add songs'),
          actions: [
            TextButton(
              onPressed: selected.isEmpty || saving || playlist == null
                  ? null
                  : () async {
                      setState(() => saving = true);
                      await controller.addSongsToPlaylist(
                        widget.playlistId,
                        controller.songs.where(
                          (song) => selected.contains(song.id),
                        ),
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
              child: Text(
                selected.isEmpty
                    ? 'Add to playlist'
                    : 'Add ${selected.length} to playlist',
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SearchArea(
          fieldKey: const Key('playlist-song-search'),
          hintText: 'Search songs, artists, albums',
          results: (context, query) {
            final matches = searchSongs(songs, query);
            if (matches.isEmpty) return noResults(context, query);
            return [
              SliverList.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) =>
                    _choice(matches[index], existing),
              ),
            ];
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${selected.length} selected of ${songs.length} songs',
                    style: const TextStyle(color: muted),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: songs.length,
                  itemBuilder: (context, index) =>
                      _choice(songs[index], existing),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
