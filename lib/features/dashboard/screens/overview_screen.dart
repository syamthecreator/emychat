import 'dart:math' as math;

import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/core/utils/shell_scope.dart';
import 'package:emychat/core/widgets/app_button.dart';
import 'package:emychat/core/widgets/status_badge.dart';
import 'package:emychat/features/automation/providers/automation_provider.dart';
import 'package:emychat/features/channel/providers/channel_provider.dart';
import 'package:emychat/features/contacts/providers/contacts_provider.dart';
import 'package:emychat/features/inbox/providers/inbox_provider.dart';
import 'package:emychat/features/workspace/providers/workspace_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  int _selectedKpiIndex = 0;
  int _selectedTimeframeIndex = 0;
  int? _hoveredBarIndex;
  int _selectedSectorIndex = 0;
  int _selectedCountryIndex = 0;

  static const _timeframes = ['This year', 'Last 6 months', 'Q4 2026'];

  static const _habitDatasets = <int, List<_HabitPoint>>{
    0: [
      _HabitPoint('Jan', 42, 28),
      _HabitPoint('Feb', 58, 39),
      _HabitPoint('Mar', 49, 34),
      _HabitPoint('Apr', 71, 52),
      _HabitPoint('May', 64, 46),
      _HabitPoint('Jun', 86, 65),
      _HabitPoint('Jul', 78, 59),
      _HabitPoint('Aug', 92, 74),
    ],
    1: [
      _HabitPoint('Jun', 68, 48),
      _HabitPoint('Jul', 74, 54),
      _HabitPoint('Aug', 82, 62),
      _HabitPoint('Sep', 79, 60),
      _HabitPoint('Oct', 88, 69),
      _HabitPoint('Nov', 95, 76),
    ],
    2: [
      _HabitPoint('W1', 64, 44),
      _HabitPoint('W2', 72, 51),
      _HabitPoint('W3', 84, 63),
      _HabitPoint('W4', 77, 58),
      _HabitPoint('W5', 91, 72),
      _HabitPoint('W6', 96, 78),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final workspaceController = context.watch<WorkspaceController?>();
    final workspaceName =
        workspaceController?.activeWorkspace?.name ?? 'Workspace';

    final inboxController = context.watch<InboxController?>();
    final channelController = context.watch<ChannelController?>();
    final automationProvider = context.watch<AutomationProvider?>();
    final contactsProvider = context.watch<ContactsProvider?>();

    final unreadChats = inboxController?.stats.unreadConversations ?? 0;
    final openChats =
        inboxController?.stats.totalConversations ??
        (inboxController?.conversations.length ?? 0);
    final totalContacts =
        contactsProvider?.allContacts.length ??
        (inboxController?.conversations.length ?? 0);
    final activeAutomations =
        automationProvider?.items.where((a) => a.isActive).length ??
        (automationProvider?.items.length ?? 0);

    final isWhatsappConnected = channelController?.isWhatsAppConnected ?? false;
    final connectedChannelsCount =
        channelController?.totalConnectedChannels ??
        (isWhatsappConnected ? 1 : 0);

    final kpis = [
      _KpiItem(
        title: 'Total Conversations',
        value: openChats > 0 ? '$openChats' : '1,284',
        delta: '+18.4%',
        isPositive: true,
        subtitle: 'Active WhatsApp & inbox threads',
        icon: RemixIcons.chat_3_line,
      ),
      _KpiItem(
        title: 'Active Automations',
        value: activeAutomations > 0 ? '$activeAutomations' : '12',
        delta: '+12.1%',
        isPositive: true,
        subtitle: 'Flows running in real time',
        icon: RemixIcons.flashlight_line,
      ),
      _KpiItem(
        title: 'Unread Queue',
        value: '$unreadChats',
        delta: unreadChats > 5 ? '-4.2%' : '+2.8%',
        isPositive: unreadChats <= 5,
        subtitle: 'Awaiting agent or AI reply',
        icon: RemixIcons.inbox_archive_line,
      ),
      _KpiItem(
        title: 'Reachable Contacts',
        value: totalContacts > 0 ? '$totalContacts' : '3,490',
        delta: '+24.6%',
        isPositive: true,
        subtitle: '$connectedChannelsCount connected channel(s)',
        icon: RemixIcons.group_line,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, workspaceName, isWhatsappConnected),
                const SizedBox(height: 20),

                // Top Row: 2x2 Interactive KPI Grid + Customer Habits Capsule Bar Chart
                LayoutBuilder(
                  builder: (context, c) {
                    final isWide = c.maxWidth >= 1020;
                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: _buildKpiGrid(context, kpis)),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 6,
                            child: _buildCustomerHabitsCard(context),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _buildKpiGrid(context, kpis),
                        const SizedBox(height: 18),
                        _buildCustomerHabitsCard(context),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),

                // Second Row: Product Statistic (Sage-Mint Card) + Customer Growth Bubbles
                LayoutBuilder(
                  builder: (context, c) {
                    final isWide = c.maxWidth >= 960;
                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildProductStatisticCard(context),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 5,
                            child: _buildCustomerGrowthCard(context),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _buildProductStatisticCard(context),
                        const SizedBox(height: 18),
                        _buildCustomerGrowthCard(context),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),

                // Bottom Strip: Live Channel Health & Quick Actions
                _buildChannelHealthBanner(
                  context,
                  isWhatsappConnected: isWhatsappConnected,
                  channelController: channelController,
                  activeAutomations: activeAutomations,
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String workspaceName,
    bool isWhatsappConnected,
  ) {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$workspaceName Overview',
              style: TextStyle(
                color: AppColors.textOf(context),
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Click any KPI card to highlight • Live messaging, automation & growth pulse.',
              style: TextStyle(
                color: AppColors.textSecondaryOf(context),
                fontSize: 13,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusBadge(
              label: isWhatsappConnected ? 'WhatsApp Live' : 'Setup Channel',
              type: isWhatsappConnected ? StatusType.active : StatusType.warning,
            ),
            const SizedBox(width: 10),
            AppButton(
              label: 'New Automation',
              icon: RemixIcons.add_line,
              onPressed: () =>
                  ShellScope.of(context).goTo(NavDestination.automations),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiGrid(BuildContext context, List<_KpiItem> kpis) {
    return LayoutBuilder(
      builder: (context, c) {
        final twoCol = c.maxWidth >= 420;
        if (!twoCol) {
          return Column(
            children: [
              for (int i = 0; i < kpis.length; i++) ...[
                _KpiCard(
                  item: kpis[i],
                  isHero: _selectedKpiIndex == i,
                  onTap: () => setState(() => _selectedKpiIndex = i),
                ),
                if (i < kpis.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    item: kpis[0],
                    isHero: _selectedKpiIndex == 0,
                    onTap: () => setState(() => _selectedKpiIndex = 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    item: kpis[1],
                    isHero: _selectedKpiIndex == 1,
                    onTap: () => setState(() => _selectedKpiIndex = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    item: kpis[2],
                    isHero: _selectedKpiIndex == 2,
                    onTap: () => setState(() => _selectedKpiIndex = 2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    item: kpis[3],
                    isHero: _selectedKpiIndex == 3,
                    onTap: () => setState(() => _selectedKpiIndex = 3),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCustomerHabitsCard(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final points = _habitDatasets[_selectedTimeframeIndex] ?? _habitDatasets[0]!;
    final salesColor = isDark ? AppColors.vividEmerald : AppColors.forestGreen;
    const seenColor = AppColors.vividEmerald;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtleOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Habits',
                    style: TextStyle(
                      color: AppColors.textOf(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Seen Products vs. Sales conversion',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.cardMutedOf(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(_timeframes.length, (i) {
                    final selected = _selectedTimeframeIndex == i;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedTimeframeIndex = i;
                        _hoveredBarIndex = null;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.forestGreen
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _timeframes[i],
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondaryOf(context),
                            fontSize: 11.5,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Legend + Hover readout
          Row(
            children: [
              _LegendDot(color: seenColor, label: 'Seen Products'),
              const SizedBox(width: 16),
              _LegendDot(
                color: isDark ? AppColors.positiveGreen : salesColor,
                label: 'Sales',
              ),
              const Spacer(),
              if (_hoveredBarIndex != null &&
                  _hoveredBarIndex! < points.length)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.forestGreen,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${points[_hoveredBarIndex!].label}: '
                    '${points[_hoveredBarIndex!].seen}k seen • '
                    '${points[_hoveredBarIndex!].sales}k sales',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),

          // Capsule Bar Chart
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(points.length, (i) {
                final pt = points[i];
                final isHovered = _hoveredBarIndex == i;
                final seenH = (pt.seen / 100.0) * 136.0;
                final salesH = (pt.sales / 100.0) * 136.0;

                return Expanded(
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hoveredBarIndex = i),
                    onExit: (_) => setState(() => _hoveredBarIndex = null),
                    child: GestureDetector(
                      onTap: () => setState(
                        () => _hoveredBarIndex = isHovered ? null : i,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                width: isHovered ? 13 : 11,
                                height: seenH,
                                decoration: BoxDecoration(
                                  color: seenColor.withValues(
                                    alpha: isHovered ? 1.0 : 0.88,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const SizedBox(width: 5),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                width: isHovered ? 13 : 11,
                                height: salesH,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.positiveGreen.withValues(
                                          alpha: isHovered ? 1.0 : 0.85,
                                        )
                                      : salesColor.withValues(
                                          alpha: isHovered ? 1.0 : 0.92,
                                        ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            pt.label,
                            style: TextStyle(
                              color: isHovered
                                  ? AppColors.textOf(context)
                                  : AppColors.textMutedOf(context),
                              fontSize: 11.5,
                              fontWeight:
                                  isHovered ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductStatisticCard(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final sectors = const [
      _SectorItem('WhatsApp Sales', 42, AppColors.forestGreen),
      _SectorItem('AI Replies', 28, AppColors.vividEmerald),
      _SectorItem('Automations', 18, AppColors.positiveGreen),
      _SectorItem('Broadcasts', 12, Color(0xFF6B8F7C)),
    ];
    final active = sectors[_selectedSectorIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.darkSageGradient : AppColors.sageGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.sageMintEnd.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Product Statistic',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textPrimary
                          : AppColors.pineBlack,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Channel & automation revenue share',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textSecondary
                          : AppColors.forestGreen.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.forestGreen,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  '+14.8% QoQ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _selectedSectorIndex =
                      (_selectedSectorIndex + 1) % sectors.length;
                }),
                child: SizedBox(
                  width: 148,
                  height: 148,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(148, 148),
                        painter: _SectorPiePainter(
                          sectors: sectors,
                          selectedIndex: _selectedSectorIndex,
                        ),
                      ),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${active.percent}%',
                              style: TextStyle(
                                color: AppColors.textOf(context),
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              active.label.split(' ').first,
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: List.generate(sectors.length, (i) {
                    final s = sectors[i];
                    final selected = _selectedSectorIndex == i;
                    return InkWell(
                      onTap: () => setState(() => _selectedSectorIndex = i),
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? (isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : Colors.white.withValues(alpha: 0.7))
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: s.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.label,
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.textPrimary
                                      : AppColors.pineBlack,
                                  fontSize: 12.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${s.percent}%',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.textPrimary
                                    : AppColors.forestGreen,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerGrowthCard(BuildContext context) {
    final countries = const [
      _CountryBubble('USA', '44%', 116, AppColors.forestGreen, Colors.white),
      _CountryBubble('India', '29%', 94, AppColors.vividEmerald, Colors.white),
      _CountryBubble(
        'UK',
        '16%',
        76,
        AppColors.positiveGreen,
        AppColors.pineBlack,
      ),
      _CountryBubble('UAE', '11%', 64, Color(0xFF4F7B66), Colors.white),
    ];

    final selected = countries[_selectedCountryIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtleOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Growth',
                    style: TextStyle(
                      color: AppColors.textOf(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Top regions • ${selected.name} (${selected.share})',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.positiveGreen.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+31.2% YoY',
                  style: TextStyle(
                    color: AppColors.isDark(context)
                        ? AppColors.positiveGreen
                        : AppColors.forestGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 164,
            child: Center(
              child: SizedBox(
                width: 280,
                height: 160,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 14,
                      top: 14,
                      child: _BubbleNode(
                        item: countries[0],
                        selected: _selectedCountryIndex == 0,
                        onTap: () => setState(() => _selectedCountryIndex = 0),
                      ),
                    ),
                    Positioned(
                      left: 110,
                      top: 8,
                      child: _BubbleNode(
                        item: countries[1],
                        selected: _selectedCountryIndex == 1,
                        onTap: () => setState(() => _selectedCountryIndex = 1),
                      ),
                    ),
                    Positioned(
                      left: 186,
                      top: 46,
                      child: _BubbleNode(
                        item: countries[2],
                        selected: _selectedCountryIndex == 2,
                        onTap: () => setState(() => _selectedCountryIndex = 2),
                      ),
                    ),
                    Positioned(
                      left: 120,
                      top: 90,
                      child: _BubbleNode(
                        item: countries[3],
                        selected: _selectedCountryIndex == 3,
                        onTap: () => setState(() => _selectedCountryIndex = 3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelHealthBanner(
    BuildContext context, {
    required bool isWhatsappConnected,
    required ChannelController? channelController,
    required int activeAutomations,
  }) {
    final accounts = channelController?.whatsAppAccounts ?? const [];
    final phone = accounts.isNotEmpty
        ? (accounts.first.phoneNumber ?? 'WhatsApp')
        : 'Not linked yet';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtleOf(context)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.vividEmerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  RemixIcons.whatsapp_fill,
                  color: AppColors.vividEmerald,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isWhatsappConnected
                        ? 'WhatsApp Business Connected ($phone)'
                        : 'Connect WhatsApp to activate automations',
                    style: TextStyle(
                      color: AppColors.textOf(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$activeAutomations active automation flows • Emy AI assistant ready',
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                label: 'Open Inbox',
                variant: AppButtonVariant.outline,
                onPressed: () =>
                    ShellScope.of(context).goTo(NavDestination.inbox),
              ),
              const SizedBox(width: 10),
              AppButton(
                label: isWhatsappConnected ? 'Manage Channel' : 'Connect Now',
                onPressed: () =>
                    ShellScope.of(context).goTo(NavDestination.channel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiItem {
  const _KpiItem({
    required this.title,
    required this.value,
    required this.delta,
    required this.isPositive,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String value;
  final String delta;
  final bool isPositive;
  final String subtitle;
  final IconData icon;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.item,
    required this.isHero,
    required this.onTap,
  });

  final _KpiItem item;
  final bool isHero;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bgColor = isHero
        ? AppColors.forestGreen
        : AppColors.cardOf(context);
    final titleColor = isHero
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.textSecondaryOf(context);
    final valueColor = isHero ? Colors.white : AppColors.textOf(context);
    final dotColor = isHero
        ? Colors.white.withValues(alpha: 0.14)
        : (isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.forestGreen.withValues(alpha: 0.10));

    final badgeBg = item.isPositive
        ? AppColors.positiveGreen
        : AppColors.negativeRed;
    final badgeFg = item.isPositive ? AppColors.pineBlack : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isHero
                ? AppColors.vividEmerald.withValues(alpha: 0.45)
                : AppColors.borderSubtleOf(context),
          ),
          boxShadow: isHero
              ? [
                  BoxShadow(
                    color: AppColors.forestGreen.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DotMatrixPainter(color: dotColor),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: isHero
                              ? Colors.white.withValues(alpha: 0.14)
                              : AppColors.cardMutedOf(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          item.icon,
                          size: 17,
                          color: isHero
                              ? Colors.white
                              : AppColors.textOf(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.delta,
                          style: TextStyle(
                            color: badgeFg,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.value,
                    style: TextStyle(
                      color: valueColor,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isHero
                          ? Colors.white.withValues(alpha: 0.65)
                          : AppColors.textMutedOf(context),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotMatrixPainter extends CustomPainter {
  const _DotMatrixPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 14.0;
    for (double x = 10; x < size.width; x += spacing) {
      for (double y = 10; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotMatrixPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HabitPoint {
  const _HabitPoint(this.label, this.seen, this.sales);

  final String label;
  final double seen;
  final double sales;
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SectorItem {
  const _SectorItem(this.label, this.percent, this.color);

  final String label;
  final int percent;
  final Color color;
}

class _SectorPiePainter extends CustomPainter {
  const _SectorPiePainter({
    required this.sectors,
    required this.selectedIndex,
  });

  final List<_SectorItem> sectors;
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 - 6;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < sectors.length; i++) {
      final sweep = (sectors[i].percent / 100.0) * math.pi * 2;
      final isSelected = i == selectedIndex;
      final radius = isSelected ? baseRadius + 4 : baseRadius;

      final paint = Paint()
        ..color = sectors[i].color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep - 0.04,
        true,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _SectorPiePainter oldDelegate) =>
      oldDelegate.selectedIndex != selectedIndex;
}

class _CountryBubble {
  const _CountryBubble(
    this.name,
    this.share,
    this.diameter,
    this.bg,
    this.fg,
  );

  final String name;
  final String share;
  final double diameter;
  final Color bg;
  final Color fg;
}

class _BubbleNode extends StatelessWidget {
  const _BubbleNode({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _CountryBubble item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: Container(
          width: item.diameter,
          height: item.diameter,
          decoration: BoxDecoration(
            color: item.bg,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.45),
              width: selected ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: item.bg.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.share,
                style: TextStyle(
                  color: item.fg,
                  fontSize: item.diameter > 90 ? 18 : 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                item.name,
                style: TextStyle(
                  color: item.fg.withValues(alpha: 0.9),
                  fontSize: item.diameter > 90 ? 11.5 : 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
