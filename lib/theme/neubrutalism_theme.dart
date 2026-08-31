import 'package:flutter/material.dart';

class NeuThemeExtension extends ThemeExtension<NeuThemeExtension> {
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color purple;
  final Color blue;
  final Color pink;
  final Color background;
  final Color surface;
  final Color text;
  final Color border;

  const NeuThemeExtension({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.purple,
    required this.blue,
    required this.pink,
    required this.background,
    required this.surface,
    required this.text,
    required this.border,
  });

  @override
  ThemeExtension<NeuThemeExtension> copyWith({
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? purple,
    Color? blue,
    Color? pink,
    Color? background,
    Color? surface,
    Color? text,
    Color? border,
  }) {
    return NeuThemeExtension(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      purple: purple ?? this.purple,
      blue: blue ?? this.blue,
      pink: pink ?? this.pink,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      text: text ?? this.text,
      border: border ?? this.border,
    );
  }

  @override
  ThemeExtension<NeuThemeExtension> lerp(ThemeExtension<NeuThemeExtension>? other, double t) {
    if (other is! NeuThemeExtension) return this;
    return NeuThemeExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      purple: Color.lerp(purple, other.purple, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      pink: Color.lerp(pink, other.pink, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      text: Color.lerp(text, other.text, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

class NeuTheme {
  // Vibrant Neubrutalism Light Colors
  static const Color _lightPrimary = Color(0xFF88D66C);
  static const Color _lightSecondary = Color(0xFFFFD93D);
  static const Color _lightAccent = Color(0xFFFF6B6B);
  static const Color _lightPurple = Color(0xFFBB9CFF);
  static const Color _lightBlue = Color(0xFF6EC6FF);
  static const Color _lightPink = Color(0xFFFF9ECD);
  static const Color _lightBackground = Color(0xFFF5F0E8);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightText = Color(0xFF1A1A2E);
  static const Color _lightBorder = Color(0xFF1A1A2E);

  // Vibrant Neubrutalism Dark Colors (Cyberpunk/Neon vibe)
  static const Color _darkPrimary = Color(0xFF72C785);
  static const Color _darkSecondary = Color(0xFFE2C464);
  static const Color _darkAccent = Color(0xFFE87A7A);
  static const Color _darkPurple = Color(0xFFB392F0);
  static const Color _darkBlue = Color(0xFF73B4E3);
  static const Color _darkPink = Color(0xFFF094C4);
  static const Color _darkBackground = Color(0xFF242424);
  static const Color _darkSurface = Color(0xFF323232);
  static const Color _darkText = Color(0xFFF0F0F0);
  static const Color _darkBorder = Color(0xFF080808);

  static const double borderWidth = 3.0;
  static const Offset shadowOffset = Offset(4, 4);
  static const Offset shadowOffsetLarge = Offset(6, 6);

  static NeuThemeExtension of(BuildContext context) {
    return Theme.of(context).extension<NeuThemeExtension>()!;
  }

  static BoxDecoration neuDecoration(
    BuildContext context, {
    Color? color,
    Offset? offset,
  }) {
    final theme = of(context);
    return BoxDecoration(
      color: color ?? theme.surface,
      border: Border.all(color: theme.border, width: borderWidth),
      boxShadow: [
        BoxShadow(
          color: theme.border,
          offset: offset ?? shadowOffset,
        ),
      ],
    );
  }

  static final NeuThemeExtension lightThemeExtension = const NeuThemeExtension(
    primary: _lightPrimary,
    secondary: _lightSecondary,
    accent: _lightAccent,
    purple: _lightPurple,
    blue: _lightBlue,
    pink: _lightPink,
    background: _lightBackground,
    surface: _lightSurface,
    text: _lightText,
    border: _lightBorder,
  );

  static final NeuThemeExtension darkThemeExtension = const NeuThemeExtension(
    primary: _darkPrimary,
    secondary: _darkSecondary,
    accent: _darkAccent,
    purple: _darkPurple,
    blue: _darkBlue,
    pink: _darkPink,
    background: _darkBackground,
    surface: _darkSurface,
    text: _darkText,
    border: _darkBorder,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightBackground,
      primaryColor: _lightPrimary,
      colorScheme: const ColorScheme.light(
        primary: _lightPrimary,
        secondary: _lightSecondary,
        error: _lightAccent,
        surface: _lightSurface,
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: _lightText, fontWeight: FontWeight.w900, fontSize: 36),
        displayMedium: TextStyle(color: _lightText, fontWeight: FontWeight.w800, fontSize: 28),
        titleLarge: TextStyle(color: _lightText, fontWeight: FontWeight.w900, fontSize: 22),
        titleMedium: TextStyle(color: _lightText, fontWeight: FontWeight.w800, fontSize: 18),
        bodyLarge: TextStyle(color: _lightText, fontWeight: FontWeight.w600, fontSize: 16),
        bodyMedium: TextStyle(color: _lightText, fontWeight: FontWeight.w500, fontSize: 14),
        labelLarge: TextStyle(color: _lightText, fontWeight: FontWeight.w900, fontSize: 16),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _lightPrimary,
        foregroundColor: _lightText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: _lightText,
          fontWeight: FontWeight.w900,
          fontSize: 24,
          fontFamily: 'Roboto',
        ),
      ),
      extensions: [lightThemeExtension],
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkBackground,
      primaryColor: _darkPrimary,
      colorScheme: const ColorScheme.dark(
        primary: _darkPrimary,
        secondary: _darkSecondary,
        error: _darkAccent,
        surface: _darkSurface,
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: _darkText, fontWeight: FontWeight.w900, fontSize: 36),
        displayMedium: TextStyle(color: _darkText, fontWeight: FontWeight.w800, fontSize: 28),
        titleLarge: TextStyle(color: _darkText, fontWeight: FontWeight.w900, fontSize: 22),
        titleMedium: TextStyle(color: _darkText, fontWeight: FontWeight.w800, fontSize: 18),
        bodyLarge: TextStyle(color: _darkText, fontWeight: FontWeight.w600, fontSize: 16),
        bodyMedium: TextStyle(color: _darkText, fontWeight: FontWeight.w500, fontSize: 14),
        labelLarge: TextStyle(color: _darkText, fontWeight: FontWeight.w900, fontSize: 16),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkPrimary,
        foregroundColor: _darkBorder,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: _darkBorder,
          fontWeight: FontWeight.w900,
          fontSize: 24,
          fontFamily: 'Roboto',
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: _darkBackground,
        hourMinuteTextColor: _darkText,
        hourMinuteColor: _darkSurface,
        dayPeriodTextColor: _darkText,
        dayPeriodColor: _darkSurface,
        dialHandColor: _darkPrimary,
        dialBackgroundColor: _darkSurface,
        dialTextColor: _darkText,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: _darkBackground,
        headerBackgroundColor: _darkPrimary,
        headerForegroundColor: _darkBorder,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _darkBorder; // Text color when selected
          }
          return _darkText; // Default text color
        }),
        todayForegroundColor: WidgetStateProperty.all(_darkPrimary),
      ),
      extensions: [darkThemeExtension],
    );
  }
}
