import 'package:flutter/material.dart';

/// EmyChat Design System — Forest Obsidian, Soft Mint Alabaster, Electric Lime & Sage Teal
/// Inspired by modern high-contrast Light & Dark UI palettes:
/// - Electric Lime Accent: #A7F432
/// - Deep Forest Obsidian: #0F1F16
/// - Soft Mint Alabaster:  #EAF3E7
/// - Sage Teal Secondary:  #3B8F7B
abstract final class AppColors {
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. FOREST OBSIDIAN DARK THEME TOKENS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color forestAbyss = Color(0xFF0A160F);      // Deepest forest canvas
  static const Color forestObsidian = Color(0xFF0F1F16);   // Primary dark background
  static const Color darkBackground = forestObsidian;
  static const Color darkSidebar = forestAbyss;
  static const Color darkCard = Color(0xFF152A1E);         // Elevated forest card
  static const Color darkCardMuted = Color(0xFF1D3829);    // Hover / muted card
  static const Color darkBorder = Color(0xFF284836);       // Crisp forest border
  static const Color darkBorderSubtle = Color(0xFF1E3729);
  static const Color darkDivider = Color(0xFF1E3729);
  static const Color darkInput = Color(0xFF11241A);
  static const Color darkInputBorder = Color(0xFF2B4D3A);

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. SOFT MINT ALABASTER LIGHT THEME TOKENS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color mintAlabaster = Color(0xFFEAF3E7);    // Primary light background
  static const Color lightBackground = mintAlabaster;
  static const Color lightSidebar = Color(0xFFF6FBF4);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardMuted = Color(0xFFDCEAD8);
  static const Color lightBorder = Color(0xFFC3D9BE);
  static const Color lightBorderSubtle = Color(0xFFD5E6D1);
  static const Color lightInput = Color(0xFFFFFFFF);
  static const Color lightInputBorder = Color(0xFFB7D1B2);

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. BRAND ACCENTS (ELECTRIC LIME & SAGE TEAL)
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color electricLime = Color(0xFFA7F432);     // Primary brand accent
  static const Color electricLimeSoft = Color(0xFFC3FA6E);
  static const Color sageTeal = Color(0xFF3B8F7B);         // Secondary brand accent
  static const Color sageTealDark = Color(0xFF2B6F5F);
  static const Color deepForest = Color(0xFF152A1E);
  static const Color silver = Color(0xFF9CB5A5);           // Muted sage-silver
  static const Color crispWhite = Color(0xFFFFFFFF);

  // Semantic aliases (preserving existing token names across the codebase)
  static const Color midnightNavy = forestAbyss;
  static const Color deepNavy = forestObsidian;
  static const Color arcticBlue = electricLime;
  static const Color arcticBlueLight = electricLimeSoft;
  static const Color sapphireBlue = sageTeal;
  static const Color deepSapphire = deepForest;
  static const Color royalSapphire = sageTealDark;

  static const Color primary = electricLime;
  static const Color onPrimary = forestObsidian;
  static const Color secondary = sageTeal;
  static const Color onSecondary = crispWhite;
  static const Color accent = electricLime;
  static const Color accentPrimary = electricLime;
  static const Color accentLime = electricLime;
  static const Color accentMint = sageTeal;
  static const Color mint = electricLime;

  static const Color background = darkBackground;
  static const Color surface = darkCard;
  static const Color surfaceVariant = darkCardMuted;
  static const Color surfaceMuted = darkCardMuted;
  static const Color card = darkCard;
  static const Color cardMuted = darkCardMuted;
  static const Color dialog = darkCard;
  static const Color navBar = darkSidebar;
  static const Color sidebar = darkSidebar;
  static const Color sidebarBorder = darkBorder;

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. TYPOGRAPHY COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color textPrimary = Color(0xFFEAF3E7);      // Soft Mint Alabaster text
  static const Color textSecondary = Color(0xFF9CB5A5);    // Muted Sage
  static const Color textMuted = Color(0xFF6B8575);        // Deep Sage
  static const Color lightTextPrimary = Color(0xFF0F1F16); // Forest Obsidian text
  static const Color lightTextSecondary = Color(0xFF365242);
  static const Color lightTextMuted = Color(0xFF658070);

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. BORDERS & INPUTS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color border = darkBorder;
  static const Color borderSubtle = darkBorderSubtle;
  static const Color borderGlow = electricLime;
  static const Color divider = darkDivider;

