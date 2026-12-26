import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../state/audio_player_controller.dart';

class GlobalAudioPlayerBar extends StatelessWidget {
  final AudioPlayerController player;

  const GlobalAudioPlayerBar({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final song = player.currentSong;
    if (song == null) return const SizedBox.shrink();
    final c = context.appColors;
    final totalMs = player.duration.inMilliseconds;
    final posMs = player.position.inMilliseconds.clamp(0, totalMs > 0 ? totalMs : 1);
    final progress = totalMs > 0 ? posMs / totalMs : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: c.bgCardElevated,
        border: Border(top: BorderSide(color: c.borderStrong, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 2.5,
            backgroundColor: c.border,
            valueColor: AlwaysStoppedAnimation(c.primaryBlue),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: song.cover,
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.textPrimary),
                      ),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: player.prevTrack,
                  icon: Icon(Icons.skip_previous_rounded, color: c.textPrimary),
                ),
                IconButton(
                  onPressed: player.togglePlay,
                  icon: Icon(
                    player.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                    color: c.primaryBlue,
                    size: 34,
                  ),
                ),
                IconButton(
                  onPressed: player.nextTrack,
                  icon: Icon(Icons.skip_next_rounded, color: c.textPrimary),
                ),
                IconButton(
                  onPressed: player.close,
                  icon: Icon(Icons.close_rounded, color: c.textMuted, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
