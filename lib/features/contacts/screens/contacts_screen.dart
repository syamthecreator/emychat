import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/core/widgets/app_button.dart';
import '../providers/contacts_provider.dart';
import '../widgets/contact_row_item.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final contactsProvider = context.watch<ContactsProvider>();
    final filtered = contactsProvider.filteredContacts;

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
                // Top Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contacts & Leads',
                            style: TextStyle(
                              color: AppColors.textOf(context),
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Unified directory of contacts acquired across WhatsApp.',
                            style: TextStyle(
                              color: AppColors.textSecondaryOf(context),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppButton.primary(
                      label: 'Add Contact',
                      icon: RemixIcons.user_add_line,
                      size: AppButtonSize.sm,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Controls row: Search and Filter Pills
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 600;
                      if (isNarrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildSearchField(context, contactsProvider),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _buildFilterPill(context, contactsProvider, 'All', 'all'),
                                const SizedBox(width: 6),
                                _buildFilterPill(
                                  context,
                                  contactsProvider,
                                  'WhatsApp',
                                  'whatsapp',
                                ),
                              ],
                            ),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: _buildSearchField(context, contactsProvider)),
                          const SizedBox(width: 12),
                          _buildFilterPill(context, contactsProvider, 'All', 'all'),
                          const SizedBox(width: 6),
                          _buildFilterPill(
                            context,
                            contactsProvider,
                            'WhatsApp',
                            'whatsapp',
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Table
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final tableWidth = constraints.maxWidth < 780
                            ? 780.0
                            : constraints.maxWidth;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: tableWidth,
                            child: Column(
                              children: [
                                // Header row
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 11,
                                  ),
                                  color: AppColors.cardMutedOf(context),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          'CONTACT',
                                          style: TextStyle(
                                            color: AppColors.textMutedOf(context),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          'CHANNEL',
                                          style: TextStyle(
                                            color: AppColors.textMutedOf(context),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          'LAST ACTIVE',
                                          style: TextStyle(
                                            color: AppColors.textMutedOf(context),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          'STATUS',
                                          style: TextStyle(
                                            color: AppColors.textMutedOf(context),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 40),
                                    ],
                                  ),
                                ),

                                // List of items
                                if (filtered.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 40,
                                      horizontal: 20,
                                    ),
                                    alignment: Alignment.center,
                                    child: Column(
                                      children: [
                                        Icon(
                                          RemixIcons.contacts_line,
                                          size: 36,
                                          color: AppColors.textMutedOf(context)
                                              .withValues(alpha: 0.5),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'No contacts found',
                                          style: TextStyle(
                                            color: AppColors.textOf(context),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Connect your WhatsApp channel or start chatting to sync contacts automatically.',
                                          style: TextStyle(
                                            color: AppColors.textMutedOf(context),
                                            fontSize: 12,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  for (int i = 0; i < filtered.length; i++) ...[
                                    if (i > 0)
                                      Divider(
                                        color: AppColors.borderSubtleOf(context),
                                        height: 1,
                                      ),
                                    ContactRowItem(contact: filtered[i]),
                                  ],
                              ],
                            ),
                          ),
                        );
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

  Widget _buildSearchField(BuildContext context, ContactsProvider provider) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.inputOf(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.inputBorderOf(context)),
      ),
      child: Row(
        children: [
          Icon(
            RemixIcons.search_line,
            color: AppColors.textMutedOf(context),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: provider.setSearchQuery,
              style: TextStyle(
                color: AppColors.textOf(context),
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: 'Search by name or handle...',
                hintStyle: TextStyle(color: AppColors.textMutedOf(context), fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(
    BuildContext context,
    ContactsProvider provider,
    String title,
    String key,
  ) {
    final isSelected = provider.selectedChannelFilter == key;
    return InkWell(
      onTap: () => provider.setChannelFilter(key),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardMutedOf(context) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.borderOf(context) : Colors.transparent,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.textOf(context) : AppColors.textSecondaryOf(context),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
