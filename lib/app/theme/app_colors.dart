import 'package:flutter/material.dart';

/// EmyChat Executive Design System
/// - Executive Light Mode: Warm-Stone (#D9D8D6) + Pure White (#FFFFFF) + Deep Forest Green (#063B22)
/// - Matched Dark Mode: Deep Pine-Black (#0A1410) + Pine Slate (#112019) + Vivid Emerald (#08B85F)
abstract final class AppColors {
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. EXECUTIVE LIGHT MODE TOKENS (DEFAULT)
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color warmStone = Color(0xFFD9D8D6);        // Primary light canvas
  static const Color lightBackground = warmStone;
  static const Color lightSidebar = Color(0xFFF4F4F2);     // Crisp warm-alabaster nav
  static const Color lightCard = Color(0xFFFFFFFF);        // Pure white cards
  static const Color lightCardMuted = Color(0xFFECECE9);   // Soft stone hover/muted
  static const Color lightBorder = Color(0xFFC8C7C3);      // Crisp hairline border
  static const Color lightBorderSubtle = Color(0xFFE2E1DE);
  static const Color lightInput = Color(0xFFF9F9F8);
  static const Color lightInputBorder = Color(0xFFC8C7C3);

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. MATCHED DEEP PINE DARK MODE TOKENS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color pineAbyss = Color(0xFF070E0B);        // Deepest pine sidebar
  static const Color pineBlack = Color(0xFF0A1410);        // Primary dark canvas
  static const Color darkBackground = pineBlack;
  static const Color darkSidebar = pineAbyss;
  static const Color darkCard = Color(0xFF112019);         // Elevated pine card
  static const Color darkCardMuted = Color(0xFF182C22);    // Hover / muted pine
  static const Color darkBorder = Color(0xFF223A2E);       // Pine border
  static const Color darkBorderSubtle = Color(0xFF192D23);
  static const Color darkDivider = Color(0xFF1B3025);
  static const Color darkInput = Color(0xFF0E1B15);
  static const Color darkInputBorder = Color(0xFF274335);

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. BRAND & DATA ACCENTS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color forestGreen = Color(0xFF063B22);      // Hero highlights & Sales
  static const Color forestGreenDeep = Color(0xFF042917);
  static const Color vividEmerald = Color(0xFF08B85F);     // Seen Products & Dark CTA
  static const Color positiveGreen = Color(0xFF4ADE80);    // Positive KPI badge
  static const Color negativeRed = Color(0xFFDC2626);      // High-contrast negative badge
  static const Color sageMintStart = Color(0xFFD6E7DE);    // Soft sage-mint gradient start
  static const Color sageMintEnd = Color(0xFFA8C6B7);      // Soft sage-mint gradient end
  static const Color silver = Color(0xFF9FB3A8);
  static const Color crispWhite = Color(0xFFFFFFFF);

  // Semantic aliases (preserving existing token names across the codebase)
  static const Color midnightNavy = pineAbyss;
  static const Color deepNavy = pineBlack;
  static const Color arcticBlue = vividEmerald;
  static const Color arcticBlueLight = positiveGreen;
  static const Color sapphireBlue = forestGreen;
  static const Color deepSapphire = darkCard;
  static const Color royalSapphire = forestGreenDeep;

  static const Color primary = forestGreen;
  static const Color onPrimary = crispWhite;
  static const Color secondary = vividEmerald;
  static const Color onSecondary = crispWhite;
  static const Color accent = vividEmerald;
  static const Color accentPrimary = vividEmerald;
  static const Color accentLime = positiveGreen;
  static const Color accentMint = vividEmerald;
  static const Color mint = positiveGreen;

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
  static const Color textPrimary = Color(0xFFF2F5F3);      // Crisp off-white (Dark)
  static const Color textSecondary = Color(0xFF9FB3A8);    // Muted sage (Dark)
  static const Color textMuted = Color(0xFF6E8478);        // Deep sage (Dark)
  static const Color lightTextPrimary = Color(0xFF0A1410); // Pine-black ink (Light)
  static const Color lightTextSecondary = Color(0xFF475A50);
  static const Color lightTextMuted = Color(0xFF6F8076);

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. BORDERS & INPUTS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color border = darkBorder;
  static const Color borderSubtle = darkBorderSubtle;
  static const Color borderGlow = vividEmerald;
  static const Color divider = darkDivider;

  static const Color input = darkInput;
  static const Color inputFill = darkInput;
  static const Color inputBorder = darkInputBorder;
  static const Color inputFocused = vividEmerald;

