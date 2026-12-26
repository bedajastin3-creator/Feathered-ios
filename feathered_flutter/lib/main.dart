import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'services/fcm_service.dart';
import 'state/app_controller.dart';
import 'state/audio_player_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await FcmService.instance.initialize();

  final appController = AppController();
  final audioController = AudioPlayerController();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appController),
        ChangeNotifierProvider.value(value: audioController),
      ],
      child: const FeatheredApp(),
    ),
  );

  // Hydrate session, feed, stories, products, and FCM token registration.
  appController.bootstrap();
}
