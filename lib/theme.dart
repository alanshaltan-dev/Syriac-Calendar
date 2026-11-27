import 'package:flutter/material.dart';

/// Colours taken from the printed calendar: deep church red, icon gold,
/// and the warm orange / teal watercolour background.
const churchRed = Color(0xFF9E1B32);
const iconGold = Color(0xFFC9962B);
const feastPink = Color(0xFFD81B60);
const fastTeal = Color(0xFF1E8C93);
const sundayRed = Color(0xFFE53935);

ThemeData buildTheme(Brightness b) {
  final scheme = ColorScheme.fromSeed(
    seedColor: churchRed,
    brightness: b,
    secondary: iconGold,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        b == Brightness.light ? const Color(0xFFFFF8EE) : scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: b == Brightness.light ? churchRed : scheme.surface,
      foregroundColor: b == Brightness.light ? Colors.white : scheme.onSurface,
      centerTitle: true,
    ),
    cardTheme: const CardThemeData(
      elevation: 0.5,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
  );
}

/// A small Latin cross, used to mark fasting days.
class FastCross extends StatelessWidget {
  final double size;
  final Color color;
  const FastCross({super.key, this.size = 12, this.color = fastTeal});

  @override
  Widget build(BuildContext context) {
    final bar = size * 0.2;
    return SizedBox(
      width: size * 0.75,
      height: size,
      child: Stack(
        children: [
          // upright
          Positioned(
            left: (size * 0.75 - bar) / 2,
            top: 0,
            width: bar,
            height: size,
            child: DecoratedBox(
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(bar / 2))),
          ),
          // crossbar
          Positioned(
            left: 0,
            top: size * 0.28,
            width: size * 0.75,
            height: bar,
            child: DecoratedBox(
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(bar / 2))),
          ),
        ],
      ),
    );
  }
}
