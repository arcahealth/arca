import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestApp({
    required KeyValueStorage store,
    VoidCallback? onBack,
    VoidCallback? onResetSuccess,
  }) {
    return WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: SettingsScreen(
        store: store,
        onBack: onBack,
        onResetSuccess: onResetSuccess,
      ),
    );
  }

  group('SettingsScreen', () {
    testWidgets('renders measurement units, 100% On-Device privacy status, and app version from store', (tester) async {
      final store = InMemoryKeyValueStorage();
      await store.stringEntry(SettingsStorageKey.appVersion.key).write('0.2.0+5');
      addTearDown(store.dispose);

      await tester.pumpWidget(buildTestApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('MEASUREMENT UNITS'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('kg'), findsOneWidget);
      expect(find.text('lb'), findsOneWidget);
      expect(find.text('Temperature'), findsOneWidget);
      expect(find.text('°C'), findsOneWidget);
      expect(find.text('°F'), findsOneWidget);
      expect(find.text('Glucose'), findsOneWidget);
      expect(find.text('mg/dL'), findsOneWidget);
      expect(find.text('mmol/L'), findsOneWidget);

      expect(find.text('PRIVACY & STORAGE'), findsOneWidget);
      expect(find.text('100% On-Device'), findsOneWidget);
      expect(find.text('0.2.0+5'), findsOneWidget);
      expect(find.text('Reset Onboarding'), findsOneWidget);
    });

    testWidgets('selecting measurement units persists preferences in KeyValueStorage', (tester) async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);

      await tester.pumpWidget(buildTestApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.text('lb'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('°F'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('mmol/L'));
      await tester.pumpAndSettle();

      expect(await store.stringEntry(SettingsStorageKey.weightUnit.key).read(), WeightUnit.lb.name);
      expect(await store.stringEntry(SettingsStorageKey.temperatureUnit.key).read(), TemperatureUnit.fahrenheit.name);
      expect(await store.stringEntry(SettingsStorageKey.glucoseUnit.key).read(), GlucoseUnit.mmolL.name);
    });

    testWidgets('Reset Onboarding clears onboarding flag and fires onResetSuccess', (tester) async {
      final store = InMemoryKeyValueStorage();
      await store.boolEntry(AppStorageKeys.initialOnboardingCompleted).write(true);
      addTearDown(store.dispose);

      var resetSucceeded = false;
      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onResetSuccess: () => resetSucceeded = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Reset Onboarding'), 100);
      await tester.tap(find.text('Reset Onboarding'));
      // SettingsResetSuccess keeps the button in a loading spinner state until
      // the parent navigates away, so pump frames instead of pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(await store.boolEntry(AppStorageKeys.initialOnboardingCompleted).read(), isNull);
      expect(resetSucceeded, isTrue);
    });

    testWidgets('Back button fires onBack callback', (tester) async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);

      var backPressed = false;
      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onBack: () => backPressed = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(backPressed, isTrue);
    });

    testWidgets('enforces minimum 48x48 dp touch targets and semantic labels', (tester) async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);

      await tester.pumpWidget(buildTestApp(store: store, onBack: () {}));
      await tester.pumpAndSettle();

      final kgFinder = find.bySemanticsLabel('Weight unit Kilograms (kg)');
      expect(kgFinder, findsOneWidget);
      expect(tester.getSize(kgFinder).height, greaterThanOrEqualTo(48.0));
      expect(tester.getSize(kgFinder).width, greaterThanOrEqualTo(48.0));

      final resetFinder = find.bySemanticsLabel('Reset onboarding and return to welcome screen');
      expect(resetFinder, findsOneWidget);
      expect(tester.getSize(resetFinder).height, greaterThanOrEqualTo(48.0));
    });
  });
}
