import 'package:flutter/material.dart';

/// Paleta de colores de la aplicación
class AppColors {
  // Colores primarios - Gradiente moderno estilo Samsung Health
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4339CC);

  // Colores secundarios
  static const Color secondary = Color(0xFFFF6584);
  static const Color secondaryLight = Color(0xFFFF94A9);
  static const Color secondaryDark = Color(0xFFCC3F5F);

  // Colores de fondo - Tema claro
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Colors.white;
  static const Color cardLight = Colors.white;

  // Colores de fondo - Tema oscuro
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF2C2C2C);

  // Colores de texto
  static const Color textPrimary = Color(0xFF2D3142);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDark = Color(0xFFE5E5E5);
  static const Color textDarkSecondary = Color(0xFF9CA3AF);

  // Colores de actividades
  static const Color walking = Color(0xFF10B981);
  static const Color running = Color(0xFFEF4444);
  static const Color cycling = Color(0xFF3B82F6);
  static const Color yoga = Color(0xFF8B5CF6);
  static const Color gym = Color(0xFFF59E0B);
  static const Color swimming = Color(0xFF06B6D4);

  // Colores de métricas
  static const Color steps = Color(0xFF6366F1);
  static const Color calories = Color(0xFFF59E0B);
  static const Color distance = Color(0xFF10B981);
  static const Color time = Color(0xFFEC4899);

  // Colores de estado
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF8F9FA), Color(0xFFE8EAF6)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkBackgroundGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFF8F9FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Colores de gráficos (para fl_chart)
  static const List<Color> chartColors = [
    Color(0xFF6C63FF),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
  ];

  /// Obtiene el color según el tipo de actividad
  static Color getActivityColor(String type) {
    switch (type.toLowerCase()) {
      case 'caminar':
      case 'walking':
        return walking;
      case 'correr':
      case 'running':
        return running;
      case 'ciclismo':
      case 'cycling':
        return cycling;
      case 'yoga':
        return yoga;
      case 'gimnasio':
      case 'gym':
        return gym;
      case 'natación':
      case 'swimming':
        return swimming;
      default:
        return primary;
    }
  }

  /// Obtiene el ícono según el tipo de actividad
  static IconData getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'caminar':
      case 'walking':
        return Icons.directions_walk;
      case 'correr':
      case 'running':
        return Icons.directions_run;
      case 'ciclismo':
      case 'cycling':
        return Icons.directions_bike;
      case 'yoga':
        return Icons.self_improvement;
      case 'gimnasio':
      case 'gym':
        return Icons.fitness_center;
      case 'natación':
      case 'swimming':
        return Icons.pool;
      default:
        return Icons.sports;
    }
  }
}
```

### Paso 3: Guardar

- Presiona **`Ctrl + S`** para guardar

---

## ✅ Verificación

Ahora deberías ver en el lado izquierdo:
```
lib/
├── theme/
│   └── colors.dart ✅ (debe tener un ícono de Dart)