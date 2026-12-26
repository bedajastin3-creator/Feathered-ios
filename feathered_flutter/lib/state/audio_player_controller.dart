import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/music_and_ads_model.dart';

/// Global persistent audio player controller for F-Music tracks & voice notes.
class AudioPlayerController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  List<Song> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _isExpanded = false;
  bool _isShuffle = false;
  bool _isRepeat = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  final Set<String> _likedIds = {};

  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _queue.length) ? _queue[_currentIndex] : null;
  bool get isPlaying => _isPlaying;
  bool get isExpanded => _isExpanded;
  bool get isShuffle => _isShuffle;
  bool get isRepeat => _isRepeat;
  Duration get position => _position;
  Duration get duration => _duration;
  bool isLiked(String id) => _likedIds.contains(id);

  AudioPlayerController() {
    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      if (state.processingState == ProcessingState.completed) {
        if (_isRepeat) {
          _player.seek(Duration.zero);
          _player.play();
        } else {
          nextTrack();
        }
      }
      notifyListeners();
    });
    _player.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    _player.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });
  }

  Future<void> playSong(Song song, {List<Song>? queue}) async {
    if (queue != null && queue.isNotEmpty) {
      _queue = queue;
      _currentIndex = _queue.indexWhere((s) => s.id == song.id);
      if (_currentIndex < 0) {
        _queue = [song, ..._queue];
        _currentIndex = 0;
      }
    } else {
      final existing = _queue.indexWhere((s) => s.id == song.id);
      if (existing >= 0) {
        _currentIndex = existing;
      } else {
        _queue = [song, ..._queue];
        _currentIndex = 0;
      }
    }
    notifyListeners();
    try {
      await _player.setUrl(song.audioUrl);
      await _player.play();
    } catch (e) {
      if (kDebugMode) debugPrint('[AudioPlayer] error: $e');
    }
  }

  Future<void> togglePlay() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> nextTrack() async {
    if (_queue.isEmpty) return;
    _currentIndex = _isShuffle
        ? (_currentIndex + 1 + (DateTime.now().millisecond % _queue.length)) % _queue.length
        : (_currentIndex + 1) % _queue.length;
    await playSong(_queue[_currentIndex]);
  }

  Future<void> prevTrack() async {
    if (_queue.isEmpty) return;
    _currentIndex = (_currentIndex - 1 + _queue.length) % _queue.length;
    await playSong(_queue[_currentIndex]);
  }

  void toggleExpanded() {
    _isExpanded = !_isExpanded;
    notifyListeners();
  }

  void setExpanded(bool expanded) {
    _isExpanded = expanded;
    notifyListeners();
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeat = !_isRepeat;
    notifyListeners();
  }

  void toggleLike(String id) {
    if (_likedIds.contains(id)) {
      _likedIds.remove(id);
    } else {
      _likedIds.add(id);
    }
    notifyListeners();
  }

  Future<void> close() async {
    await _player.stop();
    _currentIndex = -1;
    _isExpanded = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
