import 'package:flutter/widgets.dart';

/// The icons drawn on special keys.
enum KeyboardIconKind {
  shift,
  shiftOn,
  capsLock,
  backspace,
  returnKey,
  dismiss,
  globe,
}

/// A line icon for a special key, drawn with paths on a 24×24 grid (1.75
/// stroke, round caps and joins), so the package needs no icon font.
class KeyboardIcon extends StatelessWidget {
  const KeyboardIcon(
    this.kind, {
    super.key,
    required this.color,
    this.size = 22,
  });

  final KeyboardIconKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _KeyboardIconPainter(kind, color)),
    );
  }
}

class _KeyboardIconPainter extends CustomPainter {
  _KeyboardIconPainter(this.kind, this.color);

  final KeyboardIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (kind) {
      case KeyboardIconKind.shift:
        canvas.drawPath(_arrow(4.5, 12, 18.5), stroke);
      case KeyboardIconKind.shiftOn:
        final arrow = _arrow(4.5, 12, 18.5);
        canvas
          ..drawPath(arrow, fill)
          ..drawPath(arrow, stroke);
      case KeyboardIconKind.capsLock:
        final arrow = _arrow(3.5, 11, 16);
        canvas
          ..drawPath(arrow, fill)
          ..drawPath(arrow, stroke)
          ..drawLine(const Offset(8.5, 20), const Offset(15.5, 20), stroke);
      case KeyboardIconKind.backspace:
        final body = Path()
          ..moveTo(9.2, 5.5)
          ..lineTo(19, 5.5)
          ..arcToPoint(const Offset(20.5, 7),
              radius: const Radius.circular(1.5))
          ..lineTo(20.5, 17)
          ..arcToPoint(
            const Offset(19, 18.5),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(9.2, 18.5)
          ..lineTo(3.5, 12)
          ..close();
        canvas
          ..drawPath(body, stroke)
          ..drawLine(const Offset(12, 9.5), const Offset(17, 14.5), stroke)
          ..drawLine(const Offset(17, 9.5), const Offset(12, 14.5), stroke);
      case KeyboardIconKind.returnKey:
        final tail = Path()
          ..moveTo(19, 5.5)
          ..lineTo(19, 11.5)
          ..arcToPoint(const Offset(16, 14.5), radius: const Radius.circular(3))
          ..lineTo(5.5, 14.5);
        final head = Path()
          ..moveTo(9, 10.5)
          ..lineTo(5, 14.5)
          ..lineTo(9, 18.5);
        canvas
          ..drawPath(tail, stroke)
          ..drawPath(head, stroke);
      case KeyboardIconKind.dismiss:
        canvas.drawRRect(
          RRect.fromLTRBR(3, 3.5, 21, 15, const Radius.circular(2.5)),
          stroke,
        );
        for (final x in const [7.0, 10.33, 13.67, 17.0]) {
          canvas.drawCircle(Offset(x, 7.5), 0.95, fill);
        }
        canvas.drawLine(const Offset(8, 11.2), const Offset(16, 11.2), stroke);
        final chevron = Path()
          ..moveTo(9, 18.5)
          ..lineTo(12, 21)
          ..lineTo(15, 18.5);
        canvas.drawPath(chevron, stroke);
      case KeyboardIconKind.globe:
        canvas
          ..drawCircle(const Offset(12, 12), 8.5, stroke)
          ..drawLine(const Offset(3.5, 12), const Offset(20.5, 12), stroke);
        final meridian = Path()
          ..moveTo(12, 3.5)
          ..cubicTo(14.4, 5.9, 15.5, 8.8, 15.5, 12)
          ..cubicTo(15.5, 15.2, 14.4, 18.1, 12, 20.5)
          ..cubicTo(9.6, 18.1, 8.5, 15.2, 8.5, 12)
          ..cubicTo(8.5, 8.8, 9.6, 5.9, 12, 3.5)
          ..close();
        canvas.drawPath(meridian, stroke);
    }
  }

  /// The shift arrow: a point at the top, shoulders at [shoulderY] and a
  /// stem down to [bottom].
  static Path _arrow(double top, double shoulderY, double bottom) {
    return Path()
      ..moveTo(12, top)
      ..lineTo(4.5, shoulderY)
      ..lineTo(8.5, shoulderY)
      ..lineTo(8.5, bottom)
      ..lineTo(15.5, bottom)
      ..lineTo(15.5, shoulderY)
      ..lineTo(19.5, shoulderY)
      ..close();
  }

  @override
  bool shouldRepaint(_KeyboardIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}
