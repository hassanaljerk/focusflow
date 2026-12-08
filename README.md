# FocusFlow — واجهات Flutter

تطبيق واجهات (UI) لتركيز ومهام، مبني بـ Flutter.

## المحتويات
- `lib/main.dart` — النسخة الحالية: ملف واحد مستقل يحتوي كل الشاشات والألوان والمكوّنات.
- `lib/main_preview.dart` — نقطة تشغيل للمعاينة فقط.
- `lib/focusflow/` — النسخة المعيارية السابقة (مقسّمة إلى وحدات)، محفوظة للمرجع فقط
  ولم تعد مستوردة من `main.dart`.

## التشغيل محلياً
المستودع يحتوي على كود `lib/` فقط، لذلك أنشئ مشروع Flutter أولاً:

```bash
flutter create . --project-name focusflow_app --platforms=android,web
flutter pub get
flutter run
```

أو للمعاينة على الشبكة المحلية:

```bash
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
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
