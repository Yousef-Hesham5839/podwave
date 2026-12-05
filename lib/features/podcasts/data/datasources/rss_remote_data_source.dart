import 'package:dio/dio.dart';
import 'package:xml/xml.dart';
import '../../domain/entities/podcast_entity.dart';

class RssRemoteDataSource {
  final Dio _dio;

  RssRemoteDataSource({Dio? dio}) : _dio = dio ?? Dio();

  static const List<String> defaultFeedUrls = [
    'https://feeds.megaphone.fm/vergecast',
    'https://feeds.megaphone.fm/darknetdiaries',
    'https://feed.syntax.fm/rss',
    'https://feeds.npr.org/510289/podcast.xml',
  ];

  Future<PodcastEntity> fetchPodcastFromFeed(String feedUrl) async {
    final response = await _dio.get<String>(
      feedUrl,
      options: Options(responseType: ResponseType.plain),
    );

    final xmlDoc = XmlDocument.parse(response.data ?? '');
    final channel = xmlDoc.findAllElements('channel').first;

    final title = _getElementText(channel, 'title') ?? 'Unknown Podcast';
    final description = _getElementText(channel, 'description') ?? '';
    final author =
        _getElementText(channel, 'itunes:author') ?? 'Unknown Author';
    final podcastImage = _getItunesImage(channel) ??
        _getElementText(channel.findElements('image').firstOrNull, 'url') ??
        '';

    final items = channel.findElements('item').take(25);
    final episodes = <EpisodeEntity>[];

    for (final item in items) {
      final enclosure = item.findElements('enclosure').firstOrNull;
      final audioUrl = enclosure?.getAttribute('url') ?? '';
      if (audioUrl.isEmpty) continue;

      final epTitle = _getElementText(item, 'title') ?? 'Untitled Episode';
      final epDesc = _stripHtml(_getElementText(item, 'description') ?? '');
      final epImage = _getItunesImage(item) ?? podcastImage;
      final durationStr = _getElementText(item, 'itunes:duration') ?? '0';
      final pubDateStr = _getElementText(item, 'pubDate') ?? '';
      final guid = _getElementText(item, 'guid') ?? audioUrl;

      episodes.add(
        EpisodeEntity(
          id: guid,
          title: epTitle,
          description: epDesc,
          audioUrl: audioUrl,
          imageUrl: epImage,
          podcastTitle: title,
          duration: _parseDuration(durationStr),
          publishedAt: _parseDate(pubDateStr),
        ),
      );
    }

    return PodcastEntity(
      title: title,
      author: author,
      description: _stripHtml(description),
      imageUrl: podcastImage,
      feedUrl: feedUrl,
      episodes: episodes,
    );
  }

  String? _getElementText(XmlElement? parent, String tagName) {
    if (parent == null) return null;
    return parent.findElements(tagName).firstOrNull?.innerText.trim();
  }

  String? _getItunesImage(XmlElement parent) {
    return parent.findElements('itunes:image').firstOrNull?.getAttribute('href');
  }

  Duration _parseDuration(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return Duration.zero;
    final parts = trimmed.split(':').map(int.tryParse).toList();
    if (parts.length == 3 && parts.every((e) => e != null)) {
      return Duration(hours: parts[0]!, minutes: parts[1]!, seconds: parts[2]!);
    }
    if (parts.length == 2 && parts.every((e) => e != null)) {
      return Duration(minutes: parts[0]!, seconds: parts[1]!);
    }
    final seconds = int.tryParse(trimmed) ?? 0;
    return Duration(seconds: seconds);
  }

  DateTime _parseDate(String raw) {
    try {
      return DateTime.parse(raw);
    } catch (_) {
      return DateTime.now();
    }
  }

  String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}