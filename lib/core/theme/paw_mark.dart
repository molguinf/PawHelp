import 'package:material_ui/material_ui.dart';

import 'pawhelp_theme.dart';

class PawMark extends StatelessWidget {
  const PawMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _PawPainter()),
  );
}

class _PawPainter extends CustomPainter {
  const _PawPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final paint = Paint()..color = primaryGreen;
    for (final (x, y, angle) in [
      (21.0, 37.0, -.52),
      (39.0, 22.0, -.21),
      (61.0, 22.0, .21),
      (79.0, 37.0, .52),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 17, height: 22),
        paint,
      );
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(50, 44)
        ..cubicTo(38, 44, 35, 57, 25, 65)
        ..cubicTo(9, 79, 22, 94, 38, 88)
        ..quadraticBezierTo(50, 83, 62, 88)
        ..cubicTo(78, 94, 91, 79, 75, 65)
        ..cubicTo(65, 57, 62, 44, 50, 44)
        ..close(),
      paint,
    );
    paint.color = terracotta;
    canvas.drawPath(
      Path()
        ..moveTo(50, 79)
        ..cubicTo(47, 76, 37, 69, 37, 63)
        ..cubicTo(37, 56, 46, 53, 50, 60)
        ..cubicTo(54, 53, 63, 56, 63, 63)
        ..cubicTo(63, 69, 53, 76, 50, 79)
        ..close(),
      paint,
    );
    canvas.save();
    canvas.translate(50, 67);
    canvas.rotate(-.43);
    paint.color = cream;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 17, height: 6),
        const Radius.circular(2.7),
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PawPainter oldDelegate) => false;
}
