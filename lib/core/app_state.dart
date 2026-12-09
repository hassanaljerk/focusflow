import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تخزين بسيط قابل للاستبدال: في الاختبارات نستخدم MemoryStore بلا قنوات نظام.
abstract class Store {
  String? getString(String key);
  Future<void> setString(String key, String value);
}

class MemoryStore implements Store {
  MemoryStore([Map<String, String>? seed]) : _m = {...?seed};
  final Map<String, String> _m;

  @override
  String? getString(String key) => _m[key];

  @override
  Future<void> setString(String key, String value) async => _m[key] = value;
}

class PrefsStore implements Store {
  PrefsStore(this._p);
  final SharedPreferences _p;

  static Future<PrefsStore> open() async =>
      PrefsStore(await SharedPreferences.getInstance());

  @override
  String? getString(String key) => _p.getString(key);

  @override
  Future<void> setString(String key, String value) => _p.setString(key, value);
}

class Task {
  Task({required this.ar, required this.en, this.minutes = 25, this.done = false});

  final String ar;
  final String en;
  int minutes;
  bool done;

  String name(bool isAr) => isAr ? ar : en;

  Map<String, Object?> toJson() =>
      {'ar': ar, 'en': en, 'minutes': minutes, 'done': done};

  static Task? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final ar = raw['ar'];
    final en = raw['en'];
    if (ar is! String || en is! String) return null;
    final minutes = raw['minutes'];
    return Task(
      ar: ar,
      en: en,
      minutes: minutes is int && minutes > 0 ? minutes : 25,
      done: raw['done'] == true,
    );
  }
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
///
/// الوقت المتبقي يُحسب من لحظة الانتهاء المخزّنة (`_endsAt`) لا من عدّ النبضات،
/// لذلك يبقى صحيحاً لو تجمّد التطبيق في الخلفية أو تأخّر المؤقّت الدوري.
class FocusTimer extends ChangeNotifier {
  FocusTimer({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  int total = 25 * 60;
  int left = 25 * 60;
  DateTime? _endsAt;
  Timer? _ticker;
  bool _running = false;
  String? reviewAr;
  String? reviewEn;

  /// يُنادى مرة واحدة عند وصول الوقت إلى الصفر (اهتزاز/تنبيه).
  VoidCallback? onFinish;

  bool get isReview => reviewAr != null;
  bool get running => _running;
  bool get isIdle => !_running && left == total;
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
    _endsAt = null;
    reviewAr = ar;
    reviewEn = en;
    notifyListeners();
  }

  void start() {
    if (_running) return;
    if (left <= 0) left = total;
    _endsAt = _clock().add(Duration(seconds: left));
    _running = true;
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => sync());
    notifyListeners();
  }

  void pause() {
    sync();
    _stop();
    notifyListeners();
  }

  void reset() {
    _stop();
    _endsAt = null;
    left = total;
    notifyListeners();
  }

  /// يعيد حساب الوقت المتبقي من الساعة الحقيقية. يُنادى من النبضات ومن
  /// `AppLifecycleState.resumed` بعد عودة التطبيق من الخلفية.
  void sync() {
    if (!_running) return;
    final end = _endsAt;
    if (end == null) {
      _stop();
      return;
    }
    final ms = end.difference(_clock()).inMilliseconds;
    final next = ms <= 0 ? 0 : (ms / 1000).ceil();
    if (next != left) {
      left = next;
      notifyListeners();
    }
    if (next == 0) {
      _stop();
      _endsAt = null;
      onFinish?.call();
    }
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _running = false;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

/// حالة التطبيق: الوضع الليلي، اللغة، التبويب، المهام، المراجعات.
class AppState extends ChangeNotifier {
  AppState({Store? store, FocusTimer? focusTimer, DateTime Function()? clock})
      : _store = store ?? MemoryStore(),
        timer = focusTimer ?? FocusTimer(clock: clock) {
    _restore();
    current = tasks.firstWhere((t) => !t.done, orElse: () => tasks.first);
    timer.configure(current!.minutes);
  }

  static const String _kTasks = 'ff.tasks';
  static const String _kDark = 'ff.dark';
  static const String _kLang = 'ff.lang';

  final Store _store;
  final FocusTimer timer;

  bool dark = false;
  Locale locale = const Locale('ar');
  int tab = 0;

  List<Task> tasks = [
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

  List<ReviewItem> get dueReviews => reviews.where((r) => r.due).toList();

  /// مهمة «مستحقة للمراجعة» = اسمها يطابق مراجعة مستحقة اليوم.
  bool hasDueReview(Task t) =>
      reviews.any((r) => r.due && (r.ar == t.ar || r.en == t.en));

  void toggleTheme() {
    dark = !dark;
    notifyListeners();
    _saveSettings();
  }

  void toggleLocale() {
    locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
    _saveSettings();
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

  /// «تخطي»: ينتقل إلى أول مهمة غير مكتملة بعد الحالية (ويلفّ حول القائمة)،
  /// ويصفّر المؤقّت على مدّتها. إن كانت كل المهام مكتملة ينتقل للتالية كما هي.
  void skip() {
    if (tasks.isEmpty) return;
    final i = current == null ? -1 : tasks.indexOf(current!);
    for (var k = 1; k <= tasks.length; k++) {
      final t = tasks[(i + k) % tasks.length];
      if (!t.done) {
        selectTask(t);
        return;
      }
    }
    selectTask(tasks[(i + 1) % tasks.length]);
  }

  void toggleDone(Task t) {
    t.done = !t.done;
    notifyListeners();
    _saveTasks();
  }

  void addTask(String title) {
    final v = title.trim();
    if (v.isEmpty) return;
    tasks.add(Task(ar: v, en: v));
    notifyListeners();
    _saveTasks();
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex < 0 || oldIndex >= tasks.length) return;
    if (newIndex < 0 || newIndex >= tasks.length) return;
    final t = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, t);
    notifyListeners();
    _saveTasks();
  }

  void startReview(ReviewItem r) {
    timer.configure(r.minutes, ar: r.ar, en: r.en);
    tab = 0;
    notifyListeners();
    timer.start();
  }

  // ───────── التخزين ─────────

  void _restore() {
    final raw = _store.getString(_kTasks);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final loaded = decoded.map(Task.fromJson).whereType<Task>().toList();
          if (loaded.isNotEmpty) tasks = loaded;
        }
      } catch (_) {
        // بيانات تالفة: نتجاهلها ونبدأ بالقائمة الافتراضية.
      }
    }
    dark = _store.getString(_kDark) == '1';
    if (_store.getString(_kLang) == 'en') locale = const Locale('en');
  }

  void _saveTasks() {
    _store.setString(_kTasks, jsonEncode([for (final t in tasks) t.toJson()]));
  }

  void _saveSettings() {
    _store.setString(_kDark, dark ? '1' : '0');
    _store.setString(_kLang, locale.languageCode);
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

  /// بدون اشتراك (للأستخدام داخل الأحداث)
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
