import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/indian_theme.dart';

class RangoliPainter extends CustomPainter {
  final Color color;
  final int petals;

  const RangoliPainter({this.color = const Color(0x33F3D99B), this.petals = 12});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2 * 0.94;
    if (maxR <= 0) return;

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color;
    final dot = Paint()..color = color;

    for (final r in [0.25, 0.48, 0.74, 0.96]) {
      canvas.drawCircle(center, maxR * r, ring);
    }

    void drawPetalRing(double innerR, double outerR, int count, double widthFactor) {
      for (int i = 0; i < count; i++) {
        final a = (2 * math.pi / count) * i;
        final aLeft = a - math.pi / count * widthFactor;
        final aRight = a + math.pi / count * widthFactor;
        final pInner = Offset(center.dx + math.cos(a) * maxR * innerR, center.dy + math.sin(a) * maxR * innerR);
        final pTip = Offset(center.dx + math.cos(a) * maxR * outerR, center.dy + math.sin(a) * maxR * outerR);
        final pLeft = Offset(center.dx + math.cos(aLeft) * maxR * (innerR + outerR) * 0.5, center.dy + math.sin(aLeft) * maxR * (innerR + outerR) * 0.5);
        final pRight = Offset(center.dx + math.cos(aRight) * maxR * (innerR + outerR) * 0.5, center.dy + math.sin(aRight) * maxR * (innerR + outerR) * 0.5);
        final path = Path()
          ..moveTo(pInner.dx, pInner.dy)
          ..quadraticBezierTo(pLeft.dx, pLeft.dy, pTip.dx, pTip.dy)
          ..quadraticBezierTo(pRight.dx, pRight.dy, pInner.dx, pInner.dy)
          ..close();
        canvas.drawPath(path, ring);
      }
    }

    drawPetalRing(0.06, 0.26, petals ~/ 2, 0.9);
    drawPetalRing(0.26, 0.5, petals, 0.9);
    drawPetalRing(0.5, 0.75, petals, 0.95);
    drawPetalRing(0.74, 0.96, petals * 2, 0.85);

    for (int i = 0; i < petals * 2; i++) {
      final a = (2 * math.pi / (petals * 2)) * i;
      canvas.drawCircle(Offset(center.dx + math.cos(a) * maxR * 0.97, center.dy + math.sin(a) * maxR * 0.97), 2.2, dot);
    }
    canvas.drawCircle(center, maxR * 0.05, dot);
  }

  @override
  bool shouldRepaint(covariant RangoliPainter oldDelegate) => oldDelegate.color != color || oldDelegate.petals != petals;
}

class ToranPainter extends CustomPainter {
  final Color leafColor;
  final Color flowerColor;

  const ToranPainter({this.leafColor = const Color(0xFF6D8F3B), this.flowerColor = const Color(0xFFF2A93B)});

  @override
  void paint(Canvas canvas, Size size) {
    const step = 18.0;
    final cord = Paint()
      ..color = flowerColor
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, 2), Offset(size.width, 2), cord);

    for (double x = 0; x < size.width; x += step) {
      final leaf = Path()
        ..moveTo(x + 2, 3)
        ..quadraticBezierTo(x + step / 2, size.height * 0.85, x + step / 2, size.height)
        ..quadraticBezierTo(x + step - 2, size.height * 0.85, x + step - 2, 3)
        ..close();
      canvas.drawPath(leaf, Paint()..color = leafColor.withValues(alpha: 0.75));
      canvas.drawCircle(Offset(x + step / 2, 4), 3.2, Paint()..color = flowerColor);
    }
  }

  @override
  bool shouldRepaint(covariant ToranPainter oldDelegate) => oldDelegate.leafColor != leafColor || oldDelegate.flowerColor != flowerColor;
}

class LotusMotifPainter extends CustomPainter {
  final Color color;
  const LotusMotifPainter({this.color = IndianColors.gold});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fill = Paint()..color = color.withValues(alpha: 0.9);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    Path petal(double cx, double topY, double halfW, double baseY, double lean) {
      return Path()
        ..moveTo(cx + lean * 0.2, baseY)
        ..quadraticBezierTo(cx - halfW + lean, (baseY + topY) * 0.55, cx + lean, topY)
        ..quadraticBezierTo(cx + halfW + lean, (baseY + topY) * 0.55, cx + lean * 0.2, baseY)
        ..close();
    }

