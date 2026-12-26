import 'package:flutter/material.dart';
import '../models/messaging_and_notifications_model.dart';
import '../services/messages_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/feathered_avatar.dart';

class CallScreen extends StatelessWidget {
  final AppController controller;
  final ActiveCallState call;

  const CallScreen({super.key, required this.controller, required this.call});

  @override
  Widget build(BuildContext context) {
    final isIncoming = call.phase == 'incoming';
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text('FEATHERED CALL', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
            ),
            Column(
              children: [
                FeatheredAvatar(name: call.peer.name, imageUrl: call.peer.profileImageUrl, size: 120, borderWidth: 3, borderColor: const Color(0xFF1877F2)),
                const SizedBox(height: 18),
                Text(call.peer.name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  isIncoming
                      ? 'Incoming ${call.mode} call...'
                      : (call.phase == 'connected' ? 'Connected' : 'Calling...'),
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 15),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(14)),
                  child: const Text(
                    'Signaling connected — attach WebRTC media track in iOS build',
                    style: TextStyle(color: Color(0xFF38BDF8), fontSize: 11),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 42),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (isIncoming) ...[
                    _CallBtn(
                      icon: Icons.call_rounded,
                      bg: const Color(0xFF10B981),
                      onTap: () async {
                        await MessagesApiService.instance.sendCallSignal(callId: call.callId, type: 'accept');
                        controller.updateCallState(call.copyWith(phase: 'connected'));
                      },
                    ),
                    _CallBtn(icon: Icons.call_end_rounded, bg: const Color(0xFFEF4444), onTap: controller.endCall),
                  ] else ...[
                    _CallBtn(
                      icon: call.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      bg: const Color(0xFF1E293B),
                      onTap: () => controller.updateCallState(call.copyWith(isMuted: !call.isMuted)),
                    ),
                    _CallBtn(
                      icon: call.isSpeaker ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                      bg: const Color(0xFF1E293B),
                      onTap: () => controller.updateCallState(call.copyWith(isSpeaker: !call.isSpeaker)),
                    ),
                    _CallBtn(icon: Icons.call_end_rounded, bg: const Color(0xFFEF4444), onTap: controller.endCall),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CallBtn extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final VoidCallback onTap;

  const _CallBtn({required this.icon, required this.bg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
