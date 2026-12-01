import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, this.icon, this.onTap});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        hoverColor: AppColors.cardMutedOf(context),
        splashColor: AppColors.primaryOf(context).withValues(alpha: .10),
        child: Ink(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.cardOf(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.textSecondaryOf(context)),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppTextStyles.of(
                  context,
                  14,
                  w: FontWeight.w600,
                  c: AppColors.textOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STUDIO CHIPS
// ─────────────────────────────────────────────────────────────────────────────

class StudioChips extends StatelessWidget {
  const StudioChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < options.length; i++)
          _StudioChip(
            label: options[i],
            isSelected: i == selected,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

class _StudioChip extends StatelessWidget {
  const _StudioChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryOf(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        hoverColor: primary.withValues(alpha: .06),
        splashColor: primary.withValues(alpha: .12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? primary.withValues(alpha: .14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? primary.withValues(alpha: .55)
                  : AppColors.borderOf(context),
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.of(
              context,
              13,
              w: FontWeight.w600,
              c: isSelected ? primary : AppColors.textSecondaryOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
