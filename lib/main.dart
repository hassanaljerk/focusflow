import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/palette.dart';
import 'core/strings.dart';
import 'core/widgets.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/review_screen.dart';
import 'screens/tasks_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await PrefsStore.open();
  runApp(FocusFlowApp(state: AppState(store: store)));
}

class FocusFlowApp extends StatefulWidget {
  const FocusFlowApp({super.key, this.state, this.builder});

  /// يُمرَّر في الاختبارات بحالة معزولة (تخزين في الذاكرة وساعة قابلة للتحكم).
  final AppState? state;

  /// يُمرَّر في الاختبارات لفرض مقياس نص كبير بلا الاعتماد على إعدادات النظام.
  final TransitionBuilder? builder;

  @override
  State<FocusFlowApp> createState() => _FocusFlowAppState();
}

class _FocusFlowAppState extends State<FocusFlowApp> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldMessengerState> _messenger = GlobalKey<ScaffoldMessengerState>();
  late final AppState _state = widget.state ?? AppState();
  late final bool _ownsState = widget.state == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.timer.onFinish = _onTimerFinished;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.timer.onFinish = null;
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  /// المؤقّت يعتمد على لحظة انتهاء مخزّنة، فمجرد إعادة الحساب عند العودة
  /// من الخلفية يكفي لتصحيح الوقت.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _state.timer.sync();
  }

  void _onTimerFinished() {
    HapticFeedback.vibrate();
    SystemSound.play(SystemSoundType.alert);
    final ctx = _messenger.currentContext;
    if (ctx == null) return;
    _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(S.of(ctx).timerDone),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final dark = _state.dark;
          return MaterialApp(
            title: 'FocusFlow',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: _messenger,
            locale: _state.locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildTheme(Palette.light, Brightness.light),
            darkTheme: buildTheme(Palette.dark, Brightness.dark),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            themeAnimationDuration: const Duration(milliseconds: 420),
            themeAnimationCurve: Curves.easeInOut,
            builder: widget.builder,
            home: const Shell(),
          );
        },
      ),
    );
  }
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const List<Widget> _pages = [
    HomeScreen(),
    TasksScreen(),
    ReviewScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = context.pal;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: app.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: app.dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: p.bg,
        systemNavigationBarIconBrightness: app.dark ? Brightness.light : Brightness.dark,
      ),
    );
    return Container(
      // خلفية متدرّجة ثابتة خلف كل الشاشات (على طريقة المشروع الأول)
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.bgTop, p.bgBottom],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: motion(context, 260),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
            child: KeyedSubtree(
              key: ValueKey<int>(app.tab),
              child: _pages[app.tab],
            ),
          ),
        ),
        bottomNavigationBar: const _NavBar(),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final p = context.pal;

    final due = app.dueReviews.length;
    final items = <(IconData, IconData, String, int)>[
      (Icons.home_outlined, Icons.home, s.navHome, 0),
      (Icons.check_box_outlined, Icons.check_box, s.navTasks, 0),
      (
        Icons.autorenew,
        Icons.autorenew,
        s.navReview,
        due
      ),
      (Icons.bar_chart, Icons.bar_chart, s.navHistory, 0),
    ];

    return SafeArea(
      top: false,
      // شريط عائم بزوايا مستديرة وظل ناعم، تظهر خلفه الخلفية المتدرّجة
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 12),
        child: Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: p.line),
            boxShadow: cardShadow(context, p),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 6),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Pressable(
                      scale: .94,
                      onTap: () => app.setTab(i),
                      semanticLabel: items[i].$3,
                      child: SizedBox(
                        height: 58,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: motion(context, 260),
                              curve: Curves.easeOutCubic,
                              width: app.tab == i ? 58 : 34,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: app.tab == i ? p.brandSoft : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    app.tab == i ? items[i].$2 : items[i].$1,
                                    size: 24,
                                    color: app.tab == i ? p.brand : p.muted,
                                  ),
                                  if (items[i].$4 > 0)
                                    PositionedDirectional(
                                      top: -7,
                                      end: -9,
                                      child: CountBadge(s.d(items[i].$4)),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            AnimatedDefaultTextStyle(
                              duration: motion(context, 200),
                              style: uiText(
                                app.tab == i ? p.brand : p.muted,
                                12,
                                weight: app.tab == i ? FontWeight.w700 : FontWeight.w500,
                                height: 1.2,
                              ),
                              child: Text(
                                items[i].$3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
