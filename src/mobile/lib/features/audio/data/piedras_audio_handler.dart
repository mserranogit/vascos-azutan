import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/audio_track.dart';

/// Manejador nativo de reproducción en segundo plano para Android.
/// Integra just_audio con notificación y controles de pantalla bloqueada.
class PiedrasAudioHandler extends BaseAudioHandler with SeekHandler {
  PiedrasAudioHandler() {
    _init();
  }

  final AudioPlayer _player = AudioPlayer();
  List<AudioTrack> _queue = const [];
  int _currentIndex = -1;
  bool _autoAdvance = true;
  VoidCallbackWithTrack? onTrackChanged;

  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  Future<void> _init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());

    _player.playbackEventStream.listen(_broadcastState);
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        if (_autoAdvance && _currentIndex < _queue.length - 1) {
          unawaited(skipToNext());
        } else {
          unawaited(_player.seek(Duration.zero));
          unawaited(_player.pause());
        }
      }
    });
  }

  void setAutoAdvance(bool value) => _autoAdvance = value;

  Future<void> loadQueueAndPlay(
    List<AudioTrack> tracks, {
    required int startIndex,
    bool autoPlay = true,
  }) async {
    _queue = tracks;
    _currentIndex = startIndex.clamp(0, tracks.length - 1);
    queue.add(tracks.map(_toMediaItem).toList(growable: false));
    await _loadCurrent(autoPlay: autoPlay);
  }

  Future<void> _loadCurrent({required bool autoPlay}) async {
    if (_currentIndex < 0 || _currentIndex >= _queue.length) return;
    final track = _queue[_currentIndex];
    mediaItem.add(_toMediaItem(track));
    onTrackChanged?.call(_currentIndex);
    await _player.setAsset(track.assetPath);
    if (autoPlay) {
      await _player.play();
    }
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) {
    final maxDur = _player.duration;
    final target = maxDur != null && position > maxDur
        ? maxDur
        : (position < Duration.zero ? Duration.zero : position);
    return _player.seek(target);
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> skipToNext() async {
    if (_currentIndex >= _queue.length - 1) return;
    _currentIndex++;
    await _loadCurrent(autoPlay: true);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_player.position.inSeconds > 4 || _currentIndex <= 0) {
      await seek(Duration.zero);
      return;
    }
    _currentIndex--;
    await _loadCurrent(autoPlay: true);
  }

  Future<void> skipBy(Duration offset) => seek(_player.position + offset);

  MediaItem _toMediaItem(AudioTrack track) {
    return MediaItem(
      id: track.id,
      album: _siteDisplayName(track.siteId),
      title: track.title,
      artist: 'Piedras de Toledo',
      duration: Duration(seconds: track.durationSeconds),
    );
  }

  static String _siteDisplayName(String siteId) => switch (siteId) {
        'vascos' => 'Ciudad de Vascos',
        'dolmen-azutan' => 'Dolmen de Azután',
        'pueblo-azutan' => 'Pueblo de Azután',
        'belvis-jara' => 'Belvís de la Jara',
        'sevilleja-idolo' => 'Ídolo de Sevilleja',
        _ => 'Piedras de Toledo',
      };

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          MediaControl.rewind,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.fastForward,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.setSpeed,
        },
        androidCompactActionIndices: const [0, 2, 4],
        processingState: switch (_player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: _currentIndex >= 0 ? _currentIndex : null,
      ),
    );
  }

  Future<void> disposePlayer() => _player.dispose();
}

typedef VoidCallbackWithTrack = void Function(int newIndex);
