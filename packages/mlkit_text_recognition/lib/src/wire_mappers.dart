import 'package:mlkit_core/mlkit_core.dart';

import 'text_recognition_api.g.dart';

/// Maps an [MlkitImageFormat] to the corresponding Android `android.graphics.ImageFormat` constant.
int androidImageFormatCode(MlkitImageFormat format) => switch (format) {
  .nv21 => 17,
  .yv12 => 842094169,
  .yuv420888 => 35,
};

/// Maps a Pigeon [WireMlkitRect] into an [MlkitRect].
MlkitRect mapRectFromWire(WireMlkitRect rect) => MlkitRect(
  left: rect.left,
  top: rect.top,
  right: rect.right,
  bottom: rect.bottom,
);

/// Maps a Pigeon [WireMlkitTextElement] into an [MlkitTextElement].
MlkitTextElement mapElementFromWire(WireMlkitTextElement element) => MlkitTextElement(
  text: element.text,
  boundingBox: mapRectFromWire(element.boundingBox),
  confidence: element.confidence,
  recognizedLanguage: element.recognizedLanguage,
);

/// Maps a Pigeon [WireMlkitTextLine] into an [MlkitTextLine].
MlkitTextLine mapLineFromWire(WireMlkitTextLine line) => MlkitTextLine(
  text: line.text,
  boundingBox: mapRectFromWire(line.boundingBox),
  confidence: line.confidence,
  recognizedLanguage: line.recognizedLanguage,
  elements: List.unmodifiable(line.elements.map(mapElementFromWire)),
);

/// Maps a Pigeon [WireMlkitTextBlock] into an [MlkitTextBlock].
MlkitTextBlock mapBlockFromWire(WireMlkitTextBlock block) => MlkitTextBlock(
  text: block.text,
  boundingBox: mapRectFromWire(block.boundingBox),
  recognizedLanguage: block.recognizedLanguage,
  lines: List.unmodifiable(block.lines.map(mapLineFromWire)),
);

/// Maps a Pigeon [WireMlkitOcrResult] into an [MlkitOcrResult].
MlkitOcrResult mapOcrResultFromWire(WireMlkitOcrResult result) => MlkitOcrResult(
  fullText: result.fullText,
  blocks: List.unmodifiable(result.blocks.map(mapBlockFromWire)),
);

/// Maps a Pigeon [WireMlkitPageOcrResult] into an [MlkitPageOcrResult].
MlkitPageOcrResult mapPageOcrResultFromWire(WireMlkitPageOcrResult page) => MlkitPageOcrResult(
  pageIndex: page.pageIndex,
  fullText: page.fullText,
  blocks: List.unmodifiable(page.blocks.map(mapBlockFromWire)),
);
