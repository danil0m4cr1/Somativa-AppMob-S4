import 'package:flutter/material.dart';

class MF {
  static const bg = Color(0xFF080808);
  static const header = Color(0xFF080808);
  static const menu = Color(0xFF101010);
  static const card = Color(0xFF191919);
  static const input = Color(0xFF141414);
  static const border = Color(0xFF292929);
  static const borderFav = Color(0xFF343434);
  static const favBtn = Color(0xFF171717);
  static const headerBorder = Color(0x12FFFFFF);

  static const red = Color(0xFFE50914);
  static const redDark = Color(0xFFBD0710);
  static const redFav = Color(0xFFFF3440);
  static const redFavBorder = Color(0xFF76232A);
  static const gold = Color(0xFFFFC857);

  static const text = Color(0xFFF5F5F5);
  static const textSoft = Color(0xFFC2C2C2);
  static const textMeta = Color(0xFFC5C5C5);
  static const textNav = Color(0xFFBCBCBC);
  static const muted = Color(0xFF999999);
  static const mutedDark = Color(0xFF888888);
  static const mutedDarker = Color(0xFF555555);

  static const authBg = Color(0xFF030712);
  static const authField = Color(0xFF111827);
  static const authBorder = Color(0xFF374151);
  static const authLabel = Color(0xFFE5E7EB);
  static const authMuted = Color(0xFF9CA3AF);
  static const authHint = Color(0xFF6B7280);
  static const authBtn = Color(0xFFDC2626);
  static const authBtnHover = Color(0xFFB91C1C);
  static const authLink = Color(0xFFEF4444);
  static const authError = Color(0xFFF87171);

  static ThemeData theme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: red,
        secondary: red,
        surface: bg,
        error: authError,
      ),
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: red),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF1F1F1F),
        contentTextStyle: TextStyle(color: text),
        behavior: SnackBarBehavior.floating,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: menu,
        indicatorColor: Colors.transparent,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: s.contains(WidgetState.selected) ? Colors.white : mutedDark,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? red : mutedDark,
            )),
      ),
    );
  }
}
