import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/app_state.dart';
import 'package:focusflow/main.dart';

import 'app_test.dart' show pumpApp, goTab;

void main() {
  for (final lang in const ['ar', 'en']) {
    for (final dark in const [false, true]) {
      testWidgets('renders $lang ${dark ? 'dark' : 'light'} on every tab', (tester) async {
        final state = await pumpApp(tester, english: lang == 'en', dark: dark);
        expect(tester.takeException(), isNull);

        final scaffold = tester.element(find.byType(Scaffold).first);
        expect(Directionality.of(scaffold), lang == 'ar' ? TextDirection.rtl : TextDirection.ltr);
        expect(Theme.of(scaffold).brightness, dark ? Brightness.dark : Brightness.light);

        // أرقام هندية في العربية ولاتينية في الإنجليزية، بترتيب LTR داخل RTL.
        expect(find.text(lang == 'ar' ? '٣٠:٠٠' : '30:00'), findsOneWidget);

        for (final tab in const ['Tasks', 'Review', 'History']) {
          await goTab(tester, lang == 'ar' ? _arTab(tab) : tab);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('320px wide at 1.3 text scale overflows nothing', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final english in const [false, true]) {
      final state = await pumpApp(tester, english: english);
      expect(tester.takeException(), isNull);

      final tabs = english
          ? const ['Tasks', 'Review', 'History', 'Home']
          : const ['المهام', 'المراجعة', 'السجل', 'الرئيسية'];
      for (final tab in tabs) {
        await goTab(tester, tab);
        expect(tester.takeException(), isNull, reason: 'overflow on $tab (en=$english)');
      }

      // شاشة المهام بفلتر «المراجعة» أيضاً.
      await goTab(tester, english ? 'Tasks' : 'المهام');
      await tester.tap(find.text(english ? 'Review' : 'المراجعة').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      state.timer.pause();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });
}

String _arTab(String en) => switch (en) {
      'Tasks' => 'المهام',
      'Review' => 'المراجعة',
      _ => 'السجل',
    };
