# FocusFlow — واجهات Flutter

تطبيق واجهات (UI) لتطبيق تركيز ومهام، مبني بـ Flutter.

## المحتويات
- `lib/main.dart` — نقطة التشغيل الرئيسية.
- `lib/main_preview.dart` — نقطة تشغيل للمعاينة فقط.
- `lib/focusflow/`
  - `ff_theme.dart` — الألوان والوضع الفاتح/الداكن.
  - `ff_widgets.dart` — المكوّنات المشتركة (بطاقات، أزرار، شريط سفلي، حلقات تقدّم).
  - `ff_screens.dart` — الشاشات: Home, Tasks, Review, History.
  - `focusflow_shell.dart` — الهيكل الذي يربط الشاشات مع التنقل السفلي.

## التشغيل محلياً
المستودع يحتوي على كود `lib/` فقط، لذلك أنشئ مشروع Flutter أولاً:

```bash
flutter create . --project-name focusflow_app --platforms=android,web
flutter pub get
flutter run
```

## معاينة الواجهات
- **متصفح:** تُبنى نسخة الويب وتُنشر تلقائياً على GitHub Pages عند كل دفع إلى `main`
  عبر `.github/workflows/web_preview.yml`.
- **أندرويد:** يُبنى ملف APK عبر `.github/workflows/build_apk.yml`
  ويُحمَّل من تبويب Actions ← Artifacts ← `focusflow-release-apk`.

## ملاحظات
- البيانات (المهام والإحصاءات) تجريبية في الذاكرة، وليست متصلة بقاعدة بيانات.
- المؤقّت يعمل أثناء فتح التطبيق فقط.
- هذا نموذج واجهات وليس بديلاً جاهزاً للإنتاج.
