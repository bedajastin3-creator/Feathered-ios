import 'enums_and_helpers.dart';
import 'user_model.dart';

class ChatAttachment {
  final String url;
  final String type; // image, video, audio, file
  final String name;
  final int size;
  final int? durationSeconds;
  final int? productId;

  const ChatAttachment({
    required this.url,
    required this.type,
    this.name = '',
    this.size = 0,
    this.durationSeconds,
    this.productId,
  });

  factory ChatAttachment.fromJson(Map<String, dynamic> json) => ChatAttachment(
        url: parseNullableString(json['url'] ?? json['media_url']) ?? '',
        type: parseNullableString(json['type'] ?? json['mime_type']) ?? 'file',
        name: parseNullableString(json['name'] ?? json['filename']) ?? '',
        size: parseInt(json['size']),
        durationSeconds: parseIntOrNull(json['duration'] ?? json['duration_seconds']),
        productId: parseIntOrNull(json['product_id']),
      );

  Map<String, dynamic> toJson() => {
        'url': url,
        'type': type,
        if (name.isNotEmpty) 'name': name,
        if (size > 0) 'size': size,
        if (durationSeconds != null) 'duration': durationSeconds,
        if (productId != null) 'product_id': productId,
      };
}

class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
  final int recipientId;
  final String text;
  final String timestamp;
  final bool isRead;
  final bool isEdited;
  final bool isDeleted;
  final int? parentMessageId;
  final List<ChatAttachment> attachments;
  final String status; // sending, sent, delivered, read, failed

  const ChatMessage({
    required this.id,
    this.conversationId = 0,
    required this.senderId,
    this.recipientId = 0,
    this.text = '',
    this.timestamp = '',
    this.isRead = false,
    this.isEdited = false,
    this.isDeleted = false,
    this.parentMessageId,
    this.attachments = const [],
    this.status = 'sent',
  });

  ChatMessage copyWith({
    String? text,
    bool? isRead,
    bool? isEdited,
    bool? isDeleted,
    String? status,
  }) =>
      ChatMessage(
        id: id,
        conversationId: conversationId,
        senderId: senderId,
        recipientId: recipientId,
        text: text ?? this.text,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
        isEdited: isEdited ?? this.isEdited,
        isDeleted: isDeleted ?? this.isDeleted,
        parentMessageId: parentMessageId,
        attachments: attachments,
        status: status ?? this.status,
      );

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final atts = <ChatAttachment>[];
    if (json['attachments'] is List) {
      for (final a in json['attachments'] as List) {
        if (a is Map<String, dynamic>) atts.add(ChatAttachment.fromJson(a));
      }
    }
    return ChatMessage(
      id: parseInt(json['id'] ?? json['message_id']),
      conversationId: parseInt(json['conversation_id']),
      senderId: parseInt(json['sender_id']),
      recipientId: parseInt(json['recipient_id']),
      text: parseNullableString(json['text_content'] ?? json['text'] ?? json['content']) ?? '',
      timestamp: parseNullableString(json['created_at'] ?? json['timestamp']) ?? '',
      isRead: parseBool(json['is_read'] ?? json['read']),
      isEdited: parseBool(json['is_edited'] ?? json['edited']),
      isDeleted: parseBool(json['is_deleted'] ?? json['deleted']),
      parentMessageId: parseIntOrNull(json['parent_message_id']),
      attachments: atts,
      status: parseNullableString(json['status']) ?? (parseBool(json['is_read']) ? 'read' : 'sent'),
    );
  }
}

class Conversation {
  final int id;
  final User participant;
  final String lastMessage;
  final String lastTimestamp;
  final int unreadCount;
  final List<ChatMessage> messages;

  const Conversation({
    required this.id,
    required this.participant,
    this.lastMessage = '',
    this.lastTimestamp = '',
    this.unreadCount = 0,
    this.messages = const [],
  });

