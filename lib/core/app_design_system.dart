import 'package:flutter/material.dart';

/// NexSpace Design System
/// Single source of truth for colors, typography, spacing, and reusable atoms.
/// Import this wherever you need design tokens or shared widgets.

// ─────────────────────────────────────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────────────────────────────────────
class LColors {
  LColors._();

  // Primary colors from new design
  static const Color primary     = Color(0xFF004D65);
  static const Color primaryDark = Color(0xFF003A54);
  static const Color primaryContainer = Color(0xFF006685);
  static const Color onPrimary   = Colors.white;
  static const Color onPrimaryContainer = Color(0xFFA4E0FF);

  // Secondary colors
  static const Color secondary   = Color(0xFF00687B);
  static const Color secondaryContainer = Color(0xFF7EE2FE);
  static const Color onSecondary = Colors.white;
  static const Color onSecondaryContainer = Color(0xFF006478);

  // Surface colors
  static const Color surface     = Color(0xFFF8F9FF);
  static const Color background  = Color(0xFFF8F9FF);
  static const Color surfaceContainerLowest = Colors.white;
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFDCE9FF);
  static const Color surfaceContainerHighest = Color(0xFFD3E4FE);

  // Text colors
  static const Color onBackground = Color(0xFF0B1C30);
  static const Color onSurface   = Color(0xFF0B1C30);
  static const Color onSurfaceVariant = Color(0xFF3F484D);
  static const Color outline     = Color(0xFF70787E);
  static const Color outlineVariant = Color(0xFFBFC8CE);

  // Legacy colors for compatibility
  static const Color teal        = primary;
  static const Color tealDark    = primaryDark;
  static const Color tealLight   = Color(0xFFD6E9F5);
  static const Color tealBg      = surface;
  static const Color tealBorder  = outlineVariant;

  static const Color gold        = Color(0xFFFFB800);
  static const Color green       = Color(0xFF4CAF50);
  static const Color red         = Color(0xFFE53935);

  // Legacy surfaces for compatibility
  static const Color cardBg      = surfaceContainerLowest;
  static const Color chipBg      = surfaceContainerLow;
  static const Color chipBorder  = outlineVariant;
  static const Color divider     = outlineVariant;

  static const Color textPrimary   = onSurface;
  static const Color textSecondary = onSurfaceVariant;
  static const Color textHint      = outline;

  // Dark mode equivalents
  static const Color surfaceDark    = Color(0xFF1A2733);
  static const Color chipBgDark     = Color(0xFF243040);
  static const Color textPrimaryDk  = Colors.white;
  static const Color textSecondaryDk = Color(0xFF9DB8C9);
}

// ─────────────────────────────────────────────────────────────────────────────
// SPACING & RADIUS
// ─────────────────────────────────────────────────────────────────────────────
class LSpacing {
  LSpacing._();
  static const double xs   = 4;
  static const double sm   = 8;
  static const double md   = 12;
  static const double lg   = 16;
  static const double xl   = 20;
  static const double xxl  = 24;
  static const double xxxl = 32;
}

class LRadius {
  LRadius._();
  static const double sm   = 10;
  static const double md   = 14;
  static const double lg   = 20;
  static const double xl   = 24;
  static const double pill = 50;
}

// ─────────────────────────────────────────────────────────────────────────────
// SHADOWS
// ─────────────────────────────────────────────────────────────────────────────
class LShadows {
  LShadows._();

  static List<BoxShadow> card = [
    BoxShadow(color: LColors.teal.withOpacity(0.10), blurRadius: 18, offset: const Offset(0, 5)),
    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 1)),
  ];

  static List<BoxShadow> button = [
    BoxShadow(color: LColors.teal.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> subtle = [
    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE ATOM WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

/// Teal-outlined tag pill (e.g. interests, categories)
class LTagChip extends StatelessWidget {
  final String label;
  final bool outlined;
  final bool isDark;
  const LTagChip(this.label, {super.key, this.outlined = true, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(LRadius.pill),
          border: Border.all(color: LColors.teal, width: 1.5),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12, color: LColors.teal, fontWeight: FontWeight.w600)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? LColors.chipBgDark : LColors.chipBg,
        borderRadius: BorderRadius.circular(LRadius.pill),
      ),
      child: Text(label, style: TextStyle(
          fontSize: 12,
          color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
          fontWeight: FontWeight.w500)),
    );
  }
}

/// Stat chip: icon + label on light bg
class LStatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  const LStatChip({super.key, required this.icon, required this.label, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? LColors.chipBgDark : LColors.tealBg,
        borderRadius: BorderRadius.circular(LRadius.pill),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.10) : LColors.tealBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: LColors.teal),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white70 : LColors.textSecondary,
              fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

/// Premium gold badge
class LPremiumBadge extends StatelessWidget {
  const LPremiumBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: LColors.gold, borderRadius: BorderRadius.circular(LRadius.pill)),
    child: const Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.workspace_premium_rounded, size: 10, color: Colors.white),
      SizedBox(width: 4),
      Text('Premium', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
    ]),
  );
}

/// Primary solid teal button
class LPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  const LPrimaryButton({super.key, required this.label, this.icon, this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: loading ? null : onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: loading ? LColors.teal.withOpacity(0.6) : LColors.teal,
        borderRadius: BorderRadius.circular(LRadius.pill),
        boxShadow: LShadows.button,
      ),
      child: loading
          ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (icon != null) ...[Icon(icon, size: 16, color: Colors.white), const SizedBox(width: 7)],
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            ]),
    ),
  );
}

/// Secondary ghost button
class LSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isDark;
  const LSecondaryButton({super.key, required this.label, this.icon, this.onTap, this.isDark = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: isDark ? LColors.chipBgDark : LColors.chipBg,
        borderRadius: BorderRadius.circular(LRadius.pill),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.12) : LColors.chipBorder),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (icon != null) ...[Icon(icon, size: 16, color: isDark ? Colors.white70 : LColors.textSecondary), const SizedBox(width: 7)],
        Text(label, style: TextStyle(
          color: isDark ? Colors.white70 : LColors.textSecondary,
          fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

/// Standard page appbar matching home screen style
class LAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;
  const LAppBar({super.key, required this.title, this.actions, this.showBack = true});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? const Color(0xFF111E28) : Colors.white,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (showBack)
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.08) : LColors.chipBg,
                        borderRadius: BorderRadius.circular(LRadius.sm),
                        border: Border.all(color: isDark ? Colors.white.withOpacity(0.10) : LColors.chipBorder),
                      ),
                      child: Icon(Icons.arrow_back_ios_new_rounded, size: 16,
                          color: isDark ? Colors.white : LColors.textPrimary),
                    ),
                  ),
                if (showBack) const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : LColors.textPrimary,
                    fontFamily: 'Satoshi-Bold',
                  )),
                ),
                if (actions != null) ...actions!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Section header used across cards/pages
class LSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const LSectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(title, style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w700,
            color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
            letterSpacing: 0.4,
          ))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Divider matching design system
class LDivider extends StatelessWidget {
  const LDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(height: 1, color: isDark ? Colors.white.withOpacity(0.08) : LColors.divider);
  }
}
