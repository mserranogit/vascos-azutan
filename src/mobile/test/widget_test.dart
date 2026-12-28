import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:piedras_de_toledo/app.dart';
import 'package:piedras_de_toledo/features/audio/data/audio_controller.dart';
import 'package:piedras_de_toledo/features/audio/data/tracks_repository.dart';
import 'package:piedras_de_toledo/features/audio/domain/audio_track.dart';
import 'package:piedras_de_toledo/features/credits/data/credits_repository.dart';
import 'package:piedras_de_toledo/features/credits/domain/credits_model.dart';
import 'package:piedras_de_toledo/features/sites/data/sites_repository.dart';
import 'package:piedras_de_toledo/features/sites/domain/site_models.dart';
import 'package:piedras_de_toledo/features/timeline/data/timeline_repository.dart';
import 'package:piedras_de_toledo/features/timeline/domain/timeline_event.dart';

ProviderScope buildTestApp() {
  final sites = (jsonDecode(File('assets/data/sites.json').readAsStringSync())
          as List<dynamic>)
      .map((e) => Site.fromJson(e as Map<String, dynamic>))
      .toList(growable: false);
  final tracks = (jsonDecode(File('assets/data/tracks.json').readAsStringSync())
          as List<dynamic>)
      .map((e) => AudioTrack.fromJson(e as Map<String, dynamic>))
      .toList(growable: false);
  final credits = CreditsData.fromJson(
    jsonDecode(File('assets/data/credits.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final timeline =
      (jsonDecode(File('assets/data/timeline.json').readAsStringSync())
              as List<dynamic>)
          .map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);

  return ProviderScope(
    overrides: [
      sitesProvider.overrideWith((ref) async => sites),
      tracksProvider.overrideWith((ref) async => tracks),
      creditsProvider.overrideWith((ref) async => credits),
      timelineEventsProvider.overrideWith((ref) async => timeline),
    ],
    child: const PiedrasDeToledoApp(),
  );
}

void main() {
  testWidgets('Home loads real sites and bottom navigation', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Piedras de Toledo'), findsOneWidget);
    expect(find.text('Recorrido de la ruta · 36,7 km offline'), findsOneWidget);
    expect(find.text('Ciudad de Vascos'), findsWidgets);
    expect(find.text('Belvís de la Jara'), findsWidgets);
    expect(find.text('100 % offline'), findsOneWidget);
    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Audioguía'), findsOneWidget);
    expect(find.text('Historia'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Yacimientos principales'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Dolmen de Azután'), findsWidgets);
  });

  testWidgets('SiteDetail opens with real content and badges', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ciudad de Vascos').first);
    await tester.pumpAndSettle();

    expect(find.text('Madīna andalusí de la Marca Media'), findsOneWidget);
    expect(find.text('Parada 4 de 5 en la ruta'), findsOneWidget);
    expect(find.text('Foto real'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Acceso y visita'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Acceso y visita'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Audioguías in situ'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Audioguías in situ'), findsOneWidget);
  });

  testWidgets('Timeline tab filters events by site', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Historia'));
    await tester.pumpAndSettle();

    expect(find.text('17 hitos ordenados cronológicamente.'), findsOneWidget);

    final chipScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
    );
    await tester.scrollUntilVisible(
      find.text('Belvís'),
      120,
      scrollable: chipScroll,
    );
    await tester.tap(find.text('Belvís'));
    await tester.pumpAndSettle();
    expect(find.text('2 hitos ordenados cronológicamente.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sevilleja'),
      120,
      scrollable: chipScroll,
    );
    await tester.tap(find.text('Sevilleja'));
    await tester.pumpAndSettle();
    expect(find.text('1 hito en el periodo seleccionado.'), findsOneWidget);
  });

  testWidgets('MiniPlayer appears only when a track is active', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tracks =
        (jsonDecode(File('assets/data/tracks.json').readAsStringSync())
                as List<dynamic>)
            .map((e) => AudioTrack.fromJson(e as Map<String, dynamic>))
            .toList(growable: false);

    final app = buildTestApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Cerrar reproductor'), findsNothing);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(PiedrasDeToledoApp)));
    await container
        .read(audioControllerProvider.notifier)
        .playQueue(tracks, startIndex: 0);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Cerrar reproductor'), findsOneWidget);
    expect(find.text('El enigma de Vascos: ¿Basak o Nafza?'), findsOneWidget);
  });
}
