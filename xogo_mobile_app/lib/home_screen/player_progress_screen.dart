import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';

/// A linked Player's play over the last 90 days, game by game: the same charts
/// as the Caretaker's player list on the website (progress-charts.ts). Only
/// numbers the games record are drawn; nothing is scored here beyond adding up
/// a day's minutes and levels.
class PlayerProgressScreen extends StatefulWidget {
  const PlayerProgressScreen({super.key, required this.player, this.load});

  final LinkedPlayer player;

  /// Where the data comes from; the API unless a test supplies it.
  final Future<PlayerProgress> Function()? load;

  @override
  State<PlayerProgressScreen> createState() => _PlayerProgressScreenState();
}

/// The website's game names (Website/src/data/games.ts), in its order.
const Map<String, String> _gameNames = {
  'monster_mash': 'Monster Mash',
  'music_cafe': 'Music Café',
  'cloudy_garden': 'Cloudy Garden',
  'endless_runner': 'Endless Runner',
  'world_tour': 'World Tour',
};

class _LevelChart {
  const _LevelChart(this.title, this.series);
  final String title;

  /// Legend name → API field.
  final List<(String, String)> series;
}

const _LevelChart _timePerLevel =
    _LevelChart('Time per level (seconds)', [('Seconds', 'duration_sec')]);

/// The numbers each game records when a level is finished (EventPayloads.cs).
const Map<String, List<_LevelChart>> _levelCharts = {
  'monster_mash': [
    _timePerLevel,
    _LevelChart('Attempts per level', [('Attempts', 'attempts')]),
    _LevelChart('Failed mixes per level', [('Failed mixes', 'failed_mix_count')]),
  ],
  'music_cafe': [
    _LevelChart('Notes missed per level',
        [('Notes', 'note_count'), ('Missed', 'notes_missed')]),
    _timePerLevel,
  ],
  'cloudy_garden': [
    _LevelChart('Rain per level', [('Hits', 'rain_hits'), ('Misses', 'rain_misses')]),
    _LevelChart('Flowers per level',
        [('In level', 'flowers_in_level'), ('Watered', 'flowers_watered')]),
    _timePerLevel,
  ],
};

class _Series {
  const _Series(this.name, this.values);
  final String name;
  final List<double?> values;
}

class _ChartData {
  const _ChartData(this.title, this.bars, this.labels, this.series);
  final String title;
  final bool bars;
  final List<String> labels;
  final List<_Series> series;
}

