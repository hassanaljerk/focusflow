import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'core/app_state.dart';
import 'core/palette.dart';
import 'core/strings.dart';
import 'core/widgets.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/review_screen.dart';
import 'screens/tasks_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FocusFlowApp());
}

class FocusFlowApp extends StatefulWidget {
  const FocusFlowApp({super.key});

  @override
  State<FocusFlowApp> createState() => _FocusFlowAppState();
}

class _FocusFlowAppState extends State<FocusFlowApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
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
    return Scaffold(
      backgroundColor: p.bg,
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

    final items = <(IconData, IconData, String, int)>[
      (PhosphorIconsRegular.house, PhosphorIconsFill.house, s.navHome, 0),
      (PhosphorIconsRegular.checkSquare, PhosphorIconsFill.checkSquare, s.navTasks, 0),
      (
        PhosphorIconsRegular.arrowsClockwise,
        PhosphorIconsBold.arrowsClockwise,
        s.navReview,
        app.reviews.where((r) => r.due).length + 1
      ),
      (PhosphorIconsRegular.chartBar, PhosphorIconsFill.chartBar, s.navHistory, 0),
    ];

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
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
                                PhosphorIcon(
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
                            child: Text(items[i].$3),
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
    );
  }
}
