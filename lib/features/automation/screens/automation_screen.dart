import 'package:emychat/features/automation/models/automation_enums.dart';
import 'package:emychat/features/channel/providers/channel_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/app/theme/app_input_decorations.dart';
import 'package:emychat/app/theme/app_text_styles.dart';
import 'package:emychat/core/widgets/app_snackbar.dart';
import 'package:emychat/core/widgets/ghost_button.dart';
import 'package:emychat/core/widgets/gradient_button.dart';
import 'package:emychat/core/widgets/responsive_grid.dart';
import 'package:emychat/core/widgets/studio_card.dart';
import 'package:emychat/core/widgets/studio_icon_box.dart';
import 'package:emychat/core/widgets/studio_page.dart';
import 'package:emychat/core/widgets/studio_page_heading.dart';
import 'package:emychat/core/widgets/studio_pill.dart';

import '../models/automation_model.dart';
import '../models/flow_step_model.dart';
import '../providers/automation_provider.dart';

String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

// ════════════════════════════════════════════════════════════════════════════
//  RECIPES
// ════════════════════════════════════════════════════════════════════════════

class _Recipe {
  const _Recipe({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.platform = 'WhatsApp',
    required this.build,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String platform;
  final Automation Function() build;
}

List<_Recipe> _recipes() => [
  _Recipe(
    title: 'WhatsApp Interactive Lead & Demo Funnel',
    description: 'Full 6-step interactive flow: Auto-welcome, native list options (Book Demo, Brochure, Talk to Agent), lead qualification, and specialist routing.',
    icon: RemixIcons.sparkling_2_line,
    color: AppColors.waColor,
    platform: 'WhatsApp',
    build: () => Automation(
      id: _newId(),
      channelType: 'WHATSAPP',
      name: 'WhatsApp Interactive Lead & Demo Funnel',
      trigger: TriggerType.welcomeMessage,
      steps: [
        FlowStep(
          id: '${_newId()}a',
          type: StepType.sendMessage,
          text: '🎯 Personalized Broadcasts & Campaigns\n🔄 Follow-Up Automation & Cart Recovery\n👥 Shared Team Inbox with Analytics\n\nHow can we help your business today?',
        ),
        FlowStep(
          id: '${_newId()}b',
          type: StepType.quickReplies,
          text: 'Choose an option to continue:',
          options: [
            '📅 Book a Demo',
            '📄 Download Brochure',
            '🗣️ Talk to an Agent',
          ],
        ),
        FlowStep(id: '${_newId()}c', type: StepType.addTag, tag: 'Demo Lead'),
      ],
    ),
  ),
  _Recipe(
    title: 'WhatsApp Catalog & Price Bot',
    description: 'Instantly reply to WhatsApp enquiries with full pricing, PDF catalog and booking options.',
    icon: RemixIcons.whatsapp_line,
    color: AppColors.waColor,
    platform: 'WhatsApp',
    build: () => Automation(
      id: _newId(),
      channelType: 'WHATSAPP',
      name: 'WhatsApp Catalog & Price Bot',
      trigger: TriggerType.dmKeyword,
      keywords: ['PRICE', 'CATALOG', 'BUY', 'ORDER'],
      steps: [
        FlowStep(
          id: '${_newId()}a',
          type: StepType.sendMessage,
          text: 'Hello {first_name}! 👋 Thanks for reaching out on WhatsApp. Here is our pricing and catalog.',
        ),
        FlowStep(
          id: '${_newId()}b',
          type: StepType.quickReplies,
          text: 'How can we help you right now?',
          options: ['View Price List', 'Order Products', 'Talk to Sales'],
        ),
        FlowStep(
          id: '${_newId()}c',
          type: StepType.addTag,
          tag: 'WhatsApp Lead',
        ),
      ],
    ),
  ),
  _Recipe(
    title: 'WhatsApp 24/7 Welcome Flow',
    description: 'Warm greeting for first-time WhatsApp messages with smart routing buttons.',
    icon: RemixIcons.user_smile_line,
    color: AppColors.waColor,
    platform: 'WhatsApp',
    build: () => Automation(
      id: _newId(),
      channelType: 'WHATSAPP',
      name: 'WhatsApp 24/7 Welcome Flow',
      trigger: TriggerType.welcomeMessage,
      steps: [
        FlowStep(
          id: '${_newId()}a',
          type: StepType.sendMessage,
          text:
              'Welcome! 🌟 Thanks for messaging our official WhatsApp support.',
        ),
        FlowStep(id: '${_newId()}b', type: StepType.delay, delayMinutes: 1),
        FlowStep(
          id: '${_newId()}c',
          type: StepType.quickReplies,
          text: 'Choose an option to get started immediately:',
          options: ['Browse Services', 'Track Order', 'Live Agent'],
        ),
      ],
    ),
  ),
  _Recipe(
    title: 'WhatsApp After-Hours Responder',
    description: 'Default fallback message when outside business hours or when no keyword matches.',
    icon: RemixIcons.time_line,
    color: AppColors.waColor,
    platform: 'WhatsApp',
    build: () => Automation(
      id: _newId(),
      channelType: 'WHATSAPP',
      name: 'WhatsApp After-Hours Responder',
      trigger: TriggerType.fallbackDefault,
      steps: [
        FlowStep(
          id: '${_newId()}a',
          type: StepType.sendMessage,
          text: 'Thanks for your message! Our team is currently away, but we will respond as soon as we are online.',
        ),
        FlowStep(
          id: '${_newId()}b',
          type: StepType.addTag,
          tag: 'After-hours Inquiry',
        ),
      ],
    ),
  ),
];

// ════════════════════════════════════════════════════════════════════════════
//  AUTOMATIONS SCREEN
// ════════════════════════════════════════════════════════════════════════════

class AutomationsScreen extends StatefulWidget {
  const AutomationsScreen({super.key});

  @override
  State<AutomationsScreen> createState() => _AutomationsScreenState();
}

class _AutomationsScreenState extends State<AutomationsScreen> {
  AutomationProvider get _provider => context.read<AutomationProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.loadAutomations();
      context.read<ChannelController>().loadChannels();
    });
  }

  void _openBuilder({
    Automation? existing,
    Automation? prefilled,
    String? defaultChannelType,
  }) {
    if (existing == null && prefilled == null) {
      final channelCtrl = context.read<ChannelController>();
      final wa = channelCtrl.primaryWhatsAppAccount;
      prefilled = Automation(
        id: _newId(),
        channelType: 'WHATSAPP',
        whatsAppChannelId: wa?.id,
        whatsAppNumber: wa?.displayPhoneNumber,
        trigger: TriggerType.dmKeyword,
        steps: [FlowStep(id: _newId(), type: StepType.sendMessage)],
      );
    }
    _provider.openBuilder(existing: existing, prefilled: prefilled);
  }

  void _closeBuilder() => _provider.closeBuilder();

  Future<void> _saveAutomation(Automation automation) async {
    final channelCtrl = context.read<ChannelController>();
    if (automation.whatsAppChannelId == null ||
        automation.whatsAppChannelId!.isEmpty) {
      final wa = channelCtrl.primaryWhatsAppAccount;
      if (wa != null) {
        automation.whatsAppChannelId = wa.id;
        automation.whatsAppNumber = wa.displayPhoneNumber;
      }
    }

    final success = await _provider.saveAutomation(automation);
    if (!mounted) return;

    if (success) {
      AppSnackBar.success(
        context,
        automation.status == AutomationStatus.active
            ? 'WhatsApp Automation published and active (Anti-Ban protected)'
            : 'Draft saved successfully',
      );
    } else {
      AppSnackBar.error(
        context,
        _provider.errorMessage ?? 'Failed to save automation',
      );
    }
  }

  Future<void> _toggleStatus(Automation automation, bool enabled) async {
    final success = await _provider.toggleStatus(automation, enabled);
    if (!mounted) return;

    if (success) {
      AppSnackBar.info(
        context,
        enabled
            ? '"${automation.name}" is now active'
            : '"${automation.name}" paused',
      );
    } else {
      AppSnackBar.error(
        context,
        _provider.errorMessage ?? 'Failed to toggle status',
      );
    }
  }

  Future<void> _duplicate(Automation automation) async {
    final success = await _provider.duplicateAutomation(automation);
    if (!mounted) return;

    if (success) {
      AppSnackBar.success(context, 'Automation duplicated as draft');
    } else {
      AppSnackBar.error(
        context,
        _provider.errorMessage ?? 'Failed to duplicate automation',
      );
    }
  }

  void _confirmDelete(Automation automation) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.borderOf(context)),
        ),
        title: Row(
          children: [
            const StudioIconBox(
              RemixIcons.delete_bin_line,
              AppColors.error,
              size: 38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Delete automation',
                style: AppTextStyles.of(context, 18, w: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Text(
          'Delete "${automation.name}"? Its flow will stop running and this cannot be undone.',
          style: AppTextStyles.of(
            context,
            14,
            c: AppColors.textSecondaryOf(context),
            h: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: AppTextStyles.of(
                context,
                14,
                c: AppColors.textSecondaryOf(context),
              ),
            ),
          ),
          GradientButton(
            label: 'Delete',
            icon: RemixIcons.delete_bin_line,
            onTap: () async {
              Navigator.of(ctx).pop();
              final success = await _provider.deleteAutomation(automation.id);
              if (!mounted) return;

              if (success) {
                AppSnackBar.success(context, 'Automation deleted');
              } else {
                AppSnackBar.error(
                  context,
                  _provider.errorMessage ?? 'Failed to delete automation',
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showRecipesDialog() {
    final recipes = _recipes();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.cardOf(context),
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: AppColors.borderOf(context)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StudioIconBox(
                      RemixIcons.magic_line,
                      AppColors.primaryOf(context),
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready-made recipes',
                            style: AppTextStyles.of(
                              context,
                              18,
                              w: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Start from a proven flow and edit anything.',
                            style: AppTextStyles.of(
                              context,
                              12.5,
                              c: AppColors.textMutedOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: Icon(
                        RemixIcons.close_line,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: recipes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _RecipeCard(
                      recipe: recipes[i],
                      onUse: () {
                        Navigator.of(ctx).pop();
                        _openBuilder(prefilled: recipes[i].build());
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AutomationProvider>(
      builder: (context, provider, _) {
        if (provider.builderDraft != null) {
          return _AutomationBuilder(
            key: ValueKey(provider.builderDraft!.id),
            initial: provider.builderDraft!,
            isEdit: provider.builderIsEdit,
            onBack: _closeBuilder,
            onSave: _saveAutomation,
          );
        }

        if (provider.isLoading && provider.items.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(60),
              child: CircularProgressIndicator(
                color: AppColors.primaryOf(context),
              ),
            ),
          );
        }

        final active = provider.activeCount;
        final paused = provider.pausedCount;
        final drafts = provider.draftCount;
        final totalSent = provider.totalMessagesSent;
        final items = provider.items;
        final list = provider.filteredAutomations;

        return StudioPage(
          children: [
            StudioPageHeading(
              actions: [
                GhostButton(
                  label: 'Refresh',
                  icon: RemixIcons.refresh_line,
                  onTap: () => provider.loadAutomations(),
                ),
                GhostButton(
                  label: 'Browse recipes',
                  icon: RemixIcons.magic_line,
                  onTap: _showRecipesDialog,
                ),
                GradientButton(
                  label: 'New automation',
                  icon: RemixIcons.add_line,
                  onTap: () => _openBuilder(),
                ),
              ],
            ),
            _AutomationHeroBanner(
              activeCount: active,
              totalCount: provider.totalCount,
              onCreate: () => _openBuilder(),
              onRecipes: _showRecipesDialog,
            ),
            ResponsiveGrid(
              minItemWidth: 230,
              maxColumns: 4,
              spacing: 16,
              children: [
                _StatCard(
                  icon: RemixIcons.git_branch_line,
                  label: 'Total automations',
                  value: '${provider.totalCount}',
                  subtitle: 'All created workflows',
                  accent: AppColors.primaryOf(context),
                ),
                _StatCard(
                  icon: RemixIcons.checkbox_circle_line,
                  label: 'Active',
                  value: '$active',
                  subtitle: 'Currently running',
                  accent: AppColors.success,
                ),
                _StatCard(
                  icon: RemixIcons.pause_circle_line,
                  label: 'Paused & drafts',
                  value: '${paused + drafts}',
                  subtitle: 'Not running yet',
                  accent: AppColors.warning,
                ),
                _StatCard(
                  icon: RemixIcons.chat_3_line,
                  label: 'Messages triggered',
                  value: '$totalSent',
                  subtitle: 'Automated conversations',
                  accent: AppColors.primaryOf(context),
                ),
              ],
            ),
            StudioCard(
              hoverable: false,
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final wide = c.maxWidth > 760;
                        final titleBlock = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your automations',
                              style: AppTextStyles.of(
                                context,
                                17,
                                w: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Manage all your WhatsApp workflows.',
                              style: AppTextStyles.of(
                                context,
                                12.5,
                                c: AppColors.textMutedOf(context),
                              ),
                            ),
                          ],
                        );

                        final search = SizedBox(
                          width: wide ? 260 : double.infinity,
                          child: TextField(
                            controller: provider.searchController,
                            style: AppTextStyles.of(context, 13.5),
                            decoration: AppInputDecorations.of(
                              context,
                              'Search name or keyword...',
                              icon: RemixIcons.search_line,
                            ),
                          ),
                        );

                        return wide
                            ? Row(
                                children: [
                                  Expanded(child: titleBlock),
                                  search,
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  titleBlock,
                                  const SizedBox(height: 14),
                                  search,
                                ],
                              );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                    child: StudioChips(
                      options: [
                        'All (${provider.totalCount})',
                        'Active ($active)',
                        'Paused ($paused)',
                        'Drafts ($drafts)',
                      ],
                      selected: provider.selectedFilter,
                      onChanged: provider.changeFilter,
                    ),
                  ),
                  Divider(height: 1, color: AppColors.borderOf(context)),
                  if (items.isEmpty)
                    _EmptyState(
                      onCreate: () => _openBuilder(),
                      onRecipes: _showRecipesDialog,
                    )
                  else if (list.isEmpty)
                    const _NoResults()
                  else
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: ResponsiveGrid(
                        minItemWidth: 440,
                        maxColumns: 2,
                        spacing: 20,
                        children: list
                            .map(
                              (automation) => _AutomationCard(
                                automation: automation,
                                onEdit: () =>
                                    _openBuilder(existing: automation),
                                onDuplicate: () => _duplicate(automation),
                                onDelete: () => _confirmDelete(automation),
                                onToggle: (value) =>
                                    _toggleStatus(automation, value),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
            _WhatsAppAutomationBanner(
              onCreateWhatsApp: () =>
                  _openBuilder(defaultChannelType: 'WHATSAPP'),
              onBrowseRecipes: _showRecipesDialog,
            ),
          ],
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  HERO BANNER
// ════════════════════════════════════════════════════════════════════════════

class _AutomationHeroBanner extends StatelessWidget {
  const _AutomationHeroBanner({
    required this.activeCount,
    required this.totalCount,
    required this.onCreate,
    required this.onRecipes,
  });

  final int activeCount;
  final int totalCount;
  final VoidCallback onCreate;
  final VoidCallback onRecipes;

  @override
  Widget build(BuildContext context) {
    return StudioCard(
      hoverable: false,
      padding: const EdgeInsets.all(26),

      child: LayoutBuilder(
        builder: (context, c) {
          final isWide = c.maxWidth > 880;
          final left = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StudioPill(
                    activeCount > 0
                        ? '$activeCount Running'
                        : 'No Active Automations',
                    color: activeCount > 0
                        ? AppColors.success
                        : AppColors.textMutedOf(context),
                    icon: RemixIcons.flashlight_line,
                  ),
                  const StudioPill(
                    'WhatsApp Live',
                    color: AppColors.waColor,
                    icon: RemixIcons.whatsapp_line,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Automation Studio',
                style: AppTextStyles.of(
                  context,
                  28,
                  w: FontWeight.w700,
                  ls: -.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Build WhatsApp conversation flows that reply to messages and keywords instantly, qualify leads, and hand over to your team when it matters.',
                style: AppTextStyles.of(
                  context,
                  14.5,
                  c: AppColors.textSecondaryOf(context),
                  h: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  GradientButton(
                    label: 'Create automation',
                    icon: RemixIcons.add_circle_line,
                    onTap: onCreate,
                  ),
                  GhostButton(
                    label: 'Browse recipes',
                    icon: RemixIcons.magic_line,
                    onTap: onRecipes,
                  ),
                ],
              ),
            ],
          );

          final summaryBox = Container(
            width: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.isDark(context)
                  ? Colors.white.withValues(alpha: .03)
                  : AppColors.cardMutedOf(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.isDark(context)
                    ? Colors.white.withValues(alpha: .08)
                    : AppColors.borderSubtleOf(context),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Flow Engine',
                      style: AppTextStyles.of(context, 14, w: FontWeight.w700),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: .7),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _MiniStatusRow(
                  icon: RemixIcons.whatsapp_line,
                  color: AppColors.waColor,
                  label: 'WhatsApp',
                  value: '$totalCount flows',
                ),
                const SizedBox(height: 10),
                _MiniStatusRow(
                  icon: RemixIcons.flashlight_line,
                  color: AppColors.primaryOf(context),
                  label: 'Triggers',
                  value: '3 available',
                ),
                const SizedBox(height: 10),
                _MiniStatusRow(
                  icon: RemixIcons.shield_check_line,
                  color: AppColors.primaryOf(context),
                  label: 'Policy',
                  value: 'Anti-Ban Protected',
                ),
              ],
            ),
          );

          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: left),
                    const SizedBox(width: 32),
                    summaryBox,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [left, const SizedBox(height: 20), summaryBox],
                );
        },
      ),
    );
  }
}

class _MiniStatusRow extends StatelessWidget {
  const _MiniStatusRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.of(
            context,
            12.5,
            c: AppColors.textSecondaryOf(context),
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.of(context, 12.5, w: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  STAT CARD
// ════════════════════════════════════════════════════════════════════════════

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return StudioCard(
      hoverable: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudioIconBox(icon, accent, size: 40),
          const SizedBox(height: 18),
          Text(
            value,
            style: AppTextStyles.of(context, 30, w: FontWeight.w700, ls: -1),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.of(context, 13.5, w: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: AppTextStyles.of(
              context,
              12,
              c: AppColors.textMutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  EMPTY / NO RESULTS
// ════════════════════════════════════════════════════════════════════════════

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate, required this.onRecipes});

  final VoidCallback onCreate;
  final VoidCallback onRecipes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryOf(context).withValues(alpha: .22),
                      AppColors.primaryOf(context).withValues(alpha: .06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.primaryOf(context).withValues(alpha: .25),
                  ),
                ),
                child: Icon(
                  RemixIcons.git_branch_line,
                  size: 34,
                  color: AppColors.primaryOf(context),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'No automations yet',
                style: AppTextStyles.of(context, 20, w: FontWeight.w700),
              ),
              const SizedBox(height: 9),
              Text(
                'Create your first WhatsApp automation to automatically respond to messages, keywords, and welcome flows.',
                textAlign: TextAlign.center,
                style: AppTextStyles.of(
                  context,
                  14,
                  c: AppColors.textSecondaryOf(context),
                  h: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  GradientButton(
                    label: 'Create your first automation',
                    icon: RemixIcons.add_line,
                    onTap: onCreate,
                  ),
                  GhostButton(
                    label: 'Use a recipe',
                    icon: RemixIcons.magic_line,
                    onTap: onRecipes,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(
              RemixIcons.search_line,
              size: 28,
              color: AppColors.textMutedOf(context),
            ),
            const SizedBox(height: 12),
            Text(
              'No automations match your filters',
              style: AppTextStyles.of(
                context,
                14,
                c: AppColors.textSecondaryOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  AUTOMATION CARD
// ════════════════════════════════════════════════════════════════════════════

class _AutomationCard extends StatelessWidget {
  const _AutomationCard({
    required this.automation,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
    required this.onToggle,
  });

  final Automation automation;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final a = automation;
    final isActive = a.status == AutomationStatus.active;
    final isDraft = a.status == AutomationStatus.draft;
    final primaryColor = AppColors.waColor;
    final channelIcon = RemixIcons.whatsapp_line;
    final channelLabel =
        'WhatsApp · ${a.trigger.title}${a.whatsAppNumber != null && a.whatsAppNumber!.isNotEmpty ? ' · ${a.whatsAppNumber}' : ''}';

    return StudioCard(
      hoverable: true,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudioIconBox(channelIcon, primaryColor, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            a.name.isEmpty ? 'Untitled automation' : a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.of(
                              context,
                              16.5,
                              w: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StudioPill(
                          a.status.label,
                          color: AppColors.statusColor(a.status.label),
                        ),
                        const SizedBox(width: 6),
                        const StudioPill(
                          'Anti-Ban',
                          color: AppColors.waColor,
                          icon: RemixIcons.shield_check_line,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      channelLabel,
                      style: AppTextStyles.of(
                        context,
                        12.5,
                        c: AppColors.textMutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                color: AppColors.cardOf(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: AppColors.borderOf(context)),
                ),
                icon: Icon(
                  RemixIcons.more_2_fill,
                  size: 18,
                  color: AppColors.textMutedOf(context),
                ),
                onSelected: (v) {
                  if (v == 'edit') onEdit();
                  if (v == 'duplicate') onDuplicate();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (menuContext) => [
                  _menuItem(
                    menuContext,
                    'edit',
                    RemixIcons.edit_line,
                    'Edit flow',
                  ),
                  _menuItem(
                    menuContext,
                    'duplicate',
                    RemixIcons.file_copy_line,
                    'Duplicate',
                  ),
                  _menuItem(
                    menuContext,
                    'delete',
                    RemixIcons.delete_bin_line,
                    'Delete',
                    color: AppColors.error,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Flow summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardMutedOf(context).withValues(alpha: .45),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flow',
                  style: AppTextStyles.of(
                    context,
                    11.5,
                    c: AppColors.textMutedOf(context),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 8,
                  children: [
                    _FlowNode(icon: a.trigger.icon, color: primaryColor),
                    ...a.steps
                        .take(5)
                        .expand(
                          (s) => [
                            Icon(
                              RemixIcons.arrow_right_s_line,
                              size: 16,
                              color: AppColors.textMutedOf(context),
                            ),
                            _FlowNode(icon: s.type.icon, color: s.type.color),
                          ],
                        ),
                    if (a.steps.length > 5)
                      Text(
                        '+${a.steps.length - 5}',
                        style: AppTextStyles.of(
                          context,
                          12,
                          w: FontWeight.w600,
                          c: AppColors.textSecondaryOf(context),
                        ),
                      ),
                  ],
                ),
                if (a.trigger.usesKeywords && a.keywords.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(height: 1, color: AppColors.borderOf(context)),
                  const SizedBox(height: 12),
                  Text(
                    a.exactMatch ? 'Exact keywords' : 'Keywords (contains)',
                    style: AppTextStyles.of(
                      context,
                      11.5,
                      c: AppColors.textMutedOf(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: a.keywords
                        .map((k) => _KeywordChip(label: k))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Icon(
                RemixIcons.chat_3_line,
                size: 14,
                color: AppColors.textSecondaryOf(context),
              ),
              const SizedBox(width: 6),
              Text(
                '${a.messagesSent} sent · ${a.steps.length} steps',
                style: AppTextStyles.of(
                  context,
                  12.5,
                  c: AppColors.textSecondaryOf(context),
                ),
              ),
              const Spacer(),
              if (isDraft)
                GhostButton(
                  label: 'Continue editing',
                  icon: RemixIcons.edit_line,
                  onTap: onEdit,
                )
              else ...[
                Text(
                  isActive ? 'Running' : 'Paused',
                  style: AppTextStyles.of(
                    context,
                    12.5,
                    c: AppColors.textMutedOf(context),
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: isActive,
                  onChanged: onToggle,
                  thumbColor: const WidgetStatePropertyAll(Colors.white),
                  trackColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.selected)
                        ? AppColors.success
                        : AppColors.borderOf(context),
                  ),
                  trackOutlineColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    BuildContext context,
    String value,
    IconData icon,
    String label, {
    Color? color,
  }) {
    final effectiveColor = color ?? AppColors.textOf(context);
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 16, color: effectiveColor),
          const SizedBox(width: 10),
          Text(label, style: AppTextStyles.of(context, 13, c: effectiveColor)),
        ],
      ),
    );
  }
}

class _FlowNode extends StatelessWidget {
  const _FlowNode({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Icon(icon, size: 15, color: color),
    );
  }
}

class _KeywordChip extends StatelessWidget {
  const _KeywordChip({required this.label, this.onRemove});

  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(9, 4, onRemove == null ? 9 : 5, 4),
      decoration: BoxDecoration(
        color: AppColors.primaryOf(context).withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primaryOf(context).withValues(alpha: .25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.of(
              context,
              11.5,
              w: FontWeight.w600,
              c: AppColors.primaryOf(context),
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  RemixIcons.close_line,
                  size: 13,
                  color: AppColors.primaryOf(context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  RECIPE CARD
// ════════════════════════════════════════════════════════════════════════════

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.onUse});

  final _Recipe recipe;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return StudioCard(
      hoverable: true,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudioIconBox(recipe.icon, recipe.color, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        recipe.title,
                        style: AppTextStyles.of(
                          context,
                          14.5,
                          w: FontWeight.w700,
                        ),
                      ),
                    ),
                    const StudioPill(
                      'WhatsApp',
                      color: AppColors.waColor,
                      icon: RemixIcons.whatsapp_line,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  recipe.description,
                  style: AppTextStyles.of(
                    context,
                    12.5,
                    c: AppColors.textSecondaryOf(context),
                    h: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                GhostButton(
                  label: 'Use recipe',
                  icon: RemixIcons.arrow_right_line,
                  onTap: onUse,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  WHATSAPP AUTOMATION SPOTLIGHT
// ════════════════════════════════════════════════════════════════════════════

class _WhatsAppAutomationBanner extends StatelessWidget {
  const _WhatsAppAutomationBanner({
    required this.onCreateWhatsApp,
    required this.onBrowseRecipes,
  });

  final VoidCallback onCreateWhatsApp;
  final VoidCallback onBrowseRecipes;

  @override
  Widget build(BuildContext context) {
    final channelCtrl = context.watch<ChannelController>();
    final primaryWa = channelCtrl.primaryWhatsAppAccount;
    final isConnected = channelCtrl.isWhatsAppConnected;

    return StudioCard(
      hoverable: false,
      padding: const EdgeInsets.all(26),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StudioIconBox(
                RemixIcons.whatsapp_line,
                AppColors.waColor,
                size: 46,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WhatsApp Automations Studio',
                      style: AppTextStyles.of(context, 17, w: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isConnected
                          ? '${primaryWa?.displayPhoneNumber ?? "Connected"} · ${primaryWa?.name ?? "Linked Device"} · Active Session'
                          : 'Baileys Multi-Device Protocol · 10 Golden Anti-Ban Rules',
                      style: AppTextStyles.of(
                        context,
                        12.5,
                        c: AppColors.textMutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              StudioPill(
                isConnected ? 'Active & Protected' : 'Ready to Link',
                color: isConnected ? AppColors.waColor : AppColors.warning,
                icon: isConnected
                    ? RemixIcons.checkbox_circle_line
                    : RemixIcons.link,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            isConnected
                ? 'Automate inbound keyword replies, send instant welcome menus, qualify leads with multi-step questions, deliver PDF brochures, and route inquiries to live specialists on WhatsApp.'
                : 'Connect your WhatsApp phone or business number in under 15 seconds in the Channel tab to enable automated keyword flows, interactive welcome menus, lead capture, and instant auto-responders.',
            style: AppTextStyles.of(
              context,
              13.5,
              c: AppColors.textSecondaryOf(context),
              h: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _WaShieldPill(
                label: 'Native Interactive Menus & Buttons',
                icon: RemixIcons.list_check,
              ),
              _WaShieldPill(
                label: 'Multi-Step Lead Qualification',
                icon: RemixIcons.sparkling_2_line,
              ),
              _WaShieldPill(
                label: 'PDF Brochure & Catalog Delivery',
                icon: RemixIcons.file_pdf_2_line,
              ),
              _WaShieldPill(
                label: 'Live Specialist & Agent Routing',
                icon: RemixIcons.customer_service_2_line,
              ),
              _WaShieldPill(
                label: 'Anti-Ban Rate Limiter & Cooldown',
                icon: RemixIcons.shield_check_line,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              GradientButton(
                label: 'Create WhatsApp flow',
                icon: RemixIcons.add_line,
                onTap: onCreateWhatsApp,
              ),
              const SizedBox(width: 12),
              GhostButton(
                label: 'WhatsApp recipes',
                icon: RemixIcons.magic_line,
                onTap: onBrowseRecipes,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaShieldPill extends StatelessWidget {
  const _WaShieldPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.waColor.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.waColor.withValues(alpha: .22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: AppColors.waColor),
          const SizedBox(width: 7),
          Text(
            label,
            style: AppTextStyles.of(
              context,
              12,
              c: AppColors.textSecondaryOf(context),
              w: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  BUILDER  (create / edit flow)
// ════════════════════════════════════════════════════════════════════════════

class _AutomationBuilder extends StatefulWidget {
  const _AutomationBuilder({
    super.key,
    required this.initial,
    required this.isEdit,
    required this.onBack,
    required this.onSave,
  });

  final Automation initial;
  final bool isEdit;
  final VoidCallback onBack;
  final ValueChanged<Automation> onSave;

  @override
  State<_AutomationBuilder> createState() => _AutomationBuilderState();
}

class _AutomationBuilderState extends State<_AutomationBuilder> {
  AutomationProvider get _provider => context.read<AutomationProvider>();

  Automation get _automation => _provider.builderDraft ?? widget.initial;

  TextEditingController get _name => _provider.nameController!;
  TextEditingController get _kw => _provider.keywordController;

  TriggerType get _trigger => _automation.trigger;
  List<String> get _keywords => _provider.keywords;
  bool get _exact => _automation.exactMatch;
  List<FlowStep> get _steps => _provider.steps;

  void _addKeywords(String raw) => _provider.addKeywords(raw);

  void _addStep(StepType type) {
    if (_provider.stepCount >= AutomationProvider.maxSteps) {
      AppSnackBar.info(
        context,
        'You can add up to ${AutomationProvider.maxSteps} steps',
      );
      return;
    }
    _provider.addStep(type);
  }

  void _moveStep(int index, int delta) {
    if (index < 0 || index >= _steps.length) return;
    final id = _steps[index].id;
    if (delta < 0) {
      _provider.moveStepUp(id);
    } else if (delta > 0) {
      _provider.moveStepDown(id);
    }
  }

  void _removeStep(int index) {
    if (_steps.length <= 1) {
      AppSnackBar.info(context, 'A flow needs at least one step');
      return;
    }
    _provider.removeStep(_steps[index].id);
  }

  void _saveDraft() {
    final automation = _provider.composeAutomation(_provider.draftSaveStatus);
    if (automation != null) widget.onSave(automation);
  }

  void _publish() {
    final error = _provider.validateForPublish();
    if (error != null) {
      AppSnackBar.error(context, error);
      return;
    }

    final automation = _provider.composeAutomation(_provider.publishStatus);
    if (automation != null) widget.onSave(automation);
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  //  Wide screens : editor scrolls on the left, iPhone preview is FIXED right.
  //  Narrow screens: "Preview" button opens the phone in a dialog.

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) => LayoutBuilder(
        builder: (context, c) {
          final fixedPreview = c.maxWidth > 1100 && c.maxHeight.isFinite;

          final page = StudioPage(
            children: [
              StudioPageHeading(
                actions: [
                  GhostButton(
                    label: 'Back',
                    icon: RemixIcons.arrow_left_line,
                    onTap: widget.onBack,
                  ),
                  if (!fixedPreview)
                    GhostButton(
                      label: 'Preview',
                      icon: RemixIcons.smartphone_line,
                      onTap: _showPreviewDialog,
                    ),
                  GhostButton(
                    label: _provider.isSaving ? 'Saving...' : 'Save draft',
                    icon: RemixIcons.save_line,
                    onTap: _provider.isSaving ? null : _saveDraft,
                  ),
                  GradientButton(
                    label: _provider.isSaving
                        ? 'Publishing...'
                        : (widget.isEdit ? 'Update & publish' : 'Publish'),
                    icon: RemixIcons.rocket_line,
                    onTap: _provider.isSaving ? null : _publish,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSetupCard(),
                  const SizedBox(height: 20),
                  _buildTriggerCard(),
                  const SizedBox(height: 20),
                  _buildFlowCard(),
                ],
              ),
            ],
          );

          if (!fixedPreview) return page;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: page), // only this side scrolls
              _FixedPreviewPanel(
                isWhatsApp: _automation.isWhatsApp,
                trigger: _trigger,
                keywords: _keywords,
                steps: _steps,
                whatsAppNumber: _automation.whatsAppNumber,
              ), // this side never scrolls
            ],
          );
        },
      ),
    );
  }

  void _showPreviewDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .88,
          child: Stack(
            children: [
              Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: _WhatsAppPhone(
                    trigger: _trigger,
                    keywords: List.of(_keywords),
                    steps: _steps.map((s) => s.copy()).toList(),
                    whatsAppNumber: _automation.whatsAppNumber,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.cardOf(context),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: Icon(
                    RemixIcons.close_line,
                    color: AppColors.textOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section 1: Setup ───────────────────────────────────────────────────────

  Widget _buildSetupCard() {
    final channelCtrl = context.watch<ChannelController>();
    final primaryWa = channelCtrl.primaryWhatsAppAccount;

    return _SectionCard(
      number: 1,
      title: 'Setup',
      subtitle: 'Name your automation and configure your WhatsApp channel.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FieldLabel('Automation name'),
          TextField(
            controller: _name,
            style: AppTextStyles.of(context, 13.5),
            decoration: AppInputDecorations.of(
              context,
              'e.g. Free guide lead magnet',
              icon: RemixIcons.edit_line,
            ),
          ),
          const SizedBox(height: 18),
          const _FieldLabel('Channel'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ChannelTile(
                icon: RemixIcons.whatsapp_line,
                color: AppColors.waColor,
                title: 'WhatsApp',
                subtitle: primaryWa != null
                    ? '${primaryWa.displayPhoneNumber} · Active'
                    : 'Linked device protocol',
                selected: true,
                comingSoon: false,
                onTap: () {
                  if (!channelCtrl.isWhatsAppConnected) {
                    AppSnackBar.info(
                      context,
                      'Please connect your WhatsApp channel first in the Channel tab.',
                    );
                    return;
                  }
                  _provider.setDraftWhatsAppChannel(
                    primaryWa?.id,
                    number: primaryWa?.displayPhoneNumber,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.waColor.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.waColor.withValues(alpha: .25),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  RemixIcons.shield_check_line,
                  size: 18,
                  color: AppColors.waColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '10 Anti-Ban Safeguards Active: Outbound rate limiting (20/min), natural typing delay (1.0–1.8s), onWhatsApp validation, and official macOS·Chrome fingerprint.',
                    style: AppTextStyles.of(
                      context,
                      12,
                      c: AppColors.textSecondaryOf(context),
                      h: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Section 2: Trigger ─────────────────────────────────────────────────────

  Widget _buildTriggerCard() {
    const availableTriggers = [
      TriggerType.dmKeyword,
      TriggerType.welcomeMessage,
      TriggerType.fallbackDefault,
    ];

    return _SectionCard(
      number: 2,
      title: 'Trigger',
      subtitle: _automation.isWhatsApp
          ? 'Choose what starts this WhatsApp automation.'
          : 'Choose what starts this automation.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResponsiveGrid(
            minItemWidth: 240,
            maxColumns: 2,
            spacing: 12,
            children: availableTriggers
                .map(
                  (t) => _TriggerTile(
                    type: t,
                    selected: t == _trigger,
                    onTap: () => _provider.changeTrigger(t),
                  ),
                )
                .toList(),
          ),
          if (_trigger.usesKeywords) ...[
            const SizedBox(height: 22),
            const _FieldLabel('Keywords'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _kw,
                    style: AppTextStyles.of(context, 13.5),
                    onSubmitted: _addKeywords,
                    decoration: AppInputDecorations.of(
                      context,
                      'Type a keyword and press enter (comma separated)',
                      icon: RemixIcons.price_tag_3_line,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GhostButton(
                  label: 'Add',
                  icon: RemixIcons.add_line,
                  onTap: () => _addKeywords(_kw.text),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_keywords.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final k in _keywords)
                    _KeywordChip(
                      label: k,
                      onRemove: () => _provider.removeKeyword(k),
                    ),
                ],
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Suggestions:',
                    style: AppTextStyles.of(
                      context,
                      12,
                      c: AppColors.textMutedOf(context),
                    ),
                  ),
                  for (final s in const ['PRICE', 'INFO', 'LINK', 'GUIDE'])
                    _ChoicePill(
                      label: s,
                      selected: false,
                      onTap: () => _addKeywords(s),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            const _FieldLabel('Match rule'),
            Wrap(
              spacing: 8,
              children: [
                _ChoicePill(
                  label: 'Contains keyword',
                  selected: !_exact,
                  onTap: () => _provider.changeExactMatch(false),
                ),
                _ChoicePill(
                  label: 'Exact match',
                  selected: _exact,
                  onTap: () => _provider.changeExactMatch(true),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 16),
            _InfoStrip(
              text: _trigger == TriggerType.storyMention
                  ? 'Runs whenever someone mentions your account in their story. No keyword needed.'
                  : 'Runs for every reply to your stories. No keyword needed.',
            ),
          ],
        ],
      ),
    );
  }

  // ── Section 3: Flow ────────────────────────────────────────────────────────

  Widget _buildFlowCard() {
    return _SectionCard(
      number: 3,
      title: 'Conversation flow',
      subtitle: 'Steps run in order, top to bottom.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Trigger start node
          Row(
            children: [
              SizedBox(
                width: 40,
                child: Center(
                  child: StudioIconBox(
                    _trigger.icon,
                    AppColors.waColor,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'When: ${_trigger.title.toLowerCase()}'
                  '${_trigger.usesKeywords && _keywords.isNotEmpty ? ' → ${_keywords.join(', ')}' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.of(context, 13, w: FontWeight.w600),
                ),
              ),
            ],
          ),
          for (int i = 0; i < _steps.length; i++)
            IntrinsicHeight(
              key: ValueKey(_steps[i].id),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 40,
                    child: Column(
                      children: [
                        Container(
                          width: 2,
                          height: 12,
                          color: AppColors.borderOf(context),
                        ),
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _steps[i].type.color.withValues(alpha: .16),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _steps[i].type.color.withValues(alpha: .5),
                            ),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: AppTextStyles.of(
                              context,
                              11.5,
                              w: FontWeight.w700,
                              c: _steps[i].type.color,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppColors.borderOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
                      child: _StepEditor(
                        step: _steps[i],
                        canMoveUp: i > 0,
                        canMoveDown: i < _steps.length - 1,
                        onMoveUp: () => _moveStep(i, -1),
                        onMoveDown: () => _moveStep(i, 1),
                        onDelete: () => _removeStep(i),
                        onChanged: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              const SizedBox(width: 50),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add a step',
                      style: AppTextStyles.of(
                        context,
                        12,
                        c: AppColors.textMutedOf(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in StepType.values)
                          if (!_automation.isWhatsApp ||
                              t != StepType.replyComment)
                            _AddStepChip(type: t, onTap: () => _addStep(t)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  STEP EDITOR
// ════════════════════════════════════════════════════════════════════════════

class _StepEditor extends StatefulWidget {
  const _StepEditor({
    required this.step,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
    required this.onChanged,
  });

  final FlowStep step;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;
  final VoidCallback onChanged;

  @override
  State<_StepEditor> createState() => _StepEditorState();
}

class _StepEditorState extends State<_StepEditor> {
  AutomationProvider get _provider => context.read<AutomationProvider>();

  FlowStep get s => widget.step;

  TextEditingController get _text => _provider.stepTextController(s.id);

  TextEditingController get _option => _provider.optionController(s.id);

  void _insertVariable() {
    _provider.insertVariable(s.id);
  }

  void _addOption(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return;

    if (s.options.length >= AutomationProvider.maxQuickReplies) {
      AppSnackBar.info(
        context,
        'Maximum ${AutomationProvider.maxQuickReplies} quick replies allowed',
      );
      return;
    }

    if (s.options.contains(value)) return;
    _provider.addQuickReply(s.id, value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        final color = s.type.color;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardMutedOf(context).withValues(alpha: .45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StudioIconBox(s.type.icon, color, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.type.label,
                      style: AppTextStyles.of(
                        context,
                        13.5,
                        w: FontWeight.w700,
                      ),
                    ),
                  ),
                  _IconAction(
                    icon: RemixIcons.arrow_up_s_line,
                    onTap: widget.canMoveUp ? widget.onMoveUp : null,
                  ),
                  _IconAction(
                    icon: RemixIcons.arrow_down_s_line,
                    onTap: widget.canMoveDown ? widget.onMoveDown : null,
                  ),
                  _IconAction(
                    icon: RemixIcons.delete_bin_line,
                    color: AppColors.error,
                    onTap: widget.onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _body(),
            ],
          ),
        );
      },
    );
  }

  Widget _body() {
    switch (s.type) {
      case StepType.sendMessage:
      case StepType.replyComment:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 5,
              maxLength: 1000,
              style: AppTextStyles.of(context, 13.5, h: 1.4),
              onChanged: (value) => _provider.updateStepText(s.id, value),
              decoration: AppInputDecorations.of(
                context,
                s.type == StepType.replyComment
                    ? 'Public reply under the comment...'
                    : 'Write the message your customer will receive...',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _ChoicePill(
                  label: '{first_name}',
                  selected: false,
                  onTap: _insertVariable,
                ),
                const Spacer(),
                Text(
                  '${_text.text.length}/1000',
                  style: AppTextStyles.of(
                    context,
                    11.5,
                    c: AppColors.textMutedOf(context),
                  ),
                ),
              ],
            ),
          ],
        );

      case StepType.quickReplies:
        final isWhatsApp = _provider.builderDraft?.channelType == 'WHATSAPP';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _text,
              minLines: 2,
              maxLines: 4,
              style: AppTextStyles.of(context, 13.5, h: 1.4),
              onChanged: (value) => _provider.updateStepText(s.id, value),
              decoration: AppInputDecorations.of(
                context,
                isWhatsApp
                    ? 'Prompt or menu description (e.g. Choose an option:)'
                    : 'Ask a question...',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _option,
                    style: AppTextStyles.of(context, 13.5),
                    onSubmitted: _addOption,
                    decoration: AppInputDecorations.of(
                      context,
                      isWhatsApp
                          ? 'Option / Button label (e.g. 📅 Book a Demo)'
                          : 'Button label (max 3)',
                      icon: RemixIcons.list_check,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GhostButton(
                  label: 'Add',
                  icon: RemixIcons.add_line,
                  onTap: () => _addOption(_option.text),
                ),
              ],
            ),
            if (isWhatsApp) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    RemixIcons.information_line,
                    size: 13,
                    color: AppColors.waColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'WhatsApp automatically renders 1-3 options as Quick Reply buttons, and 4-10 options as a Native List Menu (Bottom Sheet).',
                      style: AppTextStyles.of(
                        context,
                        11,
                        c: AppColors.waColor.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (s.options.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final option in s.options)
                    _KeywordChip(
                      label: option,
                      onRemove: () => _provider.removeQuickReply(s.id, option),
                    ),
                ],
              ),
            ],
          ],
        );

      case StepType.delay:
        const presets = {
          '1 min': 1,
          '5 min': 5,
          '30 min': 30,
          '1 hour': 60,
          '24 hours': 1440,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pause the flow before the next step.',
              style: AppTextStyles.of(
                context,
                12.5,
                c: AppColors.textMutedOf(context),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in presets.entries)
                  _ChoicePill(
                    label: entry.key,
                    selected: s.delayMinutes == entry.value,
                    onTap: () => _provider.updateDelay(s.id, entry.value),
                  ),
              ],
            ),
          ],
        );

      case StepType.addTag:
        return TextField(
          controller: _text,
          style: AppTextStyles.of(context, 13.5),
          onChanged: (value) => _provider.updateStepText(s.id, value),
          decoration: AppInputDecorations.of(
            context,
            'Tag name, e.g. Hot lead',
            icon: RemixIcons.price_tag_3_line,
          ),
        );
    }
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({required this.icon, required this.onTap, this.color});

  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textSecondaryOf(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 17,
          color: onTap == null
              ? effectiveColor.withValues(alpha: .3)
              : effectiveColor,
        ),
      ),
    );
  }
}

class _AddStepChip extends StatelessWidget {
  const _AddStepChip({required this.type, required this.onTap});

  final StepType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: type.color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: type.color.withValues(alpha: .28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(type.icon, size: 15, color: type.color),
            const SizedBox(width: 7),
            Text(
              type.label,
              style: AppTextStyles.of(
                context,
                12.5,
                w: FontWeight.w600,
                c: type.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  LIVE PREVIEW  –  fixed iPhone + real WhatsApp chat view
// ════════════════════════════════════════════════════════════════════════════

// ── Fixed side panel (never scrolls) ─────────────────────────────────────────

class _FixedPreviewPanel extends StatelessWidget {
  const _FixedPreviewPanel({
    this.isWhatsApp = true,
    required this.trigger,
    required this.keywords,
    required this.steps,
    this.whatsAppNumber,
  });

  final bool isWhatsApp;
  final TriggerType trigger;
  final List<String> keywords;
  final List<FlowStep> steps;
  final String? whatsAppNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 450,
      margin: const EdgeInsets.fromLTRB(0, 24, 24, 24),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                RemixIcons.smartphone_line,
                size: 17,
                color: AppColors.waColor,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live preview',
                      style: AppTextStyles.of(context, 13, w: FontWeight.w700),
                    ),
                    Text(
                      'Updates as you edit your flow',
                      style: AppTextStyles.of(
                        context,
                        10.5,
                        c: AppColors.textMutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              const StudioPill(
                'WhatsApp',
                color: AppColors.waColor,
                icon: RemixIcons.whatsapp_line,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: _WhatsAppPhone(
                  trigger: trigger,
                  keywords: keywords,
                  steps: steps,
                  whatsAppNumber: whatsAppNumber,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sample WhatsApp chat · Anti-Ban delay & rate-limit active',
            style: AppTextStyles.of(
              context,
              10.5,
              c: AppColors.textMutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

// ── iPhone + WhatsApp Chat ────────────────────────────────────────────────────

class _WhatsAppPhone extends StatefulWidget {
  const _WhatsAppPhone({
    required this.trigger,
    required this.keywords,
    required this.steps,
    this.whatsAppNumber,
  });

  final TriggerType trigger;
  final List<String> keywords;
  final List<FlowStep> steps;
  final String? whatsAppNumber;

  @override
  State<_WhatsAppPhone> createState() => _WhatsAppPhoneState();
}

class _WhatsAppPhoneState extends State<_WhatsAppPhone> {
  static const double _screenW = 393;
  static const double _screenH = 852;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollToEnd();
  }

  @override
  void didUpdateWidget(covariant _WhatsAppPhone oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scrollToEnd();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  String _fill(String s) => s.replaceAll('{first_name}', 'Alex');

  @override
  Widget build(BuildContext context) {
    final sample = widget.keywords.isNotEmpty ? widget.keywords.first : 'PRICE';
    final number = widget.whatsAppNumber ?? '+91 81379 22114';

    const frameW = _screenW + 2 * (8 + 4);
    const frameH = _screenH + 2 * (8 + 4);

    return SizedBox(
      width: frameW + 8,
      height: frameH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Hardware buttons
          const Positioned(left: 0, top: 150, child: _SideButton(height: 32)),
          const Positioned(left: 0, top: 205, child: _SideButton(height: 62)),
          const Positioned(left: 0, top: 280, child: _SideButton(height: 62)),
          const Positioned(right: 0, top: 235, child: _SideButton(height: 98)),

          // Titanium frame
          Positioned(
            left: 4,
            right: 4,
            top: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(64),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF5A606B),
                    Color(0xFF2B2F36),
                    Color(0xFF4A505A),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .45),
                    blurRadius: 40,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(60),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(52),
                  child: Container(
                    color: const Color(0xFF0B141A),
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: 54), // status bar space
                            // WhatsApp Header
                            Container(
                              height: 62,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFF1F2C34),
                                border: Border(
                                  bottom: BorderSide(color: Color(0xFF182229)),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 19,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF00A884),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      RemixIcons.whatsapp_fill,
                                      size: 22,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          number,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.of(
                                            context,
                                            14.5,
                                            w: FontWeight.w700,
                                            c: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          'online',
                                          style: AppTextStyles.of(
                                            context,
                                            11.5,
                                            c: const Color(0xFF00A884),
                                            w: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.videocam_outlined,
                                    size: 24,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 14),
                                  const Icon(
                                    Icons.call_outlined,
                                    size: 21,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    RemixIcons.more_2_fill,
                                    size: 18,
                                    color: Colors.white70,
                                  ),
                                ],
                              ),
                            ),
                            // Chat Area
                            Expanded(
                              child: ScrollConfiguration(
                                behavior: ScrollConfiguration.of(context)
                                    .copyWith(scrollbars: false),
                                child: ListView(
                                  controller: _scroll,
                                  physics: const ClampingScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    10,
                                    14,
                                    14,
                                  ),
                                  children: [
                                    // Encryption Notice
                                    Center(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF182229),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              RemixIcons.lock_fill,
                                              size: 11,
                                              color: Color(0xFFFFD279),
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                'Messages are end-to-end encrypted',
                                                textAlign: TextAlign.center,
                                                style: AppTextStyles.of(
                                                  context,
                                                  10.5,
                                                  c: const Color(0xFFFFD279),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Date pill
                                    Center(
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF182229),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'TODAY',
                                          style: AppTextStyles.of(
                                            context,
                                            10,
                                            c: const Color(0xFF8696A0),
                                            w: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Inbound trigger message (user)
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        constraints: const BoxConstraints(
                                          maxWidth: 270,
                                        ),
                                        padding: const EdgeInsets.fromLTRB(
                                          12,
                                          8,
                                          12,
                                          6,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF1F2C34),
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(0),
                                            topRight: Radius.circular(10),
                                            bottomLeft: Radius.circular(10),
                                            bottomRight: Radius.circular(10),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.trigger ==
                                                      TriggerType.welcomeMessage
                                                  ? 'Hi!'
                                                  : (widget.trigger ==
                                                            TriggerType
                                                                .fallbackDefault
                                                        ? 'Hello, I have an inquiry'
                                                        : sample),
                                              style: AppTextStyles.of(
                                                context,
                                                13.5,
                                                c: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Align(
                                              alignment: Alignment.bottomRight,
                                              child: Text(
                                                '09:41',
                                                style: AppTextStyles.of(
                                                  context,
                                                  10,
                                                  c: const Color(0xFF8696A0),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Automated Steps
                                    for (final step in widget.steps) ...[
                                      if (step.type == StepType.delay)
                                        Center(
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 6,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF182229),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  RemixIcons.timer_line,
                                                  size: 12,
                                                  color: Color(0xFF00A884),
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  'typing...',
                                                  style: AppTextStyles.of(
                                                    context,
                                                    10.5,
                                                    c: const Color(0xFF00A884),
                                                    w: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      else if (step.type ==
                                              StepType.sendMessage &&
                                          step.text.trim().isNotEmpty)
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Container(
                                            margin: const EdgeInsets.only(
                                              bottom: 8,
                                            ),
                                            constraints: const BoxConstraints(
                                              maxWidth: 280,
                                            ),
                                            padding: const EdgeInsets.fromLTRB(
                                              12,
                                              8,
                                              10,
                                              6,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: Color(
                                                0xFF005C4B,
                                              ), // WhatsApp dark green
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(10),
                                                topRight: Radius.circular(0),
                                                bottomLeft: Radius.circular(10),
                                                bottomRight: Radius.circular(
                                                  10,
                                                ),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _fill(step.text),
                                                  style: AppTextStyles.of(
                                                    context,
                                                    13.5,
                                                    c: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    const Spacer(),
                                                    Text(
                                                      '09:41',
                                                      style: AppTextStyles.of(
                                                        context,
                                                        10,
                                                        c: const Color(
                                                          0xFF8696A0,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    const Icon(
                                                      RemixIcons
                                                          .check_double_line,
                                                      size: 13,
                                                      color: Color(0xFF53BDEB),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      else if (step.type ==
                                          StepType.quickReplies) ...[
                                        if (step.text.trim().isNotEmpty)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                bottom: 6,
                                              ),
                                              constraints: const BoxConstraints(
                                                maxWidth: 280,
                                              ),
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    12,
                                                    8,
                                                    10,
                                                    6,
                                                  ),
                                              decoration: const BoxDecoration(
                                                color: Color(0xFF005C4B),
                                                borderRadius: BorderRadius.only(
                                                  topLeft: Radius.circular(10),
                                                  topRight: Radius.circular(0),
                                                  bottomLeft: Radius.circular(
                                                    10,
                                                  ),
                                                  bottomRight: Radius.circular(
                                                    10,
                                                  ),
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _fill(step.text),
                                                    style: AppTextStyles.of(
                                                      context,
                                                      13.5,
                                                      c: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      const Spacer(),
                                                      Text(
                                                        '09:41',
                                                        style: AppTextStyles.of(
                                                          context,
                                                          10,
                                                          c: const Color(
                                                            0xFF8696A0,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      const Icon(
                                                        RemixIcons
                                                            .check_double_line,
                                                        size: 13,
                                                        color: Color(
                                                          0xFF53BDEB,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        if (step.options.length <= 3) ...[
                                          for (final opt in step.options)
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: Container(
                                                margin: const EdgeInsets.only(
                                                  bottom: 6,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 9,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFF1F2C34,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFF00A884,
                                                    ).withValues(alpha: .5),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      RemixIcons.reply_line,
                                                      size: 14,
                                                      color: Color(0xFF00A884),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      opt,
                                                      style: AppTextStyles.of(
                                                        context,
                                                        12.5,
                                                        c: const Color(
                                                          0xFF00A884,
                                                        ),
                                                        w: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ] else ...[
                                          // WhatsApp Native List Bottom Sheet Selector
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                bottom: 6,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 10,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF1F2C34),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFF00A884,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    RemixIcons.menu_line,
                                                    size: 15,
                                                    color: Color(0xFF00A884),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    'Select (${step.options.length} options)',
                                                    style: AppTextStyles.of(
                                                      context,
                                                      12.5,
                                                      c: const Color(
                                                        0xFF00A884,
                                                      ),
                                                      w: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            // WhatsApp Composer
                            Container(
                              height: 60,
                              color: const Color(0xFF0B141A),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 44,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1F2C34),
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            RemixIcons.emotion_line,
                                            size: 20,
                                            color: Color(0xFF8696A0),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Message',
                                              style: AppTextStyles.of(
                                                context,
                                                13.5,
                                                c: const Color(0xFF8696A0),
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            RemixIcons.attachment_2,
                                            size: 18,
                                            color: Color(0xFF8696A0),
                                          ),
                                          const SizedBox(width: 12),
                                          const Icon(
                                            RemixIcons.camera_line,
                                            size: 18,
                                            color: Color(0xFF8696A0),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF00A884),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      RemixIcons.mic_line,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const _HomeIndicator(),
                          ],
                        ),
                        // Status bar
                        const Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: 54,
                          child: _IosStatusBar(),
                        ),
                        // Dynamic Island
                        Positioned(
                          top: 11,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 124,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Align(
                                alignment: const Alignment(.62, 0),
                                child: Container(
                                  width: 11,
                                  height: 11,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF0B0E16),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF4A505A),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _IosStatusBar extends StatelessWidget {
  const _IosStatusBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 8, 34, 0),
      child: Row(
        children: [
          Text(
            '9:41',
            style: AppTextStyles.of(
              context,
              17,
              w: FontWeight.w700,
              c: Colors.white,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.signal_cellular_alt_rounded,
            size: 18,
            color: Colors.white,
          ),
          const SizedBox(width: 5),
          const Icon(Icons.wifi_rounded, size: 18, color: Colors.white),
          const SizedBox(width: 5),
          const Icon(Icons.battery_full_rounded, size: 25, color: Colors.white),
        ],
      ),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      color: Colors.black,
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 4),
      child: Container(
        width: 136,
        height: 5,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  SHARED BUILDER WIDGETS
// ════════════════════════════════════════════════════════════════════════════

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final int number;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StudioCard(
      hoverable: false,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppColors.darkGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$number',
                  style: AppTextStyles.of(
                    context,
                    13,
                    w: FontWeight.w700,
                    c: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.of(context, 16, w: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.of(
                        context,
                        12.5,
                        c: AppColors.textMutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppTextStyles.of(
          context,
          12,
          w: FontWeight.w600,
          c: AppColors.textSecondaryOf(context),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryOf(context).withValues(alpha: .14)
              : AppColors.cardMutedOf(context).withValues(alpha: .5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primaryOf(context)
                : AppColors.borderOf(context),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.of(
            context,
            12,
            w: FontWeight.w600,
            c: selected
                ? AppColors.primaryOf(context)
                : AppColors.textSecondaryOf(context),
          ),
        ),
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.comingSoon = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool selected;
  final bool comingSoon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: comingSoon ? .65 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 250,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: .10)
                : AppColors.cardMutedOf(context).withValues(alpha: .45),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : AppColors.borderOf(context),
            ),
          ),
          child: Row(
            children: [
              StudioIconBox(icon, color, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.of(
                        context,
                        13.5,
                        w: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.of(
                        context,
                        11.5,
                        c: AppColors.textMutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (comingSoon)
                const StudioPill('Soon', color: AppColors.waColor)
              else if (selected)
                Icon(RemixIcons.checkbox_circle_fill, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _TriggerTile extends StatelessWidget {
  const _TriggerTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final TriggerType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryOf(context).withValues(alpha: .10)
              : AppColors.cardMutedOf(context).withValues(alpha: .45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primaryOf(context)
                : AppColors.borderOf(context),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StudioIconBox(
              type.icon,
              selected ? AppColors.primaryOf(context) : AppColors.waColor,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.title,
                    style: AppTextStyles.of(context, 13.5, w: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    type.description,
                    style: AppTextStyles.of(
                      context,
                      12,
                      c: AppColors.textMutedOf(context),
                      h: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(
                  RemixIcons.checkbox_circle_fill,
                  size: 18,
                  color: AppColors.primaryOf(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardMutedOf(context).withValues(alpha: .4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Icon(
            RemixIcons.information_line,
            size: 16,
            color: AppColors.textMutedOf(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.of(
                context,
                12,
                c: AppColors.textMutedOf(context),
                h: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