class _PlayerProgressScreenState extends State<PlayerProgressScreen> {
  PlayerProgress? _progress;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final PlayerProgress progress = await (widget.load?.call() ??
          CaretakerApi.instance.getPlayerProgress(widget.player.playerId));
      if (!mounted) return;
      setState(() {
        _progress = progress;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  List<_ChartData> _charts(String game, PlayerProgress p) {
    final List<ProgressSession> sessions =
        p.sessions.where((s) => s.game == game).toList();
    final List<ProgressLevel> levels =
        p.levels.where((l) => l.game == game).toList();
    final DateFormat dayLabel = DateFormat.MMMd();
    final List<_ChartData> charts = [];

    final List<DateTime> starts = [
      if (sessions.isNotEmpty) sessions.first.startedAt,
      if (levels.isNotEmpty) levels.first.finishedAt,
    ]..sort();
    if (starts.isNotEmpty) {
      // Every day from the first one played to today, so a day off is a gap.
      final List<DateTime> days = [];
      final DateTime today = _day(DateTime.now());
      for (DateTime d = _day(starts.first);
          !d.isAfter(today);
          d = DateTime(d.year, d.month, d.day + 1)) {
        days.add(d);
      }
      List<double?> perDay(Iterable<(DateTime, double)> items) {
        final Map<DateTime, double> totals = {for (final d in days) d: 0};
        for (final (DateTime at, double amount) in items) {
          final DateTime key = _day(at);
          if (totals.containsKey(key)) totals[key] = totals[key]! + amount;
        }
        return days.map((d) => (totals[d]! * 10).round() / 10).toList();
      }

      final List<String> labels = days.map(dayLabel.format).toList();
      charts.add(_ChartData('Minutes played per day', true, labels, [
        _Series('Minutes',
            perDay(sessions.map((s) => (s.startedAt, (s.durationSec ?? 0) / 60)))),
      ]));
      charts.add(_ChartData('Levels finished per day', true, labels, [
        _Series('Levels', perDay(levels.map((l) => (l.finishedAt, 1.0)))),
      ]));
    }

    if (levels.isNotEmpty) {
      final List<String> labels =
          levels.map((l) => dayLabel.format(l.finishedAt)).toList();
      for (final _LevelChart chart in _levelCharts[game] ?? const []) {
        final List<_Series> series = [
          for (final (String name, String key) in chart.series)
            _Series(name, levels.map((l) => l.values[key]).toList()),
        ];
        if (series.every((s) => s.values.every((v) => v == null))) continue;
        charts.add(_ChartData(chart.title, false, labels, series));
      }
    }
    return charts;
  }

  List<Widget> _content() {
    final PlayerProgress? p = _progress;
    if (_failed) {
      return [
        AaEmptyState(
          message: "The charts couldn't be loaded. Try again in a moment.",
          actionLabel: 'Try again',
          onAction: () {
            setState(() => _failed = false);
            _load();
          },
        ),
      ];
    }
    if (p == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CupertinoActivityIndicator()),
        ),
      ];
    }
    final List<String> played = {
      ...p.sessions.map((s) => s.game),
      ...p.levels.map((l) => l.game),
    }.toList()
      ..sort((a, b) {
        final List<String> order = _gameNames.keys.toList();
        int rank(String g) =>
            order.contains(g) ? order.indexOf(g) : order.length;
        return rank(a) - rank(b);
      });

    final List<Widget> sections = [];
    for (final String game in played) {
      final List<_ChartData> charts = _charts(game, p);
      if (charts.isEmpty) continue;
      sections.add(Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 0),
        child: Semantics(
          header: true,
          child: Text(
            _gameNames[game] ?? game,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AaColors.label.resolveFrom(context),
            ),
          ),
        ),
      ));
      for (final _ChartData chart in charts) {
        sections.add(AaSection(
          header: chart.title,
          children: [_ChartCard(chart)],
        ));
      }
    }
    if (sections.isEmpty) {
      return const [AaEmptyState(message: 'No games played in the last 90 days.')];
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    return AaPage(
      title: widget.player.label,
      largeTitle: false,
      onRefresh: _load,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
          child: Text(
            'The last 90 days, game by game.',
            style: TextStyle(
              fontSize: 15,
              color: AaColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
        ..._content(),
      ],
    );
  }
}

