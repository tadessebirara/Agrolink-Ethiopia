
enum MessageType {
  text,
  image,
  file,
  audio,
  location,
  system,
  productCard,
  orderCard,
}

class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String? senderImageUrl;
  final MessageType type;
  final String content;
  final Map<String, dynamic>? metadata;
  final DateTime timestamp;
  final bool isRead;
  final bool isDelivered;
  final String? replyToMessageId;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    this.senderImageUrl,
    required this.type,
    required this.content,
    this.metadata,
    required this.timestamp,
    this.isRead = false,
    this.isDelivered = true,
    this.replyToMessageId,
  });

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderName,
    String? senderRole,
    String? senderImageUrl,
    MessageType? type,
    String? content,
    Map<String, dynamic>? metadata,
    DateTime? timestamp,
    bool? isRead,
    bool? isDelivered,
    String? replyToMessageId,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
      senderImageUrl: senderImageUrl ?? this.senderImageUrl,
      type: type ?? this.type,
      content: content ?? this.content,
      metadata: metadata ?? this.metadata,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isDelivered: isDelivered ?? this.isDelivered,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderRole: json['senderRole'] as String,
      senderImageUrl: json['senderImageUrl'] as String?,
      type: MessageType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => MessageType.text,
      ),
      content: json['content'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['isRead'] as bool? ?? false,
      isDelivered: json['isDelivered'] as bool? ?? true,
      replyToMessageId: json['replyToMessageId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'senderImageUrl': senderImageUrl,
      'type': type.name,
      'content': content,
      'metadata': metadata,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'isDelivered': isDelivered,
      'replyToMessageId': replyToMessageId,
    };
  }
}

class Conversation {
  final String id;
  final List<String> participantIds;
  final List<String> participantNames;
  final List<String> participantRoles;
  final List<String>? participantImages;
  final ChatMessage? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;
  final DateTime createdAt;
  final bool isGroup;
  final String? groupName;
  final String? groupImageUrl;

  const Conversation({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.participantRoles,
    this.participantImages,
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
    required this.createdAt,
    this.isGroup = false,
    this.groupName,
    this.groupImageUrl,
  });

  String getDisplayName(String currentUserId) {
    if (isGroup && groupName != null) {
      return groupName!;
    }
    final index = participantIds.indexOf(currentUserId);
    if (index >= 0 && index < participantNames.length) {
      // Return the other participant's name for 1-on-1
      final otherIndex = participantIds.length > 1 ? (index == 0 ? 1 : 0) : 0;
      if (otherIndex < participantNames.length) {
        return participantNames[otherIndex];
      }
    }
    return participantNames.isNotEmpty ? participantNames.first : 'Unknown';
  }

  String? getDisplayImage(String currentUserId) {
    if (isGroup && groupImageUrl != null) {
      return groupImageUrl;
    }
    final index = participantIds.indexOf(currentUserId);
    if (participantImages != null && participantImages!.isNotEmpty) {
      final otherIndex = participantIds.length > 1 ? (index == 0 ? 1 : 0) : 0;
      if (otherIndex < participantImages!.length) {
        return participantImages![otherIndex];
      }
    }
    return null;
  }

  String getDisplayRole(String currentUserId) {
    final index = participantIds.indexOf(currentUserId);
    if (index >= 0 && index < participantRoles.length) {
      final otherIndex = participantIds.length > 1 ? (index == 0 ? 1 : 0) : 0;
      if (otherIndex < participantRoles.length) {
        return participantRoles[otherIndex];
      }
    }
    return participantRoles.isNotEmpty ? participantRoles.first : '';
  }

  Conversation copyWith({
    String? id,
    List<String>? participantIds,
    List<String>? participantNames,
    List<String>? participantRoles,
    List<String>? participantImages,
    ChatMessage? lastMessage,
    int? unreadCount,
    DateTime? updatedAt,
    DateTime? createdAt,
    bool? isGroup,
    String? groupName,
    String? groupImageUrl,
  }) {
    return Conversation(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      participantRoles: participantRoles ?? this.participantRoles,
      participantImages: participantImages ?? this.participantImages,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      isGroup: isGroup ?? this.isGroup,
      groupName: groupName ?? this.groupName,
      groupImageUrl: groupImageUrl ?? this.groupImageUrl,
    );
  }
}