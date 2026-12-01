import 'package:emychat/features/inbox/providers/inbox_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

import 'package:emychat/app/theme/app_colors.dart';
import 'package:emychat/app/theme/app_input_decorations.dart';
import 'package:emychat/app/theme/app_text_styles.dart';
import 'package:emychat/core/utils/web_helper.dart';
import 'package:emychat/core/widgets/studio_card.dart';
import 'package:emychat/core/widgets/studio_page.dart';
import 'package:emychat/core/widgets/studio_pill.dart';

import '../models/inbox_conversation_model.dart';
import '../models/inbox_message_model.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<InboxController>();
      controller.loadStats();
      controller.loadConversations();
      controller.startPolling();
    });
  }

  @override
  void dispose() {
    context.read<InboxController>().stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<InboxController>();
    final screenHeight = MediaQuery.sizeOf(context).height;
    final containerHeight = (screenHeight - 170).clamp(550.0, 920.0);

    return StudioPage(
      children: [
        // Main inbox card
        SizedBox(
          height: containerHeight,
          width: double.infinity,
          child: StudioCard(
            padding: EdgeInsets.zero,
            child: _buildInboxContent(context, controller),
          ),
        ),
      ],
    );
  }

  Widget _buildInboxContent(BuildContext context, InboxController controller) {
    if (controller.isLoadingConversations && controller.conversations.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primaryOf(context)),
      );
    }

    if (controller.errorMessage != null && controller.conversations.isEmpty) {
      return _buildErrorState(controller);
    }

    final conversations = controller.filteredConversations;
    final conversation = controller.selectedConversation;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final listWidth = width < 900 ? 260.0 : 330.0;
        final showInfo = width > 1150;

        return Row(
          children: [
            // Left: Conversation list
            SizedBox(
              width: listWidth,
              child: _buildConversationList(context, controller, conversations),
            ),

            Container(width: 1, color: AppColors.borderOf(context)),

            // Middle: Active live message thread
            Expanded(
              child: conversation == null
                  ? _buildSelectConversationState(conversations.isEmpty)
                  : _MessagePanel(
                      key: ValueKey(conversation.id),
                      conversation: conversation,
                      controller: controller,
                    ),
            ),

            // Right: Contact info & CRM details
            if (showInfo && conversation != null) ...[
              Container(width: 1, color: AppColors.borderOf(context)),
              SizedBox(
                width: 290,
                child: _ContactDetailsSidebar(
                  key: ValueKey('sidebar_${conversation.id}'),
                  conversation: conversation,
                  controller: controller,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // Conversation list column
  Widget _buildConversationList(
    BuildContext context,
    InboxController controller,
    List<InboxConversationModel> conversations,
  ) {
    return Column(
      children: [
        // Search & Filter header
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              TextField(
                onChanged: controller.updateSearch,
                style: AppTextStyles.of(context, 13.5),
                cursorColor: AppColors.primaryOf(context),
                decoration: AppInputDecorations.of(context, 
                  'Search conversations, contacts...',
                  icon: RemixIcons.search_line,
                ),
              ),

              const SizedBox(height: 10),

              // Channel filter pills: All, WhatsApp
              Row(
                children: [
                  _ChannelFilterPill(
                    label: 'All (${controller.conversations.length})',
                    active: controller.selectedChannel == 'All',
                    onTap: () => controller.selectChannel('All'),
                  ),
                  const SizedBox(width: 6),
                  _ChannelFilterPill(
                    label: 'WhatsApp (${controller.whatsAppCount})',
                    icon: RemixIcons.whatsapp_line,
                    color: AppColors.waColor,
                    active: controller.selectedChannel == 'WhatsApp',
                    onTap: () => controller.selectChannel('WhatsApp'),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Filter pills: All, Unread, Archived
              Row(
                children: [
                  _FilterTab(
                    label: 'All',
                    active: controller.statusFilter == 'all',
                    onTap: () => controller.setStatusFilter('all'),
                  ),
                  const SizedBox(width: 6),
                  _FilterTab(
                    label: 'Unread',
                    count: controller.stats.unreadConversations > 0
                        ? controller.stats.unreadConversations
                        : null,
                    active: controller.statusFilter == 'unread',
                    onTap: () => controller.setStatusFilter('unread'),
                  ),
                  const SizedBox(width: 6),
                  _FilterTab(
                    label: 'Archived',
                    active: controller.statusFilter == 'archived',
                    onTap: () => controller.setStatusFilter('archived'),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(RemixIcons.refresh_line, size: 16),
                    tooltip: 'Refresh conversations',
                    color: AppColors.textSecondaryOf(context),
                    onPressed: () {
                      controller.loadConversations();
                      controller.loadStats();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        Container(height: 1, color: AppColors.borderOf(context)),

        // Conversation items
        Expanded(
          child: conversations.isEmpty
              ? _buildEmptyState(controller)
              : ListView.builder(
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final conv = conversations[index];
                    final active = conv.id == controller.selectedConversationId;

                    return _ConversationTile(
                      conversation: conv,
                      active: active,
                      onTap: () => controller.selectConversation(conv.id),
                      onTogglePin: () => controller.togglePin(conv.id),
                      onToggleArchive: () => controller.toggleArchive(conv.id),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(InboxController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              RemixIcons.whatsapp_line,
              size: 38,
              color: AppColors.waColor.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              'No conversations found',
              style: AppTextStyles.of(context, 15, w: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              controller.searchQuery.isNotEmpty
                  ? 'Try changing your search term.'
                  : controller.statusFilter == 'unread'
                  ? 'No unread messages right now.'
                  : 'New WhatsApp messages will automatically appear here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.of(context, 12, c: AppColors.textMutedOf(context)),
            ),
            if (controller.searchQuery.isNotEmpty ||
                controller.statusFilter != 'all') ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: controller.resetFilters,
                child: const Text('Reset filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(InboxController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              RemixIcons.error_warning_line,
              size: 40,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load conversations',
              style: AppTextStyles.of(context, 16, w: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage ?? 'Please check your connection.',
              textAlign: TextAlign.center,
              style: AppTextStyles.of(context, 12, c: AppColors.textMutedOf(context)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOf(context),
                foregroundColor: AppColors.onPrimaryOf(context),
              ),
              onPressed: () {
                controller.loadConversations();
                controller.loadStats();
              },
              icon: const Icon(RemixIcons.refresh_line, size: 16),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectConversationState(bool emptyList) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardMutedOf(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                RemixIcons.chat_smile_2_line,
                size: 42,
                color: AppColors.primaryOf(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              emptyList ? 'No Conversations Yet' : 'Select a conversation',
              style: AppTextStyles.of(context, 17, w: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              emptyList
                  ? 'When users message your connected WhatsApp number, live chats will appear here.'
                  : 'Choose a conversation from the left to read and reply in real time.',
              textAlign: TextAlign.center,
              style: AppTextStyles.of(context, 13, c: AppColors.textMutedOf(context)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Channel Filter Pill
// ---------------------------------------------------------
class _ChannelFilterPill extends StatelessWidget {
  const _ChannelFilterPill({
    required this.label,
    this.icon,
    this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primaryOf(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? activeColor : AppColors.borderOf(context),
            width: active ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 12,
                color: active ? activeColor : AppColors.textMutedOf(context),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.of(context, 
                11.5,
                w: active ? FontWeight.w600 : FontWeight.w500,
                c: active ? activeColor : AppColors.textSecondaryOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Filter Tab Chip
// ---------------------------------------------------------
class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.active,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primaryOf(context).withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AppColors.primaryOf(context) : AppColors.borderOf(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.of(context, 
                12,
                w: active ? FontWeight.w600 : FontWeight.w500,
                c: active ? AppColors.primaryOf(context) : AppColors.textSecondaryOf(context),
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.primaryOf(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.of(context, 
                    10,
                    w: FontWeight.w800,
                    c: AppColors.onPrimaryOf(context),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Conversation Tile (List item)
// ---------------------------------------------------------
class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.active,
    required this.onTap,
    required this.onTogglePin,
    required this.onToggleArchive,
  });

  final InboxConversationModel conversation;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleArchive;

  @override
  Widget build(BuildContext context) {
    final showUnread = conversation.unreadCount > 0 && !active;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryOf(context).withValues(alpha: 0.08) : null,
          border: Border(
            left: BorderSide(
              color: active ? AppColors.primaryOf(context) : Colors.transparent,
              width: 3,
            ),
            bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5),
          ),
        ),
        child: Row(
          children: [
            // Avatar with WhatsApp badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                _ContactAvatar(
                  name: conversation.contactName,
                  profilePic: conversation.profilePic,
                  size: 42,
                  isWhatsApp: conversation.isWhatsApp,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color: AppColors.cardOf(context),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    child: const Icon(
                      RemixIcons.whatsapp_fill,
                      size: 10,
                      color: AppColors.waColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(width: 11),

            // Middle info: name, handle, snippet
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (conversation.isPinned) ...[
                        Icon(
                          RemixIcons.pushpin_fill,
                          size: 11,
                          color: AppColors.primaryOf(context),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          conversation.contactName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.of(context, 
                            13.5,
                            w: showUnread ? FontWeight.w700 : FontWeight.w600,
                            c: AppColors.textOf(context),
                          ),
                        ),
                      ),
                      if (conversation.lastMessageAt != null)
                        Text(
                          _formatTime(conversation.lastMessageAt!),
                          style: AppTextStyles.of(context, 
                            11,
                            c: showUnread
                                ? AppColors.primaryOf(context)
                                : AppColors.textMutedOf(context),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.of(context, 
                            12,
                            c: showUnread
                                ? AppColors.textOf(context)
                                : AppColors.textSecondaryOf(context),
                            w: showUnread ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (showUnread)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOf(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            style: AppTextStyles.of(context, 
                              10,
                              w: FontWeight.w800,
                              c: AppColors.onPrimaryOf(context),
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
    );
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final now = DateTime.now();

    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final minute = local.minute.toString().padLeft(2, '0');
      final period = local.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }

    return '${local.day}/${local.month}';
  }
}

// ---------------------------------------------------------
// Active Message Thread Panel (Center)
// ---------------------------------------------------------
class _MessagePanel extends StatefulWidget {
  const _MessagePanel({
    super.key,
    required this.conversation,
    required this.controller,
  });

  final InboxConversationModel conversation;
  final InboxController controller;

  @override
  State<_MessagePanel> createState() => _MessagePanelState();
}

class _MessagePanelState extends State<_MessagePanel> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    _isTyping = false;
    widget.controller.sendAction(widget.conversation.id, 'typing_off');

    final success = await widget.controller.sendMessage(
      contactId: widget.conversation.id,
      text: text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ??
                'Failed to send message to ${widget.conversation.channel}',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _onTextChanged(String value) {
    final hasText = value.trim().isNotEmpty;
    if (hasText && !_isTyping) {
      _isTyping = true;
      widget.controller.sendAction(widget.conversation.id, 'typing_on');
    } else if (!hasText && _isTyping) {
      _isTyping = false;
      widget.controller.sendAction(widget.conversation.id, 'typing_off');
    }
  }

  void _pickAndUploadMedia({String? type}) {
    pickMediaFile(
      type: type,
      onLoaded: (result, fileName, mime) async {
        final success = await widget.controller.uploadAndSendMedia(
          contactId: widget.conversation.id,
          fileBase64: result,
          filename: fileName,
          mimeType: mime,
        );
        if (!success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.controller.errorMessage ??
                    'Failed to upload and send media',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final conversation = widget.conversation;
    final messages = widget.controller.currentMessages;

    return Column(
      children: [
        // Thread header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              _ContactAvatar(
                name: conversation.contactName,
                profilePic: conversation.profilePic,
                size: 38,
                isWhatsApp: conversation.isWhatsApp,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            conversation.contactName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.of(context, 14.5, w: FontWeight.w700),
                          ),
                        ),
                        if (conversation.username != null &&
                            conversation.username!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () {
                              if (conversation.isWhatsApp) {
                                final numOnly =
                                    conversation.phoneNumber?.replaceAll(
                                      RegExp(r'[^0-9]'),
                                      '',
                                    ) ??
                                    conversation.jid?.split('@')[0] ??
                                    '';
                                if (numOnly.isNotEmpty) {
                                  openBrowserUrl('https://wa.me/$numOnly');
                                }
                              }
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  conversation.handle,
                                  style: AppTextStyles.of(context, 
                                    12,
                                    c: conversation.isWhatsApp
                                        ? AppColors.waColor
                                        : AppColors.primaryOf(context),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  RemixIcons.external_link_line,
                                  size: 11,
                                  color: conversation.isWhatsApp
                                      ? AppColors.waColor
                                      : AppColors.primaryOf(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          RemixIcons.whatsapp_line,
                          size: 12,
                          color: AppColors.waColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          conversation.channelUsername != null
                              ? 'Via ${conversation.channelUsername}'
                              : 'WhatsApp Linked Device',
                          style: AppTextStyles.of(context, 11.5, c: AppColors.textMutedOf(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const StudioPill(
                '24/7 Active',
                color: AppColors.waColor,
                icon: RemixIcons.checkbox_circle_line,
              ),

              const SizedBox(width: 8),

              // Pin toggle button
              IconButton(
                icon: Icon(
                  conversation.isPinned
                      ? RemixIcons.pushpin_fill
                      : RemixIcons.pushpin_line,
                  size: 18,
                  color: conversation.isPinned
                      ? AppColors.primaryOf(context)
                      : AppColors.textMutedOf(context),
                ),
                tooltip: conversation.isPinned ? 'Unpin' : 'Pin conversation',
                onPressed: () => widget.controller.togglePin(conversation.id),
              ),

              // Archive toggle button
              IconButton(
                icon: Icon(
                  conversation.isArchived
                      ? RemixIcons.inbox_unarchive_line
                      : RemixIcons.inbox_archive_line,
                  size: 18,
                  color: AppColors.textMutedOf(context),
                ),
                tooltip: conversation.isArchived ? 'Unarchive' : 'Archive',
                onPressed: () =>
                    widget.controller.toggleArchive(conversation.id),
              ),

              // Refresh thread button
              IconButton(
                icon: Icon(
                  RemixIcons.refresh_line,
                  size: 18,
                  color: AppColors.textMutedOf(context),
                ),
                tooltip: 'Refresh messages',
                onPressed: () =>
                    widget.controller.loadMessages(conversation.id),
              ),
            ],
          ),
        ),

        Container(height: 1, color: AppColors.borderOf(context)),

        // Message bubbles list
        Expanded(
          child: widget.controller.isLoadingMessages && messages.isEmpty
              ? Center(
                  child: CircularProgressIndicator(color: AppColors.primaryOf(context)),
                )
              : messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        RemixIcons.chat_voice_line,
                        size: 36,
                        color: AppColors.textMutedOf(context),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No messages yet',
                        style: AppTextStyles.of(context, 14, w: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Send a WhatsApp message below to start the conversation.',
                        style: AppTextStyles.of(context, 12, c: AppColors.textMutedOf(context)),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages.reversed.toList()[index];
                    return _MessageBubble(
                      message: message,
                      controller: widget.controller,
                      onReply: () => widget.controller.setReplyingTo(message),
                    );
                  },
                ),
        ),

        // Quoted reply banner if active
        if (widget.controller.replyingToMessage != null)
          _ReplyingToBanner(
            message: widget.controller.replyingToMessage!,
            onCancel: () => widget.controller.setReplyingTo(null),
          ),

        // Uploading indicator if in progress
        if (widget.controller.isUploading)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.cardMutedOf(context),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryOf(context),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Uploading media attachment...',
                  style: AppTextStyles.of(context, 12, c: AppColors.textSecondaryOf(context)),
                ),
              ],
            ),
          ),

        // Composer bar
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Media attachment button
              PopupMenuButton<String>(
                icon: Icon(
                  RemixIcons.attachment_2,
                  size: 20,
                  color: AppColors.textSecondaryOf(context),
                ),
                tooltip: 'Attach media',
                color: AppColors.cardOf(context),
                onSelected: (val) => _pickAndUploadMedia(type: val),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'image',
                    child: Row(
                      children: [
                        Icon(
                          RemixIcons.image_line,
                          size: 18,
                          color: AppColors.primaryOf(context),
                        ),
                        SizedBox(width: 10),
                        Text('Send Photo / Image'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'video',
                    child: Row(
                      children: [
                        Icon(
                          RemixIcons.video_line,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        SizedBox(width: 10),
                        Text('Send Video Clip'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'audio',
                    child: Row(
                      children: [
                        Icon(
                          RemixIcons.mic_line,
                          size: 18,
                          color: AppColors.warning,
                        ),
                        SizedBox(width: 10),
                        Text('Send Voice Note / Audio'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'file',
                    child: Row(
                      children: [
                        Icon(
                          RemixIcons.file_text_line,
                          size: 18,
                          color: AppColors.primaryOf(context),
                        ),
                        SizedBox(width: 10),
                        Text('Send Document / File'),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 6),

              // Text input field
              Expanded(
                child: TextField(
                  controller: _textController,
                  onChanged: _onTextChanged,
                  maxLines: 4,
                  minLines: 1,
                  style: AppTextStyles.of(context, 13.5),
                  cursorColor: AppColors.primaryOf(context),
                  onSubmitted: (_) => _sendMessage(),
                  decoration:
                      AppInputDecorations.of(context, 
                        'Type a WhatsApp reply... (Enter to send)',
                      ).copyWith(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                ),
              ),

              const SizedBox(width: 10),

              // Send button
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryOf(context),
                  foregroundColor: AppColors.onPrimaryOf(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(12),
                ),
                onPressed: widget.controller.isSending ? null : _sendMessage,
                icon: widget.controller.isSending
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimaryOf(context),
                        ),
                      )
                    : const Icon(RemixIcons.send_plane_2_fill, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// Quoted Reply Banner
// ---------------------------------------------------------
class _ReplyingToBanner extends StatelessWidget {
  const _ReplyingToBanner({required this.message, required this.onCancel});

  final InboxMessageModel message;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardMutedOf(context),
        border: Border(
          top: BorderSide(color: AppColors.borderOf(context)),
          left: BorderSide(color: AppColors.primaryOf(context), width: 3),
        ),
      ),
      child: Row(
        children: [
          Icon(RemixIcons.reply_line, size: 16, color: AppColors.primaryOf(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replying to ${message.isInbound ? "Customer" : "You"}',
                  style: AppTextStyles.of(context, 
                    11.5,
                    w: FontWeight.w600,
                    c: AppColors.primaryOf(context),
                  ),
                ),
                Text(
                  message.displayText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.of(context, 12, c: AppColors.textSecondaryOf(context)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(RemixIcons.close_line, size: 16),
            color: AppColors.textMutedOf(context),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Message Bubble Widget
// ---------------------------------------------------------
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.controller,
    required this.onReply,
  });

  final InboxMessageModel message;
  final InboxController controller;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    final mine = message.isOutbound;
    final bot = message.sender == InboxMessageSender.automation;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mine)
            IconButton(
              icon: Icon(RemixIcons.reply_line, size: 14),
              color: AppColors.textMutedOf(context).withValues(alpha: 0.5),
              tooltip: 'Quote reply',
              onPressed: onReply,
            ),

          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              decoration: BoxDecoration(
                gradient: mine && !bot ? AppColors.darkGradient : null,
                color: bot
                    ? AppColors.cardMutedOf(context)
                    : mine
                    ? null
                    : AppColors.cardMutedOf(context),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(mine ? 16 : 4),
                  bottomRight: Radius.circular(mine ? 4 : 16),
                ),
                border: bot
                    ? Border.all(
                        color: AppColors.primaryOf(context).withValues(alpha: 0.3),
                      )
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bot badge
                  if (bot)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            RemixIcons.robot_2_line,
                            size: 13,
                            color: AppColors.primaryOf(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Automation Bot',
                            style: AppTextStyles.of(context, 
                              11,
                              w: FontWeight.w700,
                              c: AppColors.primaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Quoted preview if message has replyToMetaMessageId
                  if (message.replyToMetaMessageId != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: mine && !bot
                            ? Colors.black.withValues(alpha: 0.2)
                            : AppColors.cardOf(context).withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                        border: Border(
                          left: BorderSide(color: AppColors.primaryOf(context), width: 2),
                        ),
                      ),
                      child: Text(
                        'Quoted message',
                        style: AppTextStyles.of(
                          context,
                          11,
                          c: mine && !bot ? Colors.white70 : AppColors.textSecondaryOf(context),
                        ),
                      ),
                    ),

                  // Media content renderer
                  if (message.mediaUrl != null && message.mediaUrl!.isNotEmpty)
                    _MediaRenderer(message: message, controller: controller),

                  // Text content
                  if (message.text != null && message.text!.isNotEmpty)
                    SelectableText(
                      message.text!,
                      style: AppTextStyles.of(context, 
                        13.5,
                        c: mine && !bot ? Colors.white : AppColors.textOf(context),
                        h: 1.4,
                      ),
                    ),

                  // Quick replies pills if inbound or outbound
                  if (message.rawPayload?['quickReplies'] is List)
                    _QuickRepliesPills(
                      items: message.rawPayload!['quickReplies'] as List,
                    ),

                  const SizedBox(height: 4),

                  // Timestamp & Delivery status checkmarks
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        _formatTime(message.sentAt),
                        style: AppTextStyles.of(context, 
                          10.5,
                          c: mine && !bot
                              ? Colors.white.withValues(alpha: 0.75)
                              : AppColors.textMutedOf(context),
                        ),
                      ),
                      if (mine) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead
                              ? RemixIcons.check_double_line
                              : RemixIcons.check_line,
                          size: 13,
                          color: message.isRead
                              ? AppColors.onPrimaryOf(context)
                              : Colors.white70,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (!mine)
            IconButton(
              icon: Icon(RemixIcons.reply_line, size: 14),
              color: AppColors.textMutedOf(context).withValues(alpha: 0.5),
              tooltip: 'Quote reply',
              onPressed: onReply,
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

// ---------------------------------------------------------
// Media Renderer for Images, Videos, Voice notes
// ---------------------------------------------------------
class _MediaRenderer extends StatelessWidget {
  const _MediaRenderer({required this.message, required this.controller});

  final InboxMessageModel message;
  final InboxController controller;

  @override
  Widget build(BuildContext context) {
    final url = message.mediaUrl!;

    // Image
    if (message.isImage) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        constraints: const BoxConstraints(maxHeight: 280),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    height: 180,
                    color: Colors.black26,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryOf(context),
                      ),
                    ),
                  );
                },
                errorBuilder: (errorContext, error, stackTrace) => _mediaFallback(
                  errorContext,
                  RemixIcons.image_line,
                  'Photo attachment',
                  url,
                ),
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: InkWell(
                  onTap: () => openBrowserUrl(url),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      RemixIcons.fullscreen_line,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Video
    if (message.isVideo) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryOf(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                RemixIcons.play_fill,
                size: 18,
                color: AppColors.onPrimaryOf(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Video Attachment',
                    style: AppTextStyles.of(context, 13, w: FontWeight.w600),
                  ),
                  Text(
                    'Click to play in player',
                    style: AppTextStyles.of(context, 11, c: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(RemixIcons.external_link_line, size: 16),
              color: AppColors.primaryOf(context),
              onPressed: () => openBrowserUrl(url),
            ),
          ],
        ),
      );
    }

    // Audio / Voice note
    if (message.isAudio) {
      return _AudioMessagePlayer(url: url, controller: controller);
    }

    // Fallback file attachment
    return _mediaFallback(context, RemixIcons.file_line, 'Attachment', url);
  }

  Widget _mediaFallback(
    BuildContext context,
    IconData icon,
    String title,
    String url,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryOf(context)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              style: AppTextStyles.of(context, 12.5, w: FontWeight.w600),
            ),
          ),
          IconButton(
            icon: Icon(RemixIcons.download_line, size: 16),
            color: AppColors.primaryOf(context),
            onPressed: () => openBrowserUrl(url),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Inline Audio Voice Note Player for Flutter Web
// ---------------------------------------------------------
class _AudioMessagePlayer extends StatelessWidget {
  const _AudioMessagePlayer({required this.url, required this.controller});

  final String url;
  final InboxController controller;

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.select<InboxController, bool>(
      (value) => value.isAudioPlaying(url),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryOf(context),
              foregroundColor: AppColors.onPrimaryOf(context),
              padding: const EdgeInsets.all(8),
            ),
            icon: Icon(
              isPlaying ? RemixIcons.pause_fill : RemixIcons.play_fill,
              size: 16,
            ),
            onPressed: () => controller.toggleAudioPlayback(url),
          ),
          const SizedBox(width: 10),
          Icon(
            RemixIcons.voiceprint_line,
            size: 20,
            color: AppColors.primaryOf(context),
          ),
          const SizedBox(width: 8),
          Text('Voice Note', style: AppTextStyles.of(context, 12.5, w: FontWeight.w600)),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(RemixIcons.external_link_line, size: 14),
            color: AppColors.textMutedOf(context),
            onPressed: () => openBrowserUrl(url),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Quick Replies Pills
// ---------------------------------------------------------
class _QuickRepliesPills extends StatelessWidget {
  const _QuickRepliesPills({required this.items});

  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: items.map((item) {
          final title = item is Map
              ? item['title']?.toString() ?? ''
              : item.toString();
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primaryOf(context).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryOf(context)),
            ),
            child: Text(
              title,
              style: AppTextStyles.of(context, 
                11.5,
                w: FontWeight.w600,
                c: AppColors.primaryOf(context),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------
// Contact Details Sidebar (Right Pane)
// ---------------------------------------------------------
class _ContactDetailsSidebar extends StatefulWidget {
  const _ContactDetailsSidebar({
    super.key,
    required this.conversation,
    required this.controller,
  });

  final InboxConversationModel conversation;
  final InboxController controller;

  @override
  State<_ContactDetailsSidebar> createState() => _ContactDetailsSidebarState();
}

class _ContactDetailsSidebarState extends State<_ContactDetailsSidebar> {
  late TextEditingController _notesController;
  final TextEditingController _tagInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(
      text: widget.conversation.notes ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _ContactDetailsSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversation.id != widget.conversation.id ||
        oldWidget.conversation.notes != widget.conversation.notes) {
      _notesController.text = widget.conversation.notes ?? '';
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  Future<void> _saveNotes() async {
    await widget.controller.saveNotes(
      widget.conversation.id,
      _notesController.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Staff notes saved successfully!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showAddTagDialog() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.cardOf(context),
        title: Text(
          'Add CRM Tag',
          style: AppTextStyles.of(context, 16, w: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _tagInputController,
              autofocus: true,
              style: AppTextStyles.of(context, 14),
              decoration: AppInputDecorations.of(context, 
                'Tag name (e.g. VIP, Lead, Sale)',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Quick suggestions:',
              style: AppTextStyles.of(context, 12, c: AppColors.textMutedOf(context)),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: ['VIP', 'Lead', 'Customer', 'Follow-up', 'Closed']
                  .map(
                    (tag) => ActionChip(
                      label: Text(tag, style: AppTextStyles.of(context, 11)),
                      backgroundColor: AppColors.cardMutedOf(context),
                      onPressed: () {
                        widget.controller.addTag(widget.conversation.id, tag);
                        Navigator.of(dialogCtx).pop();
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOf(context),
              foregroundColor: AppColors.onPrimaryOf(context),
            ),
            onPressed: () {
              final newTag = _tagInputController.text.trim();
              if (newTag.isNotEmpty) {
                widget.controller.addTag(widget.conversation.id, newTag);
                _tagInputController.clear();
              }
              Navigator.of(dialogCtx).pop();
            },
            child: const Text('Add Tag'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final conv = widget.conversation;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header
          Center(
            child: _ContactAvatar(
              name: conv.contactName,
              profilePic: conv.profilePic,
              size: 68,
              isWhatsApp: conv.isWhatsApp,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              conv.contactName,
              textAlign: TextAlign.center,
              style: AppTextStyles.of(context, 15.5, w: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Center(
            child: Text(
              conv.handle,
              style: AppTextStyles.of(context, 12, c: AppColors.textMutedOf(context)),
            ),
          ),

          const SizedBox(height: 12),

          // External Profile or WhatsApp link button
          if (conv.isWhatsApp)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.waColor),
                  foregroundColor: AppColors.waColor,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  final numOnly =
                      conv.phoneNumber?.replaceAll(RegExp(r'[^0-9]'), '') ??
                      conv.jid?.split('@')[0] ??
                      '';
                  if (numOnly.isNotEmpty) {
                    openBrowserUrl('https://wa.me/$numOnly');
                  }
                },
                icon: const Icon(RemixIcons.whatsapp_line, size: 16),
                label: const Text('Open WhatsApp Chat'),
              ),
            ),

          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.borderOf(context)),
          const SizedBox(height: 14),

          // Conversation Meta
          _infoRow('Channel', 'WhatsApp'),
          _infoRow(
            'Unread Messages',
            '${widget.controller.selectedConversationId == conv.id ? 0 : conv.unreadCount}',
          ),
          _infoRow('Total Messages', '${conv.messagesCount}'),
          if (conv.channelUsername != null)
            _infoRow('WhatsApp Channel', conv.channelUsername!),
          if (conv.lastMessageAt != null)
            _infoRow(
              'Last Active',
              '${conv.lastMessageAt!.toLocal().day}/${conv.lastMessageAt!.toLocal().month} ${conv.lastMessageAt!.toLocal().hour}:${conv.lastMessageAt!.toLocal().minute.toString().padLeft(2, '0')}',
            ),

          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.borderOf(context)),
          const SizedBox(height: 14),

          // CRM Tags Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('CRM Tags', style: AppTextStyles.of(context, 13, w: FontWeight.w700)),
              InkWell(
                onTap: _showAddTagDialog,
                child: Row(
                  children: [
                    Icon(
                      RemixIcons.add_line,
                      size: 14,
                      color: AppColors.primaryOf(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Add',
                      style: AppTextStyles.of(context, 
                        12,
                        w: FontWeight.w600,
                        c: AppColors.primaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Tag chips
          if (conv.tags.isEmpty)
            Text(
              'No tags assigned yet. Click +Add to categorize.',
              style: AppTextStyles.of(context, 11.5, c: AppColors.textMutedOf(context)),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: conv.tags.map((tag) {
                return Chip(
                  label: Text(tag, style: AppTextStyles.of(context, 11.5)),
                  backgroundColor: AppColors.cardMutedOf(context),
                  deleteIcon: Icon(RemixIcons.close_line, size: 12),
                  onDeleted: () => widget.controller.removeTag(conv.id, tag),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: AppColors.borderOf(context)),
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.borderOf(context)),
          const SizedBox(height: 14),

          // Internal Notes
          Text(
            'Internal Staff Notes',
            style: AppTextStyles.of(context, 13, w: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _notesController,
            maxLines: 4,
            style: AppTextStyles.of(context, 12.5),
            decoration: AppInputDecorations.of(context, 
              'Record customer background, preferences, follow-up dates...',
            ).copyWith(contentPadding: const EdgeInsets.all(10)),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOf(context),
                foregroundColor: AppColors.onPrimaryOf(context),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
              onPressed: widget.controller.isSavingNotes ? null : _saveNotes,
              icon: widget.controller.isSavingNotes
                  ? SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimaryOf(context),
                      ),
                    )
                  : const Icon(RemixIcons.save_line, size: 14),
              label: const Text('Save Note'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.of(context, 12, c: AppColors.textMutedOf(context))),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.of(context, 12, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// Contact Avatar with network photo support & sleek silhouette fallback
// ---------------------------------------------------------
class _ContactAvatar extends StatelessWidget {
  const _ContactAvatar({
    required this.name,
    this.profilePic,
    this.size = 40,
    this.isWhatsApp = false,
  });

  final String name;
  final String? profilePic;
  final double size;
  final bool isWhatsApp;

  @override
  Widget build(BuildContext context) {
    if (profilePic != null && profilePic!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.network(
          profilePic!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (errorContext, error, stackTrace) =>
              _buildFallbackSilhouette(errorContext),
        ),
      );
    }
    return _buildFallbackSilhouette(context);
  }

  Widget _buildFallbackSilhouette(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cardOf(context),
        border: Border.all(
          color: isWhatsApp
              ? const Color(0xFF25D366).withValues(alpha: 0.35)
              : const Color(0xFFE1306C).withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Center(
        child: Icon(
          RemixIcons.user_3_fill,
          size: size * 0.52,
          color: isWhatsApp
              ? const Color(0xFF4ADE80).withValues(alpha: 0.85)
              : const Color(0xFF94A3B8),
        ),
      ),
    );
  }
}
