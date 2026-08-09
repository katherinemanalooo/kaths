import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'package:melody/app.dart';
import 'package:melody/services/audio/audio_player_service.dart';
import 'package:melody/services/audio/melody_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('BOOT 1: Flutter initialized');

  // =========================================================
  // LIQUID GLASS
  // =========================================================

  await LiquidGlassWidgets.initialize(
    enablePerformanceMonitor: false,
  );

  debugPrint('BOOT 2: Liquid Glass initialized');

  // =========================================================
  // BACKGROUND AUDIO
  // =========================================================

  debugPrint('BOOT 3: Starting AudioService');

  final MelodyAudioHandler audioHandler =
  await AudioService.init<MelodyAudioHandler>(
    builder: () {
      return MelodyAudioHandler(
        AudioPlayerService(),
      );
    },
    config: AudioServiceConfig(
      androidNotificationChannelId:
      'com.example.melody.channel.audio',

      androidNotificationChannelName:
      'Melody Playback',

      androidNotificationChannelDescription:
      'Music playback controls for Melody',

      // Keep the media notification persistent
      // while playback is active.
      androidNotificationOngoing: true,

      // IMPORTANT:
      // Required when androidNotificationOngoing is true
      // in audio_service 0.18.19.
      androidStopForegroundOnPause: true,

      androidShowNotificationBadge: false,

      androidNotificationIcon:
      'mipmap/ic_launcher',

      fastForwardInterval:
      const Duration(seconds: 10),

      rewindInterval:
      const Duration(seconds: 10),
    ),
  );

  debugPrint('BOOT 4: AudioService initialized');

  // =========================================================
  // APP
  // =========================================================

  runApp(
    LiquidGlassWidgets.wrap(
      adaptiveQuality: true,
      theme: GlassThemeData.simple(
        blur: 10,
        thickness: 30,
        quality: GlassQuality.standard,
      ),
      child: ProviderScope(
        overrides: [
          melodyAudioHandlerProvider.overrideWithValue(
            audioHandler,
          ),
        ],
        child: const MelodyApp(),
      ),
    ),
  );

  debugPrint('BOOT 5: runApp called');
}