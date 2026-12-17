import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Zaeelink mark: a gold tile with a shop awning.
class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 44});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 44;
    canvas.scale(k);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 44, 44), const Radius.circular(12)), Paint()..color = Brand.gold);
    canvas.drawPath(Path()..moveTo(9, 18)..lineTo(12, 11)..lineTo(32, 11)..lineTo(35, 18)..close(), Paint()..color = Brand.red);
    final scallop = Path()
      ..moveTo(9, 18)
      ..lineTo(35, 18)
      ..lineTo(35, 21)
      ..arcToPoint(const Offset(26.3, 21), radius: const Radius.circular(4.35))
      ..arcToPoint(const Offset(17.7, 21), radius: const Radius.circular(4.3))
      ..arcToPoint(const Offset(9, 21), radius: const Radius.circular(4.35))
      ..close();
    canvas.drawPath(scallop, Paint()..color = Colors.white);
    canvas.drawPath(Path()..moveTo(12, 25)..lineTo(12, 34)..lineTo(32, 34)..lineTo(32, 25),
        Paint()
          ..color = Brand.green
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
