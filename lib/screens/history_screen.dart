import 'package:flutter/material.dart';

import '../core/art.dart';
import '../core/palette.dart';
import '../core/strings.dart';
import '../core/widgets.dart';

class _Range {
  const _Range({
    required this.bars,
    required this.peak,
    required this.sessions,
    required this.hours,
    required this.streak,
    required this.record,
    required this.progress,
  });

  final List<double> bars;
  final int peak; // فهرس أعلى عمود
  final int sessions;
  final int hours;
  final int streak;
  final int record; // الرقم القياسي: أطول سلسلة أيام
  final int progress; // نسبة تقدّم المراجعة
}

// بيانات تجريبية. استبدلها بقراءة حقيقية من قاعدة بياناتك.
const _week = _Range(
  bars: [.95, .75, .28, .42, .50, .65, .48],
  peak: 0,
  sessions: 18,
  hours: 9,
  streak: 5,
  record: 7,
  progress: 85,
);
const _month = _Range(
  bars: [.55, .70, .62, .88],
  peak: 3,
  sessions: 71,
  hours: 36,
  streak: 5,
  record: 16,
  progress: 78,
);
const _year = _Range(
  bars: [.30, .42, .38, .55, .60, .52, .48, .66, .72, .80, .68, .90],
  peak: 11,
  sessions: 640,
  hours: 312,
  streak: 21,
  record: 34,
  progress: 81,
);

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _range = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.pal;
    final data = [_week, _month, _year][_range];
    final labels = [
      s.weekLabels,
      [for (var i = 1; i <= 4; i++) s.weekN(i)],
      s.monthLabels,
    ][_range];

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
      children: [
        ScreenTitle(s.historyTitle, trailing: const CalendarClockArt(size: 44, withClock: false)),
        Segmented(
          labels: [s.week, s.month, s.year],
          index: _range,
          onChanged: (i) => setState(() => _range = i),
        ),
        const SizedBox(height: 14),
        // الرقم القياسي: أطول سلسلة أيام حقّقها المستخدم في الفترة المختارة.
        _RecordCard(days: data.record),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _Stat(
                icon: Icons.check_circle,
                color: p.ok,
                value: s.d(data.sessions),
                label: s.statSessions,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(
                icon: Icons.schedule,
                color: p.brandAlt,
                value: s.hoursShort(data.hours),
                label: s.statFocus,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(
                icon: Icons.emoji_events,
                color: p.warn,
                value: s.d(data.streak),
                label: s.statStreak,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Surface(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.trendTitle, style: displayText(p.ink, 19)),
              const SizedBox(height: 16),
              _BarChart(
                key: ValueKey<int>(_range),
                values: data.bars,
                labels: labels,
                peak: data.peak,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Surface(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.progressTitle, style: displayText(p.ink, 19)),
              const SizedBox(height: 14),
              Row(
                children: [
                  TweenAnimationBuilder<double>(
                    key: ValueKey<int>(data.progress),
                    tween: Tween(begin: 0, end: data.progress / 100),
                    duration: motion(context, 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => ProgressRing(
                      value: v,
                      size: 124,
                      stroke: 11,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          s.pct((v * 100).round()),
                          style: displayText(p.ink, 28, height: 1.1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 22),
                  const Expanded(child: _ReviewChecklist()),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// بطاقة الرقم القياسي: أبرز ما في السجل، بتدرّج العلامة.
class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.pal;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: brandGradient(p),
        boxShadow: brandShadow(p, alpha: .28, blur: 18, dy: 6),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.onBrand.withAlpha(36),
            ),
            child: Icon(Icons.emoji_events, size: 24, color: p.onBrand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.recordTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: uiText(p.onBrand, 12.5, weight: FontWeight.w700, height: 1.3),
                ),
                const SizedBox(height: 2),
                Text(
                  s.dayPhrase(days),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayText(p.onBrand, 24, weight: 700, height: 1.15),
                ),
                Text(
                  s.recordSub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: uiText(p.onBrand.withAlpha(216), 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Surface(
      radius: 18,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        children: [
          // قرص ملوّن بأيقونة مرسومة (بديل صورة PNG)
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tint(color, .14),
            ),
            child: Icon(icon, size: 21, color: color),
          ),
          const SizedBox(height: 6),
          Text(value, style: displayText(p.ink, 24, height: 1.1)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: uiText(p.muted, 12),
          ),
        ],
      ),
    );
  }
}

/// أعمدة تنمو من الأسفل عند فتح الشاشة أو تبديل الفترة (تعرض ما تغيّر).
/// أعلى عمود بلون العلامة، والباقي هادئ.
class _BarChart extends StatelessWidget {
  const _BarChart({super.key, required this.values, required this.labels, required this.peak});

  final List<double> values;
  final List<String> labels;
  final int peak;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final n = values.length;
    final barW = n > 8 ? 14.0 : 22.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion(context, 700),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: (values[i] * t).clamp(0.0, 1.0),
                          child: Container(
                            width: barW,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: i == peak
                                    ? [p.brandAlt, p.brand]
                                    : [tint(p.brandAlt, .55), tint(p.brand, .3)],
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        style: uiText(p.muted, n > 8 ? 11 : 12, height: 1.2),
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

class _ReviewChecklist extends StatelessWidget {
  const _ReviewChecklist();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.pal;
    return Column(
      children: [
        for (var i = 1; i <= 5; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.reviewNo(i),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: uiText(i <= 2 ? p.ink : p.muted, 14, weight: FontWeight.w500),
                  ),
                ),
                Icon(
                  i <= 2 ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 21,
                  color: i <= 2 ? p.ok : tint(p.muted, .7),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
