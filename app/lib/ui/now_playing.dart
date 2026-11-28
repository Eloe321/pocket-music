import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import '../core/music_controller.dart';
import 'music_theme.dart';
import 'song_widgets.dart';

void showPlayer(BuildContext context, MusicController controller) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => NowPlaying(controller: controller)),
  );
}

/// Compact player. Swipe the track left for the next song, right for the
/// previous one; the buttons and tap-to-open keep working.
class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key, required this.controller});
  final MusicController controller;
  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer>
    with SingleTickerProviderStateMixin {
  // Horizontal offset of the track info, in logical pixels.
  late final _slide = AnimationController.unbounded(vsync: this);
  double _width = 1;
  bool _changing = false;
  MusicController get controller => widget.controller;

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_changing) _slide.value += details.delta.dx;
  }

  void _springBack([double velocity = 0]) => _slide.animateWith(
    SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 520, damping: 34),
      _slide.value,
      0,
      velocity,
    ),
  );

  Future<void> _onDragEnd(DragEndDetails details) async {
    if (_changing) return;
    final offset = _slide.value;
    final velocity = details.primaryVelocity ?? 0;
    final flung = velocity.abs() > 650 && velocity.sign == offset.sign;
    if (offset == 0 || !(offset.abs() > _width * .28 || flung)) {
      _springBack(velocity);
      return;
    }
    await _changeTrack(next: offset < 0);
  }

  Future<void> _changeTrack({required bool next}) async {
    // One change at a time: a second swipe or a TalkBack double-activation
    // must not skip twice.
    if (_changing) return;
    _changing = true;
    unawaited(HapticFeedback.selectionClick());
    final still = MediaQuery.disableAnimationsOf(context);
    final direction = next ? -1.0 : 1.0;
    final change = next
        ? controller.next()
        : controller.previous(restart: false);
    try {
      if (!still) {
        await _slide
            .animateTo(
              direction * _width,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
            )
            .orCancel;
      }
      await change;
      if (!mounted) return;
      // The new track enters from the side the old one left.
      _slide.value = still ? 0 : -direction * _width * .35;
      await _slide
          .animateTo(
            0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          )
          .orCancel;
    } on TickerCanceled {
      // Disposed mid-slide; nothing left to animate.
    } finally {
      _changing = false;
      if (mounted && !_slide.isAnimating) _slide.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = controller.currentSong;
    if (song == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Semantics(
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Next track'): () =>
              _changeTrack(next: true),
          const CustomSemanticsAction(label: 'Previous track'): () =>
              _changeTrack(next: false),
        },
        child: GestureDetector(
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          // A tap during the track change cancels the drag recognizer;
          // springing back then would cancel the change animation.
          onHorizontalDragCancel: () {
            if (!_changing) _springBack();
          },
          child: Material(
            color: panel,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('mini-player'),
              onTap: () => showPlayer(context, controller),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, box) {
                              _width = math.max(1, box.maxWidth);
                              return ClipRect(
                                child: AnimatedBuilder(
                                  animation: _slide,
                                  builder: (context, child) =>
                                      Transform.translate(
                                        offset: Offset(_slide.value, 0),
                                        child: Opacity(
                                          opacity:
                                              1 -
                                              (_slide.value.abs() /
                                                      (_width * .5))
                                                  .clamp(0.0, 1.0),
                                          child: child,
                                        ),
                                      ),
                                  child: Row(
                                    key: const Key('mini-player-track'),
                                    children: [
                                      CoverArt(song: song, size: 40),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              song.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              song.artist,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: muted,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: controller.shuffleEnabled
                              ? 'Shuffle on'
                              : 'Ordered playback',
                          onPressed: controller.toggleShuffle,
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 44,
                          ),
                          padding: EdgeInsets.zero,
                          iconSize: 22,
                          icon: Icon(
                            controller.shuffleEnabled
                                ? Icons.shuffle_rounded
                                : Icons.format_list_numbered_rounded,
                            color: controller.shuffleEnabled ? copper : muted,
                          ),
                        ),
                        IconButton(
                          tooltip: controller.isPlaying ? 'Pause' : 'Play',
                          onPressed: controller.togglePlayPause,
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 44,
                          ),
                          padding: EdgeInsets.zero,
                          iconSize: 25,
                          icon: Icon(
                            controller.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: copper,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next track',
                          onPressed: controller.next,
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 44,
                          ),
                          padding: EdgeInsets.zero,
                          iconSize: 24,
                          icon: const Icon(Icons.skip_next_rounded),
                        ),
                        IconButton(
                          tooltip: 'Show queue',
                          onPressed: () => showQueue(context, controller),
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 44,
                          ),
                          padding: EdgeInsets.zero,
                          iconSize: 22,
                          icon: const Icon(Icons.queue_music_rounded),
                        ),
                      ],
                    ),
                  ),
                  LinearProgressIndicator(
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    value: controller.duration.inMilliseconds <= 0
                        ? 0
                        : (controller.position.inMilliseconds /
                                  controller.duration.inMilliseconds)
                              .clamp(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NowPlaying extends StatefulWidget {
  const NowPlaying({super.key, required this.controller});
  final MusicController controller;
  @override
  State<NowPlaying> createState() => _NowPlayingState();
}

class _NowPlayingState extends State<NowPlaying> {
  double? dragging;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      final song = c.currentSong;
      final total = math.max(1.0, c.duration.inMilliseconds.toDouble());
      return Scaffold(
        appBar: AppBar(
          title: const Text('Now playing'),
          leading: IconButton(
            tooltip: 'Close player',
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            if (song != null) SongMenu(song: song, controller: c),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, space) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    children: [
                      CoverArt(
                        song: song,
                        size: math.min(320, math.max(120, space.maxWidth - 80)),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song?.title ?? 'Queue is empty',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  song?.artist ??
                                      'Choose a song from your library',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 17,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip:
                                song != null && c.favorites.contains(song.id)
                                ? 'Remove from favorites'
                                : 'Add to favorites',
                            onPressed: song == null
                                ? null
                                : () => c.toggleFavorite(song),
                            icon: Icon(
                              song != null && c.favorites.contains(song.id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: copper,
                            ),
                          ),
                        ],
                      ),
                      if (c.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            c.error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 22),
                      Semantics(
                        label: 'Playback position',
                        child: Slider(
                          value:
                              (dragging ?? c.position.inMilliseconds.toDouble())
                                  .clamp(0, total),
                          min: 0,
                          max: total,
                          label: timeLabel(
                            Duration(
                              milliseconds:
                                  (dragging ??
                                          c.position.inMilliseconds.toDouble())
                                      .round(),
                            ),
                          ),
                          onChanged:
                              song == null || c.duration.inMilliseconds <= 0
                              ? null
                              : (value) => setState(() => dragging = value),
                          onChangeEnd: (value) {
                            c.seek(Duration(milliseconds: value.round()));
                            setState(() => dragging = null);
                          },
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            timeLabel(
                              Duration(
                                milliseconds:
                                    (dragging ??
                                            c.position.inMilliseconds
                                                .toDouble())
                                        .round(),
                              ),
                            ),
                            style: const TextStyle(color: muted),
                          ),
                          Text(
                            timeLabel(c.duration),
                            style: const TextStyle(color: muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            tooltip: 'Shuffle',
                            isSelected: c.shuffleEnabled,
                            color: c.shuffleEnabled ? copper : muted,
                            onPressed: song == null ? null : c.toggleShuffle,
                            icon: const Icon(Icons.shuffle_rounded),
                          ),
                          IconButton(
                            tooltip: 'Previous track',
                            iconSize: 36,
                            onPressed: song == null ? null : c.previous,
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          SizedBox.square(
                            dimension: 76,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: const CircleBorder(),
                              ),
                              onPressed: song == null
                                  ? null
                                  : c.togglePlayPause,
                              child: Icon(
                                c.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 40,
                                semanticLabel: c.isPlaying ? 'Pause' : 'Play',
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next track',
                            iconSize: 36,
                            onPressed: song == null ? null : c.next,
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                          IconButton(
                            tooltip: 'Repeat: ${c.repeatMode.name}',
                            color: c.repeatMode == RepeatMode.off
                                ? muted
                                : copper,
                            onPressed: song == null ? null : c.cycleRepeat,
                            icon: Icon(
                              c.repeatMode == RepeatMode.one
                                  ? Icons.repeat_one_rounded
                                  : Icons.repeat_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          const Icon(
                            Icons.album_outlined,
                            size: 16,
                            color: muted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              song?.album ?? 'Local music',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: muted),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Show queue',
                            onPressed: () => showQueue(context, c),
                            icon: const Icon(
                              Icons.queue_music_rounded,
                              color: copper,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showQueue(BuildContext context, MusicController c) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _QueueSheet(controller: c),
    );

/// Keys that survive a reorder: a song id plus which repeat of it this is.
List<Key> _stableKeys(String prefix, Iterable<Song> songs) {
  final seen = <String, int>{};
  return [
    for (final song in songs)
      ValueKey(
        '$prefix-${song.id}-${seen.update(song.id, (n) => n + 1, ifAbsent: () => 0)}',
      ),
  ];
}

Widget _liftWhileDragging(Widget child, int index, Animation<double> lift) =>
    AnimatedBuilder(
      animation: lift,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(lift.value);
        return Transform.scale(
          scale: 1 + .02 * t,
          child: Material(
            color: Color.lerp(ink, panel, t),
            elevation: 10 * t,
            shadowColor: Colors.black,
            borderRadius: BorderRadius.circular(14),
            child: child,
          ),
        );
      },
      child: child,
    );

class _QueueSheet extends StatefulWidget {
  const _QueueSheet({required this.controller});
  final MusicController controller;
  @override
  State<_QueueSheet> createState() => _QueueSheetState();
}

class _QueueSheetState extends State<_QueueSheet> {
  // A dropped row must land in its new place on the very next frame. The
  // controller only notifies after saving to disk, so the sheet shows the
  // new order itself until that reorder command has finished.
  List<Song>? _upNextOrder;
  List<QueueEntry>? _normalOrder;
  int _pending = 0;
  MusicController get c => widget.controller;

  void _settle(Future<void> reorder) {
    final generation = ++_pending;
    reorder.whenComplete(() {
      if (mounted && generation == _pending) {
        setState(() {
          _upNextOrder = null;
          _normalOrder = null;
        });
      }
    });
  }

  void _reorderUpNext(List<Song> upNext, int oldIndex, int newIndex) {
    setState(() {
      // onReorderItem reports the final index, after removal.
      final order = List.of(upNext);
      _upNextOrder = order..insert(newIndex, order.removeAt(oldIndex));
    });
    _settle(
      c.reorderUpNext(oldIndex, newIndex > oldIndex ? newIndex + 1 : newIndex),
    );
  }

  void _reorderNormal(
    List<QueueEntry> entries,
    int normalOffset,
    int oldIndex,
    int newIndex,
  ) {
    // Only upcoming songs move: never above the paused current song, never
    // into the already played tail.
    final first = entries.isNotEmpty && entries.first.isCurrent ? 1 : 0;
    final upcoming = entries.where((e) => !e.isCurrent && !e.isPlayed).length;
    if (oldIndex < first || oldIndex >= first + upcoming) return;
    final target = newIndex.clamp(first, first + upcoming - 1);
    if (target == oldIndex) return;
    // onReorderItem reports the final index, after removal.
    final order = List.of(entries);
    order.insert(target, order.removeAt(oldIndex));
    setState(() {
      // In order mode the controller moves songs between queue slots, so each
      // row takes the slot index of its new position; shuffle reorders the
      // play order and every song keeps its own slot.
      _normalOrder = c.shuffleEnabled
          ? order
          : [
              for (var i = 0; i < order.length; i++)
                QueueEntry(
                  order[i].song,
                  entries[i].sourceIndex,
                  isCurrent: entries[i].isCurrent,
                  isPlayed: entries[i].isPlayed,
                ),
            ];
    });
    _settle(
      c.reorderDisplayedQueue(oldIndex + normalOffset, target + normalOffset),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .78,
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final displayedQueue = c.displayQueue;
          final currentSong = c.currentSong;
          final normalOffset =
              !c.isPlayingUpNext &&
                  displayedQueue.isNotEmpty &&
                  displayedQueue.first.isCurrent
              ? 1
              : 0;
          final normalEntries =
              _normalOrder ?? displayedQueue.skip(normalOffset).toList();
          final upNext = _upNextOrder ?? c.upNext;
          final upNextKeys = _stableKeys('up-next', upNext);
          final normalKeys = _stableKeys(
            'queue',
            normalEntries.map((e) => e.song),
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Play queue',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (upNext.isNotEmpty)
                            const Text(
                              'Up next plays before the normal queue',
                              style: TextStyle(color: muted),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close queue',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              if (currentSong != null)
                ListTile(
                  key: const Key('queue-current-song'),
                  selected: true,
                  leading: CoverArt(song: currentSong, size: 44),
                  title: Text(
                    currentSong.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    c.isPlayingUpNext
                        ? 'Playing from Up next · ${currentSong.artist}'
                        : 'Playing now · ${currentSong.artist}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: c.isPlayingUpNext
                      ? null
                      : IconButton(
                          tooltip: 'Remove ${currentSong.title} from queue',
                          onPressed: () => c.removeFromQueue(c.currentIndex),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                ),
              if (upNext.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Up next · ${upNext.length} waiting',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                SizedBox(
                  height: math.min(220.0, upNext.length * 72.0),
                  child: ReorderableListView.builder(
                    itemCount: upNext.length,
                    buildDefaultDragHandles: false,
                    proxyDecorator: _liftWhileDragging,
                    onReorderStart: (_) => HapticFeedback.selectionClick(),
                    onReorderItem: (oldIndex, newIndex) =>
                        _reorderUpNext(upNext, oldIndex, newIndex),
                    itemBuilder: (context, index) {
                      final song = upNext[index];
                      return ListTile(
                        key: upNextKeys[index],
                        leading: CoverArt(song: song, size: 44),
                        title: Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Remove ${song.title} from Up next',
                              onPressed: () => c.removeFromUpNext(index),
                              icon: const Icon(Icons.close_rounded, size: 20),
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: const Padding(
                                padding: EdgeInsets.all(12),
                                child: Icon(Icons.drag_handle_rounded),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 12),
              ],
              if (normalEntries.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Normal queue · ${normalEntries.length} ${normalEntries.length == 1 ? 'song' : 'songs'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              if (currentSong == null && normalEntries.isEmpty)
                const Expanded(
                  child: Center(child: Text('Add a song to start your queue.')),
                )
              else if (normalEntries.isNotEmpty)
                Expanded(
                  child: ReorderableListView.builder(
                    itemCount: normalEntries.length,
                    buildDefaultDragHandles: false,
                    proxyDecorator: _liftWhileDragging,
                    onReorderStart: (_) => HapticFeedback.selectionClick(),
                    onReorderItem: (oldIndex, newIndex) => _reorderNormal(
                      normalEntries,
                      normalOffset,
                      oldIndex,
                      newIndex,
                    ),
                    itemBuilder: (context, index) {
                      final entry = normalEntries[index];
                      final song = entry.song;
                      return ListTile(
                        key: normalKeys[index],
                        selected: false,
                        leading: CoverArt(song: song, size: 44),
                        title: Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          entry.isCurrent && c.isPlayingUpNext
                              ? 'Resumes after Up next · ${song.artist}'
                              : song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        // Until a drop is saved, c.queue still has the old order.
                        onTap: _normalOrder != null
                            ? null
                            : () => c.playQueue(
                                List.of(c.queue),
                                startIndex: entry.sourceIndex,
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Remove ${song.title} from queue',
                              onPressed: () =>
                                  c.removeFromQueue(entry.sourceIndex),
                              icon: const Icon(Icons.close_rounded, size: 20),
                            ),
                            if (!entry.isCurrent && !entry.isPlayed)
                              ReorderableDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Icon(
                                    Icons.drag_handle_rounded,
                                    semanticLabel: 'Drag to reorder',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
