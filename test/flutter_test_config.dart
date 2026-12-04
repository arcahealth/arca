import 'dart:async';

import 'package:arca_ui/arca_ui.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  ArcaUIControls.enableAnimations = false;
  await testMain();
}
