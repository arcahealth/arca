import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';
import 'package:mlkit_text_recognition_example/sample_inputs.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'exercises all mlkit_text_recognition APIs on Android',
    timeout: const Timeout(Duration(minutes: 3)),
    (tester) async {
      final recognizer = MlkitTextRecognizer();
      final rendered = await renderSampleImage('ARCA LAB REPORT\nHemoglobin A1c: 6.4%');

      Future<void> runStep(String name, Future<void> Function() fn) async {
        debugPrint('STEP START: $name');
        try {
          await fn();
          debugPrint('STEP OK: $name');
        } on PlatformException catch (e) {
          debugPrint('STEP FAIL ($name): PlatformException(${e.code}): ${e.message}\n${e.stacktrace}');
          rethrow;
        } on Object catch (e, st) {
          debugPrint('STEP FAIL ($name): $e\n$st');
          rethrow;
        }
      }

      await runStep('recognizeFromBytes', () async {
        final res = await recognizer.recognizeFromBytes(rendered.pngBytes);
        expect(res.fullText, contains('ARCA'));
      });

      await runStep('recognizeFromFile', () async {
        final file = File('${Directory.systemTemp.path}/it_sample.png');
        await file.writeAsBytes(rendered.pngBytes, flush: true);
        try {
          final res = await recognizer.recognizeFromFile(file.path);
          expect(res.fullText, contains('ARCA'));
        } finally {
          if (await file.exists()) await file.delete();
        }
      });

      final pdfBytes = buildSamplePdfBytes(const [
        ['ARCA PDF PAGE 1', 'Glucose: 98 mg/dL'],
      ]);

      await runStep('recognizeFromPdfBytes', () async {
        final pages = await recognizer.recognizeFromPdfBytes(pdfBytes);
        expect(pages, hasLength(1));
        expect(pages.single.fullText, contains('ARCA'));
      });

      await runStep('recognizeFromPdfFile', () async {
        final file = File('${Directory.systemTemp.path}/it_sample.pdf');
        await file.writeAsBytes(pdfBytes, flush: true);
        try {
          final pages = await recognizer.recognizeFromPdfFile(file.path);
          expect(pages, hasLength(1));
          expect(pages.single.fullText, contains('ARCA'));
        } finally {
          if (await file.exists()) await file.delete();
        }
      });

      for (final format in MlkitImageFormat.values) {
        await runStep('recognizeFromCameraFrame(${format.name})', () async {
          final frame = rgbaToMlkitCameraFrame(
            rendered.rgbaBytes,
            rendered.width,
            rendered.height,
            format,
          );
          final res = await recognizer.recognizeFromCameraFrame(frame);
          expect(res.fullText, contains('ARCA'));
        });
      }
    },
  );
}
