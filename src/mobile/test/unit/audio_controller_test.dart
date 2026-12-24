import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piedras_de_toledo/features/audio/data/audio_controller.dart';
import 'package:piedras_de_toledo/features/audio/domain/audio_playback_state.dart';
import 'package:piedras_de_toledo/features/audio/domain/audio_track.dart';

void main() {
  const sampleQueue = [
    AudioTrack(
      id: 'v01',
      siteId: 'vascos',
      order: 1,
      title: 'Pista 1',
      durationSeconds: 120,
      assetPath: 'assets/audio/v01.mp3',
      coverImagePath: 'assets/images/vascos/vascos_muralla.webp',
      coverIsRecreation: false,
      voice: 'es-ES-AlvaroNeural',
      summary: 'Resumen 1',
      transcript: 'Texto 1',
      sourceRefs: ['Fuente'],
    ),
    AudioTrack(
      id: 'v02',
      siteId: 'vascos',
      order: 2,
      title: 'Pista 2',
      durationSeconds: 90,
      assetPath: 'assets/audio/v02.mp3',
      coverImagePath: 'assets/images/vascos/vascos_muralla.webp',
      coverIsRecreation: false,
      voice: 'es-ES-AlvaroNeural',
      summary: 'Resumen 2',
      transcript: 'Texto 2',
      sourceRefs: ['Fuente'],
    ),
  ];

  test('queue navigation, seek clamping, speed, and transcript scale work', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ctrl = container.read(audioControllerProvider.notifier);
    await ctrl.playQueue(sampleQueue, startIndex: 0);

    var state = container.read(audioControllerProvider);
    expect(state.currentTrack?.id, 'v01');
    expect(state.hasNext, isTrue);
    expect(state.hasPrevious, isFalse);

    await ctrl.seekTo(const Duration(seconds: 200));
    expect(
      container.read(audioControllerProvider).position,
      const Duration(seconds: 120),
    );

    await ctrl.skipBySeconds(-15);
    expect(
      container.read(audioControllerProvider).position,
      const Duration(seconds: 105),
    );

    await ctrl.skipNext();
    state = container.read(audioControllerProvider);
    expect(state.currentTrack?.id, 'v02');
    expect(state.position, Duration.zero);

    await ctrl.setSpeed(1.25);
    expect(container.read(audioControllerProvider).speed, 1.25);

    await ctrl.changeTranscriptScale(0.2);
    expect(container.read(audioControllerProvider).transcriptFontScale, closeTo(1.2, 0.01));

    await ctrl.changeTranscriptScale(1.0);
    expect(container.read(audioControllerProvider).transcriptFontScale, 1.45);

    expect(AudioPlaybackState.formatDuration(const Duration(seconds: 144)), '2:24');
  });
}
