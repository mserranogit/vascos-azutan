import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/theme/app_colors.dart';
import 'features/audio/data/audio_controller.dart';
import 'features/audio/data/piedras_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  PiedrasAudioHandler? audioHandler;
  try {
    audioHandler = await AudioService.init<PiedrasAudioHandler>(
      builder: PiedrasAudioHandler.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.piedrasdetoledo.audio',
        androidNotificationChannelName: 'Audioguías Piedras de Toledo',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        notificationColor: AppColors.brandTerracotta,
      ),
    );
  } catch (e) {
    debugPrint('AudioService no pudo inicializarse: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (audioHandler != null)
          piedrasAudioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const PiedrasDeToledoApp(),
    ),
  );
}
