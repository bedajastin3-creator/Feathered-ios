import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../state/app_controller.dart';
import '../state/audio_player_controller.dart';
import '../widgets/empty_state.dart';

class MusicSystemScreen extends StatelessWidget {
  final AppController controller;
  final AudioPlayerController player;

  const MusicSystemScreen({super.key, required this.controller, required this.player});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final songs = controller.songs;

    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('F-Music', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshSongs,
        child: controller.isMusicLoading && songs.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : songs.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.music_note_rounded,
                    title: 'No tracks yet',
                    subtitle: 'Stream music uploaded by Feathered creators.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 110),
                    itemCount: songs.length,
                    itemBuilder: (_, i) {
                      final song = songs[i];
                      final isCurrent = player.currentSong?.id == song.id;
                      return ListTile(
                        onTap: () => player.playSong(song, queue: songs),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: song.cover,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isCurrent ? c.primaryBlue : c.textPrimary,
                          ),
                        ),
                        subtitle: Text('${song.artist} • ${song.genre}', style: TextStyle(fontSize: 12.5, color: c.textSecondary)),
                        trailing: Icon(
                          isCurrent && player.isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded,
                          color: c.primaryBlue,
                          size: 32,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
