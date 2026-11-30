import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    appDirectory: 'example/',
    configDirectory: '.',
    dartOut: 'lib/src/text_recognition_api.g.dart',
    dartOptions: DartOptions(),
    swiftOut: [
      'ios/apple_vision_text_recognition/Sources/apple_vision_text_recognition/TextRecognitionApi.g.swift',
    ],
    swiftOptions: SwiftOptions(
      useFfi: true,
      ffiModuleName: 'apple_vision_text_recognition',
      includeErrorClass: true,
      errorClassName: 'VisionOcrPigeonError',
    ),
  ),
)
class OcrNormalizedRect {
  OcrNormalizedRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  double left;
  double top;
  double width;
  double height;
}

class OcrTextBlock {
  OcrTextBlock({
    required this.text,
    required this.confidence,
    required this.boundingBox,
  });

  String text;
  double confidence;
  OcrNormalizedRect boundingBox;
}

class OcrResult {
  OcrResult({
    required this.fullText,
    required this.blocks,
  });

  String fullText;
  List<OcrTextBlock> blocks;
}

@HostApi()
abstract class AppleVisionTextRecognitionHostApi {
  @async
  OcrResult recognizeFromFile(
    String filePath,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  );

  @async
  OcrResult recognizeFromBytes(
    Uint8List bytes,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  );

  @async
  OcrResult recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int bytesPerRow,
    int pixelFormat,
    int cgImageOrientation,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  );
}