String _number(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// One chart: a legend when it has two lines, then the drawing. A screen reader
/// hears the title and every value instead of the picture.
class _ChartCard extends StatelessWidget {
  const _ChartCard(this.chart);
  final _ChartData chart;

  String _spoken() {
    final List<String> parts = [];
    for (int i = 0; i < chart.labels.length; i++) {
      final List<String> values = [];
      for (final _Series s in chart.series) {
        final double? v = s.values[i];
        // Days with nothing played are gaps in the bars; reading them out is noise.
        if (chart.bars && (v == null || v == 0)) continue;
        if (v != null) {
          values.add(chart.series.length > 1 ? '${s.name} ${_number(v)}' : _number(v));
        }
      }
      if (values.isNotEmpty) parts.add('${chart.labels[i]}: ${values.join(', ')}');
    }
    return parts.join('. ');
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = [
      AaColors.accent.resolveFrom(context),
      CupertinoDynamicColor.resolve(_orange, context),
    ];
    final Color muted = AaColors.secondaryLabel.resolveFrom(context);
    return Semantics(
      label: chart.title,
      value: _spoken(),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chart.series.length > 1)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Wrap(
                  spacing: 16,
                  children: [
                    for (int i = 0; i < chart.series.length; i++)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: colors[i % colors.length],
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(chart.series[i].name,
                              style: TextStyle(fontSize: 14, color: muted)),
                        ],
                      ),
                  ],
                ),
              ),
            AspectRatio(
              aspectRatio: 360 / 190,
              child: CustomPaint(
                painter: _ChartPainter(
                  chart: chart,
                  colors: colors,
                  muted: muted,
                  rule: AaColors.separator.resolveFrom(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The website's second series colour (orange ink), light and dark.
const CupertinoDynamicColor _orange = CupertinoDynamicColor.withBrightness(
  color: Color(0xFF8A3A00),
  darkColor: Color(0xFFF0A566),
);

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.chart,
    required this.colors,
    required this.muted,
    required this.rule,
  });

  final _ChartData chart;
  final List<Color> colors;
  final Color muted;
  final Color rule;

  static const double _left = 34, _right = 6, _top = 8, _bottom = 22;

  /// A round top for the y axis, so the gridlines land on plain numbers.
  static double _niceMax(double max) {
    if (max <= 0) return 1;
    final double step =
        math.pow(10, (math.log(max) / math.ln10).floor()).toDouble();
    for (final double m in [1, 2, 2.5, 5, 10]) {
      if (m * step >= max) return m * step;
    }
    return 10 * step;
  }

  void _text(Canvas canvas, String text, Offset at, {bool alignRight = false}) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 12,
          color: muted,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(alignRight ? at.dx - tp.width : at.dx, at.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width - _left - _right;
    final double h = size.height - _top - _bottom;
    final List<double> all = [
      for (final _Series s in chart.series) ...s.values.whereType<double>(),
    ];
    final double top = _niceMax(all.fold(0.0, math.max));
    double y(double v) => _top + h - (v / top) * h;

    // Counts get whole-number gridlines: no "0.5 levels".
    final bool whole = all.every((v) => v == v.roundToDouble());
    final List<double> ticks =
        whole && top / 2 != (top / 2).roundToDouble() ? [0, top] : [0, top / 2, top];
    for (final double tick in ticks) {
      final Paint line = Paint()
        ..color = tick == 0 ? muted : rule
        ..strokeWidth = 1;
      canvas.drawLine(Offset(_left, y(tick)), Offset(size.width - _right, y(tick)), line);
      _text(canvas, _number(tick), Offset(_left - 6, y(tick)), alignRight: true);
    }

    final int n = chart.labels.length;
    if (n > 0) {
      _text(canvas, chart.labels.first, Offset(_left, size.height - 8));
      if (n > 1) {
        _text(canvas, chart.labels.last, Offset(size.width - _right, size.height - 8),
            alignRight: true);
      }
    }

    if (chart.bars) {
      final double slot = w / math.max(n, 1);
      final double barW = math.max(1, math.min(28, slot * 0.7));
      final Paint fill = Paint()..color = colors[0];
      final List<double?> values = chart.series.first.values;
      for (int i = 0; i < n; i++) {
        final double? v = values[i];
        if (v == null || v == 0) continue;
        final Rect r = Rect.fromLTRB(
          _left + i * slot + (slot - barW) / 2,
          y(v),
          _left + i * slot + (slot + barW) / 2,
          y(0),
        );
        canvas.drawRRect(
            RRect.fromRectAndCorners(r,
                topLeft: Radius.circular(math.min(3, barW / 2)),
                topRight: Radius.circular(math.min(3, barW / 2))),
            fill);
      }
      return;
    }

    double x(int i) => n == 1 ? _left + w / 2 : _left + (i / (n - 1)) * w;
    for (int si = 0; si < chart.series.length; si++) {
      final Color color = colors[si % colors.length];
      final Paint stroke = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      final Paint dot = Paint()..color = color;
      final Path path = Path();
      bool started = false;
      final List<double?> values = chart.series[si].values;
      for (int i = 0; i < n; i++) {
        final double? v = values[i];
        if (v == null) continue;
        if (started) {
          path.lineTo(x(i), y(v));
        } else {
          path.moveTo(x(i), y(v));
          started = true;
        }
      }
      canvas.drawPath(path, stroke);
      for (int i = 0; i < n; i++) {
        final double? v = values[i];
        if (v != null) canvas.drawCircle(Offset(x(i), y(v)), n > 40 ? 2 : 3.5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.chart != chart || old.colors != colors || old.muted != muted;
}
