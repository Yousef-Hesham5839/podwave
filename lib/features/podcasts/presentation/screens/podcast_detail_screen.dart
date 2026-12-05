import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../player/presentation/providers/player_provider.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(podcast.title)),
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
          ...podcast.episodes.map(
            (ep) => Card(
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
                trailing: IconButton(
                  icon: const Icon(
                    Icons.play_circle_fill,
                    color: AppTheme.primary,
                    size: 36,
                  ),
                  onPressed: () {
                    ref.read(currentEpisodeProvider.notifier).state = ep;
                    ref.read(audioHandlerProvider).playEpisode(ep);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}