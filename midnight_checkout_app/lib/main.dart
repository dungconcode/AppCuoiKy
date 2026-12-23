import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'game/port.dart';
import 'ui/audio/game_audio.dart';
import 'ui/midnight_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final port = StoreGamePort();
  final audio = GameAudio();
  await audio.prepare();
  runApp(MidnightApp(port: port, audio: audio));
  await port.load();
}
