import 'package:flutter/material.dart';

// Material 3 ColorScheme basado en rojo existente y grises suaves.
// Ajustable posteriormente si se agregan modos oscuro/claro.
const Color _brandRed = Color(0xFFE53935); // rojo principal
const Color _brandRedDark = Color(0xFFB71C1C);
// Eliminado _neutralBackground (ya no se usa tras remover background/onBackground)

final ColorScheme lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: _brandRed,
  onPrimary: Colors.white,
  primaryContainer: const Color(0xFFFFCDD2),
  onPrimaryContainer: _brandRedDark,
  secondary: const Color(0xFF546E7A),
  onSecondary: Colors.white,
  secondaryContainer: const Color(0xFFCFD8DC),
  onSecondaryContainer: const Color(0xFF263238),
  tertiary: const Color(0xFF8D6E63),
  onTertiary: Colors.white,
  tertiaryContainer: const Color(0xFFD7CCC8),
  onTertiaryContainer: const Color(0xFF4E342E),
  error: const Color(0xFFB00020),
  onError: Colors.white,
  errorContainer: const Color(0xFFFCDADA),
  onErrorContainer: const Color(0xFF790000),
  // background/onBackground deprecados => usar surface/onSurface
  surface: Colors.white,
  onSurface: const Color(0xFF1C1B1F),
  surfaceVariant: const Color(0xFFE0E0E0),
  onSurfaceVariant: const Color(0xFF49454F),
  outline: const Color(0xFF79747E),
  outlineVariant: const Color(0xFFC4C7C5),
  shadow: Colors.black.withValues(alpha: 0.25),
  scrim: Colors.black.withValues(alpha: 0.54),
  inverseSurface: const Color(0xFF313033),
  onInverseSurface: const Color(0xFFF4EFF4),
  inversePrimary: _brandRedDark,
);

// Espaciados base (multiplos de 4/8) para consistencia
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

// Radius tokens
class AppRadius {
  static const double sm = 6;
  static const double md = 12;
  static const double lg = 20;
}

// Elevation tokens (Material 3 recomienda bajo relieve)
class AppElevation {
  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
}
