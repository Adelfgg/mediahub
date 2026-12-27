import 'package:flutter/cupertino.dart';

abstract final class AppTheme {
  static const Color iosBlueDark = Color(0xFF0A84FF);
  static const Color iosBlueLight = Color(0xFF007AFF);

  static CupertinoThemeData iosDark() {
    return const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: iosBlueDark,
      primaryContrastingColor: CupertinoColors.white,
      scaffoldBackgroundColor: Color(0xFF000000),
      barBackgroundColor: Color(0xCC161618),
      textTheme: CupertinoTextThemeData(
        primaryColor: iosBlueDark,
        textStyle: TextStyle(
          fontFamily: '.SF Pro Text',
          color: CupertinoColors.white,
          fontSize: 16,
          letterSpacing: -0.32,
        ),
        navLargeTitleTextStyle: TextStyle(
          fontFamily: '.SF Pro Display',
          color: CupertinoColors.white,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.37,
        ),
        navTitleTextStyle: TextStyle(
          fontFamily: '.SF Pro Text',
          color: CupertinoColors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
        ),
      ),
    );
  }

  static CupertinoThemeData iosLight() {
    return const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: iosBlueLight,
      primaryContrastingColor: CupertinoColors.white,
      scaffoldBackgroundColor: Color(0xFFF2F2F7),
      barBackgroundColor: Color(0xCCF9F9F9),
      textTheme: CupertinoTextThemeData(
        primaryColor: iosBlueLight,
        textStyle: TextStyle(
          fontFamily: '.SF Pro Text',
          color: CupertinoColors.black,
          fontSize: 16,
          letterSpacing: -0.32,
        ),
        navLargeTitleTextStyle: TextStyle(
          fontFamily: '.SF Pro Display',
          color: CupertinoColors.black,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.37,
        ),
        navTitleTextStyle: TextStyle(
          fontFamily: '.SF Pro Text',
          color: CupertinoColors.black,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
        ),
      ),
    );
  }

  /// Semantic grouped card surface matching iOS Settings / Apple Music.
  static Color groupedSurface(BuildContext context) {
    return CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
  }

  /// Semantic elevated control fill matching iOS search fields & pills.
  static Color tertiaryFill(BuildContext context) {
    return CupertinoColors.tertiarySystemFill.resolveFrom(context);
  }

  /// Hairline iOS 0.5pt separator.
  static Color separator(BuildContext context) {
    return CupertinoColors.separator.resolveFrom(context);
  }

  /// Primary semantic label.
  static Color label(BuildContext context) {
    return CupertinoColors.label.resolveFrom(context);
  }

  /// Secondary muted iOS label.
  static Color secondaryLabel(BuildContext context) {
    return CupertinoColors.secondaryLabel.resolveFrom(context);
  }
}
