import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:drift/drift.dart' show OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'alter_profile.dart';
import 'package:provider/provider.dart';

enum StatsRange { week, month, quarter, allTime }

extension StatsRangeExt on StatsRange {
  String get label {
    switch (this) {
      case StatsRange.week:
        return '7d';
      case StatsRange.month:
        return '30d';
      case StatsRange.quarter:
        return '90d';
      case StatsRange.allTime:
        return 'All';
    }
  }

  DateTime? get since {
    final now = DateTime.now();
    switch (this) {
      case StatsRange.week:
        return now.subtract(const Duration(days: 7));
      case StatsRange.month:
        return now.subtract(const Duration(days: 30));
      case StatsRange.quarter:
        return now.subtract(const Duration(days: 90));
      case StatsRange.allTime:
        return null;
    }
  }
}

class _FrontStat {
  final Alter alter;
  final Duration totalTime;
  final int sessionCount;
  _FrontStat({
    required this.alter,
    required this.totalTime,
    required this.sessionCount,
  });
}

class _CoFrontPair {
  final Alter a;
  final Alter b;
  final int count;
  final Duration totalDuration;
  _CoFrontPair({
    required this.a,
    required this.b,
    required this.count,
    this.totalDuration = Duration.zero,
  });
}

class _HourBucket {
  final int hour;
  final int count;
  _HourBucket(this.hour, this.count);
}

