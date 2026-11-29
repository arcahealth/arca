import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';

import 'package:arca/app/router/onboarding_routes.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/onboarding/repositories/onboarding_repository.dart';

final class FakeOnboardingRepository implements OnboardingRepository {
  bool completed = false;

  @override
  Future<bool> hasCompletedOnboarding() async => completed;

  @override
  Future<void> setCompletedOnboarding(bool value) async {
    completed = value;
  }
}

Widget _buildOnboardingApp({
  required OnboardingRepository repo,
  VoidCallback? onCompleted,
}) {
  final module = OnboardingModule(repo, onCompleted);

  final routerConfig = KaiselRouterConfig<OnboardingRoute>(
    initial: const OnboardingRoute.welcome(),
    builder: module.buildPage,
  );

  return WidgetsApp.router(
    color: ArcaColors.primary,
    routerConfig: routerConfig,
  );
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Onboarding Flow Navigation Tests', () {
    testWidgets('navigates through manual flow with text/voice to overview and completion', (tester) async {
      _setViewport(tester);
      final repo = FakeOnboardingRepository();
      var completedCalled = false;

      await tester.pumpWidget(
        _buildOnboardingApp(
          repo: repo,
          onCompleted: () => completedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      // Screen 1: Welcome Screen
      expect(find.text('ARCA'), findsOneWidget);
      expect(find.text('Your medical records.\nEncrypted on your device.'), findsOneWidget);
      final startBtn = find.text('Get Started');
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      // Screen 2: User Name Screen (Information gathering)
      expect(find.text('Personal Identity'), findsOneWidget);
      final micFinder = find.bySemanticsLabel('Dictate name with voice');
      await tester.ensureVisible(micFinder);
      await tester.tap(micFinder);
      await tester.pumpAndSettle();

      final continueBtn = find.text('Continue to Overview');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Screen 3: Overview Screen
      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);

      final confirmBtn = find.text('Confirm & Create Vault');
      await tester.ensureVisible(confirmBtn);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(repo.completed, isTrue);
      expect(completedCalled, isTrue);
    });

    testWidgets('allows editing details from overview back to manual entry', (tester) async {
      _setViewport(tester);
      final repo = FakeOnboardingRepository();

      await tester.pumpWidget(_buildOnboardingApp(repo: repo));
      await tester.pumpAndSettle();

      // Welcome -> UserName -> Overview
      final startBtn = find.text('Get Started');
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      final micFinder = find.bySemanticsLabel('Dictate name with voice');
      await tester.ensureVisible(micFinder);
      await tester.tap(micFinder);
      await tester.pumpAndSettle();

      final continueBtn = find.text('Continue to Overview');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);

      // Tap Edit Details Manually
      final editBtn = find.text('Edit Details Manually');
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      // Should open manual entry with prefilled name
      expect(find.text('Personal Identity'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
    });
  });
}
