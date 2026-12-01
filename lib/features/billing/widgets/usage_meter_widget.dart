import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class UsageMeterWidget extends StatelessWidget {
  const UsageMeterWidget({
    super.key,
    required this.label,
    required this.used,
    required this.max,
    required this.unit,
  });

  final String label;
  final int used;
  final int max;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final pct = (used / max).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$used / $max $unit',
                style: TextStyle(
                  color: AppColors.textOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.cardMutedOf(context),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOf(context)),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}
