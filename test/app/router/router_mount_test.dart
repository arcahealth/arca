import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('navigates welcome -> home -> settings -> reset -> welcome', (tester) async {
    final store = InMemoryKeyValueStorage();
    addTearDown(store.dispose);
    final onboarded = store.boolEntry(AppStorageKeys.initialOnboardingCompleted);
    final routerConfig = ArcaRouter.create(initialRoute: const .welcome());

    await tester.pumpWidget(
      CircuitProvider(
        wires: [Wire<KeyValueStorage>(() => store)],
        builder: (context, state) => switch (state) {
          CircuitReady() => WidgetsApp.router(
            color: const Color(0xFF000000),
            routerConfig: routerConfig,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ARCA'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(await onboarded.read(), isTrue);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('MEASUREMENT UNITS'), findsOneWidget);

    await tester.tap(find.text('Reset Onboarding'));
    await tester.pumpAndSettle();

    expect(await onboarded.read(), isNull);
    expect(find.text('ARCA'), findsOneWidget);
  });

  testWidgets('welcome skip persists onboarding and opens home', (tester) async {
    final store = InMemoryKeyValueStorage();
    addTearDown(store.dispose);
    final onboarded = store.boolEntry(AppStorageKeys.initialOnboardingCompleted);
    final routerConfig = ArcaRouter.create(initialRoute: const .welcome());

    await tester.pumpWidget(
      CircuitProvider(
        wires: [Wire<KeyValueStorage>(() => store)],
        builder: (context, state) => switch (state) {
          CircuitReady() => WidgetsApp.router(
            color: const Color(0xFF000000),
            routerConfig: routerConfig,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip Setup'));
    await tester.pumpAndSettle();

    expect(await onboarded.read(), isTrue);
    expect(find.text('Home'), findsOneWidget);
  });
}
