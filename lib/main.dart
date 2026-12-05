import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/audio/audio_handler.dart';
import 'core/theme/app_theme.dart';
import 'features/player/presentation/providers/player_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioHandler = await AudioService.init(
    builder: () => PodWaveAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.podwave.audio',
      androidNotificationChannelName: 'PodWave Audio Playback',
      androidNotificationOngoing: true,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const PodWaveApp(),
    ),
  );
}

class PodWaveApp extends StatelessWidget {
  const PodWaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PodWave',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const Scaffold(
        body: Center(
          child: Text('PodWave 🎧'),
        ),
      ),
    );
  }
}