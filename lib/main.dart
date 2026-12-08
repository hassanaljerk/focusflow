import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const FocusFlowApp());

class FocusFlowApp extends StatefulWidget {
  const FocusFlowApp({super.key});

  @override
  State<FocusFlowApp> createState() => _FocusFlowAppState();
}

class _FocusFlowAppState extends State<FocusFlowApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FocusFlow',
      themeMode: _themeMode,
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      home: FocusFlowShell(
        onToggleTheme: _toggleTheme,
        isDark: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class AppThemes {
  static const purple = Color(0xFF713BFF);

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF080B20),
        colorScheme: const ColorScheme.dark(
          primary: purple,
          secondary: Color(0xFFA56BFF),
          surface: Color(0xFF141832),
          error: Color(0xFFFF5578),
        ),
        cardColor: const Color(0xFF141832),
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: Colors.white,
              displayColor: Colors.white,
            ),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF6F4FF),
        colorScheme: const ColorScheme.light(
          primary: purple,
          secondary: Color(0xFF9368FF),
          surface: Colors.white,
          error: Color(0xFFE84D70),
        ),
        cardColor: Colors.white,
      );
}

class TaskItem {
  TaskItem({
    required this.title,
    required this.studyMinutes,
    this.completed = false,
    this.reviewStage = 0,
    this.reviewDueToday = false,
  });

  final String title;
  final int studyMinutes;
  bool completed;
  int reviewStage;
  bool reviewDueToday;
}

