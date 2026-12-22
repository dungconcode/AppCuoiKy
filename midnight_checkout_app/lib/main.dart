import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'game/port.dart';
import 'ui/midnight_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final port = StoreGamePort();
  runApp(MidnightApp(port: port));
  await port.load();
}
