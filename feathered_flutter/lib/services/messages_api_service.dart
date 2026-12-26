import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/messaging_and_notifications_model.dart';
import '../models/user_model.dart';

class MessagesApiService {
  MessagesApiService._();
  static final MessagesApiService instance = MessagesApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Conversation>> fetchConversations() async {
    try {
      final res = await _api.get('/api/messages/conversations');
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['conversations'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(Conversation.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<ChatMessage>> fetchConversationMessages(int conversationId) async {
    try {
      final res = await _api.get('/api/messages/conversations/$conversationId');
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['messages'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(ChatMessage.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ChatMessage?> sendMessage({
    required int senderId,
    required int recipientId,
    required String text,
    int? parentMessageId,
    List<ChatAttachment> attachments = const [],
  }) async {
    try {
      final res = await _api.post('/api/messages/send', body: {
        'sender_id': senderId,
        'recipient_id': recipientId,
        'text_content': text,
        if (parentMessageId != null) 'parent_message_id': parentMessageId,
        if (attachments.isNotEmpty) 'attachments': attachments.map((e) => e.toJson()).toList(),
      });
      if (res.statusCode < 200 || res.statusCode > 299) return null;
      final body = await _api.decodeBody(res);
      if (body.trim().startsWith('{')) {
        final json = jsonDecode(body) as Map<String, dynamic>;
        final msg = json['message'] ?? json['data'] ?? json;
        if (msg is Map<String, dynamic>) return ChatMessage.fromJson(msg);
      }
    } catch (_) {}
    return null;
  }

  Future<bool> markRead({required int conversationId, required int userId}) async {
    try {
      final res = await _api.post('/api/messages/mark-read', body: {
        'conversation_id': conversationId,
        'user_id': userId,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> editMessage(int messageId, String text) async {
    try {
      final res = await _api.put('/api/messages/$messageId', body: {'text_content': text});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteMessage({
    required int messageId,
    required int userId,
    bool deleteForEveryone = false,
  }) async {
    try {
      final res = await _api.delete('/api/messages/$messageId', body: {
        'delete_for_everyone': deleteForEveryone,
        'user_id': userId,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<void> sendPresenceHeartbeat() async {
    try {
      await _api.post('/api/presence/heartbeat', body: {});
    } catch (_) {}
  }

  Future<(bool, String?)> fetchPresenceStatus(int userId) async {
    try {
      final res = await _api.get('/api/presence/status', queryParams: {'user_id': '$userId'});
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final online = json['online'] == true || json['is_online'] == true;
        final lastSeen = json['last_seen']?.toString();
        return (online, lastSeen);
      }
    } catch (_) {}
    return (false, null);
  }

  Future<List<User>> fetchFollowingForMessages() async {
    try {
      final res = await _api.get('/api/messages/following');
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['users'] ?? decoded['following'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(User.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  // Call signaling endpoints
  Future<Map<String, dynamic>?> createCall({
    required int callerId,
    required int calleeId,
    required String mode,
  }) async {
    try {
      final res = await _api.post('/api/calls/create', body: {
        'caller_id': callerId,
        'callee_id': calleeId,
        'mode': mode,
      });
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        return jsonDecode(await _api.decodeBody(res)) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> sendCallSignal({
    required String callId,
    required String type,
    Map<String, dynamic>? payload,
  }) async {
    try {
      final res = await _api.post('/api/calls/signal', body: {
        'call_id': callId,
        'type': type,
        if (payload != null) 'payload': payload,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> pollCallSignals(String callId, {int after = 0}) async {
    try {
      final res = await _api.get('/api/calls/poll', queryParams: {
        'call_id': callId,
        'after': '$after',
      });
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        final decoded = jsonDecode(res.body);
        final list = decoded is List ? decoded : (decoded['signals'] ?? []);
        if (list is List) return list.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<Map<String, dynamic>?> checkIncomingCall() async {
    try {
      final res = await _api.get('/api/calls/incoming');
      if (res.statusCode >= 200 && res.statusCode <= 299 && res.body.trim().startsWith('{')) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        if (json['call'] is Map<String, dynamic>) return json['call'] as Map<String, dynamic>;
        if (json['call_id'] != null) return json;
      }
    } catch (_) {}
    return null;
  }
}
