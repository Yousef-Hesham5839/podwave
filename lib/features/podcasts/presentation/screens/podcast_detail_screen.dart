import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../downloads/presentation/providers/downloads_provider.dart';
import '../../../player/presentation/providers/player_provider.dart';
import '../../../player/presentation/widgets/mini_player.dart';
import '../../domain/entities/podcast_entity.dart';

class PodcastDetailScreen extends ConsumerWidget {
  final PodcastEntity podcast;

  const PodcastDetailScreen({super.key, required this.podcast});

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return '';
    final mins = d.inMinutes;
    return '$mins min';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsState = ref.watch(downloadsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(podcast.title)),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: podcast.imageUrl,
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 110,
                    height: 110,
                    color: AppTheme.surface,
                    child: const Icon(Icons.podcasts, size: 40),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      podcast.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      podcast.author,
                      style: const TextStyle(color: AppTheme.accent),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      podcast.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Episodes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...podcast.episodes.map((ep) {
            final isDownloaded = downloadsState.isDownloaded(ep.id);
            final progress = downloadsState.progress[ep.id];

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                title: Text(
                  ep.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _formatDuration(ep.duration),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (progress != null)
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 2.5,
                          color: AppTheme.accent,
                        ),
                      )
                    else
                      IconButton(
                        icon: Icon(
                          isDownloaded
                              ? Icons.check_circle
                              : Icons.download_for_offline_outlined,
                          color: isDownloaded
                              ? AppTheme.accent
                              : AppTheme.textSecondary,
                        ),
                        onPressed: isDownloaded
                            ? null
                            : () => ref
                                  .read(downloadsProvider.notifier)
                                  .downloadEpisode(ep),
                      ),
                    IconButton(
                      icon: const Icon(
                        Icons.play_circle_fill,
                        color: AppTheme.primary,
                        size: 36,
                      ),
                      onPressed: () {
                        final localPath = downloadsState.localPathFor(ep.id);
                        ref.read(currentEpisodeProvider.notifier).state = ep;
                        ref
                            .read(audioHandlerProvider)
                            .playEpisode(ep, localFilePath: localPath);
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}