import 'package:flutter/material.dart';

const String appTitle = 'Southsea Cinema & Arts Centre';

const Color cinemaBrand = Color(0xFF55BEDE);
const Color cinemaBrandLight = Color(0xFF7FCEE6);
const Color cinemaBrandDark = Color(0xFF3FB5D9);

const Color cinemaBackground = Color(0xFF1B1E28);
const Color cinemaFontWhite = Color(0xFFFFFFFF);
const Color cinemaFontMuted = Color(0xFF8A90A0);
const Color cinemaSurface = Color(0xFF242936);

const TextStyle cinemaHeaderStyle = TextStyle(
  color: cinemaFontWhite,
  fontSize: 18,
  fontWeight: FontWeight.bold,
);

extension CinemaColors on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;
  Color get cinemaCard =>
      _isDark ? cinemaSurface : Theme.of(this).colorScheme.surfaceContainer;
  Color get cinemaText =>
      _isDark ? cinemaFontWhite : Theme.of(this).colorScheme.onSurface;
  Color get cinemaMutedText =>
      _isDark ? cinemaFontMuted : Theme.of(this).colorScheme.onSurfaceVariant;
  Color get cinemaAccent =>
      _isDark ? cinemaBrandLight : Theme.of(this).colorScheme.primary;
}