  // ═══════════════════════════════════════════════════════════════════════════
  // 6. FUNCTIONAL & CHANNEL ACCENTS
  // ═══════════════════════════════════════════════════════════════════════════
  static const Color error = negativeRed;
  static const Color onError = Colors.white;
  static const Color success = vividEmerald;
  static const Color onSuccess = Colors.white;
  static const Color warning = Color(0xFFF59E0B);
  static const Color onWarning = Colors.black;
  static const Color info = vividEmerald;

  static const Color waColor = Color(0xFF25D366);
  static const Color whatsapp = Color(0xFF25D366);

  // ═══════════════════════════════════════════════════════════════════════════
  // 7. THEME-AWARE CONTEXT HELPERS
  // ═══════════════════════════════════════════════════════════════════════════
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color sidebarOf(BuildContext context) =>
      isDark(context) ? darkSidebar : lightSidebar;

  static Color cardOf(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color cardMutedOf(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHighest;

  static Color borderOf(BuildContext context) =>
      Theme.of(context).colorScheme.outline;

  static Color borderSubtleOf(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant;

  static Color inputOf(BuildContext context) =>
      isDark(context) ? darkInput : lightInput;

  static Color textOf(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? textSecondary : lightTextSecondary;

  static Color textMutedOf(BuildContext context) =>
      isDark(context) ? textMuted : lightTextMuted;

  static Color primaryOf(BuildContext context) =>
      Theme.of(context).colorScheme.primary;

  static Color onPrimaryOf(BuildContext context) =>
      Theme.of(context).colorScheme.onPrimary;

  static Color inputBorderOf(BuildContext context) =>
      isDark(context) ? darkInputBorder : lightInputBorder;

  static Color dividerOf(BuildContext context) =>
      isDark(context) ? darkDivider : lightBorderSubtle;

  static Color shadowOf(
    BuildContext context, {
    double darkAlpha = 0.45,
    double lightAlpha = 0.08,
  }) => Colors.black.withValues(alpha: isDark(context) ? darkAlpha : lightAlpha);

  // ═══════════════════════════════════════════════════════════════════════════
  // 8. GRADIENTS
  // ═══════════════════════════════════════════════════════════════════════════
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF070E0B),
      Color(0xFF0A1410),
      Color(0xFF063B22),
    ],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF063B22),
      Color(0xFF08B85F),
    ],
  );

  static const LinearGradient sageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      sageMintStart,
      sageMintEnd,
    ],
  );

  static const LinearGradient darkSageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF152A20),
      Color(0xFF0D1C15),
    ],
  );

  static const LinearGradient softSilverBlueGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF4F4F2),
      Color(0xFFE6E8E4),
      Color(0xFFD9D8D6),
    ],
  );

  static const LinearGradient deepOceanGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF070E0B),
      Color(0xFF0F1E17),
    ],
  );

  static RadialGradient sapphireRadialGlow({
    Alignment center = Alignment.topCenter,
    double radius = 1.0,
    double opacity = 0.20,
  }) {
    return RadialGradient(
      center: center,
      radius: radius,
      colors: [
        vividEmerald.withValues(alpha: opacity),
        forestGreen.withValues(alpha: opacity * 0.5),
        Colors.transparent,
      ],
      stops: const [0.0, 0.55, 1.0],
    );
  }

  static const LinearGradient darkGradient = ctaGradient;
  static const LinearGradient primaryGradient = ctaGradient;
  static const LinearGradient sapphireGradient = ctaGradient;
  static const LinearGradient neonLaserGradient = ctaGradient;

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
  static const Color paletteMidnightAbyss = pineAbyss;
  static const Color paletteNeonCyan = vividEmerald;
  static const Color paletteHydroSlate = darkCard;
  static const Color paletteSpecularIce = silver;
  static const Color paletteCyberNavy = darkCardMuted;
  static const Color paletteLaserGlow = vividEmerald;
  static const Color paletteObsidian = pineAbyss;
  static const Color paletteCobalt = forestGreen;
  static const Color paletteCharcoal = darkCard;
  static const Color paletteSteel = silver;
  static const Color paletteOrange = warning;
  static const Color paletteSatinViolet = forestGreen;
  static const Color paletteSlateViolet = darkCardMuted;
  static const Color paletteLuminousLilac = silver;
  static const Color paletteMineralStone = darkCardMuted;
  static const Color paletteDeepPlum = darkCard;
}
