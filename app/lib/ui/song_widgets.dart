import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/music_controller.dart';
import 'music_theme.dart';

class CoverArt extends StatelessWidget {
  const CoverArt({super.key, this.song, this.size = 52, this.round = false});
  final Song? song;
  final double size;
  final bool round;
  @override
  Widget build(BuildContext context) {
    final fallback = CustomPaint(
      painter: _RecordPainter(),
      size: Size.square(size),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(round ? size / 2 : 12),
        child: SizedBox.square(
          dimension: size,
          child: song?.artworkPath != null
              ? Image.file(
                  File(song!.artworkPath!),
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (_, error, stack) => fallback,
                )
              : fallback,
        ),
      ),
    );
  }
}

class _RecordPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = panel);
    final center = size.center(Offset.zero);
    canvas.drawCircle(center, size.width * .43, Paint()..color = ink);
    final groove = Paint()
      ..color = muted.withValues(alpha: .18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var radius = .22; radius < .43; radius += .045) {
      canvas.drawCircle(center, size.width * radius, groove);
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.width * .36),
      -math.pi * .8,
      math.pi * .3,
      false,
      Paint()
        ..color = muted.withValues(alpha: .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(center, size.width * .16, Paint()..color = copper);
    canvas.drawCircle(center, size.width * .04, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_RecordPainter oldDelegate) => false;
}

/// The Pocket Music mark (master: docs/brand/icon.svg), drawn natively:
/// a note tucked into a back pocket like a pen.
class PocketMark extends StatelessWidget {
  const PocketMark({super.key, this.size = 26, this.color = copper});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PocketMarkPainter(color),
    ),
  );
}

class _PocketMarkPainter extends CustomPainter {
  const _PocketMarkPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    canvas
      ..scale(size.width / 256)
      ..translate(0, 16)
      ..save()
      // The note stops above the pocket's top edge, leaving a gap.
      ..clipRect(const Rect.fromLTWH(0, 0, 256, 92))
      ..translate(148, 100)
      ..rotate(-8 * math.pi / 180)
      ..translate(-148, -100)
      ..drawPath(
        Path()
          ..moveTo(138, 4)
          ..lineTo(158, 4)
          ..cubicTo(160, 28, 196, 40, 196, 76)
          ..cubicTo(196, 84, 194, 91, 190, 96)
          ..cubicTo(192, 70, 172, 58, 158, 48)
          ..lineTo(158, 128)
          ..lineTo(138, 128)
          ..close(),
        fill,
      )
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(58, 100)
          ..lineTo(198, 100)
          ..lineTo(197.1, 118)
          ..lineTo(58.9, 118)
          ..close(),
        fill,
      )
      ..drawPath(
        Path()
          ..moveTo(59.35, 127)
          ..lineTo(196.65, 127)
          ..lineTo(194, 180)
          ..quadraticBezierTo(193, 190, 184, 194)
          ..lineTo(135, 216)
          ..quadraticBezierTo(128, 219, 121, 216)
          ..lineTo(72, 194)
          ..quadraticBezierTo(63, 190, 62, 180)
          ..close(),
        fill,
      );
  }

  @override
  bool shouldRepaint(_PocketMarkPainter old) => old.color != color;
}

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.controller,
    required this.collection,
    this.onRemove,
  });
  final Song song;
  final MusicController controller;
  final List<Song> collection;
  final VoidCallback? onRemove;
  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey('swipe-${song.id}'),
    direction: DismissDirection.endToStart,
    confirmDismiss: (_) async {
      final wasIdle = controller.currentSong == null;
      await controller.addToUpNext(song);
      if (context.mounted && controller.error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              wasIdle
                  ? 'Playing ${song.title}'
                  : 'Added ${song.title} to Up next',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return false;
    },
    background: const SizedBox.shrink(),
    secondaryBackground: Container(
      color: copper.withValues(alpha: .18),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 28),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.queue_music_rounded, color: copper),
          Text('Play next', style: TextStyle(color: copper)),
        ],
      ),
    ),
    child: ListTile(
      key: Key('song-${song.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: CoverArt(song: song),
      selected: controller.currentSong?.id == song.id,
      selectedTileColor: copper.withValues(alpha: .04),
      title: Text(song.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        song.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (MediaQuery.sizeOf(context).width > 360)
            Text(
              timeLabel(song.duration),
              style: const TextStyle(
                color: muted,
                fontSize: 12,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          SongMenu(song: song, controller: controller, onRemove: onRemove),
        ],
      ),
      onTap: () => controller.playSong(song, from: collection),
    ),
  );
}

