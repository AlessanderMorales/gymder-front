import 'package:flutter/material.dart';

/// Paleta de Its Gymtastic.
class AppColors {
  static const navy = Color(0xFF0B1F3A);
  static const lima = Color(0xFFB6F23A);
  static const cian = Color(0xFF22D3EE);
  static const gris = Color(0xFFE5E9F0);
  static const grisAzul = Color(0xFF5B6B82);
  static const blanco = Color(0xFFFFFFFF);
  static const error = Color(0xFFD64545);
  static const foto = Color(0xFF33496A);
  static const limaSuave = Color(0xFFF7FBEA);
}

class AppTheme {
  static ThemeData get light {
    const radius12 = BorderRadius.all(Radius.circular(12));
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColors.blanco,
      colorScheme: const ColorScheme.light(
        primary: AppColors.navy,
        onPrimary: AppColors.blanco,
        secondary: AppColors.lima,
        onSecondary: AppColors.navy,
        tertiary: AppColors.cian,
        surface: AppColors.blanco,
        onSurface: AppColors.navy,
        error: AppColors.error,
        outline: AppColors.gris,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: AppColors.navy, displayColor: AppColors.navy).copyWith(
            headlineMedium: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.5, color: AppColors.navy),
            titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3, color: AppColors.navy),
            titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.navy),
            bodyLarge: const TextStyle(fontSize: 16, color: AppColors.navy),
            bodyMedium: const TextStyle(fontSize: 15, color: AppColors.navy),
            bodySmall: const TextStyle(fontSize: 13, color: AppColors.grisAzul),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.blanco,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.navy, fontFamily: 'Inter'),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.blanco,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: AppColors.gris)),
        enabledBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: AppColors.gris)),
        focusedBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: AppColors.cian, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: AppColors.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: AppColors.error, width: 2)),
        hintStyle: TextStyle(color: AppColors.grisAzul),
      ),
      sliderTheme: const SliderThemeData(activeTrackColor: AppColors.navy, thumbColor: AppColors.navy, inactiveTrackColor: AppColors.gris),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.navy : null),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.lima : AppColors.gris),
        thumbColor: WidgetStateProperty.all(AppColors.blanco),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.gris, thickness: 1, space: 1),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.navy,
        contentTextStyle: TextStyle(color: AppColors.blanco, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius12),
      ),
    );
  }
}
