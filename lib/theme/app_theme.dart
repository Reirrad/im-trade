import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:material_ui/material_ui.dart';

class AppTheme {
  // IM Trade visual system inspired by KPMIM's institutional maroon, blue and warm neutral palette.
  static const Color kpmMaroon = Color(0xFF7A1F2B);
  static const Color kpmMaroonDark = Color(0xFF56131D);
  static const Color kpmRed = Color(0xFF9B2736);
  static const Color kpmBlue = Color(0xFF234E78);
  static const Color kpmBlueDark = Color(0xFF183A5A);
  static const Color kpmBrown = Color(0xFF805A43);
  static const Color kpmGold = Color(0xFFC49A3A);
  static const Color goldDark = Color(0xFF8B6A22);

  static const Color maroonSoft = Color(0xFFF7E8EB);
  static const Color blueSoft = Color(0xFFEAF1F7);
  static const Color brownSoft = Color(0xFFF2EAE5);
  static const Color goldSoft = Color(0xFFF8F1DC);
  static const Color redSoft = Color(0xFFFBEAEC);

  static const Color background = Color(0xFFF3EFEA);
  static const Color surface = Color(0xFFFFFCF8);
  static const Color surfaceMuted = Color(0xFFECE6E0);
  static const Color border = Color(0xFFDCCFC6);
  static const Color textPrimary = Color(0xFF2B2522);
  static const Color textSecondary = Color(0xFF756963);

  static const Color success = Color(0xFF3F7757);
  static const Color warning = Color(0xFF9A6D20);
  static const Color danger = Color(0xFFB23A46);

  // Backward-compatible aliases used by existing screens.
  static const Color navy = kpmBlueDark;
  static const Color navyDark = kpmMaroonDark;
  static const Color teal = kpmBlue;
  static const Color amber = kpmBrown;
  static const Color tealSoft = blueSoft;
  static const Color tealBorder = Color(0xFFC7D7E6);
  static const Color goldBorder = Color(0xFFE6D6A8);
  static const Color primaryBackground = background;
  static const Color secondarySageGreen = kpmMaroon;
  static const Color accentSoftOrange = kpmGold;
  static const Color adminPrimary = kpmMaroon;
  static const Color adminSecondary = kpmBlue;
  static const Color adminBackground = background;

  static ThemeData get lightTheme {
    const scheme = ColorScheme.light(
      primary: kpmMaroon,
      onPrimary: Colors.white,
      secondary: kpmBlue,
      onSecondary: Colors.white,
      tertiary: kpmGold,
      error: danger,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      outline: border,
      outlineVariant: border,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      // Native look: Cupertino page transitions, bounce scrolling, chevron back
      // button, San Francisco system font on Apple devices and no ink ripples.
      platform: TargetPlatform.iOS,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.black.withValues(alpha: 0.04),
      cupertinoOverrideTheme: const CupertinoThemeData(primaryColor: kpmMaroon),
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge: const TextStyle(
          color: textPrimary,
          fontSize: 32,
          height: 1.15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineMedium: const TextStyle(
          color: textPrimary,
          fontSize: 26,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: const TextStyle(
          color: textPrimary,
          fontSize: 20,
          height: 1.25,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        titleMedium: const TextStyle(
          color: textPrimary,
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        bodyLarge: const TextStyle(
          color: textPrimary,
          fontSize: 16,
          height: 1.45,
        ),
        bodyMedium: const TextStyle(
          color: textPrimary,
          fontSize: 14,
          height: 1.45,
        ),
        bodySmall: const TextStyle(
          color: textSecondary,
          fontSize: 12,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: kpmMaroon,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border, width: 0.6),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 0.6,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: Color(0xFF9B9089)),
        floatingLabelStyle: const TextStyle(
          color: kpmMaroon,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 0.6),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 0.6),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kpmMaroon, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 0.8),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kpmMaroon,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD1C6C0),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: kpmMaroon,
          side: const BorderSide(color: border, width: 0.8),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: kpmMaroon,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: kpmMaroon,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: StadiumBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 56,
        backgroundColor: kpmMaroonDark,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFFC9B6BB),
            fontSize: 10,
            height: 1.1,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 23,
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFFC9B6BB),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: brownSoft,
        selectedColor: maroonSoft,
        side: const BorderSide(color: border, width: 0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          color: textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: kpmMaroonDark,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: const Color(0x33000000),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: const Color(0x33000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border, width: 0.6),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? kpmMaroon
              : const Color(0xFFD9D2CC),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: kpmMaroon,
      ),
    );
  }
}
