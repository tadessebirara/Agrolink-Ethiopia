import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/models/user.dart';

import '../models/chat_message.dart';

class ChatState {
  final List<Conversation> conversations;
  final Map<String, List<ChatMessage>> messages;
  final bool isLoading;
  final String? error;

  const ChatState({
    this.conversations = const [],
    this.messages = const {},
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<Conversation>? conversations,
    Map<String, List<ChatMessage>>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(const ChatState()) {
    _loadDemoConversations();
  }

  void _loadDemoConversations() {
    final demoConversations = _createDemoConversations();
    state = state.copyWith(conversations: demoConversations);
  }

  List<Conversation> _createDemoConversations() {
    final now = DateTime.now();
    return [
      Conversation(
        id: 'conv_1',
        participantIds: ['FAR001', 'EXP001'],
        participantNames: ['Abebe Kebede', 'Dr. Abebe Mekonnen'],
        participantRoles: ['Farmer', 'Expert'],
        lastMessage: ChatMessage(
          id: 'msg_1',
          conversationId: 'conv_1',
          senderId: 'EXP001',
          senderName: 'Dr. Abebe Mekonnen',
          senderRole: 'Expert',
          type: MessageType.text,
          content:
              'I\'ve reviewed your question about maize yellowing. It could be nitrogen deficiency. Apply 50kg Urea per hectare at knee-high stage.',
          timestamp: now.subtract(const Duration(minutes: 15)),
          isRead: false,
        ),
        unreadCount: 1,
        updatedAt: now.subtract(const Duration(minutes: 15)),
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Conversation(
        id: 'conv_2',
        participantIds: ['FAR001', 'SUP001'],
        participantNames: ['Abebe Kebede', 'Tadesse Mengistu'],
        participantRoles: ['Farmer', 'Supplier'],
        lastMessage: ChatMessage(
          id: 'msg_2',
          conversationId: 'conv_2',
          senderId: 'SUP001',
          senderName: 'Tadesse Mengistu',
          senderRole: 'Supplier',
          type: MessageType.text,
          content:
              'Your order for 50kg Urea fertilizer has been confirmed. Delivery scheduled for tomorrow morning.',
          timestamp: now.subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        unreadCount: 1,
        updatedAt: now.subtract(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Conversation(
        id: 'conv_3',
        participantIds: ['FAR001', 'TRD001'],
        participantNames: ['Abebe Kebede', 'Yonas Haile'],
        participantRoles: ['Farmer', 'Trader'],
        lastMessage: ChatMessage(
          id: 'msg_3',
          conversationId: 'conv_3',
          senderId: 'FAR001',
          senderName: 'Abebe Kebede',
          senderRole: 'Farmer',
          type: MessageType.text,
          content: 'I have 2 tons of Grade 1 Teff ready for sale. Interested?',
          timestamp: now.subtract(const Duration(hours: 5)),
          isRead: true,
        ),
        unreadCount: 0,
        updatedAt: now.subtract(const Duration(hours: 5)),
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      Conversation(
        id: 'conv_4',
        participantIds: ['FAR001', 'AGT001'],
        participantNames: ['Abebe Kebede', 'Samuel Bekele'],
        participantRoles: ['Farmer', 'Agent'],
        lastMessage: ChatMessage(
          id: 'msg_4',
          conversationId: 'conv_4',
          senderId: 'AGT001',
          senderName: 'Samuel Bekele',
          senderRole: 'Agent',
          type: MessageType.text,
          content:
              'I\'ll visit your farm this Friday at 10 AM to assess the soil. Please be available.',
          timestamp: now.subtract(const Duration(days: 1)),
          isRead: true,
        ),
        unreadCount: 0,
        updatedAt: now.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      Conversation(
        id: 'conv_5',
        participantIds: ['FAR001', 'BYR001'],
        participantNames: ['Abebe Kebede', 'Meron Getachew'],
        participantRoles: ['Farmer', 'Buyer'],
        lastMessage: ChatMessage(
          id: 'msg_5',
          conversationId: 'conv_5',
          senderId: 'BYR001',
          senderName: 'Meron Getachew',
          senderRole: 'Buyer',
          type: MessageType.text,
          content:
              'We\'re looking for 5 tons of maize for our processing plant. What\'s your availability and price?',
          timestamp: now.subtract(const Duration(days: 3)),
          isRead: true,
        ),
        unreadCount: 0,
        updatedAt: now.subtract(const Duration(days: 3)),
        createdAt: now.subtract(const Duration(days: 20)),
      ),
    ];
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String content,
    MessageType type = MessageType.text,
    Map<String, dynamic>? metadata,
    String? replyToMessageId,
  }) async {
    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      type: type,
      content: content,
      metadata: metadata,
      timestamp: DateTime.now(),
      replyToMessageId: replyToMessageId,
    );

    final conversationIndex = state.conversations.indexWhere(
      (c) => c.id == conversationId,
    );
    if (conversationIndex == -1) return;

    final conversation = state.conversations[conversationIndex];
    final updatedMessages = List<ChatMessage>.from(
      state.messages[conversationId] ?? [],
    )..add(message);

    final updatedConversation = conversation.copyWith(
      lastMessage: message,
      updatedAt: DateTime.now(),
      unreadCount:
          conversation.unreadCount + (message.senderId == senderId ? 0 : 1),
    );

    state = state.copyWith(
      conversations: [
        ...state.conversations..[conversationIndex] = updatedConversation,
      ],
      messages: {...state.messages, conversationId: updatedMessages},
    );
  }

  Future<void> markAsRead(String conversationId, String currentUserId) async {
    final conversationIndex = state.conversations.indexWhere(
      (c) => c.id == conversationId,
    );
    if (conversationIndex == -1) return;

    final conversation = state.conversations[conversationIndex];
    if (conversation.unreadCount == 0) return;

    final messages = List<ChatMessage>.from(
      state.messages[conversationId] ?? [],
    );
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].senderId != currentUserId && !messages[i].isRead) {
        messages[i] = messages[i].copyWith(isRead: true);
      }
    }

    final updatedConversation = conversation.copyWith(
      unreadCount: 0,
      lastMessage: conversation.lastMessage?.copyWith(isRead: true),
    );

    state = state.copyWith(
      conversations: [
        ...state.conversations..[conversationIndex] = updatedConversation,
      ],
      messages: {...state.messages, conversationId: messages},
    );
  }

  Future<void> startConversation({
    required User currentUser,
    required User otherUser,
  }) async {
    if (currentUser.id == otherUser.id) return;
    final currentUserId = currentUser.id;
    final otherUserId = otherUser.id;

    // Check if conversation already exists
    final existingIndex = state.conversations.indexWhere(
      (c) =>
          c.participantIds.contains(currentUserId) &&
          c.participantIds.contains(otherUserId) &&
          !c.isGroup,
    );

    if (existingIndex != -1) {
      // Move to top
      final existing = state.conversations[existingIndex];
      state = state.copyWith(
        conversations: [
          existing.copyWith(updatedAt: DateTime.now()),
          ...state.conversations.where((c) => c.id != existing.id),
        ],
      );
      return;
    }

    final newConversation = Conversation(
      id: 'conv_${DateTime.now().millisecondsSinceEpoch}',
      participantIds: [currentUserId, otherUserId],
      participantNames: [currentUser.fullName, otherUser.fullName],
      participantRoles: [currentUser.role.name, otherUser.role.name],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    state = state.copyWith(
      conversations: [newConversation, ...state.conversations],
    );
  }

  List<ChatMessage> getMessages(String conversationId) {
    return state.messages[conversationId] ?? [];
  }

  Conversation? getConversation(String conversationId) {
    try {
      return state.conversations.firstWhere((c) => c.id == conversationId);
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});
