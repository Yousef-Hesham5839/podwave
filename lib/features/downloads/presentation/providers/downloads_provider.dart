import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../podcasts/domain/entities/podcast_entity.dart';

class DownloadedEpisode {
  final EpisodeEntity episode;
  final String localPath;

  const DownloadedEpisode({
    required this.episode,
    required this.localPath,
  });

  Map<String, dynamic> toJson() => {
        'id': episode.id,
        'title': episode.title,
        'description': episode.description,
        'audioUrl': episode.audioUrl,
        'imageUrl': episode.imageUrl,
        'podcastTitle': episode.podcastTitle,
        'durationMs': episode.duration.inMilliseconds,
        'publishedAt': episode.publishedAt.toIso8601String(),
        'localPath': localPath,
      };

  factory DownloadedEpisode.fromJson(Map<String, dynamic> json) {
    return DownloadedEpisode(
      localPath: json['localPath'] as String,
      episode: EpisodeEntity(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        audioUrl: json['audioUrl'] as String,
        imageUrl: json['imageUrl'] as String,
        podcastTitle: json['podcastTitle'] as String,
        duration: Duration(milliseconds: json['durationMs'] as int),
        publishedAt: DateTime.parse(json['publishedAt'] as String),
      ),
    );
  }
}

class DownloadsState {
  final List<DownloadedEpisode> downloaded;
  final Map<String, double> progress;

  const DownloadsState({
    this.downloaded = const [],
    this.progress = const {},
  });

  bool isDownloaded(String episodeId) =>
      downloaded.any((e) => e.episode.id == episodeId);

  String? localPathFor(String episodeId) {
    for (final item in downloaded) {
      if (item.episode.id == episodeId) return item.localPath;
    }
    return null;
  }

  DownloadsState copyWith({
    List<DownloadedEpisode>? downloaded,
    Map<String, double>? progress,
  }) {
    return DownloadsState(
      downloaded: downloaded ?? this.downloaded,
      progress: progress ?? this.progress,
    );
  }
}

class DownloadsNotifier extends StateNotifier<DownloadsState> {
  static const _prefsKey = 'downloaded_episodes_v1';
  final Dio _dio = Dio();

  DownloadsNotifier() : super(const DownloadsState()) {
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_prefsKey) ?? [];
    final items = rawList
        .map((s) => DownloadedEpisode.fromJson(jsonDecode(s)))
        .where((item) => File(item.localPath).existsSync())
        .toList();
    state = state.copyWith(downloaded: items);
  }

  Future<void> _save(List<DownloadedEpisode> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> downloadEpisode(EpisodeEntity episode) async {
    if (state.isDownloaded(episode.id) ||
        state.progress.containsKey(episode.id)) {
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    final safeId = episode.id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final filePath = '${dir.path}/$safeId.mp3';

    final updatedProgress = Map<String, double>.from(state.progress);
    updatedProgress[episode.id] = 0.0;
    state = state.copyWith(progress: updatedProgress);

    try {
      await _dio.download(
        episode.audioUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final next = Map<String, double>.from(state.progress);
            next[episode.id] = received / total;
            state = state.copyWith(progress: next);
          }
        },
      );

      final nextProgress = Map<String, double>.from(state.progress)
        ..remove(episode.id);
      final nextList = [
        ...state.downloaded,
        DownloadedEpisode(episode: episode, localPath: filePath),
      ];
      state = state.copyWith(downloaded: nextList, progress: nextProgress);
      await _save(nextList);
    } catch (_) {
      final nextProgress = Map<String, double>.from(state.progress)
        ..remove(episode.id);
      state = state.copyWith(progress: nextProgress);
    }
  }

  Future<void> deleteDownload(String episodeId) async {
    final path = state.localPathFor(episodeId);
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    final nextList =
        state.downloaded.where((e) => e.episode.id != episodeId).toList();
    state = state.copyWith(downloaded: nextList);
    await _save(nextList);
  }
}

final downloadsProvider =
    StateNotifierProvider<DownloadsNotifier, DownloadsState>((ref) {
  return DownloadsNotifier();
});