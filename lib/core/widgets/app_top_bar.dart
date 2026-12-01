import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/core/controller/theme_provider.dart';
import 'package:emychat/core/utils/shell_scope.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.destination,
    required this.notificationCount,
    required this.onBellTap,
    this.onMenuTap,
    this.onNewCampaign,
  });

  final NavDestination destination;
  final int notificationCount;
  final VoidCallback onBellTap;
  final VoidCallback? onMenuTap;
  final VoidCallback? onNewCampaign;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final showSearch = c.maxWidth > 840;
        final showMobileMenu = c.maxWidth < 720 && onMenuTap != null;

        return SizedBox(
          height: 56,
          child: Row(
            children: [
              if (showMobileMenu) ...[
                IconButton(
                  icon: Icon(
                    RemixIcons.menu_line,
                    size: 20,
                    color: AppColors.textOf(context),
                  ),
                  onPressed: onMenuTap,
                  splashRadius: 20,
                  tooltip: 'Open navigation',
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textOf(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      destination.blurb,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (showSearch) ...[
                const SizedBox(width: 16),
                const SizedBox(width: 280, child: _SearchBox()),
              ],
              const SizedBox(width: 12),
              // Theme Mode Toggle
              Builder(
                builder: (context) {
                  final themeProvider = context.watch<ThemeProvider>();
                  final isDark = themeProvider.isDarkMode(context);
                  return Tooltip(
                    message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                    child: InkWell(
                      onTap: () => themeProvider.toggleTheme(),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.cardOf(context),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            isDark ? RemixIcons.sun_line : RemixIcons.moon_line,
                            key: ValueKey(isDark),
                            size: 17,
                            color: isDark
                                ? AppColors.vividEmerald
                                : AppColors.forestGreen,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              _BellButton(count: notificationCount, onTap: onBellTap),
            ],
          ),
        );
      },
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Icon(
            RemixIcons.search_line,
            size: 15,
            color: AppColors.textMutedOf(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              style: TextStyle(color: cs.onSurface, fontSize: 13),
              cursorColor: cs.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: 'Search conversations or rules...',
                hintStyle: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.cardMutedOf(context),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.borderSubtleOf(context)),
            ),
            child: Text(
              '⌘K',
              style: TextStyle(
                color: AppColors.textMutedOf(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.cardOf(context),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Icon(
                RemixIcons.notification_3_line,
                size: 17,
                color: AppColors.textSecondaryOf(context),
              ),
            ),
            if (count > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.vividEmerald,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
