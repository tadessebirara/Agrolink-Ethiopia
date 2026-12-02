import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/models/user_role.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/models/farmer_product.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';
import '../../../../features/chat/models/chat_message.dart';
import '../../../../features/chat/data/chat_provider.dart';

class ChatPage extends ConsumerStatefulWidget {
  final Conversation conversation;
  final String currentUserId;

  const ChatPage({
    super.key,
    required this.conversation,
    required this.currentUserId,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _markAsRead();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _markAsRead() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(chatProvider.notifier)
          .markAsRead(widget.conversation.id, widget.currentUserId);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      // Load more messages if needed
    }
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;
    _sendLocalMessage(content);
    _messageController.clear();
    _scrollToBottom();
  }

  void _sendLocalMessage(
    String content, {
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
  }) {
    final user = ref.read(currentUserProvider);
    if (user == null || user.id != widget.currentUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in again to use demo chat.')),
      );
      return;
    }
    ref
        .read(chatProvider.notifier)
        .sendMessage(
          conversationId: widget.conversation.id,
          senderId: user.id,
          senderName: user.fullName,
          senderRole: user.role.label,
          content: content,
          type: type,
          metadata: metadata,
        );
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final messages = chatState.messages[widget.conversation.id] ?? [];
    final displayName = widget.conversation.getDisplayName(
      widget.currentUserId,
    );
    final displayRole = widget.conversation.getDisplayRole(
      widget.currentUserId,
    );
    final displayImage = widget.conversation.getDisplayImage(
      widget.currentUserId,
    );
    final role = UserRole.fromString(displayRole);
    final color = role.color;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: _buildAppBarTitle(
          context,
          displayName,
          displayRole,
          displayImage,
          color,
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded),
            onPressed: () => _showCallOptions(context),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => _showMoreOptions(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Messages List
            Expanded(
              child: messages.isEmpty
                  ? _buildEmptyState(context, color)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(AppDimensions.spacing16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMe = message.senderId == widget.currentUserId;
                        final showTime = _shouldShowTime(messages, index);
                        final showAvatar = _shouldShowAvatar(
                          messages,
                          index,
                          isMe,
                        );

                        return _buildMessageBubble(
                          context,
                          message,
                          isMe,
                          showTime,
                          showAvatar,
                          color,
                        );
                      },
                    ),
            ),

            // Date separator if needed
            if (messages.isNotEmpty)
              _buildDateSeparator(messages.last.timestamp),

