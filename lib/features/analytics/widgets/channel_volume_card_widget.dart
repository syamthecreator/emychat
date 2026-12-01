import 'package:flutter/material.dart';
import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/core/widgets/status_badge.dart';

class ChannelVolumeCardWidget extends StatelessWidget {
  const ChannelVolumeCardWidget({
    super.key,
    required this.title,
    required this.totalVolume,
    required this.icon,
    required this.iconColor,
    required this.inbound,
    required this.outbound,
    required this.avgResponse,
  });

  final String title;
  final String totalVolume;
  final IconData icon;
  final Color iconColor;
  final String inbound;
  final String outbound;
  final String avgResponse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.textOf(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      totalVolume,
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const StatusBadge(
                label: 'Active Sync',
                type: StatusType.active,
                isSmall: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.borderSubtleOf(context), height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailItem(context, 'Inbound', inbound),
              _buildDetailItem(context, 'Outbound', outbound),
              _buildDetailItem(context, 'Avg Latency', avgResponse),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textOf(context),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
