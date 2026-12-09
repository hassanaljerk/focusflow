import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/art.dart';
import '../core/palette.dart';
import '../core/strings.dart';
import '../core/widgets.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);

    final dueCount = app.reviews.where((r) => r.due).length;
    final list = app.reviews.where((r) {
      if (_tab == 0) return r.due;
      if (_tab == 1) return !r.due;
      return true;
    }).toList()
      // ترتيب حسب الفترة: ١ ← ٣ ← ٧ ← ١٤ ← ٣٠ يوماً
      ..sort((a, b) => a.days.compareTo(b.days));

    return Column(
      children: [
        ScreenTitle(
          s.reviewTitle,
          trailing: const CalendarClockArt(size: 46),
        ),
        // فترات المراجعة مثبّتة أعلى الشاشة، تبقى ظاهرة أثناء التمرير.
        const Padding(
          padding: EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
          child: _IntervalBar(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
            children: [
              const _Banner(),
              const SizedBox(height: 16),
              Segmented(
                labels: [s.dueToday, s.upcoming, s.rAll],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
                badges: {0: s.d(dueCount)},
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: motion(context, 240),
                child: Column(
                  key: ValueKey<int>(_tab),
                  children: [
                    for (final r in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ReviewCard(item: r),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              const _SmartTimerCard(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.pal;
    return Surface(
      color: p.brandSoft,
      border: false,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // أيقونة «الذاكرة» داخل قرص فاتح (رسم بالكود، بلا صورة)
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.surface,
              border: Border.all(color: tint(p.brand, .18)),
            ),
            child: Icon(Icons.psychology, size: 30, color: p.brand),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.srTitle, style: displayText(p.ink, 19)),
                const SizedBox(height: 3),
                Text(s.srBody, style: uiText(p.muted, 13.5, height: 1.55)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item});

  final ReviewItem item;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.read(context);
    final s = S.of(context);
    final p = context.pal;

    final Color tagColor = !item.due ? p.brand : (item.urgent ? p.danger : p.warn);
    final sep = s.t('، ', ', ');
    final String sub = item.due
        ? '${s.reviewNo(item.n)}$sep${s.agoDays(item.days)}'
        : '${s.reviewNo(item.n)}$sep${s.inDays(item.days)}';

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tag(item.due ? s.dueToday : s.upcoming, tagColor),
        const SizedBox(height: 10),
        Text(
          item.name(s.ar),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: displayText(p.ink, 19),
        ),
        const SizedBox(height: 3),
        Text(
          sub,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: uiText(p.muted, 13.5),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.schedule, size: 17, color: p.muted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                s.estimate(item.minutes, item.pct),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: uiText(p.muted, 13.5),
              ),
            ),
          ],
        ),
      ],
    );

    final button = item.due
        ? PillButton(
            label: s.startReview,
            icon: Icons.play_arrow,
            height: 44,
            compact: true,
            onTap: () => app.startReview(item),
          )
        : PillButton(
            label: s.viewLabel,
            icon: isRtl(context) ? Icons.chevron_left : Icons.chevron_right,
            height: 44,
            compact: true,
            filled: false,
            onTap: () => _showUpcoming(context, item),
          );

    return Surface(
      radius: 20,
      child: LayoutBuilder(
        builder: (context, c) {
          // على الشاشات الضيقة (٣٢٠ بكسل) أو مع خط مكبَّر، الزر يُكدَّس تحت
          // النص بدل أن يزاحمه.
          if (c.maxWidth < 300) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                const SizedBox(height: 10),
                Align(alignment: AlignmentDirectional.centerEnd, child: button),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 3, child: details),
              const SizedBox(width: 10),
              Flexible(
                flex: 2,
                child: Align(alignment: AlignmentDirectional.centerEnd, child: button),
              ),
            ],
          );
        },
      ),
    );
  }

  /// «عرض» لمراجعة قادمة: تفاصيل موجزة بدل زر لا يفعل شيئاً.
  void _showUpcoming(BuildContext context, ReviewItem item) {
    final s = S.of(context);
    final p = context.pal;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name(s.ar), style: displayText(p.ink, 22)),
              const SizedBox(height: 8),
              Text(
                '${s.reviewNo(item.n)}${s.t('، ', ', ')}${s.inDays(item.days)}',
                style: uiText(p.muted, 14),
              ),
              const SizedBox(height: 6),
              Text(s.estimate(item.minutes, item.pct), style: uiText(p.muted, 14)),
              const SizedBox(height: 14),
              Text(s.notDueYet, style: uiText(p.ink, 14, weight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

/// شريط فترات المراجعة المثبّت أعلى الشاشة: ١ ← ٣ ← ٧ ← ١٤ ← ٣٠ يوماً.
/// خارج قائمة التمرير، فيبقى المرجع الزمني ظاهراً دائماً.
class _IntervalBar extends StatelessWidget {
  const _IntervalBar();

  static const List<int> _days = [1, 3, 7, 14, 30];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.pal;
    return Surface(
      radius: 18,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.autorenew, size: 17, color: p.brand),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.intervalsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: uiText(p.ink, 13, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _days.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _DayChip(s.dayPhrase(_days[i]), done: i == 0),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip(this.label, {required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      height: 26,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: done ? p.brand : p.brandSoft,
        borderRadius: BorderRadius.circular(9),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: uiText(
            done ? p.onBrand : p.ink,
            11.5,
            weight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _SmartTimerCard extends StatelessWidget {
  const _SmartTimerCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.pal;
    return Surface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt, size: 26, color: p.warn),
              const SizedBox(width: 6),
              Text(s.smartTitle, style: displayText(p.ink, 18)),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: uiText(p.ink, 14.5, height: 1.65),
              children: [
                TextSpan(text: s.smartPre),
                TextSpan(
                  text: s.smartRange,
                  style: uiText(p.brand, 14.5, weight: FontWeight.w700, height: 1.65),
                ),
                TextSpan(text: s.smartPost),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.brandSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const ClockArt(size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${s.origStudy}: ${s.min(25)}',
                        style: uiText(p.ink, 14, weight: FontWeight.w600),
                      ),
                      Text(
                        '${s.reviewTimeLabel}: ${s.estimate(7, 25)}',
                        style: uiText(p.ink, 14, weight: FontWeight.w600),
                      ),
                    ],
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
