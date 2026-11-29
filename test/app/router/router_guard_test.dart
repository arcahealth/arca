import 'package:arca/app/router/router.dart';
import 'package:arca/core/onboarding/repositories/onboarding_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeOnboardingRepository implements OnboardingRepository {
  bool completed;
  _FakeOnboardingRepository({this.completed = false});

  @override
  Future<bool> hasCompletedOnboarding() async => completed;

  @override
  Future<void> setCompletedOnboarding(bool completed) async {
    this.completed = completed;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArcaRouter startup resolution', () {
    test('resolveInitialRoute returns OnboardingMount when onboarding is incomplete', () async {
      final repo = _FakeOnboardingRepository(completed: false);
      final route = await ArcaRouter.resolveInitialRoute(repo);

      expect(route, equals(const OnboardingMount()));
    });

    test('resolveInitialRoute returns DashboardMount when onboarding is complete', () async {
      final repo = _FakeOnboardingRepository(completed: true);
      final route = await ArcaRouter.resolveInitialRoute(repo);

      expect(route, equals(const DashboardMount()));
    });

    test('ArcaRouter.create uses provided initial route', () {
      final repo = _FakeOnboardingRepository(completed: true);
      final config = ArcaRouter.create(repo, initial: const DashboardMount());

      expect(config, isNotNull);
      expect(config.router.stack, equals(const [DashboardMount()]));
    });
  });
}