class FocusFlowShell extends StatefulWidget {
  const FocusFlowShell({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  final VoidCallback onToggleTheme;
  final bool isDark;

  @override
  State<FocusFlowShell> createState() => _FocusFlowShellState();
}

class _FocusFlowShellState extends State<FocusFlowShell> {
  int _selectedIndex = 0;
  int _secondsRemaining = 25 * 60;
  int _sessionLength = 25 * 60;
  bool _isRunning = false;
  bool _isReviewMode = false;
  Timer? _timer;
  String _selectedTask = 'Study for Exam';

  final List<TaskItem> _tasks = [
    TaskItem(title: 'Study for Exam', studyMinutes: 25),
    TaskItem(title: 'Read a Book', studyMinutes: 30),
    TaskItem(title: 'Work on Project', studyMinutes: 50),
    TaskItem(title: 'Exercise', studyMinutes: 25),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer({bool review = false, TaskItem? task}) {
    if (task != null) {
      _selectedTask = task.title;
      _isReviewMode = true;
      final duration = (task.studyMinutes * .28).round().clamp(5, 180).toInt();
      _sessionLength = duration * 60;
      _secondsRemaining = _sessionLength;
    } else if (review) {
      _isReviewMode = true;
    }
    _timer?.cancel();
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _isRunning = false;
        });
        _showSessionFinished();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _secondsRemaining = _sessionLength;
    });
  }

  void _showSessionFinished() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session completed'),
        content: Text(_isReviewMode
            ? 'Your review session is complete. In the production app, save the session and schedule the next review here.'
            : 'Great work! Your focus session is complete.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _completeTask(TaskItem task) {
    setState(() {
      task.completed = true;
      task.reviewStage = 1;
      task.reviewDueToday = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${task.title}" added to Review.')),
    );
  }

  void _startReview(TaskItem task) {
    setState(() => _selectedIndex = 0);
    _startTimer(task: task);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        secondsRemaining: _secondsRemaining,
        sessionLength: _sessionLength,
        isRunning: _isRunning,
        isReviewMode: _isReviewMode,
        selectedTask: _selectedTask,
        onStart: () => _startTimer(),
        onPause: _pauseTimer,
        onReset: _resetTimer,
        onTaskChanged: (value) => setState(() => _selectedTask = value),
        tasks: _tasks,
        onOpenTasks: () => setState(() => _selectedIndex = 1),
      ),
      TasksScreen(tasks: _tasks, onComplete: _completeTask),
      ReviewScreen(tasks: _tasks, onStartReview: _startReview),
      const HistoryScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? 'FocusFlow'
              : ['FocusFlow', 'Tasks', 'Review', 'History'][_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.checklist_rounded), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.autorenew_rounded), label: 'Review'),
          NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'History'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.secondsRemaining,
    required this.sessionLength,
    required this.isRunning,
    required this.isReviewMode,
    required this.selectedTask,
    required this.onStart,
    required this.onPause,
    required this.onReset,
    required this.onTaskChanged,
    required this.tasks,
    required this.onOpenTasks,
  });

  final int secondsRemaining;
  final int sessionLength;
  final bool isRunning;
  final bool isReviewMode;
  final String selectedTask;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;
  final ValueChanged<String> onTaskChanged;
  final List<TaskItem> tasks;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    final minutes = (secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsRemaining % 60).toString().padLeft(2, '0');
    final progress = sessionLength == 0
        ? 0.0
        : 1 - secondsRemaining / sessionLength;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        _GreetingCard(isReviewMode: isReviewMode),
        const SizedBox(height: 22),
        Center(
          child: SizedBox(
            width: 270,
            height: 270,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: .16),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$minutes:$seconds',
                      style: const TextStyle(
                        fontSize:  fiftyFive,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(isReviewMode ? 'Review Mode' : 'Focus Time',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        _SurfaceCard(
          child: Row(
            children: [
              const Icon(Icons.task_alt_rounded, color: AppThemes.purple),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: tasks.any((task) => task.title == selectedTask)
                        ? selectedTask
                        : tasks.first.title,
                    isExpanded: true,
                    items: tasks
                        .map((task) => DropdownMenuItem(
                              value: task.title,
                              child: Text(task.title,
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) onTaskChanged(value);
                    },
                  ),
                ),
              ),
              IconButton(
                onPressed: onOpenTasks,
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 58,
          child: FilledButton.icon(
            onPressed: isRunning ? null : onStart,
            icon: const Icon(Icons.play_arrow_rounded, size: 26),
            label: Text(isRunning ? 'Running' : 'Start Focus',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            style: FilledButton.styleFrom(
              backgroundColor: AppThemes.purple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isRunning ? onPause : null,
                icon: const Icon(Icons.pause_rounded),
                label: const Text('Pause'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Today's Tasks",
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            TextButton(onPressed: onOpenTasks, child: const Text('See all')),
          ],
        ),
        ...tasks.where((task) => !task.completed || task.reviewDueToday).take(3).map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TaskTile(task: task, compact: true),
              ),
            ),
      ],
    );
  }
}

const double fiftyFive = 55;

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.isReviewMode});
  final bool isReviewMode;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      gradient: const LinearGradient(
        colors: [Color(0xFF35206F), Color(0xFF171B3B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Focus • Plan • Achieve',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                SizedBox(height: 7),
                Text('Make today count.',
                    style: TextStyle(color: Colors.white, fontSize: 20,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Icon(isReviewMode ? Icons.psychology_alt_rounded : Icons.nightlight_round,
              color: const Color(0xFFC5A8FF), size: 34),
        ],
      ),
    );
  }
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.tasks, required this.onComplete});
  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onComplete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionHeader(title: 'Your tasks', subtitle: 'Keep your next action clear.'),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search tasks...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 8, children: const [
          _FilterChip(label: 'All', selected: true),
          _FilterChip(label: 'Active'),
          _FilterChip(label: 'Completed'),
        ]),
        const SizedBox(height: 14),
        ...tasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TaskTile(
                task: task,
                onChanged: task.completed ? null : (_) => onComplete(task),
              ),
            )),
        const SizedBox(height: 12),
        _SurfaceCard(
          child: const Row(
            children: [
              Icon(Icons.add_circle_outline, color: AppThemes.purple),
              SizedBox(width: 12),
              Expanded(child: Text('Quick Add Task')),
              Icon(Icons.arrow_forward_ios_rounded, size: 15),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Demo note: connect this screen to your existing task database and task creation flow.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.tasks, required this.onStartReview});
  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onStartReview;

  @override
  Widget build(BuildContext context) {
    final reviewTasks = tasks.where((task) => task.completed).toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionHeader(
          title: 'Spaced Repetition',
          subtitle: 'Review at the right time to remember longer.',
        ),
        const SizedBox(height: 16),
        const _SurfaceCard(
          gradient: LinearGradient(
            colors: [Color(0xFF43218C), Color(0xFF211A4B)],
          ),
          child: Row(
            children: [
              Icon(Icons.psychology_alt_rounded, color: Color(0xFFD4BFFF), size: 34),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your completed tasks stay here and return to Today’s Tasks when a review is due.',
                  style: TextStyle(color: Colors.white, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(spacing: 8, children: const [
          _FilterChip(label: 'Due Today', selected: true),
          _FilterChip(label: 'Overdue'),
          _FilterChip(label: 'Upcoming'),
        ]),
        const SizedBox(height: 14),
        if (reviewTasks.isEmpty)
          const _EmptyState(
            icon: Icons.auto_awesome_outlined,
            title: 'No reviews yet',
            message: 'Complete a task to add it to your review schedule.',
          )
        else
          ...reviewTasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ReviewCard(task: task, onStart: () => onStartReview(task)),
              )),
        const SizedBox(height: 16),
        const Text('Review schedule',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const _ReviewTimeline(),
      ],
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionHeader(title: 'Your progress', subtitle: 'Small sessions add up.'),
        const SizedBox(height: 18),
        const Row(
          children: [
            Expanded(child: _StatCard(icon: Icons.check_circle, value: '18', label: 'Focus sessions')),
            SizedBox(width: 10),
            Expanded(child: _StatCard(icon: Icons.autorenew, value: '6', label: 'Review sessions')),
            SizedBox(width: 10),
            Expanded(child: _StatCard(icon: Icons.emoji_events, value: '5', label: 'Mastered')),
          ],
        ),
        const SizedBox(height: 18),
        _SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Focus & Review time',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              Row(
                children: [
                  SizedBox(
                    width: 118,
                    height: 118,
                    child: CircularProgressIndicator(
                      value: .75,
                      strokeWidth: 13,
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: .15),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  const SizedBox(width: 22),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LegendRow(color: AppThemes.purple, title: 'Focus time', value: '12h 30m'),
                        SizedBox(height: 12),
                        _LegendRow(color: Color(0xFF36C9B0), title: 'Review time', value: '2h 10m'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weekly activity', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              SizedBox(height: 18),
              _WeeklyBars(),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('Recent sessions',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        const _SessionRow(title: 'Focus session', subtitle: 'Today • 9:20 AM', duration: '25 min', review: false),
        const _SessionRow(title: 'Review session', subtitle: 'Today • 8:15 AM', duration: '7 min', review: true),
        const _SessionRow(title: 'Focus session', subtitle: 'Yesterday • 7:45 AM', duration: '25 min', review: false),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.task, required this.onStart});
  final TaskItem task;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final reviewMinutes = (task.studyMinutes * .28).round().clamp(5, 180);
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _StatusPill(label: 'DUE TODAY', color: Color(0xFF8A5CFF)),
              const Spacer(),
              Text('Review #${task.reviewStage}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 10),
          Text(task.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text('Original study: ${task.studyMinutes} min  •  Review: ~$reviewMinutes min',
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Review'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewTimeline extends StatelessWidget {
  const _ReviewTimeline();

  @override
  Widget build(BuildContext context) {
    const labels = ['Day 1', 'Day 3', 'Day 7', 'Day 14', 'Day 30'];
    return _SurfaceCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(labels.length, (index) {
          final done = index < 2;
          return Column(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: done ? AppThemes.purple : Colors.grey.withValues(alpha: .2),
                child: Icon(done ? Icons.check : Icons.circle_outlined,
                    size: 16, color: done ? Colors.white : Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(labels[index], style: const TextStyle(fontSize: 11)),
            ],
          );
        }),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, this.onChanged, this.compact = false});
  final TaskItem task;
  final ValueChanged<bool?>? onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 10 : 14),
      child: Row(
        children: [
          Checkbox(
            value: task.completed,
            onChanged: onChanged,
            shape: const CircleBorder(),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: task.completed ? TextDecoration.lineThrough : null,
                    )),
                const SizedBox(height: 3),
                Text('${task.studyMinutes} min • Focus',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          if (task.reviewDueToday)
            const _StatusPill(label: 'REVIEW DUE', color: Color(0xFF8A5CFF)),
          if (task.completed && !task.reviewDueToday)
            const Icon(Icons.check_circle, color: Colors.green),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
  });

  final Widget child;
  final EdgeInsets padding;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? Theme.of(context).cardColor : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: .10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? .12 : .04),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.grey)),
        ],
      );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, this.selected = false});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(label),
        backgroundColor: selected ? AppThemes.purple : Theme.of(context).cardColor,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: AppThemes.purple),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      );
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.title, required this.value});
  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          CircleAvatar(radius: 5, backgroundColor: color),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 12))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      );
}

class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars();

  @override
  Widget build(BuildContext context) {
    const values = [35.0, 55.0, 45.0, 75.0, 60.0, 90.0, 70.0];
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(values.length, (index) => Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 22,
              height: values[index],
              decoration: BoxDecoration(
                color: AppThemes.purple.withValues(alpha: .45 + index * .07),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 7),
            Text(days[index], style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        )),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.review,
  });
  final String title;
  final String subtitle;
  final String duration;
  final bool review;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: _SurfaceCard(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: (review ? const Color(0xFF36C9B0) : AppThemes.purple).withValues(alpha: .18),
                child: Icon(review ? Icons.autorenew : Icons.timer_outlined,
                    color: review ? const Color(0xFF36C9B0) : AppThemes.purple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              Text(duration, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        child: Column(
          children: [
            Icon(icon, size: 42, color: AppThemes.purple),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
}
