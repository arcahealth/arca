import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

/// Paints normalized Apple Vision OCR bounding boxes over a preview image.
final class OcrOverlayPainter extends CustomPainter {
  OcrOverlayPainter({required this.blocks});

  final List<VisionTextBlock> blocks;

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = const Color(0xFF0A66C2)
      ..style = .stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = const Color(0x280A66C2)
      ..style = .fill;

    for (var i = 0; i < blocks.length; i++) {
      final box = blocks[i].boundingBox;
      final rect = Rect.fromLTWH(
        box.left * size.width,
        box.top * size.height,
        box.width * size.width,
        box.height * size.height,
      );
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, strokePaint);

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

      final labelY = (rect.top - labelPainter.height).clamp(
        0.0,
        size.height - labelPainter.height,
      );
      labelPainter.paint(canvas, Offset(rect.left, labelY));
    }
  }

  @override
  bool shouldRepaint(covariant OcrOverlayPainter oldDelegate) =>
      oldDelegate.blocks != blocks;
}
