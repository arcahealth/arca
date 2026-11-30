import 'package:material_ui/material_ui.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';

/// Paints ML Kit OCR pixel bounding boxes scaled to the rendered image widget size.
final class MlkitOcrOverlayPainter extends CustomPainter {
  MlkitOcrOverlayPainter({
    required this.blocks,
    required this.imageWidth,
    required this.imageHeight,
    required this.showLines,
  });

  final List<MlkitTextBlock> blocks;
  final int imageWidth;
  final int imageHeight;
  final bool showLines;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageWidth <= 0 || imageHeight <= 0) {
      return;
    }

    final scaleX = size.width / imageWidth;
    final scaleY = size.height / imageHeight;

    final blockStroke = Paint()
      ..color = const Color(0xFF0A66C2)
      ..style = .stroke
      ..strokeWidth = 2;
    final blockFill = Paint()
      ..color = const Color(0x220A66C2)
      ..style = .fill;
    final lineStroke = Paint()
      ..color = const Color(0xFF0F9D58)
      ..style = .stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      final rect = _scaleRect(block.boundingBox, scaleX, scaleY);
      canvas.drawRect(rect, blockFill);
      canvas.drawRect(rect, blockStroke);

      final labelPainter = TextPainter(
        text: TextSpan(
          text: '#${i + 1}',
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            backgroundColor: Color(0xFF0A66C2),
            fontSize: 10,
            fontWeight: .w700,
          ),
        ),
        textDirection: .ltr,
      )..layout();

      final labelY = (rect.top - labelPainter.height).clamp(0.0, size.height - labelPainter.height);
      labelPainter.paint(canvas, Offset(rect.left, labelY));

      if (showLines) {
        for (final line in block.lines) {
          canvas.drawRect(_scaleRect(line.boundingBox, scaleX, scaleY), lineStroke);
        }
      }
    }
  }

  static Rect _scaleRect(MlkitRect box, double scaleX, double scaleY) => Rect.fromLTRB(
    box.left * scaleX,
    box.top * scaleY,
    box.right * scaleX,
    box.bottom * scaleY,
  );

  @override
  bool shouldRepaint(covariant MlkitOcrOverlayPainter oldDelegate) =>
      oldDelegate.blocks != blocks ||
      oldDelegate.imageWidth != imageWidth ||
      oldDelegate.imageHeight != imageHeight ||
      oldDelegate.showLines != showLines;
}
