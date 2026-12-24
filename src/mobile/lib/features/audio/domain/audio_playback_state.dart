import 'audio_track.dart';

const List<double> kSupportedPlaybackSpeeds = [0.75, 1.0, 1.25, 1.5];

final class AudioPlaybackState {
  const AudioPlaybackState({
    this.queue = const [],
    this.currentIndex = -1,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.autoAdvance = true,
    this.transcriptFontScale = 1.0,
    this.errorMessage,
  });

  final List<AudioTrack> queue;
  final int currentIndex;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final double speed;
  final bool autoAdvance;
  final double transcriptFontScale;
  final String? errorMessage;

  AudioTrack? get currentTrack {
    if (currentIndex < 0 || currentIndex >= queue.length) return null;
    return queue[currentIndex];
  }

  bool get hasActiveTrack => currentTrack != null;
  bool get hasPrevious => currentIndex > 0;
  bool get hasNext => currentIndex >= 0 && currentIndex < queue.length - 1;

  double get progress {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  AudioPlaybackState copyWith({
    List<AudioTrack>? queue,
    int? currentIndex,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    double? speed,
    bool? autoAdvance,
    double? transcriptFontScale,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AudioPlaybackState(
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      transcriptFontScale: transcriptFontScale ?? this.transcriptFontScale,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  static String formatDuration(Duration d) {
    final totalSeconds = d.inSeconds.clamp(0, 35999);
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
