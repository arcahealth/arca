import 'dart:async';


Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  ArcaUIControls.enableAnimations = false;
  await testMain();
}
