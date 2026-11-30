import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    appDirectory: 'example/',
    configDirectory: '.',
    dartOut: 'lib/src/pdf_renderer_api.g.dart',
    dartOptions: DartOptions(),
    swiftOut: [
      'ios/native_pdf_renderer/Sources/native_pdf_renderer/PdfRendererApi.g.swift',
    ],
    swiftOptions: SwiftOptions(
      useFfi: true,
      ffiModuleName: 'native_pdf_renderer',
      includeErrorClass: true,
      errorClassName: 'NativePdfRendererPigeonError',
    ),
    kotlinOut: 'android/src/main/kotlin/dev/arca/native_pdf_renderer/PdfRendererApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.arca.native_pdf_renderer',
      useJni: true,
    ),
  ),
)
class WirePdfRenderedPage {
  WirePdfRenderedPage({
    required this.pageIndex,
    required this.width,
    required this.height,
    required this.pngBytes,
  });

  int pageIndex;
  int width;
  int height;
  Uint8List pngBytes;
}

@HostApi()
abstract class NativePdfRendererHostApi {
  @async
  int openFile(String pdfPath);

  @async
  int openBytes(Uint8List pdfBytes);

  @async
  int getPageCount(int documentId);

  @async
  WirePdfRenderedPage renderPage(int documentId, int pageIndex, double renderScale);

  @async
  void closeDocument(int documentId);
}
