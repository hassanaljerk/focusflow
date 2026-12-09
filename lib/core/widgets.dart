import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'palette.dart';

/// مدة الحركة، وتساوي صفر إذا فعّل المستخدم «تقليل الحركة» في النظام
Duration motion(BuildContext c, int ms) =>
    MediaQuery.of(c).disableAnimations ? Duration.zero : Duration(milliseconds: ms);

bool isRtl(BuildContext c) => Directionality.of(c) == TextDirection.rtl;

/// ضغط خفيف (تصغير) عند اللمس بدل تموّج Material
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
    this.semanticLabel,
    this.minTarget = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  /// يفرض مساحة لمس 44×44 على الأقل حول عناصر صغيرة (نقاط الاختيار مثلاً).
  final bool minTarget;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;
    if (widget.minTarget) {
      content = ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Center(widthFactor: 1, heightFactor: 1, child: content),
      );
    }
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: motion(context, 110),
          curve: Curves.easeOut,
          child: content,
        ),
      ),
    );
  }
}

/// صورة ثلاثية الأبعاد. في الوضع الليلي تُستبدل بنسخة _dark إن وُجدت.
class Asset3D extends StatelessWidget {
  const Asset3D(this.name, this.size, {super.key});

  final String name;
  final double size;

  static const Set<String> _hasDark = {
    'spiral_calendar',
    'calendar',
    'bar_chart',
    'alarm_clock',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final file = (isDark && _hasDark.contains(name)) ? '${name}_dark' : name;
    return Image.asset(
      'assets/images/$file.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => SizedBox(width: size, height: size),
    );
  }
}

/// بطاقة ناعمة: زوايا ٢٢ وظل ملوّن خفيف (على طريقة المشروع الأول)،
/// مع حدّ شعري رفيع يبقي الحافة واضحة على الخلفيات المتدرّجة.
class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.color,
    this.border = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: p.line, width: 1) : null,
        boxShadow: cardShadow(context, p),
      ),
      child: child,
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, this.color, {super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: tint(color, .14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: uiText(color, 12, weight: FontWeight.w600, height: 1.3)),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.danger,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: p.bg, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: kUi,
          color: p.onDanger,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

class IconBtn extends StatelessWidget {
  const IconBtn({
    super.key,
    required this.child,
    required this.onTap,
    required this.label,
    this.filled = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: motion(context, 220),
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? null : p.surface,
          gradient: filled ? brandGradient(p) : null,
          border: filled ? null : Border.all(color: p.line),
          boxShadow: filled ? brandShadow(p, alpha: .28, blur: 12, dy: 4) : null,
        ),
        child: child,
      ),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: displayText(p.ink, 30, weight: 700))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = true,
    this.height = 56,
    this.compact = false,
    this.dim,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;
  final double height;
  final bool compact;
  final bool? dim;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fg = filled ? p.onBrand : p.ink;
    final dimmed = dim ?? (onTap == null);
    return Pressable(
      onTap: onTap,
      scale: .98,
      child: AnimatedOpacity(
        duration: motion(context, 200),
        opacity: dimmed ? .45 : 1,
        child: AnimatedContainer(
          duration: motion(context, 220),
          height: height,
          padding: compact ? const EdgeInsets.symmetric(horizontal: 18) : null,
          alignment: compact ? null : Alignment.center,
          decoration: BoxDecoration(
            color: filled ? null : Colors.transparent,
            gradient: filled ? brandGradient(p) : null,
            borderRadius: BorderRadius.circular(height / 2),
            border: filled ? null : Border.all(color: p.line),
            boxShadow: filled ? brandShadow(p) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: compact ? 18 : 22, color: fg),
              SizedBox(width: compact ? 6 : 8),
              // النص يتقلّص بدل أن يفيض: «إيقاف مؤقت» و«ابدأ المراجعة»
              // أطول من نظيراتها الإنجليزية، خصوصاً عند تكبير الخط.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: uiText(fg, compact ? 14 : 17,
                        weight: FontWeight.w600, height: 1.2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// تبويبات مقسّمة بمؤشر ينزلق (يعمل في الاتجاهين RTL/LTR)
class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.badges = const {},
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final Map<int, String> badges;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final n = labels.length;
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: p.line),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: motion(context, 260),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional(n == 1 ? 0 : -1 + 2 * index / (n - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / n,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.brand,
                    borderRadius: BorderRadius.circular(19),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Row(
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: Pressable(
                      scale: .96,
                      onTap: () => onChanged(i),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AnimatedDefaultTextStyle(
                                  duration: motion(context, 200),
                                  style: uiText(
                                    i == index ? p.onBrand : p.ink,
                                    14,
                                    weight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                  child: Text(labels[i], maxLines: 1),
                                ),
                              ),
                              if (badges.containsKey(i))
                                PositionedDirectional(
                                  top: -10,
                                  end: -16,
                                  child: CountBadge(badges[i]!),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// دائرة اختيار تتحرك عند التحديد (استجابة مباشرة لفعل المستخدم)
class CheckDot extends StatelessWidget {
  const CheckDot({super.key, required this.on, this.size = 28});

  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: motion(context, 220),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? p.brand : Colors.transparent,
        border: Border.all(color: on ? p.brand : tint(p.muted, .6), width: 1.6),
      ),
      child: AnimatedScale(
        scale: on ? 1 : 0,
        duration: motion(context, 260),
        curve: Curves.easeOutBack,
        child: Icon(Icons.check, size: size * .58, color: p.onBrand),
      ),
    );
  }
}

/// حلقة تقدّم بحافة مستديرة
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    this.stroke = 10,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(value: value, color: p.brand, track: p.line, stroke: stroke),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.value != value || o.color != color || o.track != track || o.stroke != stroke;
}
