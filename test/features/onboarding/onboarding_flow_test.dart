import 'dart:async';
import 'dart:typed_data';

import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:arca/core/storage/storage.dart';

final class FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey<Object>, Object> _store = {};
  final StreamController<StorageChange> _changes = StreamController<StorageChange>.broadcast();

  bool get completed => (_store[AppStorageKeys.initialOnboardingCompleted] as bool?) ?? false;

  @override
  Stream<StorageChange> get changes => _changes.stream;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => changes.where((e) => e.key == key).map((e) => e.value as T?);

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async => _store[key] as T?;

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async {
    _store[key] = value;
    _changes.add((key: key, value: value));
  }

  @override
  Future<void> remove(StorageKey<Object> key) async {
    _store.remove(key);
    _changes.add((key: key, value: null));
  }

  @override
  Future<void> clear(Iterable<StorageKey<Object>> keys) async {
    for (final key in keys) {
      _store.remove(key);
      _changes.add((key: key, value: null));
    }
  }

  @override
  Future<void> close() => _changes.close();
}

final class _FakeDocumentService implements DocumentIntelligenceService {
  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async =>
      const ExtractedProfileData();

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async => ExtractedProfileData(
    name: isPdf ? 'PDF Patient' : 'Image Patient',
    dob: '1988-04-12',
  );

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async => ClinicalProfileTextParser.parse(rawText);
}

final class _FakeDocumentPickerService implements DocumentPickerService {
  @override
  Future<String?> captureImageFromCamera() async => '/tmp/camera.jpg';

  @override
  Future<String?> pickImageFromGallery() async => '/tmp/gallery.png';

  @override
  Future<String?> pickPdfFile() async => '/tmp/lab_report.pdf';
}

Widget _buildOnboardingApp({
  required KeyValueStore store,
}) {
  final routerConfig = ArcaRouter.create(
    initialRoute: const OnboardingMount(),
  );

  return CircuitProvider(
    wires: [
      Wire<KeyValueStore>(() => store),
      Wire<DocumentIntelligenceService>(_FakeDocumentService.new),
      Wire<DocumentPickerService>(_FakeDocumentPickerService.new),
    ],
    builder: (context, state) => switch (state) {
      CircuitReady() => WidgetsApp.router(
        color: ArcaColors.primary,
        routerConfig: routerConfig,
      ),
      _ => const SizedBox.shrink(),
    },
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
      final store = FakeKeyValueStore();

      await tester.pumpWidget(
        _buildOnboardingApp(store: store),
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

      expect(store.completed, isTrue);
      expect(find.text('Dashboard'), findsOneWidget);
    });

    testWidgets('allows editing details from overview back to manual entry', (tester) async {
      _setViewport(tester);
      final store = FakeKeyValueStore();

      await tester.pumpWidget(_buildOnboardingApp(store: store));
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

    testWidgets('navigates through document scan flow to overview and completion', (tester) async {
      _setViewport(tester);
      final store = FakeKeyValueStore();

      await tester.pumpWidget(_buildOnboardingApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scan Medical Record'));
      await tester.pumpAndSettle();

      expect(find.text('Scan Medical Record'), findsOneWidget);

      await tester.enterText(
        find.byType(EditableText),
        'Name: Alex Morgan; DOB: 1988-04-12; Medication: Amoxicillin 500mg; Allergy: Penicillin',
      );
      await tester.tap(find.text('Extract On-Device'));
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
      expect(find.text('1988-04-12'), findsOneWidget);
      expect(find.text('Amoxicillin 500mg'), findsOneWidget);
      expect(find.text('Penicillin'), findsOneWidget);

      await tester.tap(find.text('Confirm & Create Vault'));
      await tester.pumpAndSettle();

      expect(store.completed, isTrue);
      expect(find.text('Dashboard'), findsOneWidget);
    });

    testWidgets('navigates through native PDF picker to overview', (tester) async {
      _setViewport(tester);
      final store = FakeKeyValueStore();

      await tester.pumpWidget(_buildOnboardingApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scan Medical Record'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Import PDF'));
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('PDF Patient'), findsOneWidget);
      expect(find.text('1988-04-12'), findsOneWidget);
    });
  });
}
