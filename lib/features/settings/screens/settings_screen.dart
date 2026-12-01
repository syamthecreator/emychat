import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/core/controller/theme_provider.dart';
import 'package:emychat/core/widgets/app_button.dart';
import 'package:emychat/core/widgets/status_badge.dart';
import 'package:emychat/features/auth/providers/auth_provider.dart';
import 'package:emychat/features/workspace/providers/workspace_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

import '../providers/settings_provider.dart';
import '../widgets/company_documents_section.dart';
import '../widgets/settings_section_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final ws = context.watch<WorkspaceController?>()?.activeWorkspace;
    if (ws?.name != null) {
      settingsProvider.initFromWorkspaceName(ws!.name);
    }

    final auth = context.watch<AuthController?>();
    final userEmail = auth?.userEmail ?? '';
    final userName = auth?.userName ??
        (userEmail.isNotEmpty ? userEmail.split('@').first : 'User');
    final userId = auth?.userId ?? 'acc_active_user';
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Workspace Settings',
                  style: TextStyle(
                    color: AppColors.textOf(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Manage organization details, webhooks, and channel security credentials.',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),

                // Account & User Profile Section
                SettingsSectionWidget(
                  title: 'Account Profile',
                  description:
                      'Personal authentication and SaaS membership credentials.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                cs.primary.withValues(alpha: 0.14),
                            child: Text(
                              userName.isNotEmpty
                                  ? userName[0].toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                color: cs.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  style: TextStyle(
                                    color: AppColors.textOf(context),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  userEmail.isNotEmpty
                                      ? userEmail
                                      : 'Active Session',
                                  style: TextStyle(
                                    color: AppColors.textMutedOf(context),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const StatusBadge(
                            label: 'Verified User',
                            type: StatusType.active,
                            isSmall: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardMutedOf(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.borderSubtleOf(context),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'User ID: ',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                userId,
                                style: TextStyle(
                                  color: AppColors.textSecondaryOf(context),
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Workspace Profile Section
                SettingsSectionWidget(
                  title: 'General Profile',
                  description:
                      'Basic identifying information for this workspace.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Workspace Name',
                        style: TextStyle(
                          color: AppColors.textSecondaryOf(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.inputOf(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: TextField(
                          controller: settingsProvider.nameController,
                          style: TextStyle(
                            color: AppColors.textOf(context),
                            fontSize: 13.5,
                          ),
                          decoration: const InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.only(top: 10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton.primary(
                          text: settingsProvider.isSaving
                              ? 'Saving...'
                              : 'Save Changes',
                          size: AppButtonSize.sm,
                          onPressed: settingsProvider.isSaving
                              ? null
                              : () => settingsProvider.saveSettings(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Appearance & Theme Section
                SettingsSectionWidget(
                  title: 'Interface Appearance & Theme',
                  description:
                      'Switch between Executive Light, Deep Pine Dark, or follow your OS preference.',
                  child: Builder(
                    builder: (context) {
                      final themeProvider = context.watch<ThemeProvider>();
                      final mode = themeProvider.themeMode;

                      Widget themeOption({
                        required String title,
                        required String subtitle,
                        required IconData icon,
                        required ThemeMode targetMode,
                      }) {
                        final isSelected = mode == targetMode;
                        return Expanded(
                          child: InkWell(
                            onTap: () => themeProvider.setThemeMode(targetMode),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.cardMutedOf(context)
                                    : AppColors.cardOf(context),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? cs.primary
                                      : AppColors.borderOf(context),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 18,
                                    color: isSelected
                                        ? cs.primary
                                        : AppColors.textMutedOf(context),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          title,
                                          style: TextStyle(
                                            color: isSelected
                                                ? AppColors.textOf(context)
                                                : AppColors.textSecondaryOf(
                                                    context,
                                                  ),
                                            fontSize: 13,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          subtitle,
                                          style: TextStyle(
                                            color: AppColors.textMutedOf(
                                              context,
                                            ),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      RemixIcons.checkbox_circle_fill,
                                      size: 16,
                                      color: cs.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 600;
                          if (isNarrow) {
                            return Column(
                              children: [
                                themeOption(
                                  title: 'Deep Pine Dark',
                                  subtitle: 'Dark Theme',
                                  icon: RemixIcons.moon_line,
                                  targetMode: ThemeMode.dark,
                                ),
                                const SizedBox(height: 8),
                                themeOption(
                                  title: 'Executive Light',
                                  subtitle: 'Light Theme',
                                  icon: RemixIcons.sun_line,
                                  targetMode: ThemeMode.light,
                                ),
                                const SizedBox(height: 8),
                                themeOption(
                                  title: 'System Default',
                                  subtitle: 'Auto Match OS',
                                  icon: RemixIcons.computer_line,
                                  targetMode: ThemeMode.system,
                                ),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              themeOption(
                                title: 'Deep Pine Dark',
                                subtitle: 'Dark Theme',
                                icon: RemixIcons.moon_line,
                                targetMode: ThemeMode.dark,
                              ),
                              const SizedBox(width: 10),
                              themeOption(
                                title: 'Executive Light',
                                subtitle: 'Light Theme',
                                icon: RemixIcons.sun_line,
                                targetMode: ThemeMode.light,
                              ),
                              const SizedBox(width: 10),
                              themeOption(
                                title: 'System Default',
                                subtitle: 'Auto Match OS',
                                icon: RemixIcons.computer_line,
                                targetMode: ThemeMode.system,
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Company Knowledge Documents for Emy AI
                const CompanyDocumentsSection(),
                const SizedBox(height: 20),

                // Webhook Settings
                SettingsSectionWidget(
                  title: 'WhatsApp Automation Webhook',
                  description:
                      'Endpoint receiving inbound events for WhatsApp automations.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inbound Event URL',
                        style: TextStyle(
                          color: AppColors.textSecondaryOf(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.inputOf(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: settingsProvider.webhookController,
                                readOnly: true,
                                style: TextStyle(
                                  color: AppColors.textOf(context),
                                  fontSize: 13,
                                  fontFamily: 'monospace',
                                ),
                                decoration: const InputDecoration(
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                RemixIcons.file_copy_line,
                                size: 16,
                                color: AppColors.textMutedOf(context),
                              ),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(
                                    text: settingsProvider.webhookController.text,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Webhook URL copied'),
                                  ),
                                );
                              },
                              tooltip: 'Copy URL',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const StatusBadge(
                            label: 'Verification Active',
                            type: StatusType.active,
                            isSmall: true,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Token hash validated with Meta App Dashboard.',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
