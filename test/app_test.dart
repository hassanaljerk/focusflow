import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/app_state.dart';
import 'package:focusflow/core/widgets.dart';
import 'package:focusflow/main.dart';

/// حالة معزولة: تخزين في الذاكرة وساعة قابلة للتحكم، بلا قنوات نظام.
Future<AppState> pumpApp(
  WidgetTester tester, {
  bool? english,
  bool? dark,
  double? textScale,
  Size size = const Size(800, 1200),
  DateTime Function()? clock,
  Map<String, String>? seed,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final state = AppState(store: MemoryStore(seed), clock: clock);
  if (english != null) {
    state.locale = english ? const Locale('en') : const Locale('ar');
  }
  if (dark != null) state.dark = dark;
  await tester.pumpWidget(FocusFlowApp(
    state: state,
    builder: textScale == null
        ? null
        : (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
  ));
  await tester.pumpAndSettle();
  return state;
}

/// التنقل السفلي آخر ما يُبنى في الشجرة، لذا `.last` يشير إليه دائماً.
Future<void> goTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// حقل نصي مركّز يُبقي مؤقّت وميض المؤشر يعمل، فلا تستقرّ pumpAndSettle أبداً.
Future<void> settle(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

/// يوقف المؤقّت ويهدم الشجرة كي لا تبقى مؤقّتات أو حركات معلّقة.
Future<void> teardown(WidgetTester tester, AppState state) async {
  state.timer.pause();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  group('timer', () {
    testWidgets('start counts down from the stored end time', (tester) async {
      var now = DateTime(2026, 1, 1, 9);
      final state = await pumpApp(tester, english: true, clock: () => now);

      expect(state.timer.total, 30 * 60);
      expect(find.text('30:00'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(state.timer.running, isTrue);

      now = now.add(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('29:55'), findsOneWidget);
      expect(state.timer.running, isTrue);

      await teardown(tester, state);
    });

    testWidgets('pause freezes the remaining time', (tester) async {
      var now = DateTime(2026, 1, 1, 9);
      final state = await pumpApp(tester, english: true, clock: () => now);

      await tester.tap(find.text('Start'));
      await tester.pump();
      now = now.add(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('29:55'), findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(state.timer.running, isFalse);

      now = now.add(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('29:55'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      await teardown(tester, state);
    });

    testWidgets('reset returns to the full duration', (tester) async {
      var now = DateTime(2026, 1, 1, 9);
      final state = await pumpApp(tester, english: true, clock: () => now);

      await tester.tap(find.text('Start'));
      await tester.pump();
      now = now.add(const Duration(minutes: 3));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('27:00'), findsOneWidget);

      await tester.tap(find.text('Reset'));
      await tester.pump();
      expect(state.timer.left, 30 * 60);
      expect(find.text('30:00'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);

      await teardown(tester, state);
    });

    testWidgets('finishing reaches 00:00 and notifies', (tester) async {
      var now = DateTime(2026, 1, 1, 9);
      final state = await pumpApp(tester, english: true, clock: () => now);
      var finished = 0;
      final original = state.timer.onFinish;
      state.timer.onFinish = () {
        finished++;
        original?.call();
      };

      await tester.tap(find.text('Start'));
      await tester.pump();
      now = now.add(const Duration(minutes: 30));
      await tester.pump(const Duration(seconds: 1));

      expect(state.timer.left, 0);
      expect(state.timer.running, isFalse);
      expect(state.timer.isDone, isTrue);
      expect(finished, 1);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('Time is up. Well done!'), findsOneWidget);
      expect(find.text('New session'), findsOneWidget);

      // «جلسة جديدة» تعيد المؤقّت كاملاً وتبدأ من جديد.
      await tester.tap(find.text('New session'));
      await tester.pump();
      expect(state.timer.running, isTrue);
      expect(state.timer.left, 30 * 60);

      await teardown(tester, state);
    });

    testWidgets('background gap is corrected by the end timestamp', (tester) async {
      var now = DateTime(2026, 1, 1, 9);
      final state = await pumpApp(tester, english: true, clock: () => now);

      await tester.tap(find.text('Start'));
      await tester.pump();

      // التطبيق «متجمد» في الخلفية: لا نبضات، ثم يعود بعد 12 دقيقة.
      now = now.add(const Duration(minutes: 12));
      state.timer.sync();
      await tester.pump();
      expect(find.text('18:00'), findsOneWidget);

      await teardown(tester, state);
    });
  });

  group('tasks', () {
    testWidgets('add, toggle and filters', (tester) async {
      final handle = tester.ensureSemantics();
      final state = await pumpApp(tester, english: true);
      await goTab(tester, 'Tasks');

      await tester.enterText(find.byType(TextField), 'Write report');
      await tester.tap(find.bySemanticsLabel('Add'));
      await settle(tester);

      expect(state.tasks.length, 5);
      expect(state.tasks.last.en, 'Write report');
      expect(find.text('Write report'), findsOneWidget);

      // إضافة النص نفسه مرة ثانية عبر Enter.
      await tester.enterText(find.byType(TextField), 'Second task');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await settle(tester);
      expect(state.tasks.length, 6);

      // إتمام مهمة عبر نقطة الاختيار.
      await tester.tap(find.byType(CheckDot).first);
      await settle(tester);
      expect(state.tasks.first.done, isTrue);

      // «المكتملة» تعرض المكتمل فقط.
      await tester.tap(find.descendant(of: find.byType(Segmented), matching: find.text('Done')));
      await settle(tester);
      expect(find.text('Read a Book'), findsOneWidget);
      expect(find.text('Work on Project'), findsNothing);

      // «النشطة» تستثني المكتمل.
      await tester.tap(find.descendant(of: find.byType(Segmented), matching: find.text('Active')));
      await settle(tester);
      expect(find.text('Read a Book'), findsNothing);
      expect(find.text('Work on Project'), findsOneWidget);

      // «الكل» يعرض الجميع.
      await tester.tap(find.descendant(of: find.byType(Segmented), matching: find.text('All')));
      await settle(tester);
      expect(find.text('Read a Book'), findsOneWidget);
      expect(find.text('Work on Project'), findsOneWidget);

      handle.dispose();
    });

    testWidgets('review filter shows tasks due for review, not completed ones', (tester) async {
      final state = await pumpApp(tester, english: true);
      await goTab(tester, 'Tasks');

      await tester.tap(find.descendant(of: find.byType(Segmented), matching: find.text('Review')));
      await settle(tester);

      final due = state.tasks.where(state.hasDueReview).toList();
      expect(due.length, 2);
      expect(find.text('Read a Book'), findsOneWidget);
      expect(find.text('Study for Exam'), findsOneWidget);
      expect(find.text('Exercise'), findsNothing);
    });

    testWidgets('reorder moves a task and keeps it in the list', (tester) async {
      final state = await pumpApp(tester, english: true);
      await goTab(tester, 'Tasks');

      final before = state.tasks.map((t) => t.en).toList();
      state.reorder(0, 3);
      await tester.pumpAndSettle();

      final after = state.tasks.map((t) => t.en).toList();
      expect(after, isNot(before));
      expect(after.first, before[1]);
      expect(after[2], before[0]);
      expect(find.text('Read a Book'), findsOneWidget);
    });
  });

  testWidgets('start review jumps home and runs the review duration', (tester) async {
    final state = await pumpApp(tester, english: true);
    await goTab(tester, 'Review');

    final firstDue = state.dueReviews.first;
    await tester.tap(find.text('Start review').first);
    await tester.pump();

    expect(state.tab, 0);
    expect(state.timer.running, isTrue);
    expect(state.timer.total, firstDue.minutes * 60);
    expect(state.timer.isReview, isTrue);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('Review: Read a Book'), findsOneWidget);

    await teardown(tester, state);
  });

  testWidgets('skip moves to the next unfinished task and resets the timer', (tester) async {
    final state = await pumpApp(tester, english: true);
    final first = state.current!;

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(state.current, isNot(first));
    expect(state.current!.en, 'Work on Project'); // تخطّى المكتملة
    expect(state.timer.isIdle, isTrue);
    expect(state.timer.total, 50 * 60);
    expect(find.text('50:00'), findsOneWidget);

    await teardown(tester, state);
  });

  testWidgets('theme and language toggles keep tasks and tab', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await pumpApp(tester, english: true);
    await goTab(tester, 'Tasks');
    final count = state.tasks.length;
    await goTab(tester, 'Home');

    await tester.tap(find.bySemanticsLabel('Toggle dark mode'));
    await tester.pumpAndSettle();
    expect(state.dark, isTrue);
    expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, Brightness.dark);

    await tester.tap(find.bySemanticsLabel('العربية'));
    await tester.pumpAndSettle();
    expect(state.isArabic, isTrue);
    expect(state.tasks.length, count);
    expect(Directionality.of(tester.element(find.byType(Scaffold).first)), TextDirection.rtl);
    expect(find.text('الرئيسية'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('English'));
    await tester.pumpAndSettle();
    expect(state.isArabic, isFalse);
    expect(state.tasks.length, count);

    handle.dispose();
  });

  testWidgets('persisted tasks, theme and language are restored', (tester) async {
    final seed = {
      'ff.dark': '1',
      'ff.lang': 'en',
      'ff.tasks': '[{"ar":"مهمة محفوظة","en":"Saved task","minutes":15,"done":false}]',
    };
    final state = await pumpApp(tester, seed: seed);

    expect(state.dark, isTrue);
    expect(state.isArabic, isFalse);
    expect(state.tasks.length, 1);
    expect(state.tasks.first.en, 'Saved task');
    expect(state.current!.en, 'Saved task');
    expect(find.text('15:00'), findsOneWidget);
  });

  testWidgets('review tasks are ordered by interval under a pinned interval bar',
      (tester) async {
    final state = await pumpApp(tester, english: true);
    await goTab(tester, 'Review');
    await tester.tap(find.descendant(of: find.byType(Segmented), matching: find.text('All')));
    await tester.pumpAndSettle();

    double y(String t) => tester.getTopLeft(find.text(t)).dy;

    // الفترات تصاعدياً: ١ يوم (Read) ← ٢ (Work) ← ٣ (Study)
    expect(y('Read a Book'), lessThan(y('Work on Project')));
    expect(y('Work on Project'), lessThan(y('Study for Exam')));
    // الشريط فوق المحتوى القابل للتمرير
    expect(y('Review intervals'), lessThan(y('Spaced repetition')));

    // يبقى ظاهراً بعد تمرير القائمة
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Review intervals'), findsOneWidget);

    await teardown(tester, state);
  });

  testWidgets('history shows the personal record for the selected range', (tester) async {
    final state = await pumpApp(tester, english: true);
    await goTab(tester, 'History');

    expect(find.text('Personal record'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget); // أسبوع: ٧ أيام (أطول من الأيام الحالية)

    await tester.tap(find.descendant(of: find.byType(Segmented), matching: find.text('Year')));
    await tester.pumpAndSettle();
    expect(find.text('34 days'), findsOneWidget);

    await teardown(tester, state);
  });

  testWidgets('every screen is drawn in code, with no bitmap images', (tester) async {
    final state = await pumpApp(tester, english: false);
    for (final tab in const ['المهام', 'المراجعة', 'السجل', 'الرئيسية']) {
      await goTab(tester, tab);
      expect(find.byType(Image), findsNothing, reason: 'bitmap image on $tab');
    }
    await teardown(tester, state);
  });
}
