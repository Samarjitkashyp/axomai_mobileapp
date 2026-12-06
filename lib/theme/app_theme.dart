import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Bento Light Theme Palette (used app-wide)
  static const Color bgMain = Color(0xFFF8FAFC); // Crisp Light Slate
  static const Color bgDark = Color(0xFFF8FAFC);
  static const Color bgSidebar = Color(0xFFFFFFFF); // Pure White Drawer
  static const Color bgCard = Color(0xFFFFFFFF); // Bento Card White
  static const Color bgSurface = Color(0xFFF1F5F9); // Soft Slate Surface
  static const Color bgCardHover = Color(0xFFE2E8F0);
  static const Color bgInput = Color(0xFFFFFFFF);
  static const Color bgPill = Color(0xFFF1F5F9);
  static const Color bgPillActive = Color(0xFFECFDF5);

  // Text Colors (High-contrast Slate on Light)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textDim = Color(0xFF94A3B8);

  // Signature Axom AI Brand Accents (Emerald Green & Amber Gold & Cyan)
  static const Color accentEmerald = Color(0xFF10B981); // Brand primary
  static const Color accentAmber = Color(0xFFF59E0B); // Brand secondary
  static const Color accentPurple = Color(0xFF10B981); // Aliased to brand primary
  static const Color accentPink = Color(0xFFF59E0B); // Aliased to brand gold
  static const Color accentViolet = Color(0xFF059669);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color successGreen = Color(0xFF10B981);
  static const Color errorRed = Color(0xFFEF4444);

  // Borders & Glassmorphism
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color glassBorder = Color(0xFFE2E8F0);
  static const Color borderFocus = Color(0x8010B981);
  static const Color borderGlow = Color(0x5910B981);

  // Light Theme Surface Colors
  static const Color lightBgMain = Color(0xFFF8FAFC);
  static const Color lightBgCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Gradients matching web chat
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFFFBBF24)], // #34d399 -> #fbbf24
  );

  // Two Signature Bento Gradients (Light & Dark)
  // Gradient 1: Emerald -> Cyan
  static const LinearGradient bentoAccentGradient1 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF06B6D4)],
  );

  static const LinearGradient bentoLightSurface1 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECFDF5), Color(0xFFE0F2FE)],
  );

  static const LinearGradient bentoDarkSurface1 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F2928), Color(0xFF0E1B2E)],
  );

  // Gradient 2: Indigo -> Warm Amber
  static const LinearGradient bentoAccentGradient2 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6366F1), Color(0xFFF59E0B)],
  );

  static const LinearGradient bentoLightSurface2 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEEF2FF), Color(0xFFFFFBEB)],
  );

  static const LinearGradient bentoDarkSurface2 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1B36), Color(0xFF231C18)],
  );

  // Dual-Gradient Page Background (Bento Light)
  static const LinearGradient bentoPageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF0FDF9), // Soft Mint-White (Gradient 1)
      Color(0xFFF8FAFC), // Crisp Light Slate Center
      Color(0xFFEEF2FF), // Soft Indigo-Lavender (Gradient 2)
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient brandTextGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F172A), Color(0xFF059669)],
  );

  static const LinearGradient glowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x3310B981), Color(0x336366F1)],
  );

  static const RadialGradient orbGradient = RadialGradient(
    colors: [
      Color(0xFF34D399),
      Color(0xFF10B981),
      Color(0xFF14B8A6),
      Color(0xFFECFDF5),
    ],
    stops: [0.0, 0.4, 0.8, 1.0],
  );

  static const LinearGradient userBubbleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECFDF5), Color(0xFFE0F2FE)],
  );

  // Cached Light Theme (darkTheme aliased to lightTheme so dark mode never appears)
  static final ThemeData lightTheme = _buildLightTheme();
  static final ThemeData darkTheme = lightTheme;

  static ThemeData _buildLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      primaryColor: accentEmerald,
      colorScheme: const ColorScheme.light(
        primary: accentEmerald,
        secondary: accentAmber,
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.light().textTheme,
      ).apply(
        bodyColor: const Color(0xFF0F172A),
        displayColor: const Color(0xFF0F172A),
        fontFamilyFallback: const [
          'Plus Jakarta Sans',
          'Inter',
          'Segoe UI',
          'Roboto',
          'Noto Sans Bengali',
          'sans-serif',
        ],
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF0F172A)),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Colors.white,
      ),
      dividerColor: const Color(0xFFE2E8F0),
    );
  }
}
