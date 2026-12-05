import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../../features/podcasts/domain/entities/podcast_entity.dart';

class PodWaveAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  PodWaveAudioHandler() {
    _notifyAudioHandlerAboutPlaybackEvents();
    _listenForDurationChanges();
  }

  AudioPlayer get player => _player;

  Future<void> playEpisode(
    EpisodeEntity episode, {
    String? localFilePath,
  }) async {
    final item = MediaItem(
      id: episode.id,
      album: episode.podcastTitle,
      title: episode.title,
      artist: episode.podcastTitle,
      duration: episode.duration,
      artUri: episode.imageUrl.isNotEmpty ? Uri.tryParse(episode.imageUrl) : null,
    );

    mediaItem.add(item);

    if (localFilePath != null) {
      await _player.setFilePath(localFilePath);
    } else {
      await _player.setUrl(episode.audioUrl);
    }
    await _player.play();
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  @override
  Future<void> fastForward() async {
    final target = _player.position + const Duration(seconds: 30);
    final max = _player.duration ?? target;
    await _player.seek(target > max ? max : target);
  }

  @override
  Future<void> rewind() async {
    final target = _player.position - const Duration(seconds: 15);
    await _player.seek(target < Duration.zero ? Duration.zero : target);
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  void _notifyAudioHandlerAboutPlaybackEvents() {
    _player.playbackEventStream.listen((PlaybackEvent event) {
      final playing = _player.playing;
      playbackState.add(
        playbackState.value.copyWith(
          controls: [
            MediaControl.rewind,
            if (playing) MediaControl.pause else MediaControl.play,
            MediaControl.fastForward,
            MediaControl.stop,
          ],
          systemActions: const {
            MediaAction.seek,
            MediaAction.seekForward,
            MediaAction.seekBackward,
          },
          androidCompactActionIndices: const [0, 1, 2],
          processingState: const {
            ProcessingState.idle: AudioProcessingState.idle,
            ProcessingState.loading: AudioProcessingState.loading,
            ProcessingState.buffering: AudioProcessingState.buffering,
            ProcessingState.ready: AudioProcessingState.ready,
            ProcessingState.completed: AudioProcessingState.completed,
          }[_player.processingState]!,
          playing: playing,
          updatePosition: _player.position,
          bufferedPosition: _player.bufferedPosition,
          speed: _player.speed,
        ),
      );
    });
  }

  void _listenForDurationChanges() {
    _player.durationStream.listen((duration) {
      final current = mediaItem.value;
      if (current != null && duration != null) {
        mediaItem.add(current.copyWith(duration: duration));
      }
    });
  }
}