import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/player_provider.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  double _speed = 1.0;

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mins:$secs' : '$mins:$secs';
  }

  void _cycleSpeed() {
    const speeds = [1.0, 1.25, 1.5, 2.0];
    final nextIndex = (speeds.indexOf(_speed) + 1) % speeds.length;
    setState(() => _speed = speeds[nextIndex]);
    ref.read(audioHandlerProvider).setSpeed(_speed);
  }

  @override
  Widget build(BuildContext context) {
    final episode = ref.watch(currentEpisodeProvider);
    final playbackState = ref.watch(playbackStateProvider).valueOrNull;
    final position = ref.watch(positionStreamProvider).valueOrNull ?? Duration.zero;
    final duration = ref.watch(durationStreamProvider).valueOrNull ??
        episode?.duration ??
        Duration.zero;

    if (episode == null) {
      return const Scaffold(
        body: Center(child: Text('No episode selected')),
      );
    }

    final isPlaying = playbackState?.playing ?? false;
    final maxMs = duration.inMilliseconds > 0
        ? duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = position.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Now Playing', style: TextStyle(fontSize: 16)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CachedNetworkImage(
                imageUrl: episode.imageUrl,
                width: 270,
                height: 270,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 270,
                  height: 270,
                  color: AppTheme.surface,
                  child: const Icon(Icons.podcasts, size: 80),
                ),
              ),
            ),
            const Spacer(),
            Text(
              episode.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              episode.podcastTitle,
              style: const TextStyle(color: AppTheme.accent, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Slider(
              value: currentMs,
              max: maxMs,
              activeColor: AppTheme.primary,
              inactiveColor: AppTheme.surface,
              onChanged: (val) {
                ref
                    .read(audioHandlerProvider)
                    .seek(Duration(milliseconds: val.toInt()));
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(position),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  _formatDuration(duration),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: _cycleSpeed,
                  child: Text(
                    '${_speed}x',
                    style: const TextStyle(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.replay_10, size: 34),
                  onPressed: () => ref.read(audioHandlerProvider).rewind(),
                ),
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppTheme.primary,
                  child: IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 36,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      final handler = ref.read(audioHandlerProvider);
                      isPlaying ? handler.pause() : handler.play();
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.forward_30, size: 34),
                  onPressed: () =>
                      ref.read(audioHandlerProvider).fastForward(),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}