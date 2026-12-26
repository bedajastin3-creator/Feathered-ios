import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../models/messaging_and_notifications_model.dart';
import '../services/messages_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/feathered_avatar.dart';

class ChatWindowScreen extends StatefulWidget {
  final AppController controller;
  final Conversation conversation;

  const ChatWindowScreen({
    super.key,
    required this.controller,
    required this.conversation,
  });

  @override
  State<ChatWindowScreen> createState() => _ChatWindowScreenState();
}

class _ChatWindowScreenState extends State<ChatWindowScreen> {
  final _input = TextEditingController();
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _peerOnline = false;
  String? _lastSeen;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _loadPresence();
    _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) => _load(silent: true));
  }

  Future<void> _load({bool silent = false}) async {
    if (widget.conversation.id <= 0) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (!silent && mounted) setState(() => _loading = true);
    final list = await MessagesApiService.instance.fetchConversationMessages(widget.conversation.id);
    if (mounted) {
      setState(() {
        _messages = list;
        _loading = false;
      });
    }
  }

  Future<void> _loadPresence() async {
    final (online, seen) = await MessagesApiService.instance.fetchPresenceStatus(widget.conversation.participant.id);
    if (mounted) {
      setState(() {
        _peerOnline = online;
        _lastSeen = seen;
      });
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    final me = widget.controller.currentUser;
    final optimistic = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch,
      conversationId: widget.conversation.id,
      senderId: me.id,
      recipientId: widget.conversation.participant.id,
      text: text,
      timestamp: DateTime.now().toIso8601String(),
      status: 'sending',
    );
    setState(() => _messages = [..._messages, optimistic]);
    final sent = await MessagesApiService.instance.sendMessage(
      senderId: me.id,
      recipientId: widget.conversation.participant.id,
      text: text,
    );
    if (mounted) {
      if (sent != null) {
        setState(() {
          _messages = _messages.map((m) => m.id == optimistic.id ? sent : m).toList();
        });
      } else {
        setState(() {
          _messages = _messages.map((m) => m.id == optimistic.id ? m.copyWith(status: 'failed') : m).toList();
        });
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final peer = widget.conversation.participant;
    final meId = widget.controller.currentUser.id;

    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: widget.controller.closeConversation,
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            FeatheredAvatar(name: peer.name, imageUrl: peer.profileImageUrl, size: 36, showOnlineDot: _peerOnline),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(peer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                  Text(
                    _peerOnline ? 'Active now' : TimeFormatter.formatLastSeen(_lastSeen),
                    style: TextStyle(fontSize: 11.5, color: _peerOnline ? const Color(0xFF10B981) : c.headerSubtext),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded),
            onPressed: () => widget.controller.startCall(peer, 'audio'),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_rounded),
            onPressed: () => widget.controller.startCall(peer, 'video'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final m = _messages[i];
                      final isMe = m.senderId == meId;
                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isMe ? c.primaryBlue : c.bgCardElevated,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.isDeleted ? 'Message deleted' : m.text,
                                style: TextStyle(
                                  color: isMe ? Colors.white : c.textPrimary,
                                  fontSize: 14.5,
                                  fontStyle: m.isDeleted ? FontStyle.italic : FontStyle.normal,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                TimeFormatter.formatChatTimestamp(m.timestamp),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isMe ? Colors.white70 : c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
              decoration: BoxDecoration(color: c.bgSurface, border: Border(top: BorderSide(color: c.border))),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    backgroundColor: c.primaryBlue,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
