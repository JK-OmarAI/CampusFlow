import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Original CampusFlow emblem drawn with Flutter CustomPainter:
/// a stylized graduation-cap diamond flowing into upward academic bars
/// set over an indigo-to-violet gradient badge.
class CampusEmblem extends StatelessWidget {
  final double size;

  const CampusEmblem({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.indigo, AppColors.violet],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.35),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: CustomPaint(painter: _CampusEmblemPainter()),
    );
  }
}

class _CampusEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final emeraldFill = Paint()
      ..color = AppColors.emerald
      ..style = PaintingStyle.fill;

    // Stylized academic diamond (mortarboard top)
    final capPath = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..lineTo(w * 0.80, h * 0.37)
      ..lineTo(w * 0.50, h * 0.54)
      ..lineTo(w * 0.20, h * 0.37)
      ..close();
    canvas.drawPath(capPath, whiteFill);

    // Flowing wave / progress arc underneath
    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    final flowPath = Path()
      ..moveTo(w * 0.26, h * 0.62)
      ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.74, h * 0.62);
    canvas.drawPath(flowPath, arcPaint);

    // Emerald achievement dot on right crest
    canvas.drawCircle(Offset(w * 0.76, h * 0.50), w * 0.075, emeraldFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
