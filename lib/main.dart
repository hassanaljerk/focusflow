import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

// ───────────────────────── الألوان ─────────────────────────
const kPrimary = Color(0xFF5B3FD9);
const kPrimary2 = Color(0xFF8A6CF5);
const kSoft = Color(0xFFEDE8FF);
const kBgTop = Color(0xFFE6E0FA);
const kBgBottom = Color(0xFFF6F3FF);
const kText = Color(0xFF1E1A3C);
const kMuted = Color(0xFF7B7797);
const kGreen = Color(0xFF3DB26B);
const kRed = Color(0xFFE5484D);
const kOrange = Color(0xFFF5A524);

void main() => runApp(const FocusFlowApp());

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kPrimary,
        scaffoldBackgroundColor: kBgBottom,
        fontFamily: 'Roboto',
      ),
      home: const Shell(),
    );
  }
}

// ───────────────────────── الهيكل + شريط التنقل ─────────────────────────
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kBgTop, kBgBottom],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: _i, children: const [
            HomePage(),
            TasksPage(),
            ReviewPage(),
            HistoryPage(),
          ]),
        ),
        bottomNavigationBar: _BottomBar(
          index: _i,
          onTap: (v) => setState(() => _i = v),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _BottomBar({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, int)>[
      (Icons.home_rounded, 'Home', 0),
      (Icons.check_box_rounded, 'Tasks', 0),
      (Icons.sync_rounded, 'Review', 3),
      (Icons.bar_chart_rounded, 'History', 0),
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: kPrimary.withOpacity(.12),
              blurRadius: 24,
              offset: const Offset(0, 8)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (n) {
            final it = items[n];
            final sel = n == index;
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onTap(n),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Icon(it.$1,
                          size: 26, color: sel ? kPrimary : kMuted),
                      if (it.$3 > 0)
                        Positioned(
                          right: -8,
                          top: -6,
                          child: _Badge('${it.$3}'),
                        ),
                    ]),
                    const SizedBox(height: 3),
                    Text(it.$2,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                sel ? FontWeight.w700 : FontWeight.w500,
                            color: sel ? kPrimary : kMuted)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String t;
  const _Badge(this.t);
  @override
  Widget build(BuildContext context) => Container(
        width: 17,
        height: 17,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: kRed, shape: BoxShape.circle),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
      );
}

// ───────────────────────── عناصر مشتركة ─────────────────────────
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  const SoftCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14),
      this.color = Colors.white});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
                color: kPrimary.withOpacity(.08),
                blurRadius: 18,
                offset: const Offset(0, 6)),
          ],
        ),
        child: child,
      );
}

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final double height;
  final double radius;
  final double fontSize;
  const GradientButton(
      {super.key,
      required this.label,
      required this.onTap,
      this.icon,
      this.height = 56,
      this.radius = 28,
      this.fontSize = 20});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: const LinearGradient(colors: [kPrimary, kPrimary2]),
            boxShadow: [
              BoxShadow(
                  color: kPrimary.withOpacity(.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: fontSize + 6),
              const SizedBox(width: 8),
            ],
            Text(label,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

class Segmented extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final Map<int, String> badges;
  const Segmented(
      {super.key,
      required this.labels,
      required this.selected,
      required this.onChanged,
      this.badges = const {}});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.55),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: List.generate(labels.length, (i) {
            final sel = i == selected;
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: sel ? kPrimary : Colors.transparent,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Text(labels[i],
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: sel ? Colors.white : kText)),
                      if (badges.containsKey(i))
                        Positioned(
                            right: 2, top: -14, child: _Badge(badges[i]!)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      );
}

class PageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const PageHeader({super.key, required this.title, this.actions = const []});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: kText))),
          ...actions,
        ]),
      );
}

class CircleIcon extends StatelessWidget {
  final IconData icon;
  final bool filled;
  const CircleIcon(this.icon, {super.key, this.filled = false});
  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 42,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: filled ? kPrimary : kSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: filled ? Colors.white : kPrimary, size: 22),
      );
}