  static const Color input = darkInput;
  static const Color inputFill = darkInput;
  static const Color inputBorder = darkInputBorder;
  static const Color inputFocused = electricLime;

  // ═══════════════════════════════════════════════════════════════════════════
  // 6. FUNCTIONAL & CHANNEL ACCENTS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color error = Color(0xFFEF4444);
  static const Color onError = Colors.white;
  static const Color success = Color(0xFF22C55E);
  static const Color onSuccess = forestObsidian;
  static const Color warning = Color(0xFFF59E0B);
  static const Color onWarning = Colors.black;
  static const Color info = sageTeal;

  static const Color waColor = Color(0xFF25D366);
  static const Color whatsapp = Color(0xFF25D366);

  // ═══════════════════════════════════════════════════════════════════════════
  // 7. THEME-AWARE CONTEXT HELPERS
  // ═══════════════════════════════════════════════════════════════════════════
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color cardOf(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color cardMutedOf(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHighest;

  static Color borderOf(BuildContext context) =>
      Theme.of(context).colorScheme.outline;

  static Color inputOf(BuildContext context) =>
      isDark(context) ? darkInput : lightInput;

  static Color textOf(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? textSecondary : lightTextSecondary;

  static Color textMutedOf(BuildContext context) =>
      isDark(context) ? textMuted : lightTextMuted;

  // ═══════════════════════════════════════════════════════════════════════════
  // 8. FOREST & LIME GRADIENTS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Deep Forest Obsidian Hero Gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A160F),
      Color(0xFF0F1F16),
      Color(0xFF183325),
    ],
  );

  /// Electric Lime to Soft Lime CTA Gradient (high-contrast dark text #0F1F16)
  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFA7F432),
      Color(0xFF8BE01F),
    ],
  );

  /// Sage Teal Accent Gradient (crisp white text)
  static const LinearGradient sageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF3B8F7B),
      Color(0xFF2B6F5F),
    ],
  );

  /// Soft Mint Alabaster Light Gradient
  static const LinearGradient softSilverBlueGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF6FBF4),
      Color(0xFFEAF3E7),
      Color(0xFFDCEAD8),
    ],
  );

  /// Deep Forest Feature Gradient
  static const LinearGradient deepOceanGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A160F),
      Color(0xFF13271C),
    ],
  );

  /// Subtle Radial Emerald/Lime Illumination
  static RadialGradient sapphireRadialGlow({
    Alignment center = Alignment.topCenter,
    double radius = 1.0,
    double opacity = 0.22,
  }) {
    return RadialGradient(
      center: center,
      radius: radius,
      colors: [
        sageTeal.withValues(alpha: opacity),
        electricLime.withValues(alpha: opacity * 0.35),
        Colors.transparent,
      ],
      stops: const [0.0, 0.55, 1.0],
    );
  }

  // Gradient aliases
  static const LinearGradient darkGradient = ctaGradient;
  static const LinearGradient primaryGradient = ctaGradient;
  static const LinearGradient sapphireGradient = sageGradient;
  static const LinearGradient neonLaserGradient = ctaGradient;

  /// Dynamic status color mapping
  static Color statusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'active':
      case 'live':
      case 'running':
      case 'connected':
      case 'open':
        return success;
      case 'paused':
      case 'draft':
      case 'pending':
      case 'warning':
      case 'reconnect':
        return warning;
      case 'error':
      case 'failed':
      case 'disabled':
      case 'disconnected':
        return error;
      default:
        return textMuted;
    }
  }

  // Backward-compatibility palette aliases
  static const Color paletteMidnightAbyss = forestAbyss;
  static const Color paletteNeonCyan = electricLime;
  static const Color paletteHydroSlate = darkCard;
  static const Color paletteSpecularIce = silver;
  static const Color paletteCyberNavy = darkCardMuted;
  static const Color paletteLaserGlow = electricLime;
  static const Color paletteObsidian = forestAbyss;
  static const Color paletteCobalt = sageTeal;
  static const Color paletteCharcoal = darkCard;
  static const Color paletteSteel = silver;
  static const Color paletteOrange = warning;
  static const Color paletteSatinViolet = sageTeal;
  static const Color paletteSlateViolet = darkCardMuted;
  static const Color paletteLuminousLilac = silver;
  static const Color paletteMineralStone = darkCardMuted;
  static const Color paletteDeepPlum = darkCard;
}
