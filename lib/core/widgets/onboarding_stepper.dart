import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({
    super.key,
    required this.currentStep,
  });

  /// 1 = Workspace, 2 = Checkout, 3 = Complete
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Row(
          children: [
            _buildStepItem(
              context,
              stepNumber: 1,
              title: 'Workspace',
              subtitle: 'Business profile',
              isActive: currentStep == 1,
              isCompleted: currentStep > 1,
              isMobile: isMobile,
            ),
            _buildConnector(context, isCompleted: currentStep > 1),
            _buildStepItem(
              context,
              stepNumber: 2,
              title: 'Subscription',
              subtitle: 'Plan & checkout',
              isActive: currentStep == 2,
              isCompleted: currentStep > 2,
              isMobile: isMobile,
            ),
            _buildConnector(context, isCompleted: currentStep > 2),
            _buildStepItem(
              context,
              stepNumber: 3,
              title: 'Ready',
              subtitle: 'Start automating',
              isActive: currentStep == 3,
              isCompleted: currentStep >= 3,
              isMobile: isMobile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(
    BuildContext context, {
    required int stepNumber,
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isCompleted,
    required bool isMobile,
  }) {
    final primary = AppColors.primaryOf(context);
    final onPrimary = AppColors.onPrimaryOf(context);

    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? primary
                  : isActive
                      ? AppColors.cardMutedOf(context)
                      : AppColors.cardOf(context),
              border: Border.all(
                color: isCompleted || isActive
                    ? primary
                    : AppColors.borderOf(context),
                width: isActive ? 2 : 1,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.35),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: isCompleted
                  ? Icon(
                      RemixIcons.check_line,
                      size: 16,
                      color: onPrimary,
                    )
                  : Text(
                      '$stepNumber',
                      style: AppTextStyles.of(
                        context,
                        13,
                        w: FontWeight.w700,
                        c: isActive ? primary : AppColors.textMutedOf(context),
                      ),
                    ),
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.of(
                      context,
                      13,
                      w: isActive || isCompleted
                          ? FontWeight.w600
                          : FontWeight.w500,
                      c: isActive || isCompleted
                          ? AppColors.textOf(context)
                          : AppColors.textSecondaryOf(context),
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.of(
                      context,
                      10,
                      w: FontWeight.w400,
                      c: AppColors.textMutedOf(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnector(BuildContext context, {required bool isCompleted}) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: isCompleted
          ? AppColors.primaryOf(context)
          : AppColors.borderOf(context),
    );
  }
}