class SongMenu extends StatelessWidget {
  const SongMenu({
    super.key,
    required this.song,
    required this.controller,
    this.onRemove,
  });
  final Song song;
  final MusicController controller;
  final VoidCallback? onRemove;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'More options for ${song.title}',
    onSelected: (action) {
      switch (action) {
        case 'favorite':
          controller.toggleFavorite(song);
        case 'queue':
          controller.addToUpNext(song);
        case 'playlist':
          choosePlaylist(context, controller, song);
        case 'remove':
          onRemove?.call();
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(
        value: 'favorite',
        child: Text(
          controller.favorites.contains(song.id)
              ? 'Remove from favorites'
              : 'Add to favorites',
        ),
      ),
      const PopupMenuItem(value: 'queue', child: Text('Play next')),
      const PopupMenuItem(value: 'playlist', child: Text('Add to playlist')),
      if (onRemove != null)
        const PopupMenuItem(
          value: 'remove',
          child: Text('Remove from playlist'),
        ),
    ],
  );
}

Future<String?> playlistName(BuildContext context, {String? initial}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _PlaylistNameDialog(initial: initial),
    );

class _PlaylistNameDialog extends StatefulWidget {
  const _PlaylistNameDialog({this.initial});
  final String? initial;
  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  late final input = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'New playlist' : 'Rename playlist'),
    content: TextField(
      key: const Key('playlist-name'),
      controller: input,
      autofocus: true,
      maxLength: 80,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: 'Playlist name'),
      onChanged: (_) => setState(() {}),
      onSubmitted: (text) {
        if (text.trim().isNotEmpty) Navigator.pop(context, text.trim());
      },
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: input.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, input.text.trim()),
        child: Text(widget.initial == null ? 'Create' : 'Save'),
      ),
    ],
  );
}

/// Lets the user tick several playlists for [song]; the sheet stays open.
/// Membership changes save once, when the sheet closes by any route.
Future<void> choosePlaylist(
  BuildContext context,
  MusicController controller,
  Song song,
) async {
  Set<String> inPlaylists() => {
    for (final list in controller.playlists)
      if (list.songIds.contains(song.id)) list.id,
  };
  final before = inPlaylists();
  final selected = {...before};
  final creating = <Future<void>>[];
  final messenger = ScaffoldMessenger.maybeOf(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * .72,
        ),
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) => ListenableBuilder(
            listenable: controller,
            builder: (sheetContext, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add to playlists',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final list in controller.playlists)
                        _PlaylistChoice(
                          key: Key('playlist-choice-${list.id}'),
                          name: list.name,
                          cover: controller
                              .songsForPlaylist(list.id)
                              .firstOrNull,
                          count:
                              list.songIds.length +
                              (selected.contains(list.id) ? 1 : 0) -
                              (list.songIds.contains(song.id) ? 1 : 0),
                          selected: selected.contains(list.id),
                          onTap: () => setSheetState(() {
                            if (!selected.add(list.id)) {
                              selected.remove(list.id);
                            }
                          }),
                        ),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                        ),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.add_rounded, color: copper),
                        ),
                        title: const Text('New playlist'),
                        onTap: () async {
                          final name = await playlistName(sheetContext);
                          if (name == null) return;
                          final create = controller.createPlaylist(name);
                          // Saved even if the sheet closes before it lands.
                          creating.add(
                            create.then((id) {
                              if (id == null) return;
                              selected.add(id);
                              if (sheetContext.mounted) setSheetState(() {});
                            }),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  child: FilledButton(
                    key: const Key('playlist-choice-done'),
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await Future.wait(creating);
  // Playlists deleted while the sheet was open drop out here.
  selected.retainWhere((id) => controller.playlists.any((p) => p.id == id));
  final added = selected.difference(before).length;
  final removed = before.difference(selected).length;
  if (added == 0 && removed == 0) return;
  await controller.setSongPlaylists(song, selected);
  if (controller.error != null) return;
  String plural(int n) => n == 1 ? '1 playlist' : '$n playlists';
  messenger?.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 2),
      content: Text(
        removed == 0
            ? 'Added to ${plural(added)}'
            : added == 0
            ? 'Removed from ${plural(removed)}'
            : 'Playlists updated',
      ),
    ),
  );
}

class _PlaylistChoice extends StatelessWidget {
  const _PlaylistChoice({
    super.key,
    required this.name,
    required this.cover,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final Song? cover;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: selected,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        leading: CoverArt(song: cover, size: 48),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          count == 1 ? '1 song' : '$count songs',
          style: const TextStyle(color: muted),
        ),
        trailing: AnimatedSwitcher(
          duration: const Duration(milliseconds: 140),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: .8, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            key: ValueKey(selected),
            color: selected ? copper : muted,
            size: 26,
          ),
        ),
        onTap: onTap,
      ),
    ),
  );
}
