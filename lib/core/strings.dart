import 'package:flutter/widgets.dart';

/// نصوص التطبيق بالعربية (الأساس) والإنجليزية.
/// استخدمها هكذا: final s = S.of(context); Text(s.start)
/// لإضافة لغة جديدة: أضف Locale في main.dart وفرّع t() هنا.
class S {
  const S._(this.ar);
  final bool ar;

  static S of(BuildContext context) =>
      S._(Localizations.localeOf(context).languageCode == 'ar');

  String t(String a, String e) => ar ? a : e;

  // ───────── أرقام وجموع ─────────
  /// أرقام هندية في العربية (٠١٢٣…) وأرقام لاتينية في الإنجليزية
  String d(Object v) {
    final s = '$v';
    if (!ar) return s;
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return s.replaceAllMapped(
        RegExp(r'[0-9]'), (m) => digits[int.parse(m[0]!)]);
  }

  String pct(int n) => ar ? '${d(n)}٪' : '$n%';

  String min(int n) {
    if (!ar) return n == 1 ? '1 min' : '$n min';
    if (n == 1) return 'دقيقة';
    if (n == 2) return 'دقيقتان';
    if (n <= 10) return '${d(n)} دقائق';
    return '${d(n)} دقيقة';
  }

  String hoursShort(int n) => ar ? '${d(n)} س' : '${n}h';

  String dayPhrase(int n) {
    if (!ar) return n == 1 ? '1 day' : '$n days';
    if (n == 1) return 'يوم';
    if (n == 2) return 'يومين';
    if (n <= 10) return '${d(n)} أيام';
    return '${d(n)} يومًا';
  }

  String agoDays(int n) => ar ? 'قبل ${dayPhrase(n)}' : '${dayPhrase(n)} ago';
  String inDays(int n) => ar ? 'بعد ${dayPhrase(n)}' : 'in ${dayPhrase(n)}';
  String reviewNo(int n) => ar ? 'المراجعة رقم ${d(n)}' : 'Review #$n';
  String estimate(int minutes, int percent) =>
      '~${min(minutes)} (${pct(percent)})';

  // ───────── عام ─────────
  String get appName => 'FocusFlow';
  String get tagline => t('ركّز، خطّط، أنجز', 'Focus, plan, achieve');
  String get toggleTheme => t('تبديل الوضع الليلي', 'Toggle dark mode');
  String get toggleLang => t('English', 'العربية');

  // ───────── التنقل ─────────
  String get navHome => t('الرئيسية', 'Home');
  String get navTasks => t('المهام', 'Tasks');
  String get navReview => t('المراجعة', 'Review');
  String get navHistory => t('السجل', 'History');

  // ───────── الرئيسية ─────────
  String get focusTime => t('وقت التركيز', 'Focus time');
  String get reviewTime => t('وقت المراجعة', 'Review time');
  String get start => t('ابدأ', 'Start');
  String get resume => t('تابع', 'Resume');
  String get focusing => t('جارٍ التركيز', 'Focusing');
  String get newSession => t('جلسة جديدة', 'New session');
  String get pause => t('إيقاف مؤقت', 'Pause');
  String get reset => t('إعادة', 'Reset');
  String get selectTask => t('اختر المهمة', 'Choose a task');
  String get reviewPrefix => t('مراجعة', 'Review');
  String get timerDone => t('انتهى الوقت. أحسنت!', 'Time is up. Well done!');
  String get sessionDone => t('أُنجزت الجلسة', 'Session finished');

  // ───────── المهام ─────────
  String get tasksTitle => t('المهام', 'Tasks');
  String get fAll => t('الكل', 'All');
  String get fActive => t('النشطة', 'Active');
  String get fDone => t('المكتملة', 'Done');
  String get fReview => t('المراجعة', 'Review');
  String get hintTask => t('أضف مهمة جديدة', 'Add a new task');
  String get addTask => t('إضافة', 'Add');
  String get focusTag => t('تركيز', 'Focus');
  String get emptyTasks =>
      t('لا توجد مهام هنا بعد. اكتب أول مهمة في الحقل أدناه.',
          'No tasks here yet. Type your first task below.');
  String get emptyReviewTasks =>
      t('لا مهام مستحقة للمراجعة الآن.', 'No tasks due for review right now.');

  // ───────── المراجعة ─────────
  String get reviewTitle => t('المراجعة', 'Review');
  String get srTitle => t('التكرار المتباعد', 'Spaced repetition');
  String get srBody => t('راجع مهامك على فترات مدروسة لتتذكّرها وقتًا أطول.',
      'Review tasks at planned intervals to remember them longer.');
  String get dueToday => t('مستحقة اليوم', 'Due today');
  String get upcoming => t('القادمة', 'Upcoming');
  String get rAll => t('الكل', 'All');
  String get startReview => t('ابدأ المراجعة', 'Start review');
  String get notDueYet => t('لم يحن موعدها بعد', 'Not due yet');
  String get viewLabel => t('عرض', 'View');
  String get scheduleTitle => t('جدول المراجعة', 'Review schedule');
  String get intervalsTitle => t('فترات المراجعة', 'Review intervals');
  String get scheduleSub => t('مبني على منحنى النسيان لإبنغهاوس',
      'Based on the Ebbinghaus forgetting curve');
  String get smartTitle => t('المؤقت الذكي', 'Smart timer');
  String get smartPre => t('تستغرق جلسة المراجعة ', 'A review session takes ');
  String get smartRange => ar ? '${d(25)}٪ – ${d(30)}٪' : '25% – 30%';
  String get smartPost => t(' من وقت الدراسة الأصلي، وبحد أدنى ٥ دقائق.',
      ' of the original study time, with a 5 minute minimum.');
  String get origStudy => t('وقت الدراسة الأصلي', 'Original study');
  String get reviewTimeLabel => t('وقت المراجعة', 'Review time');

  // ───────── السجل ─────────
  String get historyTitle => t('السجل', 'History');
  String get week => t('الأسبوع', 'Week');
  String get month => t('الشهر', 'Month');
  String get year => t('السنة', 'Year');
  String get statSessions => t('جلسة', 'Sessions');
  String get statFocus => t('وقت التركيز', 'Focus time');
  String get statStreak => t('أيام متتالية', 'Day streak');
  String get recordTitle => t('الرقم القياسي', 'Personal record');
  String get recordSub =>
      t('أفضل سلسلة تركيز حتى الآن', 'Your best focus streak so far');
  String get trendTitle => t('منحنى التركيز', 'Focus trend');
  String get progressTitle => t('تقدّم المراجعة', 'Review progress');

  /// الأسبوع يبدأ بالسبت في العربية، وبالاثنين في الإنجليزية
  List<String> get weekLabels => ar
      ? ['سبت', 'أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة']
      : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  String weekN(int i) => ar ? 'أسبوع ${d(i)}' : 'W$i';

  List<String> get monthLabels => ar
      ? [for (var i = 1; i <= 12; i++) d(i)]
      : ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
}
