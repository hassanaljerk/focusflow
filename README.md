# FocusFlow

تطبيق Flutter عربي أولاً (RTL) مع وضع ليلي وإنجليزية احتياطية.

## التشغيل
```
flutter create focusflow
# انسخ lib و assets و pubspec.yaml من الأرشيف فوق المشروع
flutter pub get
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
```

## البنية
- lib/core/palette.dart: ألوان الوضعين والخطوط
- lib/core/strings.dart: كل النصوص + الأرقام الهندية + صيغ المثنى والجمع
- lib/core/app_state.dart: الحالة (الوضع الليلي، اللغة، المؤقت، المهام)
- lib/core/widgets.dart: المكونات المشتركة
- lib/core/art.dart: رسوم مرسومة بالكود (تقويم + ساعة، ساعة صغيرة)
- lib/screens/: الشاشات الأربع

## الأصول والتراخيص
- كل الرسوم في الواجهة مرسومة بالكود (`CustomPainter`)؛ لا تُستخدم أي صور نقطية.
- `assets/images/` (Fluent UI Emoji 3D، MIT) محفوظ على القرص لكنه غير مُضمَّن في الحزمة.
- الأيقونات: Material Icons المدمجة في Flutter.
- الخطوط: IBM Plex Sans Arabic وReem Kufi (OFL)