class _MoodPoint {
  final DateTime date;
  final double mood;
  final double energy;
  _MoodPoint({required this.date, required this.mood, required this.energy});
}

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage>
    with SingleTickerProviderStateMixin {
  StatsRange _range = StatsRange.month;
  bool _loading = true;
  bool _loadPending = false;
  late TabController _tabController;
  late final StreamSubscription<dynamic> _subscription;

  List<_FrontStat> _frontStats = [];
  List<_CoFrontPair> _coFrontPairs = [];
  List<_HourBucket> _hourBuckets = [];
  List<_MoodPoint> _moodPoints = [];
  List<Alter> _allAlters = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
    _subscription = (db.select(
      db.frontEntries,
    )..where((f) => f.systemId.equals(1))).watch().listen((_) => _load());
  }

  @override
  void dispose() {
    _subscription.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted || _loadPending) return;
    _loadPending = true;
    setState(() => _loading = true);

    final since = _range.since;

    final query = db.select(db.frontEntries)
      ..where((f) => f.endTime.isNotNull())
      ..where((f) => f.systemId.equals(1))
      ..orderBy([(f) => OrderingTerm.asc(f.startTime)]);
    var entries = await query.get();
    if (!mounted) {
      _loadPending = false;
      return;
    }

    if (since != null) {
      entries = entries.where((e) => e.startTime.isAfter(since)).toList();
    }

    final alters =
        await (db.select(db.alters)
              ..where((a) => a.isArchived.equals(false))
              ..where((a) => a.systemId.equals(1)))
            .get();
    if (!mounted) {
      _loadPending = false;
      return;
    }
    final alterMap = {for (final a in alters) a.alterId: a};

    // ── Fronting time — only alters who actually fronted ──────────────────────
    final Map<int, Duration> totalTime = {};
    final Map<int, int> sessionCount = {};
    for (final e in entries) {
      final dur = e.endTime!.difference(e.startTime);
      totalTime[e.alterId] = (totalTime[e.alterId] ?? Duration.zero) + dur;
      sessionCount[e.alterId] = (sessionCount[e.alterId] ?? 0) + 1;
    }

    // Only include alters with totalTime > zero (i.e. actually fronted)
    final newFrontStats =
        totalTime.entries
            .where((kv) => alterMap.containsKey(kv.key))
            .map(
              (kv) => _FrontStat(
                alter: alterMap[kv.key]!,
                totalTime: kv.value,
                sessionCount: sessionCount[kv.key] ?? 0,
              ),
            )
            .toList()
          ..sort((a, b) => b.totalTime.compareTo(a.totalTime));
    // ─────────────────────────────────────────────────────────────────────────

    final Map<String, int> pairCount = {};
    final Map<String, Duration> pairDuration = {};
    for (int i = 0; i < entries.length; i++) {
      for (int j = i + 1; j < entries.length; j++) {
        final a = entries[i];
        final b = entries[j];
        if (a.alterId == b.alterId) continue;
        final overlapStart = a.startTime.isAfter(b.startTime)
            ? a.startTime
            : b.startTime;
        final overlapEnd = a.endTime!.isBefore(b.endTime!)
            ? a.endTime!
            : b.endTime!;
        if (!overlapStart.isBefore(overlapEnd)) continue;
        final ids = [a.alterId, b.alterId]..sort();
        final key = '${ids[0]}_${ids[1]}';
        pairCount[key] = (pairCount[key] ?? 0) + 1;
        pairDuration[key] =
            (pairDuration[key] ?? Duration.zero) +
            overlapEnd.difference(overlapStart);
      }
    }
    final newCoFrontPairs =
        pairCount.entries
            .where((kv) {
              final parts = kv.key.split('_');
              return alterMap.containsKey(int.parse(parts[0])) &&
                  alterMap.containsKey(int.parse(parts[1]));
            })
            .map((kv) {
              final parts = kv.key.split('_');
              return _CoFrontPair(
                a: alterMap[int.parse(parts[0])]!,
                b: alterMap[int.parse(parts[1])]!,
                count: kv.value,
                totalDuration: pairDuration[kv.key] ?? Duration.zero,
              );
            })
            .toList()
          ..sort((a, b) => b.totalDuration.compareTo(a.totalDuration));

    final Map<int, int> hourMap = {};
    for (final e in entries) {
      final h = e.startTime.hour;
      hourMap[h] = (hourMap[h] ?? 0) + 1;
    }
    final newHourBuckets = List.generate(
      24,
      (h) => _HourBucket(h, hourMap[h] ?? 0),
    );

    final moodEntries = entries
        .where((e) => e.mood != null || e.energy != null)
        .toList();
    final Map<String, List<int>> dayMood = {};
    final Map<String, List<int>> dayEnergy = {};
    for (final e in moodEntries) {
      final key =
          '${e.startTime.year}-${e.startTime.month.toString().padLeft(2, '0')}-${e.startTime.day.toString().padLeft(2, '0')}';
      if (e.mood != null) dayMood[key] = [...(dayMood[key] ?? []), e.mood!];
      if (e.energy != null)
        dayEnergy[key] = [...(dayEnergy[key] ?? []), e.energy!];
    }
    final allDays = {...dayMood.keys, ...dayEnergy.keys}.toList()..sort();
    final newMoodPoints = allDays.map((day) {
      final parts = day.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      final moods = dayMood[day] ?? [];
      final energies = dayEnergy[day] ?? [];
      return _MoodPoint(
        date: date,
        mood: moods.isEmpty ? 0 : moods.reduce((a, b) => a + b) / moods.length,
        energy: energies.isEmpty
            ? 0
            : energies.reduce((a, b) => a + b) / energies.length,
      );
    }).toList();

    if (!mounted) return;
    setState(() {
      _frontStats = newFrontStats;
      _coFrontPairs = newCoFrontPairs;
      _hourBuckets = newHourBuckets;
      _moodPoints = newMoodPoints;
      _allAlters = alters;
      _loading = false;
      _loadPending = false;
    });
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  String _fmtDuration(Duration d) {
    if (d.inDays > 0) return '${d.inDays}d ${d.inHours % 24}h';
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes % 60}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m';
    return 'None';
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: StatsRange.values.map((r) {
              final isSelected = _range == r;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _range = r);
                    _load();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? a11y.primaryColor
                          : a11y.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        r.label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : a11y.secondaryText,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: a11y.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: a11y.primaryColor.withValues(alpha: 0.5),
                ),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: a11y.primaryColor,
              unselectedLabelColor: a11y.secondaryText,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              tabs: const [
                Tab(icon: Icon(Icons.history, size: 16), text: 'History'),
                Tab(
                  icon: Icon(Icons.people_outline, size: 16),
                  text: 'Co-fronting',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: _loading
              ? Center(
                  child: CircularProgressIndicator(color: a11y.primaryColor),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _HistoryTab(
                      frontStats: _frontStats,
                      hourBuckets: _hourBuckets,
                      moodPoints: _moodPoints,
                      parseColour: _parseColour,
                      fmtDuration: _fmtDuration,
                      a11y: a11y,
                    ),
                    _CoFrontingTab(
                      frontStats: _frontStats,
                      allAlters: _allAlters,
                      pairs: _coFrontPairs,
                      parseColour: _parseColour,
                      a11y: a11y,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final List<_FrontStat> frontStats;
  final List<_HourBucket> hourBuckets;
  final List<_MoodPoint> moodPoints;
  final Color Function(String?) parseColour;
  final String Function(Duration) fmtDuration;
  final AccessibilityService a11y;

  const _HistoryTab({
    required this.frontStats,
    required this.hourBuckets,
    required this.moodPoints,
    required this.parseColour,
    required this.fmtDuration,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    final hasAny =
        frontStats.isNotEmpty ||
        moodPoints.isNotEmpty ||
        hourBuckets.any((b) => b.count > 0);

    if (!hasAny) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 48,
              color: a11y.secondaryText.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 12),
            Text(
              'No fronting data yet\nfor this time range.',
              textAlign: TextAlign.center,
              style: TextStyle(color: a11y.secondaryText, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      children: [
        if (frontStats.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.bar_chart_outlined,
            title: 'Fronting Time',
            a11y: a11y,
          ),
          const SizedBox(height: 10),
          _FrontingTimeChart(
            stats: frontStats,
            parseColour: parseColour,
            fmtDuration: fmtDuration,
            a11y: a11y,
          ),
          const SizedBox(height: 24),
        ],
        if (hourBuckets.any((b) => b.count > 0)) ...[
          _SectionHeader(
            icon: Icons.access_time_outlined,
            title: 'Most Active Hours',
            a11y: a11y,
          ),
          const SizedBox(height: 10),
          _HourChart(buckets: hourBuckets, a11y: a11y),
          const SizedBox(height: 24),
        ],
        if (moodPoints.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.show_chart_outlined,
            title: 'Mood & Energy Trends',
            a11y: a11y,
          ),
          const SizedBox(height: 10),
          _MoodChart(points: moodPoints, a11y: a11y),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

class _CoFrontingTab extends StatefulWidget {
  final List<_FrontStat> frontStats;
  final List<Alter> allAlters;
  final List<_CoFrontPair> pairs;
  final Color Function(String?) parseColour;
  final AccessibilityService a11y;

  const _CoFrontingTab({
    required this.frontStats,
    required this.allAlters,
    required this.pairs,
    required this.parseColour,
    required this.a11y,
  });

  @override
  State<_CoFrontingTab> createState() => _CoFrontingTabState();
}

class _CoFrontingTabState extends State<_CoFrontingTab>
    with SingleTickerProviderStateMixin {
  late TabController _subTabController;

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = widget.a11y;
    final pairs = widget.pairs;
    final uniquePairs = pairs.length;
    final recentSessions = pairs.fold(0, (s, p) => s + p.count);
    final topPair = pairs.isNotEmpty ? pairs.first : null;

    return Column(
      children: [
        if (pairs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _SummaryChip(
                    label:
                        '$uniquePairs unique pair${uniquePairs == 1 ? '' : 's'}',
                    color: a11y.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label:
                        '$recentSessions recent session${recentSessions == 1 ? '' : 's'}',
                    color: const Color(0xFF27AE60),
                  ),
                  if (topPair != null) ...[
                    const SizedBox(width: 8),
                    _SummaryChip(
                      label:
                          'Top: ${topPair.a.displayName ?? topPair.a.name} & ${topPair.b.displayName ?? topPair.b.name}',
                      color: const Color(0xFF27AE60),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _subTabController,
              indicator: BoxDecoration(
                color: a11y.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: a11y.primaryColor.withValues(alpha: 0.5),
                ),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: a11y.primaryColor,
              unselectedLabelColor: a11y.secondaryText,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              tabs: const [
                Tab(icon: Icon(Icons.grid_view, size: 14), text: 'Frequency'),
                Tab(icon: Icon(Icons.hub_outlined, size: 14), text: 'Network'),
                Tab(
                  icon: Icon(Icons.view_timeline_outlined, size: 14),
                  text: 'Timeline',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        Expanded(
          child: pairs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 48,
                        color: a11y.secondaryText.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No co-fronting data yet.',
                        style: TextStyle(color: a11y.secondaryText),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _subTabController,
                  children: [
                    ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      children: pairs
                          .map(
                            (pair) => _CoFrontRow(
                              pair: pair,
                              parseColour: widget.parseColour,
                              a11y: a11y,
                            ),
                          )
                          .toList(),
                    ),
                    _NodesGraph(
                      stats: widget.frontStats,
                      allAlters: widget.allAlters,
                      pairs: pairs,
                      parseColour: widget.parseColour,
                      a11y: a11y,
                    ),
                    _CoFrontTimeline(
                      pairs: pairs,
                      parseColour: widget.parseColour,
                      a11y: a11y,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final Color color;
  const _SummaryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final AccessibilityService a11y;
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: a11y.primaryColor, size: 16),
        const SizedBox(width: 6),
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: a11y.primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 12,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _FrontingTimeChart extends StatelessWidget {
  final List<_FrontStat> stats;
  final Color Function(String?) parseColour;
  final String Function(Duration) fmtDuration;
  final AccessibilityService a11y;

  const _FrontingTimeChart({
    required this.stats,
    required this.parseColour,
    required this.fmtDuration,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox();
    final maxMs = stats.map((s) => s.totalTime.inMilliseconds).reduce(math.max);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: stats.map((stat) {
          final colour = parseColour(stat.alter.colour);
          final ratio = maxMs == 0
              ? 0.0
              : stat.totalTime.inMilliseconds / maxMs;
          ImageProvider? alterImg;
          if (stat.alter.avatarPath != null &&
              File(stat.alter.avatarPath!).existsSync()) {
            alterImg = FileImage(File(stat.alter.avatarPath!));
          } else if (stat.alter.avatarUrl != null &&
              stat.alter.avatarUrl!.isNotEmpty) {
            alterImg = NetworkImage(stat.alter.avatarUrl!);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: colour,
                  backgroundImage: alterImg is FileImage ? alterImg : null,
                  child: alterImg is NetworkImage
                      ? ClipOval(
                          child: Image(
                            image: alterImg,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Text(
                              stat.alter.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        )
                      : alterImg == null
                      ? Text(
                          stat.alter.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              stat.alter.displayName ?? stat.alter.name,
                              style: TextStyle(
                                color: a11y.primaryText,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            fmtDuration(stat.totalTime),
                            style: TextStyle(
                              color: colour,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              Container(
                                height: 6,
                                width: constraints.maxWidth,
                                decoration: BoxDecoration(
                                  color: colour.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOut,
                                height: 6,
                                width: constraints.maxWidth * ratio,
                                decoration: BoxDecoration(
                                  color: colour,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Text(
                        '${stat.sessionCount} session${stat.sessionCount == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NodesGraph extends StatefulWidget {
  final List<_FrontStat> stats;
  final List<Alter> allAlters;
  final List<_CoFrontPair> pairs;
  final Color Function(String?) parseColour;
  final AccessibilityService a11y;

  const _NodesGraph({
    required this.stats,
    required this.allAlters,
    required this.pairs,
    required this.parseColour,
    required this.a11y,
  });

  @override
  State<_NodesGraph> createState() => _NodesGraphState();
}

class _NodesGraphState extends State<_NodesGraph>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  Map<int, Offset> _positions = {};
  int? _selectedId;
  final Map<int, ui.Image> _avatarImages = {};

  static const double _minRadius = 20.0;
  static const double _maxRadius = 38.0;
  static const double _inactiveRadius = 13.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _layoutNodes();
    _loadAvatars();
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(_NodesGraph old) {
    super.didUpdateWidget(old);
    _layoutNodes();
    _loadAvatars();
    _ctrl
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadAvatars() async {
    for (final alter in widget.allAlters) {
      if (_avatarImages.containsKey(alter.alterId)) continue;
      try {
        if (alter.avatarPath != null && File(alter.avatarPath!).existsSync()) {
          final bytes = await File(alter.avatarPath!).readAsBytes();
          final codec = await ui.instantiateImageCodec(
            bytes,
            targetWidth: 80,
            targetHeight: 80,
          );
          final frame = await codec.getNextFrame();
          if (mounted)
            setState(() => _avatarImages[alter.alterId] = frame.image);
        } else if (alter.avatarUrl != null && alter.avatarUrl!.isNotEmpty) {
          final response = await http.get(Uri.parse(alter.avatarUrl!));
          if (response.statusCode == 200) {
            final codec = await ui.instantiateImageCodec(
              response.bodyBytes,
              targetWidth: 80,
              targetHeight: 80,
            );
            final frame = await codec.getNextFrame();
            if (mounted)
              setState(() => _avatarImages[alter.alterId] = frame.image);
          }
        }
      } catch (_) {}
    }
  }

  void _layoutNodes() {
    final activeStats = widget.stats
        .where((s) => s.totalTime > Duration.zero)
        .take(12)
        .toList();
    final activeIds = activeStats.map((s) => s.alter.alterId).toSet();
    final pairedIds = <int>{};
    for (final pair in widget.pairs) {
      pairedIds.add(pair.a.alterId);
      pairedIds.add(pair.b.alterId);
    }
    final inactiveAlters = widget.allAlters
        .where(
          (a) =>
              !activeIds.contains(a.alterId) && pairedIds.contains(a.alterId),
        )
        .toList();

    final Map<int, Offset> pos = {};
    const cx = 0.5;
    const cy = 0.5;

    if (activeStats.length == 1) {
      pos[activeStats[0].alter.alterId] = const Offset(cx, cy);
    } else if (activeStats.isNotEmpty) {
      pos[activeStats[0].alter.alterId] = const Offset(cx, cy);
      final count = activeStats.length - 1;
      for (int i = 0; i < count; i++) {
        final angle = (2 * math.pi * i / count) - math.pi / 2;
        const r = 0.28;
        pos[activeStats[i + 1].alter.alterId] = Offset(
          cx + r * math.cos(angle),
          cy + r * math.sin(angle),
        );
      }
    }

    if (inactiveAlters.isNotEmpty) {
      final count = inactiveAlters.length;
      for (int i = 0; i < count; i++) {
        final angle = (2 * math.pi * i / count) - math.pi / 2;
        const r = 0.43;
        pos[inactiveAlters[i].alterId] = Offset(
          cx + r * math.cos(angle),
          cy + r * math.sin(angle),
        );
      }
    }

    _positions = pos;
  }

  double _nodeRadius(int alterId) {
    final stat = widget.stats
        .where((s) => s.alter.alterId == alterId)
        .firstOrNull;
    if (stat == null || stat.totalTime == Duration.zero) return _inactiveRadius;
    final activeStats = widget.stats
        .where((s) => s.totalTime > Duration.zero)
        .toList();
    final maxMs = activeStats.isEmpty
        ? 1
        : activeStats.map((s) => s.totalTime.inMilliseconds).reduce(math.max);
    final ratio = maxMs == 0 ? 0.5 : stat.totalTime.inMilliseconds / maxMs;
    return _minRadius + (_maxRadius - _minRadius) * ratio;
  }

  Set<int> _connectedIds(int alterId) {
    final ids = <int>{};
    for (final pair in widget.pairs) {
      if (pair.a.alterId == alterId) ids.add(pair.b.alterId);
      if (pair.b.alterId == alterId) ids.add(pair.a.alterId);
    }
    return ids;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: AnimatedBuilder(
            animation: _anim,
            builder: (context, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : 340.0;

                  return GestureDetector(
                    onTapDown: (d) {
                      bool hit = false;
                      for (final entry in _positions.entries) {
                        final pos = Offset(
                          entry.value.dx * w,
                          entry.value.dy * h,
                        );
                        if ((d.localPosition - pos).distance <
                            _nodeRadius(entry.key) + 10) {
                          setState(() {
                            _selectedId = _selectedId == entry.key
                                ? null
                                : entry.key;
                          });
                          hit = true;
                          break;
                        }
                      }
                      if (!hit) setState(() => _selectedId = null);
                    },
                    onDoubleTapDown: (d) {
                      for (final entry in _positions.entries) {
                        final pos = Offset(
                          entry.value.dx * w,
                          entry.value.dy * h,
                        );
                        if ((d.localPosition - pos).distance <
                            _nodeRadius(entry.key) + 10) {
                          final alter =
                              widget.stats
                                  .where((s) => s.alter.alterId == entry.key)
                                  .firstOrNull
                                  ?.alter ??
                              widget.allAlters
                                  .where((a) => a.alterId == entry.key)
                                  .firstOrNull;
                          if (alter != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlterProfilePage(alter: alter),
                              ),
                            );
                          }
                          break;
                        }
                      }
                    },
                    child: CustomPaint(
                      size: Size(w, h),
                      painter: _AvatarNodesPainter(
                        stats: widget.stats,
                        allAlters: widget.allAlters,
                        pairs: widget.pairs,
                        positions: _positions,
                        parseColour: widget.parseColour,
                        progress: _anim.value,
                        nodeRadius: _nodeRadius,
                        selectedId: _selectedId,
                        connectedIds: _selectedId != null
                            ? _connectedIds(_selectedId!)
                            : null,
                        avatarImages: _avatarImages,
                        canvasW: w,
                        canvasH: h,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            _selectedId != null
                ? 'Double-tap to open profile · Tap elsewhere to deselect'
                : 'Tap a node to highlight connections',
            style: TextStyle(color: widget.a11y.secondaryText, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _AvatarNodesPainter extends CustomPainter {
  final List<_FrontStat> stats;
  final List<Alter> allAlters;
  final List<_CoFrontPair> pairs;
  final Map<int, Offset> positions;
  final Color Function(String?) parseColour;
  final double progress;
  final double Function(int) nodeRadius;
  final int? selectedId;
  final Set<int>? connectedIds;
  final Map<int, ui.Image> avatarImages;
  final double canvasW;
  final double canvasH;

  _AvatarNodesPainter({
    required this.stats,
    required this.allAlters,
    required this.pairs,
    required this.positions,
    required this.parseColour,
    required this.progress,
    required this.nodeRadius,
    required this.selectedId,
    required this.connectedIds,
    required this.avatarImages,
    required this.canvasW,
    required this.canvasH,
  });

  bool _isHighlighted(int alterId) {
    if (selectedId == null) return true;
    return alterId == selectedId || (connectedIds?.contains(alterId) ?? false);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (positions.isEmpty) return;

    final maxPairs = pairs.isEmpty
        ? 1
        : pairs.map((p) => p.count).reduce(math.max);

    for (final pair in pairs) {
      final posA = positions[pair.a.alterId];
      final posB = positions[pair.b.alterId];
      if (posA == null || posB == null) continue;

      final a = Offset(posA.dx * canvasW, posA.dy * canvasH);
      final b = Offset(posB.dx * canvasW, posB.dy * canvasH);
      final colA = parseColour(pair.a.colour);
      final colB = parseColour(pair.b.colour);
      final weight = pair.count / maxPairs;
      final edgeHighlighted =
          selectedId == null ||
          pair.a.alterId == selectedId ||
          pair.b.alterId == selectedId;
      final alpha = edgeHighlighted
          ? (0.4 + 0.5 * weight) * progress
          : 0.07 * progress;

      canvas.drawLine(
        a,
        b,
        Paint()
          ..shader = LinearGradient(
            colors: [
              colA.withValues(alpha: alpha),
              colB.withValues(alpha: alpha),
            ],
          ).createShader(Rect.fromPoints(a, b))
          ..strokeWidth = edgeHighlighted ? (1.5 + 3.0 * weight) : 1.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );

      if (edgeHighlighted && pair.count > 1) {
        final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
        final tp = TextPainter(
          text: TextSpan(
            text: '×${pair.count}',
            style: TextStyle(
              color: colA.withValues(alpha: 0.9 * progress),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, mid - Offset(tp.width / 2, tp.height / 2));
      }
    }

    final activeIds = stats
        .where((s) => s.totalTime > Duration.zero)
        .map((s) => s.alter.alterId)
        .toSet();

    for (final alter in allAlters) {
      if (activeIds.contains(alter.alterId)) continue;
      _drawNode(
        canvas,
        alter.alterId,
        alter.displayName ?? alter.name,
        parseColour(alter.colour),
        false,
      );
    }
    for (final stat in stats) {
      if (stat.totalTime == Duration.zero) continue;
      _drawNode(
        canvas,
        stat.alter.alterId,
        stat.alter.displayName ?? stat.alter.name,
        parseColour(stat.alter.colour),
        true,
      );
    }
  }

  void _drawNode(
    Canvas canvas,
    int alterId,
    String name,
    Color colour,
    bool isActive,
  ) {
    final pos = positions[alterId];
    if (pos == null) return;

    final centre = Offset(pos.dx * canvasW, pos.dy * canvasH);
    final r = nodeRadius(alterId) * progress;
    final highlighted = _isHighlighted(alterId);
    final dimAlpha = highlighted ? 1.0 : 0.18;
    final avatar = avatarImages[alterId];

    if (isActive && highlighted) {
      canvas.drawCircle(
        centre,
        r + 6,
        Paint()
          ..color = colour.withValues(alpha: 0.2 * progress)
          ..style = PaintingStyle.fill,
      );
    }

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centre, radius: r)),
    );

    if (avatar != null) {
      final src = Rect.fromLTWH(
        0,
        0,
        avatar.width.toDouble(),
        avatar.height.toDouble(),
      );
      final dst = Rect.fromCircle(center: centre, radius: r);
      canvas.drawImageRect(
        avatar,
        src,
        dst,
        Paint()
          ..colorFilter = highlighted
              ? null
              : ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.65),
                  BlendMode.darken,
                ),
      );
    } else {
      canvas.drawCircle(
        centre,
        r,
        Paint()
          ..color = colour.withValues(
            alpha: (isActive ? 0.85 : 0.25) * progress * dimAlpha,
          ),
      );
      final letter = name[0].toUpperCase();
      final tp = TextPainter(
        text: TextSpan(
          text: letter,
          style: TextStyle(
            color: Colors.white.withValues(alpha: progress * dimAlpha),
            fontSize: r * 0.7,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));
    }

    canvas.restore();

    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..color = colour.withValues(
          alpha: (highlighted ? (isActive ? 1.0 : 0.5) : 0.15) * progress,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive && highlighted ? 2.5 : 1.0,
    );

    if (alterId == selectedId) {
      canvas.drawCircle(
        centre,
        r + 5,
        Paint()
          ..color = colour.withValues(alpha: 0.55 * progress)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    final shortened = name.length > 10 ? '${name.substring(0, 9)}…' : name;
    final nameTp = TextPainter(
      text: TextSpan(
        text: shortened,
        style: TextStyle(
          color: Colors.white.withValues(
            alpha: (isActive ? 0.85 : 0.35) * progress * dimAlpha,
          ),
          fontSize: isActive ? 10 : 9,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          shadows: isActive
              ? const [Shadow(color: Colors.black54, blurRadius: 3)]
              : null,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    nameTp.paint(
      canvas,
      Offset(centre.dx - nameTp.width / 2, centre.dy + r + 4),
    );
  }

  @override
  bool shouldRepaint(_AvatarNodesPainter old) =>
      old.progress != progress ||
      old.stats != stats ||
      old.allAlters != allAlters ||
      old.selectedId != selectedId ||
      old.avatarImages.length != avatarImages.length;
}

class _CoFrontRow extends StatelessWidget {
  final _CoFrontPair pair;
  final Color Function(String?) parseColour;
  final AccessibilityService a11y;

  const _CoFrontRow({
    required this.pair,
    required this.parseColour,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    final colA = parseColour(pair.a.colour);
    final colB = parseColour(pair.b.colour);
    ImageProvider? imgA;
    if (pair.a.avatarPath != null && File(pair.a.avatarPath!).existsSync()) {
      imgA = FileImage(File(pair.a.avatarPath!));
    } else if (pair.a.avatarUrl != null && pair.a.avatarUrl!.isNotEmpty) {
      imgA = NetworkImage(pair.a.avatarUrl!);
    }
    ImageProvider? imgB;
    if (pair.b.avatarPath != null && File(pair.b.avatarPath!).existsSync()) {
      imgB = FileImage(File(pair.b.avatarPath!));
    } else if (pair.b.avatarUrl != null && pair.b.avatarUrl!.isNotEmpty) {
      imgB = NetworkImage(pair.b.avatarUrl!);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 32,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: colA,
                    backgroundImage: imgA is FileImage ? imgA : null,
                    child: imgA is NetworkImage
                        ? ClipOval(
                            child: Image(
                              image: imgA,
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Text(
                                pair.a.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                        : imgA == null
                        ? Text(
                            pair.a.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          )
                        : null,
                  ),
                ),
                Positioned(
                  left: 20,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: colB,
                    backgroundImage: imgB is FileImage ? imgB : null,
                    child: imgB is NetworkImage
                        ? ClipOval(
                            child: Image(
                              image: imgB,
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Text(
                                pair.b.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                        : imgB == null
                        ? Text(
                            pair.b.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${pair.a.displayName ?? pair.a.name} & ${pair.b.displayName ?? pair.b.name}',
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colA.withValues(alpha: 0.3),
                  colB.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '×${pair.count}',
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoFrontTimeline extends StatelessWidget {
  final List<_CoFrontPair> pairs;
  final Color Function(String?) parseColour;
  final AccessibilityService a11y;

  const _CoFrontTimeline({
    required this.pairs,
    required this.parseColour,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: pairs.length,
      itemBuilder: (context, index) {
        final pair = pairs[index];
        final colA = parseColour(pair.a.colour);
        final colB = parseColour(pair.b.colour);
        ImageProvider? imgA;
        if (pair.a.avatarPath != null &&
            File(pair.a.avatarPath!).existsSync()) {
          imgA = FileImage(File(pair.a.avatarPath!));
        } else if (pair.a.avatarUrl != null && pair.a.avatarUrl!.isNotEmpty) {
          imgA = NetworkImage(pair.a.avatarUrl!);
        }
        ImageProvider? imgB;
        if (pair.b.avatarPath != null &&
            File(pair.b.avatarPath!).existsSync()) {
          imgB = FileImage(File(pair.b.avatarPath!));
        } else if (pair.b.avatarUrl != null && pair.b.avatarUrl!.isNotEmpty) {
          imgB = NetworkImage(pair.b.avatarUrl!);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colA, colB],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (index < pairs.length - 1)
                  Container(
                    width: 2,
                    height: 36,
                    color: a11y.secondaryText.withValues(alpha: 0.2),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: a11y.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 44,
                        height: 28,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: colA,
                                backgroundImage: imgA is FileImage
                                    ? imgA
                                    : null,
                                child: imgA is NetworkImage
                                    ? ClipOval(
                                        child: Image(
                                          image: imgA,
                                          width: 28,
                                          height: 28,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Text(
                                            pair.a.name[0].toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      )
                                    : imgA == null
                                    ? Text(
                                        pair.a.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                            Positioned(
                              left: 16,
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: colB,
                                backgroundImage: imgB is FileImage
                                    ? imgB
                                    : null,
                                child: imgB is NetworkImage
                                    ? ClipOval(
                                        child: Image(
                                          image: imgB,
                                          width: 28,
                                          height: 28,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Text(
                                            pair.b.name[0].toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      )
                                    : imgB == null
                                    ? Text(
                                        pair.b.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${pair.a.displayName ?? pair.a.name} & ${pair.b.displayName ?? pair.b.name}',
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        '×${pair.count}',
                        style: TextStyle(
                          color: a11y.primaryColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HourChart extends StatelessWidget {
  final List<_HourBucket> buckets;
  final AccessibilityService a11y;
  const _HourChart({required this.buckets, required this.a11y});

  @override
  Widget build(BuildContext context) {
    final maxCount = buckets.map((b) => b.count).reduce(math.max);
    if (maxCount == 0) return const SizedBox();

    final blocks = <_HourBucket>[];
    for (int i = 0; i < 24; i += 4) {
      final total = buckets.skip(i).take(4).fold(0, (s, b) => s + b.count);
      blocks.add(_HourBucket(i, total));
    }
    final maxBlock = blocks.map((b) => b.count).reduce(math.max);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: blocks.map((block) {
                final ratio = maxBlock == 0 ? 0.0 : block.count / maxBlock;
                final isActive = ratio > 0.6;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          height: 60 * ratio,
                          decoration: BoxDecoration(
                            color: isActive
                                ? a11y.primaryColor
                                : a11y.primaryColor.withValues(
                                    alpha: 0.3 + 0.4 * ratio,
                                  ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: blocks.map((b) {
              String label;
              if (b.hour == 0) {
                label = '12a';
              } else if (b.hour < 12) {
                label = '${b.hour}a';
              } else if (b.hour == 12) {
                label = '12p';
              } else {
                label = '${b.hour - 12}p';
              }
              return Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: a11y.secondaryText, fontSize: 10),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MoodChart extends StatelessWidget {
  final List<_MoodPoint> points;
  final AccessibilityService a11y;
  const _MoodChart({required this.points, required this.a11y});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _legendDot(a11y.primaryColor, 'Mood'),
              const SizedBox(width: 16),
              _legendDot(const Color(0xFF3498DB), 'Energy'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: CustomPaint(
              size: const Size(double.infinity, 100),
              painter: _LinePainter(
                points: points,
                moodColour: a11y.primaryColor,
                energyColour: const Color(0xFF3498DB),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (points.length >= 2)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _fmtDate(points.first.date),
                  style: TextStyle(color: a11y.secondaryText, fontSize: 10),
                ),
                if (points.length > 2)
                  Text(
                    _fmtDate(points[points.length ~/ 2].date),
                    style: TextStyle(color: a11y.secondaryText, fontSize: 10),
                  ),
                Text(
                  _fmtDate(points.last.date),
                  style: TextStyle(color: a11y.secondaryText, fontSize: 10),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _legendDot(Color colour, String label) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: a11y.secondaryText, fontSize: 11)),
    ],
  );

  String _fmtDate(DateTime d) => '${d.day}/${d.month}';
}

class _LinePainter extends CustomPainter {
  final List<_MoodPoint> points;
  final Color moodColour;
  final Color energyColour;

  _LinePainter({
    required this.points,
    required this.moodColour,
    required this.energyColour,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    void drawLine(List<double> values, Color colour) {
      final path = Path();
      final fillPath = Path();
      for (int i = 0; i < values.length; i++) {
        final x = i / (values.length - 1) * size.width;
        final y = size.height - (values[i] / 5) * size.height;
        if (i == 0) {
          path.moveTo(x, y);
          fillPath.moveTo(x, size.height);
          fillPath.lineTo(x, y);
        } else {
          final prevX = (i - 1) / (values.length - 1) * size.width;
          final prevY = size.height - (values[i - 1] / 5) * size.height;
          final cpX = (prevX + x) / 2;
          path.cubicTo(cpX, prevY, cpX, y, x, y);
          fillPath.cubicTo(cpX, prevY, cpX, y, x, y);
        }
      }
      fillPath.lineTo(size.width, size.height);
      fillPath.close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colour.withValues(alpha: 0.2),
              colour.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..style = PaintingStyle.fill,
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = colour
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      for (int i = 0; i < values.length; i++) {
        final x = i / (values.length - 1) * size.width;
        final y = size.height - (values[i] / 5) * size.height;
        canvas.drawCircle(
          Offset(x, y),
          3,
          Paint()
            ..color = colour
            ..style = PaintingStyle.fill,
        );
      }
    }

    drawLine(points.map((p) => p.mood).toList(), moodColour);
    drawLine(points.map((p) => p.energy).toList(), energyColour);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.points != points;
}
