import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/home_screen/player_progress_screen.dart';

/// Two finished Cloudy Garden levels and their sessions, yesterday and today.
PlayerProgress sample() {
  final DateTime now = DateTime.now();
  final DateTime yesterday = DateTime(now.year, now.month, now.day - 1, 15);
  final DateTime today = DateTime(now.year, now.month, now.day, 9);
  Map<String, dynamic> level(DateTime at, int hits, int misses) => {
        'game': 'cloudy_garden',
        'timestamp': at.toUtc().toIso8601String(),
        'level': 1,
        'duration_sec': 80,
        'attempts': 1,
        'failed_mix_count': null,
        'note_count': null,
        'notes_missed': null,
        'rain_hits': hits,
        'rain_misses': misses,
        'flowers_in_level': 3,
        'flowers_watered': 3,
      };
  return PlayerProgress.fromJson({
    'days': 90,
    'sessions': [
      {
        'game': 'cloudy_garden',
        'started_at': yesterday.toUtc().toIso8601String(),
        'duration_sec': 300,
      },
      {
        'game': 'cloudy_garden',
        'started_at': today.toUtc().toIso8601String(),
        'duration_sec': 90,
      },
    ],
    'levels': [level(yesterday, 4, 2), level(today, 6, 1)],
  });
}

Future<void> show(WidgetTester tester, Future<PlayerProgress> Function() load) {
  return tester.pumpWidget(MaterialApp(
    home: PlayerProgressScreen(
      player: const LinkedPlayer(playerId: 'p1', displayName: 'Sam'),
      load: load,
    ),
  ));
}

void main() {
  testWidgets('draws each game played, and reads every chart value out',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 8000);
    addTearDown(tester.view.reset);
    await show(tester, () async => sample());
    await tester.pumpAndSettle();

    expect(find.text('Cloudy Garden'), findsOneWidget);
    for (final String title in [
      'Minutes played per day',
      'Levels finished per day',
      'Rain per level',
      'Flowers per level',
      'Time per level (seconds)',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    // Game-specific charts of other games don't appear.
    expect(find.text('Attempts per level'), findsNothing);

    // What a screen reader hears instead of the picture.
    String spoken(String title) => tester
        .widget<Semantics>(find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == title))
        .properties
        .value!;
    expect(spoken('Rain per level'), contains('Hits 4, Misses 2'));
    expect(spoken('Rain per level'), contains('Hits 6, Misses 1'));
    expect(spoken('Minutes played per day'), contains(': 5'));
    expect(spoken('Minutes played per day'), contains(': 1.5'));
  });

  testWidgets('says so when nothing was played', (tester) async {
    await show(
        tester,
        () async => PlayerProgress.fromJson(
            {'days': 90, 'sessions': [], 'levels': []}));
    await tester.pumpAndSettle();
    expect(find.text('No games played in the last 90 days.'), findsOneWidget);
  });

  testWidgets('offers to try again when loading fails', (tester) async {
    await show(tester, () async => throw Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
  });
}
