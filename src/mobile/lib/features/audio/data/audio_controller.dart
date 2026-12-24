import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/audio_playback_state.dart';
import '../domain/audio_track.dart';
import 'piedras_audio_handler.dart';

const _prefSpeedKey = 'audio_speed';
const _prefAutoAdvanceKey = 'audio_auto_advance';
const _prefTranscriptScaleKey = 'transcript_font_scale';

/// Se sobrescribe en main() tras inicializar AudioService.init.
final piedrasAudioHandlerProvider = Provider<PiedrasAudioHandler?>((ref) {
  return null;
});

/// Se sobrescribe en main() con SharedPreferences.getInstance().
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) {
  return null;
});

final audioControllerProvider =
    NotifierProvider<AudioController, AudioPlaybackState>(AudioController.new);

class AudioController extends Notifier<AudioPlaybackState> {
  final List<StreamSubscription<dynamic>> _subs = [];

  PiedrasAudioHandler? get _handler => ref.read(piedrasAudioHandlerProvider);
  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AudioPlaybackState build() {
    ref.onDispose(_cancelSubs);

    final prefs = _prefs;
    final savedSpeed = prefs?.getDouble(_prefSpeedKey) ?? 1.0;
    final speed = kSupportedPlaybackSpeeds.contains(savedSpeed)
        ? savedSpeed
        : 1.0;
    final autoAdvance = prefs?.getBool(_prefAutoAdvanceKey) ?? true;
    final fontScale =
        (prefs?.getDouble(_prefTranscriptScaleKey) ?? 1.0).clamp(0.85, 1.45);

    final handler = _handler;
    if (handler != null) {
      handler.setAutoAdvance(autoAdvance);
      handler.onTrackChanged = (newIdx) {
        if (newIdx < 0 || newIdx >= state.queue.length) return;
        state = state.copyWith(
          currentIndex: newIdx,
          position: Duration.zero,
          duration: Duration(seconds: state.queue[newIdx].durationSeconds),
          clearError: true,
        );
      };
      _subs.add(
        handler.playerStateStream.listen((ps) {
          final isLoading = ps.processingState == ProcessingState.loading ||
              ps.processingState == ProcessingState.buffering;
          state = state.copyWith(
            isPlaying: ps.playing,
            isLoading: isLoading,
          );
        }),
      );
      _subs.add(
        handler.positionStream.listen((pos) {
          state = state.copyWith(position: pos);
        }),
      );
      _subs.add(
        handler.durationStream.listen((dur) {
          if (dur != null) {
            state = state.copyWith(duration: dur);
          }
        }),
      );
    }

    return AudioPlaybackState(
      speed: speed,
      autoAdvance: autoAdvance,
      transcriptFontScale: fontScale,
    );
  }

  void _cancelSubs() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
  }

  Future<void> playQueue(
    List<AudioTrack> tracks, {
    required int startIndex,
  }) async {
    if (tracks.isEmpty) return;
    final safeIdx = startIndex.clamp(0, tracks.length - 1);
    final track = tracks[safeIdx];
    state = state.copyWith(
      queue: tracks,
      currentIndex: safeIdx,
      position: Duration.zero,
      duration: Duration(seconds: track.durationSeconds),
      isLoading: _handler != null,
      clearError: true,
    );

    final handler = _handler;
    if (handler == null) {
      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        errorMessage: 'El servicio de audio no está disponible en este entorno.',
      );
      return;
    }

    try {
      await handler.setSpeed(state.speed);
      handler.setAutoAdvance(state.autoAdvance);
      await handler.loadQueueAndPlay(tracks, startIndex: safeIdx, autoPlay: true);
    } catch (e) {
      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        errorMessage: 'No se pudo reproducir «${track.title}»: $e',
      );
    }
  }

  Future<void> togglePlayPause() async {
    final handler = _handler;
    if (handler == null || !state.hasActiveTrack) return;
    if (state.isPlaying) {
      await handler.pause();
    } else {
      await handler.play();
    }
  }

  Future<void> seekTo(Duration position) async {
    final handler = _handler;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (state.duration > Duration.zero && position > state.duration
            ? state.duration
            : position);
    state = state.copyWith(position: clamped);
    await handler?.seek(clamped);
  }

  Future<void> skipBySeconds(int seconds) {
    return seekTo(state.position + Duration(seconds: seconds));
  }

  Future<void> skipNext() async {
    if (!state.hasNext) return;
    final handler = _handler;
    if (handler != null) {
      await handler.skipToNext();
    } else {
      final nextIdx = state.currentIndex + 1;
      state = state.copyWith(
        currentIndex: nextIdx,
        position: Duration.zero,
        duration: Duration(seconds: state.queue[nextIdx].durationSeconds),
      );
    }
  }

  Future<void> skipPrevious() async {
    final handler = _handler;
    if (handler != null) {
      await handler.skipToPrevious();
    } else if (state.position.inSeconds > 4 || !state.hasPrevious) {
      state = state.copyWith(position: Duration.zero);
    } else {
      final prevIdx = state.currentIndex - 1;
      state = state.copyWith(
        currentIndex: prevIdx,
        position: Duration.zero,
        duration: Duration(seconds: state.queue[prevIdx].durationSeconds),
      );
    }
  }

  Future<void> setSpeed(double speed) async {
    if (!kSupportedPlaybackSpeeds.contains(speed)) return;
    state = state.copyWith(speed: speed);
    await _prefs?.setDouble(_prefSpeedKey, speed);
    await _handler?.setSpeed(speed);
  }

  Future<void> toggleAutoAdvance() async {
    final next = !state.autoAdvance;
    state = state.copyWith(autoAdvance: next);
    await _prefs?.setBool(_prefAutoAdvanceKey, next);
    _handler?.setAutoAdvance(next);
  }

  Future<void> changeTranscriptScale(double delta) async {
    final next = (state.transcriptFontScale + delta).clamp(0.85, 1.45);
    state = state.copyWith(transcriptFontScale: next);
    await _prefs?.setDouble(_prefTranscriptScaleKey, next);
  }

  Future<void> stopAndClose() async {
    await _handler?.stop();
    state = AudioPlaybackState(
      speed: state.speed,
      autoAdvance: state.autoAdvance,
      transcriptFontScale: state.transcriptFontScale,
    );
  }
}
