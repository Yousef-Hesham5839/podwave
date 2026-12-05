import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/rss_remote_data_source.dart';
import '../../domain/entities/podcast_entity.dart';

final rssDataSourceProvider = Provider<RssRemoteDataSource>((ref) {
  return RssRemoteDataSource();
});

final podcastsProvider = FutureProvider<List<PodcastEntity>>((ref) async {
  final dataSource = ref.watch(rssDataSourceProvider);
  final results = await Future.wait(
    RssRemoteDataSource.defaultFeedUrls.map((url) async {
      try {
        return await dataSource.fetchPodcastFromFeed(url);
      } catch (_) {
        return null;
      }
    }),
  );
  return results.whereType<PodcastEntity>().toList();
});