// ───────────────────────── 1) الرئيسية: المؤقت ─────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const total = 25 * 60;
  int left = total;
  Timer? _t;
  bool get running => _t != null;

  void _start() {
    if (running) return;
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (left <= 1) {
        _stop();
        setState(() => left = 0);
      } else {
        setState(() => left--);
      }
    });
    setState(() {});
  }

  void _stop() {
    _t?.cancel();
    _t = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  String get _txt {
    final m = (left ~/ 60).toString().padLeft(2, '0');
    final s = (left % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
      child: Column(children: [
        Row(children: [
          const Icon(Icons.menu_rounded, size: 28, color: kText),
          const Expanded(
            child: Column(children: [
              Text('FocusFlow',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: kText)),
              Text('Focus • Plan • Achieve',
                  style: TextStyle(fontSize: 13, color: kMuted)),
            ]),
          ),
          const Icon(Icons.settings_rounded, size: 28, color: kText),
        ]),
        const SizedBox(height: 26),
        SizedBox(
          width: 250,
          height: 250,
          child: CustomPaint(
            painter: RingPainter(progress: left / total, stroke: 12),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_txt,
                    style: const TextStyle(
                        fontSize: 58,
                        fontWeight: FontWeight.w800,
                        color: kText)),
                const Text('Focus Time',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: kText)),
                const SizedBox(height: 8),
                const Icon(Icons.bar_chart_rounded, color: kPrimary, size: 24),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 26),
        SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: const [
            _CheckDot(true),
            SizedBox(width: 12),
            Expanded(
                child: Text('Study for Exam',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
            Icon(Icons.chevron_right_rounded, color: kText),
          ]),
        ),
        const SizedBox(height: 18),
        GradientButton(
          label: running ? 'Running…' : 'Start',
          icon: Icons.play_arrow_rounded,
          onTap: _start,
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: _GhostButton(
                icon: Icons.pause_rounded,
                label: 'Pause',
                onTap: () {
                  _stop();
                  setState(() {});
                }),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _GhostButton(
                icon: Icons.refresh_rounded,
                label: 'Reset',
                onTap: () {
                  _stop();
                  setState(() => left = total);
                }),
          ),
        ]),
      ]),
    );
  }
}

class _GhostButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _GhostButton(
      {required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.75),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                  color: kPrimary.withOpacity(.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: kText),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700, color: kText)),
          ]),
        ),
      );
}

class _CheckDot extends StatelessWidget {
  final bool on;
  const _CheckDot(this.on);
  @override
  Widget build(BuildContext context) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? kPrimary : Colors.transparent,
          border: Border.all(color: on ? kPrimary : kPrimary2.withOpacity(.4), width: 2),
        ),
        child: on
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
            : null,
      );
}

class RingPainter extends CustomPainter {
  final double progress;
  final double stroke;
  RingPainter({required this.progress, this.stroke = 10});
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    // الخلفية البيضاء الناعمة
    canvas.drawCircle(
        c,
        r - stroke,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = kPrimary2.withOpacity(.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [kPrimary2, kPrimary],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, p);
  }

  @override
  bool shouldRepaint(RingPainter o) => o.progress != progress;
}

