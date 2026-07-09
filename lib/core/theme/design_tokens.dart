// design_tokens.dart
//
// Pocket Arcade — Design System (Flutter edition)
// Single Source of Truth cho Color, Typography, Spacing, Radius, Shadow.
// Mọi Widget CHỈ được dùng token ở đây, không hardcode màu/font/số trực tiếp.
// Triết lý: "Beautiful Simplicity" — tương phản cao, 1 accent chính, nhiều white space.

import 'package:flutter/material.dart';

// ============================================================
// Color Tokens
// ============================================================

class _Primitive {
  // nền tối / sáng
  static const ink950 = Color(0xFF0B0D12);
  static const ink900 = Color(0xFF13161D);
  static const ink800 = Color(0xFF1C202A);
  static const ink700 = Color(0xFF2A2F3B);
  static const mist100 = Color(0xFFF7F8FA);
  static const mist200 = Color(0xFFECEEF2);
  static const mist400 = Color(0xFFC7CBD4);
  static const slate500 = Color(0xFF6B7280);

  static const accent = Color(0xFF5B5FEF);
  static const accentDim = Color(0xFF4347C4);

  static const success = Color(0xFF34C759);
  static const warning = Color(0xFFFFB020);
  static const danger = Color(0xFFFF4D4F);
}

/// Semantic color tokens — dùng trực tiếp trong Widget.
/// Vì Flutter không có "dynamic Color theo brightness" như SwiftUI Color(light:dark:),
/// dùng AppColor.of(context) để lấy đúng bộ màu theo theme hiện tại.
class AppColor {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentPrimary;
  final Color accentPressed;
  final Color success;
  final Color warning;
  final Color danger;

  const AppColor._({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentPrimary,
    required this.accentPressed,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const light = AppColor._(
    background: _Primitive.mist100,
    surface: Colors.white,
    surfaceElevated: _Primitive.mist200,
    border: _Primitive.mist400,
    textPrimary: _Primitive.ink950,
    textSecondary: _Primitive.slate500,
    accentPrimary: _Primitive.accent,
    accentPressed: _Primitive.accentDim,
    success: _Primitive.success,
    warning: _Primitive.warning,
    danger: _Primitive.danger,
  );

  static const dark = AppColor._(
    background: _Primitive.ink950,
    surface: _Primitive.ink900,
    surfaceElevated: _Primitive.ink800,
    border: _Primitive.ink700,
    textPrimary: _Primitive.mist100,
    textSecondary: _Primitive.mist400,
    accentPrimary: _Primitive.accent,
    accentPressed: _Primitive.accentDim,
    success: _Primitive.success,
    warning: _Primitive.warning,
    danger: _Primitive.danger,
  );

  /// Dùng: AppColor.of(context).textPrimary
  static AppColor of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dark : light;
  }
}

// ============================================================
// Typography Tokens
// ============================================================

/// Flutter không có sẵn "SF Pro Rounded" cross-platform miễn phí như iOS.
/// Dùng font Google Fonts "Nunito" hoặc "Baloo 2" — cả 2 đều bo tròn, thân thiện,
/// đúng vibe Nintendo Switch, và chạy được cả iOS lẫn Android.
/// (thêm package `google_fonts` vào pubspec.yaml)
class AppFont {
  static const _fontFamily = 'Nunito'; // đổi thành GoogleFonts.nunito().fontFamily nếu dùng package google_fonts

  static const display = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w700,
  );

  static const title = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );

  static const headline = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const body = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const bodyBold = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  // Số (score, timer) dùng font monospace để các chữ số đều nhau, không "nhảy" khi đổi số
  static const numeric = TextStyle(
    fontFamily: 'RobotoMono', // hoặc dùng font monospace mặc định của platform
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );
}

// ============================================================
// Spacing Tokens (4pt grid) — giữ nguyên y hệt bản Swift
// ============================================================

class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

// ============================================================
// Radius Tokens
// ============================================================

class Radius {
  static const double sm = 8; // chip, tag
  static const double md = 14; // button
  static const double lg = 20; // card
  static const double xl = 28; // sheet, modal
  static const double pill = 999;
}

// Helper để dùng trực tiếp làm BorderRadius trong Widget
class AppRadius {
  static BorderRadius get sm => BorderRadius.circular(Radius.sm);
  static BorderRadius get md => BorderRadius.circular(Radius.md);
  static BorderRadius get lg => BorderRadius.circular(Radius.lg);
  static BorderRadius get xl => BorderRadius.circular(Radius.xl);
  static BorderRadius get pill => BorderRadius.circular(Radius.pill);
}

// ============================================================
// Shadow Tokens
// ============================================================

class AppShadow {
  static List<BoxShadow> card = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> floating = [
    BoxShadow(
      color: Colors.black.withOpacity(0.16),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

// ============================================================
// ThemeData — build sẵn cho MaterialApp, dùng token ở trên
// ============================================================

class AppTheme {
  static ThemeData light() => _buildTheme(AppColor.light, Brightness.light);
  static ThemeData dark() => _buildTheme(AppColor.dark, Brightness.dark);

  static ThemeData _buildTheme(AppColor colors, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accentPrimary,
        brightness: brightness,
        surface: colors.surface,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lg),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accentPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.xl,
            vertical: Spacing.md,
          ),
          textStyle: AppFont.bodyBold,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppFont.display.copyWith(color: colors.textPrimary),
        titleLarge: AppFont.title.copyWith(color: colors.textPrimary),
        titleMedium: AppFont.headline.copyWith(color: colors.textPrimary),
        bodyLarge: AppFont.body.copyWith(color: colors.textPrimary),
        bodyMedium: AppFont.body.copyWith(color: colors.textSecondary),
        labelSmall: AppFont.caption.copyWith(color: colors.textSecondary),
      ),
    );
  }
}
