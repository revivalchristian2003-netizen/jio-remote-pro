import 'package:material_ui/material_ui.dart';

class AppColors {
  // Core OLED Midnight Surfaces
  static const Color midnightBlack = Color(0xFF040611);
  static const Color deepNavy = Color(0xFF0A0F29);
  static const Color surfaceGlass = Color(0xFF121A3E);
  static const Color surfaceElevated = Color(0xFF192350);

  // Vivid Neon Spectrum
  static const Color electricCyan = Color(0xFF00E5FF);
  static const Color ultraviolet = Color(0xFF8B5CF6);
  static const Color neonMagenta = Color(0xFFFF2E93);
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color emerald = Color(0xFF10B981);
  static const Color vibrantOrange = Color(0xFFFF7A18);
  static const Color amberWarning = Color(0xFFF59E0B);
  static const Color crimsonError = Color(0xFFFF3B5C);

  // Text
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFA5B4FC);
  static const Color textMuted = Color(0xFF64748B);

  // Multicolour Gradients
  static const LinearGradient primaryPrismGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricCyan, royalBlue, ultraviolet, neonMagenta],
  );

  static const LinearGradient cyanVioletGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricCyan, ultraviolet],
  );

  static const LinearGradient magentaOrangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonMagenta, vibrantOrange],
  );

  static const LinearGradient emeraldCyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald, electricCyan],
  );

  static const LinearGradient backdropGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [midnightBlack, deepNavy, Color(0xFF110A2E), midnightBlack],
  );
}
