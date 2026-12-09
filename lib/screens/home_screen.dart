import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/palette.dart';
import '../core/strings.dart';
import '../core/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 14, 24, 24),
      child: Column(
        children: const [
          _HomeHeader(),
          SizedBox(height: 26),
          FocusDial(),
          SizedBox(height: 28),
          _TaskPill(),
          SizedBox(height: 16),
          _Controls(),
        ],
      ),
    );
  }
}

// ───────────────────────── الرأس: الوضع الليلي واللغة ─────────────────────────
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final p = context.pal;
    return Row(
      children: [
        IconBtn(
          label: s.toggleTheme,
          onTap: app.toggleTheme,
          child: AnimatedSwitcher(
            duration: motion(context, 380),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, anim) => RotationTransition(
              turns: Tween<double>(begin: .6, end: 1).animate(anim),
              child: ScaleTransition(scale: anim, child: child),
            ),
            child: Icon(
              app.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey<bool>(app.dark),
              size: 24,
              color: app.dark ? p.warn : p.brand,
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(s.appName, style: displayText(p.ink, 26)),
              const SizedBox(height: 2),
              Text(s.tagline, style: uiText(p.muted, 13)),
            ],
          ),
        ),
        IconBtn(
          label: s.toggleLang,
          onTap: app.toggleLocale,
          child: Icon(Icons.translate, size: 22, color: p.ink),
        ),
      ],
    );
  }
}

// ───────────────────────── القرص: عنصر التصميم المميّز ─────────────────────────
/// ستون علامة حول القرص. تنطفئ علامة كل ٢٥ ثانية (لجلسة ٢٥ دقيقة)،
/// وأثناء التشغيل يتنفّس وهج خفيف خلف الأرقام.
class FocusDial extends StatefulWidget {
  const FocusDial({super.key});

  @override
  State<FocusDial> createState() => _FocusDialState();
}

