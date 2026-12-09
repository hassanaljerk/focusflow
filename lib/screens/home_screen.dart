import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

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
            child: Asset3D(
              app.dark ? 'sun' : 'crescent_moon',
              26,
              key: ValueKey<bool>(app.dark),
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
          child: PhosphorIcon(PhosphorIconsDuotone.translate, size: 22, color: p.ink),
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
              label: '${timer.isReview ? s.reviewTime : s.focusTime} ${s.d(timer.clock)}',
              child: SizedBox(
                width: dial,
                height: dial,
                child: AnimatedBuilder(
                  animation: _breath,
                  builder: (context, _) => CustomPaint(
                    painter: DialPainter(
                      progress: timer.progress,
                      active: p.brand,
                      track: tint(p.muted, .32),
                      face: p.surface,
                      rim: p.line,
                      glow: Curves.easeInOut.transform(_breath.value),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: dial * .74,
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  s.d(timer.clock),
                                  maxLines: 1,
                                  style: displayText(p.ink, 66, weight: 600, height: 1.0),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            timer.isReview ? s.reviewTime : s.focusTime,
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

class DialPainter extends CustomPainter {
  DialPainter({
    required this.progress,
    required this.active,
    required this.track,
    required this.face,
    required this.rim,
    required this.glow,
  });

  final double progress; // نسبة الوقت المنقضي 0..1
  final Color active;
  final Color track;
  final Color face;
  final Color rim;
  final double glow;

  static const int _ticks = 60;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final faceR = r - 30;

    canvas.drawCircle(c, faceR, Paint()..color = face);
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..color = rim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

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

    final elapsed = progress.clamp(0.0, 1.0) * _ticks;
    for (var i = 0; i < _ticks; i++) {
      final major = i % 5 == 0;
      final len = major ? 16.0 : 9.0;
      final a = -math.pi / 2 + i * 2 * math.pi / _ticks;
      final dir = Offset(math.cos(a), math.sin(a));

      double k; // 0 = منطفئة، 1 = مضيئة
      if (i + 1 <= elapsed) {
        k = 0;
      } else if (i >= elapsed) {
        k = 1;
      } else {
        k = i + 1 - elapsed;
      }

      final paint = Paint()
        ..color = Color.lerp(track, active, k)!
        ..strokeWidth = major ? 3.2 : 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(c + dir * (r - 4 - len), c + dir * (r - 4), paint);
    }
  }

  @override
  bool shouldRepaint(DialPainter o) =>
      o.progress != progress ||
      o.active != active ||
      o.track != track ||
      o.face != face ||
      o.rim != rim ||
      o.glow != glow;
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
                PhosphorIcon(
                  isRtl(context) ? PhosphorIconsRegular.caretLeft : PhosphorIconsRegular.caretRight,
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
                              PhosphorIcon(PhosphorIconsFill.checkCircle, size: 22, color: p.brand),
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
        if (timer.isDone) {
          label = s.newSession;
        } else if (timer.running) {
          label = s.focusing;
        } else if (timer.isIdle) {
          label = s.start;
        } else {
          label = s.resume;
        }
        return Column(
          children: [
            PillButton(
              label: label,
              icon: timer.running ? PhosphorIconsFill.timer : PhosphorIconsFill.play,
              onTap: timer.running ? null : timer.start,
              dim: false,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: s.pause,
                    icon: PhosphorIconsRegular.pause,
                    filled: false,
                    height: 52,
                    onTap: timer.running ? timer.pause : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PillButton(
                    label: s.reset,
                    icon: PhosphorIconsRegular.arrowCounterClockwise,
                    filled: false,
                    height: 52,
                    onTap: timer.isIdle ? null : timer.reset,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