// ───────────────────────── 2) المهام ─────────────────────────
class Task {
  String title;
  String sub;
  bool done;
  Task(this.title, this.sub, {this.done = false});
}

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  int filter = 0;
  final ctrl = TextEditingController();
  final tasks = <Task>[
    Task('Read a Book', '30 min • Focus'),
    Task('Study for Exam', '25 min • Focus', done: true),
    Task('Work on Project', '50 min • Focus'),
    Task('Exercise', '25 min • Focus'),
  ];

  List<Task> get shown {
    switch (filter) {
      case 1:
        return tasks.where((t) => !t.done).toList();
      case 2:
        return tasks.where((t) => t.done).toList();
      case 3:
        return tasks.where((t) => t.done).toList();
      default:
        return tasks;
    }
  }

  void _add() {
    final v = ctrl.text.trim();
    if (v.isEmpty) return;
    setState(() => tasks.add(Task(v, '25 min • Focus')));
    ctrl.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      PageHeader(title: 'Tasks', actions: const [
        Icon(Icons.search_rounded, size: 28, color: kText),
        SizedBox(width: 8),
        CircleIcon(Icons.add_rounded, filled: true),
      ]),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Segmented(
          labels: const ['All', 'Active', 'Completed', 'Review'],
          selected: filter,
          onChanged: (v) => setState(() => filter = v),
          badges: const {3: '3'},
        ),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                for (int i = 0; i < shown.length; i++) ...[
                  _taskTile(shown[i]),
                  if (i != shown.length - 1)
                    Divider(height: 1, color: kSoft.withOpacity(.9)),
                ],
              ]),
            ),
            const SizedBox(height: 16),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: const [
                  Icon(Icons.add_task_rounded, color: kPrimary),
                  SizedBox(width: 10),
                  Text('Quick Add Task',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      onSubmitted: (_) => _add(),
                      decoration: InputDecoration(
                        hintText: 'Enter a task...',
                        filled: true,
                        fillColor: kBgBottom,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _add,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient:
                              LinearGradient(colors: [kPrimary, kPrimary2])),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ),
                ]),
              ]),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ]);
  }

  Widget _taskTile(Task t) => InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => setState(() => t.done = !t.done),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(children: [
            _CheckDot(t.done),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 2),
                Text(t.sub,
                    style: const TextStyle(fontSize: 13, color: kMuted)),
              ]),
            ),
            Icon(
                t.done ? Icons.check_circle_rounded : Icons.drag_indicator_rounded,
                color: t.done ? kMuted.withOpacity(.5) : kPrimary2.withOpacity(.5)),
          ]),
        ),
      );
}

// ───────────────────────── 3) المراجعة ─────────────────────────
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});
  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        const PageHeader(title: 'Review', actions: [
          Icon(Icons.info_outline_rounded, color: kMuted, size: 26),
          SizedBox(width: 6),
          CircleIcon(Icons.calendar_month_rounded),
        ]),
        SoftCard(
          color: kSoft,
          child: Row(children: [
            const Icon(Icons.psychology_rounded, color: kPrimary, size: 40),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Spaced Repetition',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                SizedBox(height: 2),
                Text('Review tasks at optimal intervals\nto remember longer.',
                    style: TextStyle(fontSize: 12.5, color: kMuted)),
              ]),
            ),
            SizedBox(
                width: 70,
                height: 70,
                child: CustomPaint(painter: CalendarClockPainter())),
          ]),
        ),
        const SizedBox(height: 14),
        Segmented(
          labels: const ['Due Today', 'Upcoming', 'All'],
          selected: tab,
          onChanged: (v) => setState(() => tab = v),
          badges: const {0: '2'},
        ),
        const SizedBox(height: 14),
        if (tab != 1) ...[
          const ReviewCard(
              tag: 'Due Today',
              tagColor: kRed,
              title: 'Read a Book',
              sub: 'Review #1 • 1 day ago',
              time: '~ 7 min (25%)',
              action: 'Start Review'),
          const SizedBox(height: 12),
          const ReviewCard(
              tag: 'Due Today',
              tagColor: kOrange,
              title: 'Study for Exam',
              sub: 'Review #2 • 3 days ago',
              time: '~ 8 min (30%)',
              action: 'Start Review'),
          const SizedBox(height: 12),
        ],
        if (tab != 0)
          const ReviewCard(
              tag: 'Upcoming',
              tagColor: kPrimary,
              title: 'Work on Project',
              sub: 'Review #1 • in 2 days',
              time: '~ 12 min (25%)',
              action: 'View',
              ghost: true),
        const SizedBox(height: 14),
        const _ScheduleCard(),
        const SizedBox(height: 14),
        const _SmartTimerCard(),
      ],
    );
  }
}

