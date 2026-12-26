import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../services/events_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state.dart';

class EventsScreen extends StatelessWidget {
  final AppController controller;

  const EventsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final events = controller.events;

    return RefreshIndicator(
      onRefresh: controller.refreshEvents,
      child: controller.isEventsLoading && events.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : events.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.event_outlined,
                  title: 'No upcoming events',
                  subtitle: 'Discover concerts, meetups, and community events here.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                  itemCount: events.length,
                  itemBuilder: (_, i) {
                    final e = events[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: c.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (e.imageUrl.isNotEmpty)
                            CachedNetworkImage(
                              imageUrl: e.imageUrl,
                              height: 165,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${e.date} ${e.time}'.trim(),
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.brandOrange),
                                ),
                                const SizedBox(height: 4),
                                Text(e.title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.textPrimary)),
                                if (e.location.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(e.location, style: TextStyle(fontSize: 13, color: c.textSecondary)),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          await EventsApiService.instance.rsvpEvent(
                                            eventId: e.id,
                                            userId: controller.currentUser.id,
                                            action: 'attend',
                                          );
                                          controller.refreshEvents();
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: e.isGoing ? c.primaryBlue : c.bgChip,
                                          foregroundColor: e.isGoing ? Colors.white : c.textPrimary,
                                          elevation: 0,
                                        ),
                                        child: Text(e.isGoing ? 'Going ✓' : 'Going (${e.goingCount})'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () async {
                                          await EventsApiService.instance.rsvpEvent(
                                            eventId: e.id,
                                            userId: controller.currentUser.id,
                                            action: 'interested',
                                          );
                                          controller.refreshEvents();
                                        },
                                        child: Text(e.isInterested ? 'Interested ✓' : 'Interested (${e.interestedCount})'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