class _FocusDialState extends State<FocusDial> with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _breathing = false;

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  void _sync(bool running) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final want = running && !reduce;
    if (want == _breathing) return;
    _breathing = want;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_breathing) {
        _breath.repeat(reverse: true);
      } else {
        _breath.animateTo(0, duration: const Duration(milliseconds: 400));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final timer = app.timer;
    return LayoutBuilder(
      builder: (context, constraints) {
        final dial = constraints.maxWidth < 296 ? constraints.maxWidth : 296.0;
        return ListenableBuilder(
          listenable: timer,
          builder: (context, _) {
            _sync(timer.running);
            final p = context.pal;
            final s = S.of(context);
            return Semantics(
              label: '${timer.isReview ? s.reviewTime : s.focusTime} ${timer.clock}',
              child: SizedBox(
                width: dial,
                height: dial,
                child: AnimatedBuilder(
                  animation: _breath,
                  builder: (context, _) => CustomPaint(
                    painter: DialPainter(
                      progress: timer.progress,
                      active: p.brand,
                      activeAlt: p.brandAlt,
                      track: tint(p.brand, .14),
                      face: p.surface,
                      rim: p.line,
                      glow: Curves.easeInOut.transform(_breath.value),
                      stroke: dial * .05,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: dial * .70,
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  timer.clock,
                                  maxLines: 1,
                                  // أرقام لاتينية بأرقام جدولية (tnum) كي لا تهتز
                                  // أثناء العدّ، بخط Plex الرقيق.
                                  style: TextStyle(
                                    fontFamily: kUi,
                                    color: p.ink,
                                    fontSize: 66,
                                    fontWeight: FontWeight.w300,
                                    height: 1.0,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            timer.running
                                ? s.focusing
                                : (timer.isReview ? s.reviewTime : s.focusTime),
                            style: uiText(p.muted, 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// قوس تقدّم متصل بحواف مستديرة وتدرّج وتوهّج ناعم (بدل العلامات المتقطّعة).
class DialPainter extends CustomPainter {
  DialPainter({
    required this.progress,
    required this.active,
    required this.activeAlt,
    required this.track,
    required this.face,
    required this.rim,
    required this.glow,
    required this.stroke,
  });

  final double progress; // نسبة الوقت المنقضي 0..1
  final Color active;
  final Color activeAlt;
  final Color track;
  final Color face;
  final Color rim;
  final double glow;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final ringR = size.width / 2 - stroke / 2 - 1;
    final faceR = ringR - stroke - 4;

    // وجه القرص
    canvas.drawCircle(c, faceR, Paint()..color = face);
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..color = rim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // وهج داخلي خفيف يتنفّس أثناء التشغيل
    if (glow > 0) {
      canvas.drawCircle(
        c,
        faceR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              active.withAlpha((52 * glow).round()),
              active.withAlpha(0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: faceR)),
      );
    }

    // المسار الكامل
    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    final value = progress.clamp(0.0, 1.0);
    if (value <= 0) return;

    final rect = Rect.fromCircle(center: c, radius: ringR);
    final sweep = 2 * math.pi * value;

    // توهّج ناعم أسفل القوس
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.5
        ..strokeCap = StrokeCap.round
        ..color = active.withAlpha((30 + 34 * glow).round())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    // القوس المتدرّج نفسه
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [activeAlt, active],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(DialPainter o) =>
      o.progress != progress ||
      o.active != active ||
      o.activeAlt != activeAlt ||
      o.track != track ||
      o.face != face ||
      o.rim != rim ||
      o.glow != glow ||
      o.stroke != stroke;
}

// ───────────────────────── المهمة الحالية ─────────────────────────
class _TaskPill extends StatelessWidget {
  const _TaskPill();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final p = context.pal;
    return ListenableBuilder(
      listenable: app.timer,
      builder: (context, _) {
        final review = app.timer.isReview;
        final name = review
            ? '${s.reviewPrefix}: ${app.timer.reviewName(s.ar)}'
            : (app.current?.name(s.ar) ?? s.selectTask);
        return Pressable(
          onTap: () => _pickTask(context),
          semanticLabel: s.selectTask,
          child: Surface(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                CheckDot(on: !review && (app.current?.done ?? false), size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: uiText(p.ink, 17, weight: FontWeight.w600),
                  ),
                ),
                Icon(
                  isRtl(context) ? Icons.chevron_left : Icons.chevron_right,
                  size: 20,
                  color: p.muted,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pickTask(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _TaskSheet(),
    );
  }
}

class _TaskSheet extends StatelessWidget {
  const _TaskSheet();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final p = context.pal;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 12),
              child: Text(s.selectTask, style: displayText(p.ink, 22)),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in app.tasks)
                    Pressable(
                      onTap: () {
                        app.selectTask(t);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: identical(t, app.current) ? p.brandSoft : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: identical(t, app.current) ? p.brand : p.line,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.name(s.ar),
                                    style: uiText(p.ink, 16, weight: FontWeight.w600),
                                  ),
                                  Text(s.min(t.minutes), style: uiText(p.muted, 13)),
                                ],
                              ),
                            ),
                            if (identical(t, app.current))
                              Icon(Icons.check_circle, size: 22, color: p.brand),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── الأزرار ─────────────────────────
class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final timer = app.timer;
    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        final String label;
        final IconData icon;
        if (timer.isDone) {
          label = s.newSession;
          icon = Icons.replay;
        } else if (timer.running) {
          label = s.pause;
          icon = Icons.pause;
        } else if (timer.isIdle) {
          label = s.start;
          icon = Icons.play_arrow;
        } else {
          label = s.resume;
          icon = Icons.play_arrow;
        }
        // زر واحد يدمج التشغيل/الإيقاف، ويرافقه إعادة وتخطي في صف واحد.
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _RoundButton(
              icon: Icons.refresh,
              label: s.reset,
              onTap: timer.isIdle ? null : timer.reset,
            ),
            _RoundButton(
              icon: icon,
              label: label,
              size: 84,
              filled: true,
              onTap: timer.running ? timer.pause : timer.start,
            ),
            _RoundButton(
              icon: isRtl(context) ? Icons.skip_previous : Icons.skip_next,
              label: s.skip,
              onTap: app.skip,
            ),
          ],
        );
      },
    );
  }
}

/// زر دائري بأيقونة ونص صغير تحته. الممتلئ يستخدم تدرّج العلامة وظلّها.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 56,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final enabled = onTap != null;
    final fg = filled ? p.onBrand : p.ink;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      scale: .96,
      // النص داخل منطقة اللمس كي يعمل الضغط على التسمية أيضاً.
      child: AnimatedOpacity(
        duration: motion(context, 200),
        opacity: enabled ? 1 : .45,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? null : p.surface,
                gradient: filled ? brandGradient(p) : null,
                border: filled ? null : Border.all(color: p.line),
                boxShadow: filled ? brandShadow(p) : cardShadow(context, p),
              ),
              child: Icon(icon, size: size * .42, color: fg),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: size + 6,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: uiText(
                  filled ? p.brand : p.muted,
                  11.5,
                  weight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