class ReviewCard extends StatelessWidget {
  final String tag, title, sub, time, action;
  final Color tagColor;
  final bool ghost;
  const ReviewCard(
      {super.key,
      required this.tag,
      required this.tagColor,
      required this.title,
      required this.sub,
      required this.time,
      required this.action,
      this.ghost = false});
  @override
  Widget build(BuildContext context) => SoftCard(
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: tagColor.withOpacity(.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(tag,
                    style: TextStyle(
                        color: tagColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(fontSize: 13, color: kMuted)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 18, color: kMuted),
                const SizedBox(width: 6),
                Text(time,
                    style: const TextStyle(fontSize: 13, color: kMuted)),
              ]),
            ]),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: ghost ? kSoft : null,
                gradient: ghost
                    ? null
                    : const LinearGradient(colors: [kPrimary, kPrimary2]),
              ),
              child: Text(action,
                  style: TextStyle(
                      color: ghost ? kPrimary : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
            ),
          ),
        ]),
      );
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard();
  @override
  Widget build(BuildContext context) {
    const days = ['1 Day', '3 Days', '7 Days', '14 Days', '30 Days'];
    return SoftCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [
          Icon(Icons.psychology_rounded, color: kPrimary, size: 36),
          SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Review Schedule',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text('Based on the Ebbinghaus Forgetting Curve',
                  style: TextStyle(fontSize: 12, color: kMuted)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        Row(
          children: List.generate(days.length * 2 - 1, (k) {
            if (k.isOdd) {
              return Expanded(
                  child: Container(height: 3, color: kPrimary2.withOpacity(.25)));
            }
            final n = k ~/ 2;
            return Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: n == 0 ? kPrimary : kSoft,
              ),
              child: n == 0
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
                  : Text('${n + 1}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13)),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final d in days)
              Text(d,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, color: kText)),
          ],
        ),
      ]),
    );
  }
}

class _SmartTimerCard extends StatelessWidget {
  const _SmartTimerCard();
  @override
  Widget build(BuildContext context) => SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Icon(Icons.bolt_rounded, color: kOrange, size: 28),
            SizedBox(width: 6),
            Text('Smart Timer',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          ]),
          const SizedBox(height: 8),
          const Text.rich(TextSpan(
            style: TextStyle(fontSize: 13.5, color: kText, height: 1.35),
            children: [
              TextSpan(text: 'Review sessions use '),
              TextSpan(
                  text: '25% – 30%',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              TextSpan(text: ' of your original study time (min. 5 min).'),
            ],
          )),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: kSoft, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const Icon(Icons.access_time_rounded, color: kPrimary, size: 30),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                Text('Original Study: 25 min',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('Review Time: ~ 7 min (25%)',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ]),
          ),
        ]),
      );
}

// ───────────────────────── 4) السجل ─────────────────────────
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int range = 0;
  static const bars = [.28, .42, .50, .65, .48, .95, .75];
  static const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        const PageHeader(
            title: 'History',
            actions: [CircleIcon(Icons.calendar_month_rounded)]),
        Segmented(
          labels: const ['Week', 'Month', 'Year'],
          selected: range,
          onChanged: (v) => setState(() => range = v),
        ),
        const SizedBox(height: 14),
        Row(children: const [
          Expanded(
              child: _Stat(Icons.check_circle_rounded, kGreen, '18', 'Sessions')),
          SizedBox(width: 10),
          Expanded(
              child: _Stat(Icons.schedule_rounded, kPrimary2, '9h', 'Focus Time')),
          SizedBox(width: 10),
          Expanded(
              child: _Stat(Icons.emoji_events_rounded, kOrange, '5', 'Streak')),
        ]),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Focus Trend',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 12),
            SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (int i = 0; i < bars.length; i++)
                    Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Container(
                        width: 20,
                        height: 100 * bars[i],
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [kPrimary, kPrimary2]),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(dayNames[i],
                          style:
                              const TextStyle(fontSize: 12, color: kMuted)),
                    ]),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Review Progress',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 12),
            Row(children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(
                  painter: RingPainter(progress: .85, stroke: 11),
                  child: const Center(
                      child: Text('85%',
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.w800))),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(children: [
                  for (int i = 1; i <= 5; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Icon(
                            i <= 2
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 20,
                            color: i <= 2 ? kGreen : kMuted.withOpacity(.5)),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text('Review #$i',
                                style: const TextStyle(fontSize: 14))),
                        Icon(
                            i <= 2
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: i <= 2 ? kGreen : kMuted.withOpacity(.4)),
                      ]),
                    ),
                ]),
              ),
            ]),
          ]),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value, label;
  const _Stat(this.icon, this.color, this.value, this.label);
  @override
  Widget build(BuildContext context) => SoftCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
        ]),
      );
}

