import 'dart:async';

import 'package:flutter/material.dart';

class Task {
  Task({required this.ar, required this.en, this.minutes = 25, this.done = false});

  final String ar;
  final String en;
  int minutes;
  bool done;

  String name(bool isAr) => isAr ? ar : en;
}

class ReviewItem {
  const ReviewItem({
    required this.ar,
    required this.en,
    required this.n,
    required this.days,
    required this.due,
    required this.urgent,
    required this.minutes,
    required this.pct,
  });

  final String ar;
  final String en;
  final int n; // رقم المراجعة
  final int days; // قبل كم يوم (إن كانت مستحقة) أو بعد كم يوم
  final bool due;
  final bool urgent;
  final int minutes;
  final int pct;

  String name(bool isAr) => isAr ? ar : en;
}

/// مؤقت التركيز. منفصل عن AppState كي لا تُعاد بناء الواجهة كلها كل ثانية.
class FocusTimer extends ChangeNotifier {
  int total = 25 * 60;
  int left = 25 * 60;
  Timer? _ticker;
  String? reviewAr;
  String? reviewEn;

  bool get isReview => reviewAr != null;
  bool get running => _ticker != null;
  bool get isIdle => !running && left == total;
  bool get isDone => left == 0;
  double get progress => total == 0 ? 0 : 1 - left / total;

  String get clock {
    final m = (left ~/ 60).toString().padLeft(2, '0');
    final s = (left % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String reviewName(bool isAr) => (isAr ? reviewAr : reviewEn) ?? '';

  void configure(int minutes, {String? ar, String? en}) {
    _stop();
    total = minutes * 60;
    left = total;
    reviewAr = ar;
    reviewEn = en;
    notifyListeners();
  }

  void start() {
    if (running) return;
    if (left == 0) left = total;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (left <= 1) {
        left = 0;
        _stop();
      } else {
        left--;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void pause() {
    _stop();
    notifyListeners();
  }

  void reset() {
    _stop();
    left = total;
    notifyListeners();
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

/// حالة التطبيق: الوضع الليلي، اللغة، التبويب، المهام، المراجعات.
class AppState extends ChangeNotifier {
  AppState() {
    current = tasks[1];
    timer.configure(current!.minutes);
  }

  final FocusTimer timer = FocusTimer();

  bool dark = false;
  Locale locale = const Locale('ar');
  int tab = 0;

  final List<Task> tasks = [
    Task(ar: 'قراءة كتاب', en: 'Read a Book', minutes: 30),
    Task(ar: 'المذاكرة للامتحان', en: 'Study for Exam', minutes: 25, done: true),
    Task(ar: 'العمل على المشروع', en: 'Work on Project', minutes: 50),
    Task(ar: 'التمرين', en: 'Exercise', minutes: 25),
  ];

  Task? current;

  final List<ReviewItem> reviews = const [
    ReviewItem(
        ar: 'قراءة كتاب',
        en: 'Read a Book',
        n: 1,
        days: 1,
        due: true,
        urgent: true,
        minutes: 7,
        pct: 25),
    ReviewItem(
        ar: 'المذاكرة للامتحان',
        en: 'Study for Exam',
        n: 2,
        days: 3,
        due: true,
        urgent: false,
        minutes: 8,
        pct: 30),
    ReviewItem(
        ar: 'العمل على المشروع',
        en: 'Work on Project',
        n: 1,
        days: 2,
        due: false,
        urgent: false,
        minutes: 12,
        pct: 25),
  ];

  bool get isArabic => locale.languageCode == 'ar';

  void toggleTheme() {
    dark = !dark;
    notifyListeners();
  }

  void toggleLocale() {
    locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
  }

  void setTab(int i) {
    if (tab == i) return;
    tab = i;
    notifyListeners();
  }

  void selectTask(Task t) {
    current = t;
    timer.configure(t.minutes);
    notifyListeners();
  }

  void toggleDone(Task t) {
    t.done = !t.done;
    notifyListeners();
  }

  void addTask(String title) {
    final v = title.trim();
    if (v.isEmpty) return;
    tasks.add(Task(ar: v, en: v));
    notifyListeners();
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final t = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, t);
    notifyListeners();
  }

  void startReview(ReviewItem r) {
    timer.configure(r.minutes, ar: r.ar, en: r.en);
    tab = 0;
    notifyListeners();
    timer.start();
  }

  @override
  void dispose() {
    timer.dispose();
    super.dispose();
  }
}

/// وصول سريع للحالة من أي مكان: AppScope.of(context)
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// يعيد البناء عند أي تغيير
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// بدون اشتراك (للاستخدام داخل الأحداث)
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
