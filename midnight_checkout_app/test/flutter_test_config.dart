import 'dart:async';

import 'package:midnight_checkout/ui/widgets/camera_fx.dart';

/// Looping camera effects never settle, so tests run without them.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  CameraFx.ambient = false;
  await testMain();
}