            // Input Area
            _buildInputArea(context, color),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarTitle(
    BuildContext context,
    String name,
    String roleStr,
    String? image,
    Color color,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withValues(alpha: 0.15),
          backgroundImage: image != null ? NetworkImage(image) : null,
          child: image == null
              ? Icon(UserRole.fromString(roleStr).icon, color: color, size: 18)
              : null,
        ),
        const SizedBox(width: AppDimensions.spacing10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Online',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.success,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, Color color) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacing32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 40,
                color: color,
              ),
            ),
            const SizedBox(height: AppDimensions.spacing20),
            Text(
              'No messages yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacing8),
            Text(
              'Start the conversation!',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    final now = DateTime.now();
    String label;
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      label = 'Today';
    } else if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      label = 'Yesterday';
    } else {
      label = _formatDate(date);
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppDimensions.spacing8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacing12,
            vertical: AppDimensions.spacing4,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppDimensions.radius20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    ChatMessage message,
    bool isMe,
    bool showTime,
    bool showAvatar,
    Color color,
  ) {
    final timeStr = _formatTime(message.timestamp);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacing8),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            if (showAvatar)
              CircleAvatar(
                radius: 16,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(
                  UserRole.fromString(message.senderRole).icon,
                  color: color,
                  size: 16,
                ),
              )
            else
              const SizedBox(width: 36),
            const SizedBox(width: AppDimensions.spacing8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isMe && showAvatar)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppDimensions.spacing12,
                      bottom: 2,
                    ),
                    child: Text(
                      message.senderName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing14,
                    vertical: AppDimensions.spacing10,
                  ),
                  decoration: BoxDecoration(
                    color: isMe ? color : AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(AppDimensions.radius16),
                      topRight: const Radius.circular(AppDimensions.radius16),
                      bottomLeft: Radius.circular(
                        isMe ? AppDimensions.radius16 : 4,
                      ),
                      bottomRight: Radius.circular(
                        isMe ? 4 : AppDimensions.radius16,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: _buildMessageContent(context, message, isMe, color),
                ),
                if (showTime)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimensions.spacing2,
                      left: AppDimensions.spacing12,
                      right: AppDimensions.spacing12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timeStr,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          Icon(
                            message.isRead
                                ? Icons.done_all_rounded
                                : Icons.done_rounded,
                            size: 12,
                            color: message.isRead
                                ? color
                                : AppColors.textSecondary,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: AppDimensions.spacing8),
            if (showAvatar)
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              )
            else
              const SizedBox(width: 36),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageContent(
    BuildContext context,
    ChatMessage message,
    bool isMe,
    Color color,
  ) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.content,
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: isMe ? Colors.white : AppColors.textPrimary,
          ),
        );
      case MessageType.image:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.content.isNotEmpty)
              Text(
                message.content,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: isMe ? Colors.white : AppColors.textPrimary,
                ),
              ),
            const SizedBox(height: AppDimensions.spacing8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radius8),
              child: Image.network(
                message.metadata?['imageUrl'] ?? '',
                errorBuilder: (_, _, _) => Container(
                  height: 150,
                  color: AppColors.border,
                  child: const Icon(
                    Icons.broken_image_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        );
      case MessageType.productCard:
        return _buildProductCard(message, isMe, color);
      case MessageType.orderCard:
        return _buildOrderCard(message, isMe, color);
      default:
        return Text(
          message.content,
          style: TextStyle(
            fontSize: 14,
            color: isMe ? Colors.white : AppColors.textPrimary,
          ),
        );
    }
  }

  Widget _buildProductCard(ChatMessage message, bool isMe, Color color) {
    final metadata = message.metadata ?? {};
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing12),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.white.withValues(alpha: 0.2)
            : AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(
          color: isMe ? Colors.white.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radius8),
            child: Container(
              width: 60,
              height: 60,
              color: AppColors.primaryLight,
              child: metadata['imageUrl'] != null
                  ? Image.network(metadata['imageUrl'], fit: BoxFit.cover)
                  : const Icon(
                      Icons.inventory_2_rounded,
                      color: AppColors.primary,
                    ),
            ),
          ),
          const SizedBox(width: AppDimensions.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metadata['productName'] ?? 'Product',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isMe ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${metadata['price'] ?? ''} ${metadata['currency'] ?? 'ETB'}',
                  style: TextStyle(
                    color: isMe ? Colors.white70 : color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(ChatMessage message, bool isMe, Color color) {
    final metadata = message.metadata ?? {};
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing12),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.white.withValues(alpha: 0.2)
            : AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(
          color: isMe ? Colors.white.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimensions.radius8),
                ),
                child: Icon(Icons.receipt_rounded, color: color, size: 20),
              ),
              const SizedBox(width: AppDimensions.spacing10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order ${metadata['orderId'] ?? ''}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isMe ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      metadata['status'] ?? 'Pending',
                      style: TextStyle(
                        fontSize: 12,
                        color: isMe ? Colors.white70 : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${metadata['amount'] ?? ''} ${metadata['currency'] ?? 'ETB'}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isMe ? Colors.white : color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(BuildContext context, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.add_rounded,
                color: AppColors.textSecondary,
              ),
              onPressed: () => _showAttachmentOptions(context),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppDimensions.radius24),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacing16,
                      vertical: AppDimensions.spacing10,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spacing8),
            Container(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowTime(List<ChatMessage> messages, int index) {
    if (index == messages.length - 1) return true;
    final current = messages[index].timestamp;
    final next = messages[index + 1].timestamp;
    return next.difference(current).inMinutes > 5;
  }

  bool _shouldShowAvatar(List<ChatMessage> messages, int index, bool isMe) {
    if (isMe) return false;
    if (index == 0) return true;
    final prev = messages[index - 1];
    return prev.senderId != messages[index].senderId;
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spacing16),
              child: Text(
                'Attach',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            _buildAttachmentOption(
              Icons.photo_rounded,
              'Photo',
              'Send a photo from gallery',
              () {
                Navigator.pop(context);
                _showAttachmentNotice('Photo sharing');
              },
            ),
            _buildAttachmentOption(
              Icons.camera_alt_rounded,
              'Camera',
              'Take a photo',
              () {
                Navigator.pop(context);
                _showAttachmentNotice('Camera access');
              },
            ),
            _buildAttachmentOption(
              Icons.insert_drive_file_rounded,
              'Document',
              'Send a PDF or document',
              () {
                Navigator.pop(context);
                _showAttachmentNotice('Document sharing');
              },
            ),
            _buildAttachmentOption(
              Icons.location_on_rounded,
              'Location',
              'Share your location',
              () {
                Navigator.pop(context);
                _shareDemoLocation();
              },
            ),
            _buildAttachmentOption(
              Icons.mic_rounded,
              'Voice Message',
              'Record and send audio',
              () {
                Navigator.pop(context);
                _showAttachmentNotice('Voice recording');
              },
            ),
            _buildAttachmentOption(
              Icons.shopping_basket_rounded,
              'Product',
              'Share a product card',
              () {
                Navigator.pop(context);
                _chooseDemoProduct();
              },
            ),
            const SizedBox(height: AppDimensions.spacing16),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(AppDimensions.radius10),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      onTap: onTap,
    );
  }

  void _showAttachmentNotice(String feature) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$feature unavailable'),
        content: const Text(
          'This local demo does not request device permissions or upload files. You can share a sample product listing or your demo account location instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _shareDemoLocation() {
    final user = ref.read(currentUserProvider);
    if (user == null || user.id != widget.currentUserId) return;
    _sendLocalMessage(
      'Shared demo location: ${user.location}',
      type: MessageType.location,
    );
  }

  Future<void> _chooseDemoProduct() async {
    final products = ref.read(productProvider).products;
    if (products.isEmpty) {
      _showAttachmentNotice('Product sharing');
      return;
    }
    final selected = await showModalBottomSheet<FarmerProduct>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: 360,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(product.name),
                subtitle: Text(
                  '${product.pricePerUnit.toStringAsFixed(2)} ETB / ${product.unit}',
                ),
                onTap: () => Navigator.pop(sheetContext, product),
              );
            },
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    _sendLocalMessage(
      'Shared product listing: ${selected.name}',
      type: MessageType.productCard,
      metadata: {
        'productId': selected.id,
        'productName': selected.name,
        'price':
            '${selected.pricePerUnit.toStringAsFixed(2)} / ${selected.unit}',
        'currency': 'ETB',
        'imageUrl': selected.imageUrl,
      },
    );
  }

  void _showDemoCall(String callType) {
    final participant = widget.conversation.getDisplayName(
      widget.currentUserId,
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          callType == 'Video' ? Icons.videocam_outlined : Icons.call_outlined,
          color: AppColors.primary,
          size: 36,
        ),
        title: Text('$callType call preview'),
        content: Text(
          'This is a local call screen preview for $participant. No call is placed, recorded, or connected.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('End preview'),
          ),
        ],
      ),
    );
  }

  void _showConversationProfile() {
    final displayName = widget.conversation.getDisplayName(
      widget.currentUserId,
    );
    final role = widget.conversation.getDisplayRole(widget.currentUserId);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Conversation participant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayName,
              style: Theme.of(dialogContext).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(role),
            const SizedBox(height: 12),
            const Text(
              'This is sample conversation information from the local demo.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCallOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDimensions.radius10),
                ),
                child: const Icon(
                  Icons.videocam_rounded,
                  color: AppColors.success,
                ),
              ),
              title: const Text(
                'Video Call',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Start a video call'),
              onTap: () {
                Navigator.pop(context);
                _showDemoCall('Video');
              },
            ),
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDimensions.radius10),
                ),
                child: const Icon(Icons.call_rounded, color: AppColors.primary),
              ),
              title: const Text(
                'Voice Call',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Start a voice call'),
              onTap: () {
                Navigator.pop(context);
                _showDemoCall('Voice');
              },
            ),
            const SizedBox(height: AppDimensions.spacing16),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: const Text('View Profile'),
              onTap: () {
                Navigator.pop(context);
                _showConversationProfile();
              },
            ),
            ListTile(
              leading: const Icon(Icons.search_rounded),
              title: const Text('Search in Chat'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_off_rounded),
              title: const Text('Mute Notifications'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.block_rounded, color: AppColors.error),
              title: const Text(
                'Block User',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.report_rounded, color: AppColors.error),
              title: const Text(
                'Report User',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: AppDimensions.spacing16),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
