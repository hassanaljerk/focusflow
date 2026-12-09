import 'package:flutter/material.dart';

/// أسماء عائلات الخطوط (معرّفة في pubspec.yaml)
const String kUi = 'Plex'; // IBM Plex Sans Arabic: واجهة دقيقة ومقروءة
const String kDisplay = 'Kufi'; // Reem Kufi: عناوين وأرقام المؤقت

/// ألوان التطبيق للوضعين. تُقرأ عبر context.pal
/// وتتحول بينهما بسلاسة لأن Palette يعرّف lerp.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.bgTop,
    required this.bgBottom,
    required this.surface,
    required this.surfaceHi,
    required this.line,
    required this.ink,
    required this.muted,
    required this.brand,
    required this.brandAlt,
    required this.brandSoft,
    required this.onBrand,
    required this.onDanger,
    required this.danger,
    required this.warn,
    required this.ok,
  });

  final Color bg;

  /// طرفا خلفية الشاشة المتدرّجة (من الأعلى إلى الأسفل)
  final Color bgTop;
  final Color bgBottom;

  final Color surface;
  final Color surfaceHi;
  final Color line;
  final Color ink;
  final Color muted;
  final Color brand;

  /// الطرف الثاني لتدرّج العلامة (أزرار وشرائح)
  final Color brandAlt;

  final Color brandSoft;
  final Color onBrand;
  final Color onDanger;
  final Color danger;
  final Color warn;
  final Color ok;

  /// نهاري: «ورق ليلكي»
  static const Palette light = Palette(
    bg: Color(0xFFF6F3FB),
    bgTop: Color(0xFFE6E0FA),
    bgBottom: Color(0xFFF6F3FB),
    surface: Color(0xFFFFFFFF),
    surfaceHi: Color(0xFFEFEAFA),
    line: Color(0xFFE3DDF1),
    ink: Color(0xFF1D1738),
    muted: Color(0xFF6B648D),
    brand: Color(0xFF5B3FD9),
    brandAlt: Color(0xFF8A6CF5),
    brandSoft: Color(0xFFECE7FB),
    onBrand: Color(0xFFFFFFFF),
    onDanger: Color(0xFFFFFFFF),
    danger: Color(0xFFD33A40),
    warn: Color(0xFFB86E08),
    ok: Color(0xFF2B9156),
  );

  /// ليلي: «منتصف الليل»
  static const Palette dark = Palette(
    bg: Color(0xFF0B0A14),
    bgTop: Color(0xFF171330),
    bgBottom: Color(0xFF0B0A14),
    surface: Color(0xFF13111F),
    surfaceHi: Color(0xFF1C1932),
    line: Color(0xFF2A2646),
    ink: Color(0xFFECEAF7),
    muted: Color(0xFF9490B8),
    brand: Color(0xFF8B72FF),
    brandAlt: Color(0xFFA78BFF),
    brandSoft: Color(0xFF241F46),
    onBrand: Color(0xFF0B0A14),
    onDanger: Color(0xFF0B0A14),
    danger: Color(0xFFFF6B70),
    warn: Color(0xFFF2A93B),
    ok: Color(0xFF47C77D),
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      bg: l(bg, other.bg),
      bgTop: l(bgTop, other.bgTop),
      bgBottom: l(bgBottom, other.bgBottom),
      surface: l(surface, other.surface),
      surfaceHi: l(surfaceHi, other.surfaceHi),
      line: l(line, other.line),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      brand: l(brand, other.brand),
      brandAlt: l(brandAlt, other.brandAlt),
      brandSoft: l(brandSoft, other.brandSoft),
      onBrand: l(onBrand, other.onBrand),
      onDanger: l(onDanger, other.onDanger),
      danger: l(danger, other.danger),
      warn: l(warn, other.warn),
      ok: l(ok, other.ok),
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get pal => Theme.of(this).extension<Palette>()!;
}

/// لون بشفافية (بدون withOpacity لتجنّب التحذيرات بين إصدارات Flutter)
Color tint(Color c, [double a = .12]) => c.withAlpha((a * 255).round());

/// تدرّج العلامة: من brand إلى brandAlt. يتبع الاتجاه تلقائياً (RTL/LTR).
LinearGradient brandGradient(Palette p) => LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: [p.brand, p.brandAlt],
    );

/// ظل ملوّن خفيف تحت الأزرار والعناصر البارزة.
List<BoxShadow> brandShadow(
  Palette p, {
  double alpha = .32,
  double blur = 16,
  double dy = 6,
}) =>
    [
      BoxShadow(
        color: p.brand.withAlpha((alpha * 255).round()),
        blurRadius: blur,
        offset: Offset(0, dy),
      ),
    ];

/// ظل البطاقات الناعم: ليلكي خفيف نهاراً وأسود أعمق ليلاً.
List<BoxShadow> cardShadow(BuildContext context, Palette p) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(
      color: dark ? const Color(0x59000000) : p.brand.withAlpha(18),
      blurRadius: dark ? 24 : 18,
      offset: const Offset(0, 6),
    ),
  ];
}

/// نص الواجهة. لا نستخدم letterSpacing أبداً: التباعد يكسر وصل الحروف العربية.
TextStyle uiText(
  Color color,
  double size, {
  FontWeight weight = FontWeight.w500,
  double height = 1.45,
}) =>
    TextStyle(
      fontFamily: kUi,
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: height,
    );

/// نص العناوين والأرقام الكبيرة (خط كوفي متغيّر الوزن)
TextStyle displayText(
  Color color,
  double size, {
  double weight = 600,
  double height = 1.15,
}) =>
    TextStyle(
      fontFamily: kDisplay,
      color: color,
      fontSize: size,
      height: height,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weight)],
    );

ThemeData buildTheme(Palette p, Brightness b) {
  final base = ColorScheme.fromSeed(seedColor: p.brand, brightness: b);
  final scheme = base.copyWith(
    primary: p.brand,
    onPrimary: p.onBrand,
    surface: p.surface,
    onSurface: p.ink,
    outline: p.line,
    error: p.danger,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    fontFamily: kUi,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: <ThemeExtension<dynamic>>[p],
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.brand,
      selectionColor: tint(p.brand, .3),
      selectionHandleColor: p.brand,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: p.line,
    ),
  );
}
