import 'package:equatable/equatable.dart';

class EpisodeEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String audioUrl;
  final String imageUrl;
  final String podcastTitle;
  final Duration duration;
  final DateTime publishedAt;

  const EpisodeEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.audioUrl,
    required this.imageUrl,
    required this.podcastTitle,
    required this.duration,
    required this.publishedAt,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        audioUrl,
        podcastTitle,
        duration,
        publishedAt,
      ];
}

class PodcastEntity extends Equatable {
  final String title;
  final String author;
  final String description;
  final String imageUrl;
  final String feedUrl;
  final List<EpisodeEntity> episodes;

  const PodcastEntity({
    required this.title,
    required this.author,
    required this.description,
    required this.imageUrl,
    required this.feedUrl,
    required this.episodes,
  });

  @override
  List<Object?> get props => [title, author, feedUrl, episodes];
}