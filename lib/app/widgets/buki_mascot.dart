import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Maskot Resmi UlasBuku: "Buki"
/// Dilengkapi animasi idle bernapas halus dan kedipan mata natural.
class BukiMascot extends StatefulWidget {
  final double size;
  final bool animate;

  const BukiMascot({
    super.key,
    this.size = 160,
    this.animate = true,
  });

  @override
  State<BukiMascot> createState() => _BukiMascotState();
}

class _BukiMascotState extends State<BukiMascot> with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _blinkController;
  late final Animation<double> _floatAnim;
  late final Animation<double> _blinkAnim;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _floatAnim = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );
    _blinkAnim = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(1.0),
        weight: 3000,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.08),
        weight: 100,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.08, end: 1.0),
        weight: 120,
      ),
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(1.0),
        weight: 280,
      ),
    ]).animate(_blinkController);

    if (widget.animate) {
      _floatController.repeat(reverse: true);
      _blinkController.repeat();
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_floatAnim, _blinkAnim]),
      builder: (context, child) {
        final floatY = widget.animate ? _floatAnim.value : 0.0;
        final blinkScaleY = widget.animate ? _blinkAnim.value : 1.0;

        return Transform.translate(
          offset: Offset(0, floatY),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _BukiPainter(blinkScaleY: blinkScaleY),
            ),
          ),
        );
      },
    );
  }
}

class _BukiPainter extends CustomPainter {
  final double blinkScaleY;

  _BukiPainter({required this.blinkScaleY});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokeWidth = w * 0.032;
    const burgundy = AppColors.oldBurgundy;
    const pastelBlue = AppColors.pastelBlue;
    const buttermilk = AppColors.buttermilk;

    // ── A. PITA PEMBATAS BUKU ──
    final rx = w * 0.22;
    final ry = h * 0.04;
    final rw = w * 0.14;
    final rh = h * 0.24;
    final ribbonPath = Path()
      ..moveTo(rx, ry)
      ..lineTo(rx + rw, ry)
      ..lineTo(rx + rw, ry + rh)
      ..lineTo(rx + (rw / 2), ry + (rh * 0.78))
      ..lineTo(rx, ry + rh)
      ..close();

    canvas.drawPath(
      ribbonPath,
      Paint()
        ..color = buttermilk
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      ribbonPath,
      Paint()
        ..color = burgundy
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    // ── B. TUBUH BUKU ──
    final bodyLeft = w * 0.12;
    final bodyTop = h * 0.15;
    final bodyWidth = w * 0.76;
    final bodyHeight = h * 0.74;
    final bodyRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bodyLeft, bodyTop, bodyWidth, bodyHeight),
      Radius.circular(w * 0.22),
    );
    final bodyPath = Path()..addRRect(bodyRRect);

    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = pastelBlue
        ..style = PaintingStyle.fill,
    );

    // ── C. PERUT / LEMBARAN BUKU DALAM ──
    final bellyLeft = w * 0.22;
    final bellyTop = h * 0.52;
    final bellyWidth = w * 0.56;
    final bellyHeight = h * 0.33;
    final bellyRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bellyLeft, bellyTop, bellyWidth, bellyHeight),
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(
      bellyRRect,
      Paint()
        ..color = buttermilk.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill,
    );

    final pageLinePaint = Paint()
      ..color = burgundy.withValues(alpha: 0.25)
      ..strokeWidth = strokeWidth * 0.5
      ..strokeCap = StrokeCap.round;

    final pageLineY1 = bellyTop + bellyHeight * 0.38;
    final pageLineY2 = bellyTop + bellyHeight * 0.65;
    canvas.drawLine(
      Offset(bellyLeft + w * 0.08, pageLineY1),
      Offset(bellyLeft + bellyWidth - w * 0.08, pageLineY1),
      pageLinePaint,
    );
    canvas.drawLine(
      Offset(bellyLeft + w * 0.12, pageLineY2),
      Offset(bellyLeft + bellyWidth - w * 0.12, pageLineY2),
      pageLinePaint,
    );

    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = burgundy
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    final spinePath = Path()
      ..moveTo(bodyLeft + w * 0.09, bodyTop + h * 0.05)
      ..quadraticBezierTo(
        bodyLeft + w * 0.06,
        bodyTop + (bodyHeight / 2),
        bodyLeft + w * 0.09,
        bodyTop + bodyHeight - h * 0.05,
      );
    canvas.drawPath(
      spinePath,
      Paint()
        ..color = burgundy.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 0.7
        ..strokeCap = StrokeCap.round,
    );

    // ── D. PIPI MERONA ──
    final blushRadiusX = w * 0.065;
    final blushRadiusY = h * 0.035;
    final blushY = h * 0.44;
    final blushPaint = Paint()
      ..color = const Color(0xFFF6B5A2).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromLTWH(
        w * 0.24 - blushRadiusX,
        blushY - blushRadiusY,
        blushRadiusX * 2,
        blushRadiusY * 2,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(
        w * 0.76 - blushRadiusX,
        blushY - blushRadiusY,
        blushRadiusX * 2,
        blushRadiusY * 2,
      ),
      blushPaint,
    );

    // ── E. MATA KARTUN ──
    final eyeCenterY = h * 0.38;
    final eyeRadius = w * 0.11;

    void drawPetalEye(double centerX) {
      final lashBaseY = eyeCenterY - eyeRadius * 0.95;
      final lashLength = eyeRadius * 0.55;
      final lashPaint = Paint()
        ..color = burgundy
        ..strokeWidth = strokeWidth * 0.7
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(centerX - eyeRadius * 0.55, lashBaseY),
        Offset(centerX - eyeRadius * 0.85, lashBaseY - lashLength * 0.7),
        lashPaint,
      );
      canvas.drawLine(
        Offset(centerX, lashBaseY - eyeRadius * 0.1),
        Offset(centerX, lashBaseY - lashLength),
        lashPaint,
      );
      canvas.drawLine(
        Offset(centerX + eyeRadius * 0.55, lashBaseY),
        Offset(centerX + eyeRadius * 0.85, lashBaseY - lashLength * 0.7),
        lashPaint,
      );

      final pupilRadiusY = eyeRadius * blinkScaleY;
      canvas.drawOval(
        Rect.fromLTWH(
          centerX - eyeRadius,
          eyeCenterY - pupilRadiusY,
          eyeRadius * 2,
          pupilRadiusY * 2,
        ),
        Paint()
          ..color = burgundy
          ..style = PaintingStyle.fill,
      );

      if (blinkScaleY > 0.4) {
        final whitePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(centerX - eyeRadius * 0.32, eyeCenterY - pupilRadiusY * 0.3),
          eyeRadius * 0.38 * blinkScaleY,
          whitePaint,
        );
        canvas.drawCircle(
          Offset(centerX + eyeRadius * 0.36, eyeCenterY + pupilRadiusY * 0.34),
          eyeRadius * 0.16 * blinkScaleY,
          whitePaint,
        );
      }
    }

    drawPetalEye(w * 0.38);
    drawPetalEye(w * 0.62);

    // ── F. SENYUMAN ──
    final mouthY = h * 0.47;
    final mouthWidth = w * 0.12;
    final mouthPath = Path()
      ..moveTo((w / 2) - mouthWidth, mouthY)
      ..quadraticBezierTo(
        w / 2,
        mouthY + h * 0.045,
        (w / 2) + mouthWidth,
        mouthY,
      );
    canvas.drawPath(
      mouthPath,
      Paint()
        ..color = burgundy
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 0.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BukiPainter oldDelegate) {
    return oldDelegate.blinkScaleY != blinkScaleY;
  }
}
