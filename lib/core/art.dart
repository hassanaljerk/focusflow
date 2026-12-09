import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'palette.dart';

/// رسوم مرسومة بالكود (بلا أي ملف صورة)، مأخوذة من المشروع الأول.
/// تقرأ ألوان Palette فتتبدّل مع الوضع الليلي تلقائياً.

/// تقويم بسحابة ليلكية، ويمكن إضافة ساعة صغيرة في الزاوية.
class CalendarClockArt extends StatelessWidget {
  const CalendarClockArt({super.key, this.size = 56, this.withClock = true});

  final double size;
  final bool withClock;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CalendarClockPainter(
          surface: p.surface,
          line: p.line,
          soft: p.brandSoft,
          ink: p.ink,
          brand: p.brand,
          brandAlt: p.brandAlt,
          shadow: p.brand.withAlpha(70),
          withClock: withClock,
        ),
      ),
    );
  }
}

class _CalendarClockPainter extends CustomPainter {
  _CalendarClockPainter({
    required this.surface,
    required this.line,
    required this.soft,
    required this.ink,
    required this.brand,
    required this.brandAlt,
    required this.shadow,
    required this.withClock,
  });

  final Color surface;
  final Color line;
  final Color soft;
  final Color ink;
  final Color brand;
  final Color brandAlt;
  final Color shadow;
  final bool withClock;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final hair = math.max(1.0, w * .012);

    // سحابة خلفية
    final cloud = Paint()..color = brandAlt.withAlpha(34);
    canvas.drawCircle(Offset(w * .32, h * .46), w * .28, cloud);
    canvas.drawCircle(Offset(w * .62, h * .38), w * .24, cloud);
    canvas.drawCircle(Offset(w * .52, h * .66), w * .27, cloud);

    // جسم التقويم
    final cal = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * .08, h * .12, w * .64, h * .64),
      Radius.circular(w * .10),
    );
    final calPath = Path()..addRRect(cal);
    canvas.drawShadow(calPath, shadow, w * .06, false);
    canvas.drawRRect(cal, Paint()..color = surface);
    canvas.drawRRect(
      cal,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = hair,
    );

    // شريط الرأس المتدرّج
    final head = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * .08, h * .12, w * .64, h * .17),
      topLeft: Radius.circular(w * .10),
      topRight: Radius.circular(w * .10),
    );
    canvas.drawRRect(
      head,
      Paint()
        ..shader = LinearGradient(colors: [brandAlt, brand])
            .createShader(head.outerRect),
    );

    // حلقات التعليق
    final ring = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .035
      ..strokeCap = StrokeCap.round;
    for (final x in const [.26, .54]) {
      canvas.drawLine(Offset(w * x, h * .05), Offset(w * x, h * .18), ring);
    }

    // خلايا الأيام، بعضها عليه علامة إنجاز
    final cell = Paint()..color = soft;
    final tick = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .03
      ..strokeCap = StrokeCap.round;
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            w * (.14 + c * .19),
            h * (.35 + r * .13),
            w * .145,
            h * .085,
          ),
          Radius.circular(w * .03),
        );
        canvas.drawRRect(rect, cell);
        if ((r == 0 && c == 1) || (r == 1 && c == 0)) {
          final o = rect.outerRect.center;
          final path = Path()
            ..moveTo(o.dx - w * .035, o.dy)
            ..lineTo(o.dx - w * .005, o.dy + h * .025)
            ..lineTo(o.dx + w * .04, o.dy - h * .025);
          canvas.drawPath(path, tick);
        }
      }
    }

    if (!withClock) return;

    // ساعة صغيرة بحلقة متدرّجة
    final cc = Offset(w * .72, h * .72);
    final cr = w * .24;
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: cc, radius: cr)),
      shadow,
      w * .05,
      false,
    );
    canvas.drawCircle(cc, cr, Paint()..color = surface);
    canvas.drawCircle(
      cc,
      cr,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = hair,
    );
    canvas.drawCircle(
      cc,
      cr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .045
        ..shader = LinearGradient(colors: [brandAlt, brand])
            .createShader(Rect.fromCircle(center: cc, radius: cr)),
    );
    final hand = Paint()
      ..color = ink
      ..strokeWidth = w * .026
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(cc, cc + Offset(0, -cr * .55), hand);
    canvas.drawLine(cc, cc + Offset(cr * .38, cr * .1), hand);
    canvas.drawCircle(cc, w * .02, Paint()..color = brand);
  }

  @override
  bool shouldRepaint(_CalendarClockPainter o) =>
      o.surface != surface ||
      o.line != line ||
      o.soft != soft ||
      o.ink != ink ||
      o.brand != brand ||
      o.brandAlt != brandAlt ||
      o.shadow != shadow ||
      o.withClock != withClock;
}

/// ساعة صغيرة مرسومة بالكود (بديل صورة المنبّه).
class ClockArt extends StatelessWidget {
  const ClockArt({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClockPainter(
          surface: p.surface,
          line: p.line,
          ink: p.ink,
          brand: p.brand,
          brandAlt: p.brandAlt,
        ),
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  _ClockPainter({
    required this.surface,
    required this.line,
    required this.ink,
    required this.brand,
    required this.brandAlt,
  });

  final Color surface;
  final Color line;
  final Color ink;
  final Color brand;
  final Color brandAlt;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = size.center(Offset.zero);
    final r = w * .46;

    canvas.drawCircle(c, r, Paint()..color = surface);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * .02),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .13
        ..shader = LinearGradient(colors: [brandAlt, brand])
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );

    final hand = Paint()
      ..color = ink
      ..strokeWidth = w * .075
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c, c + Offset(0, -r * .45), hand);
    canvas.drawLine(c, c + Offset(r * .34, r * .12), hand);
    canvas.drawCircle(c, w * .06, Paint()..color = brand);
  }

  @override
  bool shouldRepaint(_ClockPainter o) =>
      o.surface != surface ||
      o.line != line ||
      o.ink != ink ||
      o.brand != brand ||
      o.brandAlt != brandAlt;
}
