import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    appDirectory: 'example/',
    dartOut: 'lib/src/text_recognition_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/src/main/kotlin/dev/arca/mlkit_text_recognition/TextRecognitionApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.arca.mlkit_text_recognition',
      useJni: true,
    ),
  ),
)
class WireMlkitRect {
  WireMlkitRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  int left;
  int top;
  int right;
  int bottom;
}

class WireMlkitTextElement {
  WireMlkitTextElement({
    required this.text,
    required this.boundingBox,
    this.confidence,
    this.recognizedLanguage,
  });

  String text;
  WireMlkitRect boundingBox;
  double? confidence;
  String? recognizedLanguage;
}

class WireMlkitTextLine {
  WireMlkitTextLine({
    required this.text,
    required this.boundingBox,
    this.confidence,
    this.recognizedLanguage,
    required this.elements,
  });

  String text;
  WireMlkitRect boundingBox;
  double? confidence;
  String? recognizedLanguage;
  List<WireMlkitTextElement> elements;
}

class WireMlkitTextBlock {
  WireMlkitTextBlock({
    required this.text,
    required this.boundingBox,
    this.recognizedLanguage,
    required this.lines,
  });

  String text;
  WireMlkitRect boundingBox;
  String? recognizedLanguage;
  List<WireMlkitTextLine> lines;
}

class WireMlkitOcrResult {
  WireMlkitOcrResult({
    required this.fullText,
    required this.blocks,
  });

  String fullText;
  List<WireMlkitTextBlock> blocks;
}

class WireMlkitPageOcrResult {
  WireMlkitPageOcrResult({
    required this.pageIndex,
    required this.fullText,
    required this.blocks,
  });

  int pageIndex;
  String fullText;
  List<WireMlkitTextBlock> blocks;
}

@HostApi()
abstract class MlkitTextRecognitionHostApi {
  @async
  WireMlkitOcrResult recognizeFromFile(String filePath);

  @async
  WireMlkitOcrResult recognizeFromBytes(Uint8List imageBytes);

  @async
  List<WireMlkitPageOcrResult> recognizeFromPdfFile(String pdfPath, double renderScale);

  @async
  List<WireMlkitPageOcrResult> recognizeFromPdfBytes(Uint8List pdfBytes, double renderScale);

  @async
  WireMlkitOcrResult recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int rotationDegrees,
    int imageFormat,
  );
}