// ───────────── رسم الصورة (تقويم + ساعة) بالكود بدون أي ملف صورة ─────────────
class CalendarClockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // سحابة خلفية
    final cloud = Paint()..color = kPrimary2.withOpacity(.18);
    canvas.drawCircle(Offset(w * .35, h * .45), w * .30, cloud);
    canvas.drawCircle(Offset(w * .62, h * .38), w * .26, cloud);
    canvas.drawCircle(Offset(w * .55, h * .65), w * .30, cloud);

    // جسم التقويم
    final cal = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .10, h * .14, w * .66, h * .66),
        Radius.circular(w * .09));
    canvas.drawShadow(Path()..addRRect(cal), kPrimary, 6, true);
    canvas.drawRRect(cal, Paint()..color = Colors.white);

    // شريط الرأس
    final head = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * .10, h * .14, w * .66, h * .17),
      topLeft: Radius.circular(w * .09),
      topRight: Radius.circular(w * .09),
    );
    canvas.drawRRect(
        head,
        Paint()
          ..shader = const LinearGradient(colors: [kPrimary2, kPrimary])
              .createShader(head.outerRect));

    // حلقتا التقويم
    final ring = Paint()
      ..color = kPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .035
      ..strokeCap = StrokeCap.round;
    for (final x in [.28, .58]) {
      canvas.drawLine(Offset(w * x, h * .07), Offset(w * x, h * .20), ring);
    }

    // مربعات الأيام
    final cell = Paint()..color = kSoft;
    final tick = Paint()
      ..color = kPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .03
      ..strokeCap = StrokeCap.round;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(w * (.16 + c * .20), h * (.37 + r * .14), w * .15,
                h * .10),
            Radius.circular(w * .03));
        canvas.drawRRect(rect, cell);
        if ((r == 0 && c == 1) || (r == 1 && c == 0)) {
          final o = rect.outerRect.center;
          final p = Path()
            ..moveTo(o.dx - w * .035, o.dy)
            ..lineTo(o.dx - w * .005, o.dy + h * .03)
            ..lineTo(o.dx + w * .045, o.dy - h * .03);
          canvas.drawPath(p, tick);
        }
      }
    }

    // الساعة
    final cc = Offset(w * .72, h * .70);
    final cr = w * .24;
    canvas.drawShadow(
        Path()..addOval(Rect.fromCircle(center: cc, radius: cr)), kPrimary, 5, true);
    canvas.drawCircle(cc, cr, Paint()..color = Colors.white);
    canvas.drawCircle(
        cc,
        cr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .045
          ..shader = const LinearGradient(colors: [kPrimary2, kPrimary])
              .createShader(Rect.fromCircle(center: cc, radius: cr)));
    final hand = Paint()
      ..color = kText
      ..strokeWidth = w * .028
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(cc, cc + Offset(0, -cr * .55), hand);
    canvas.drawLine(cc, cc + Offset(cr * .38, cr * .1), hand);
    canvas.drawCircle(cc, w * .02, Paint()..color = kPrimary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