  Conversation copyWith({
    User? participant,
    String? lastMessage,
    String? lastTimestamp,
    int? unreadCount,
    List<ChatMessage>? messages,
  }) =>
      Conversation(
        id: id,
        participant: participant ?? this.participant,
        lastMessage: lastMessage ?? this.lastMessage,
        lastTimestamp: lastTimestamp ?? this.lastTimestamp,
        unreadCount: unreadCount ?? this.unreadCount,
        messages: messages ?? this.messages,
      );

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final other = json['other_user'] is Map<String, dynamic>
        ? json['other_user'] as Map<String, dynamic>
        : (json['participant'] is Map<String, dynamic>
            ? json['participant'] as Map<String, dynamic>
            : json);
    return Conversation(
      id: parseInt(json['id'] ?? json['conversation_id']),
      participant: User.fromJson(other),
      lastMessage: parseNullableString(json['last_message'] ?? json['last_text']) ?? '',
      lastTimestamp: parseNullableString(json['last_message_at'] ?? json['updated_at'] ?? json['timestamp']) ?? '',
      unreadCount: parseInt(json['unread_count'] ?? json['unread']),
    );
  }
}

class ActiveCallState {
  final String callId;
  final User peer;
  final String mode; // audio | video
  final String phase; // outgoing | incoming | connecting | connected | ended
  final bool isMuted;
  final bool isSpeaker;
  final bool isCameraOff;
  final int durationSeconds;

  const ActiveCallState({
    required this.callId,
    required this.peer,
    this.mode = 'audio',
    this.phase = 'outgoing',
    this.isMuted = false,
    this.isSpeaker = false,
    this.isCameraOff = false,
    this.durationSeconds = 0,
  });

  ActiveCallState copyWith({
    String? phase,
    bool? isMuted,
    bool? isSpeaker,
    bool? isCameraOff,
    int? durationSeconds,
  }) =>
      ActiveCallState(
        callId: callId,
        peer: peer,
        mode: mode,
        phase: phase ?? this.phase,
        isMuted: isMuted ?? this.isMuted,
        isSpeaker: isSpeaker ?? this.isSpeaker,
        isCameraOff: isCameraOff ?? this.isCameraOff,
        durationSeconds: durationSeconds ?? this.durationSeconds,
      );
}

class AppNotification {
  final int id;
  final NotificationType type;
  final String message;
  final User actor;
  final String timestamp;
  final bool isRead;
  final int? targetPostId;
  final int? targetGroupId;
  final int? targetEventId;
  final int? targetProductId;
  final int? targetStoryId;
  final int? inviteId;

  const AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.actor,
    this.timestamp = 'Just now',
    this.isRead = false,
    this.targetPostId,
    this.targetGroupId,
    this.targetEventId,
    this.targetProductId,
    this.targetStoryId,
    this.inviteId,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        type: type,
        message: message,
        actor: actor,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
        targetPostId: targetPostId,
        targetGroupId: targetGroupId,
        targetEventId: targetEventId,
        targetProductId: targetProductId,
        targetStoryId: targetStoryId,
        inviteId: inviteId,
      );

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final actorObj = json['actor'] is Map<String, dynamic>
        ? json['actor'] as Map<String, dynamic>
        : (json['sender'] is Map<String, dynamic>
            ? json['sender'] as Map<String, dynamic>
            : null);
    final actor = actorObj != null
        ? User.fromJson(actorObj)
        : User(
            id: parseInt(json['actor_id'] ?? json['sender_id'] ?? json['from_user_id']),
            name: parseNullableString(json['actor_name'] ?? json['sender_name']) ?? 'Someone',
            username: '',
            profileImageUrl: parseNullableString(json['actor_avatar'] ?? json['sender_avatar']) ?? '',
          );
    return AppNotification(
      id: parseInt(json['id'] ?? json['notification_id']),
      type: parseNotificationType(json['type']?.toString()),
      message: parseNullableString(json['message'] ?? json['content'] ?? json['title']) ?? '',
      actor: actor,
      timestamp: parseNullableString(json['created_at'] ?? json['timestamp']) ?? 'Just now',
      isRead: parseBool(json['is_read'] ?? json['read']),
      targetPostId: parseIntOrNull(json['post_id'] ?? json['target_post_id']),
      targetGroupId: parseIntOrNull(json['group_id']),
      targetEventId: parseIntOrNull(json['event_id']),
      targetProductId: parseIntOrNull(json['product_id']),
      targetStoryId: parseIntOrNull(json['story_id']),
      inviteId: parseIntOrNull(json['invite_id']),
    );
  }
}
