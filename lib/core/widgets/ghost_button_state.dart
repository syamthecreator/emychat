import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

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