    canvas.drawPath(petal(w * 0.18, h * 0.3, w * 0.15, h * 0.84, -w * 0.06), fill);
    canvas.drawPath(petal(w * 0.82, h * 0.3, w * 0.15, h * 0.84, w * 0.06), fill);
    canvas.drawPath(petal(w * 0.33, h * 0.16, w * 0.17, h * 0.86, -w * 0.03), fill);
    canvas.drawPath(petal(w * 0.67, h * 0.16, w * 0.17, h * 0.86, w * 0.03), fill);
    canvas.drawPath(petal(w * 0.5, h * 0.06, w * 0.2, h * 0.86, 0), fill);
    canvas.drawLine(Offset(w * 0.08, h * 0.88), Offset(w * 0.92, h * 0.88), stroke);
  }

  @override
  bool shouldRepaint(covariant LotusMotifPainter oldDelegate) => oldDelegate.color != color;
}

class OrnamentDivider extends StatelessWidget {
  final double width;
  final Color color;
  const OrnamentDivider({super.key, this.width = 160, this.color = IndianColors.gold});

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(
          height: 1.4,
          decoration: BoxDecoration(gradient: LinearGradient(colors: [color.withValues(alpha: 0.1), color])),
        );
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Expanded(child: line()),
          const SizedBox(width: 8),
          SizedBox(width: 34, height: 16, child: CustomPaint(painter: LotusMotifPainter(color: color))),
          const SizedBox(width: 8),
          Expanded(child: RotatedBox(quarterTurns: 2, child: line())),
        ],
      ),
    );
  }
}

class ArchFrame extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderWidth;

  const ArchFrame({super.key, required this.child, this.width, this.height, this.borderWidth = 3});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: const _ArchBorderPainter(borderWidth: 3),
        child: ClipPath(
          clipper: const _ArchClipper(inset: 3),
          child: Padding(
            padding: EdgeInsets.all(borderWidth),
            child: ClipPath(clipper: _ArchClipper(inset: 3 + borderWidth), child: child),
          ),
        ),
      ),
    );
  }
}

class _ArchClipper extends CustomClipper<Path> {
  final double inset;
  const _ArchClipper({this.inset = 0});

  @override
  Path getClip(Size size) => archPath(size, inset);

  @override
  bool shouldReclip(covariant _ArchClipper oldClipper) => oldClipper.inset != inset;
}

Path archPath(Size size, double inset) {
  final l = inset, t = inset, r = size.width - inset, b = size.height - inset;
  final w = r - l, h = b - t;
  final radius = math.min(14.0, w * 0.2);
  final path = Path();
  path.moveTo(l, t + h * 0.34);
  path.cubicTo(l, t + h * 0.14, l + w * 0.3, t + h * 0.08, l + w * 0.5, t);
  path.cubicTo(l + w * 0.7, t + h * 0.08, r, t + h * 0.14, r, t + h * 0.34);
  path.lineTo(r, b - radius);
  path.quadraticBezierTo(r, b, r - radius, b);
  path.lineTo(l + radius, b);
  path.quadraticBezierTo(l, b, l, b - radius);
  path.close();
  return path;
}

class _ArchBorderPainter extends CustomPainter {
  final double borderWidth;
  const _ArchBorderPainter({this.borderWidth = 3});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(archPath(size, 1.5), Paint()..shader = const LinearGradient(colors: IndianColors.tanjoreGold).createShader(Offset.zero & size));
    final borderPath = archPath(size, 1.5);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..shader = const LinearGradient(colors: IndianColors.tanjoreGold).createShader(Offset.zero & size);
    canvas.drawPath(borderPath, stroke);
  }

  @override
  bool shouldRepaint(covariant _ArchBorderPainter oldDelegate) => oldDelegate.borderWidth != borderWidth;
}

class EntranceFade extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;

  const EntranceFade({super.key, required this.child, this.index = 0, this.duration = const Duration(milliseconds: 460)});

  @override
  Widget build(BuildContext context) {
    final begin = ((index % 5) * 0.08).clamp(0.0, 0.4);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Interval(begin, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, (1.0 - value) * 14), child: child),
        );
      },
      child: child,
    );
  }
}

class CulturalPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  CulturalPageRoute({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
        );
}
