import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      body: Column(
        children: [
          Container(
            color: a11y.cardBackground,
            child: TabBar(
              controller: _tabController,
              indicatorColor: a11y.primaryColor,
              indicatorWeight: 3,
              labelColor: a11y.primaryColor,
              unselectedLabelColor: a11y.secondaryText,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              tabs: const [
                Tab(text: 'FRONTING'),
                Tab(text: 'MOOD & ENERGY'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [_FrontingTab(), _MoodEnergyTab()],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Fronting Tab ───────────────────────────────────────────────────────────

class _FrontingTab extends StatefulWidget {
  const _FrontingTab();

  @override
  State<_FrontingTab> createState() => _FrontingTabState();
}

class _FrontingTabState extends State<_FrontingTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Future<List<_AlterStat>> _getFrontingStats() async {
    final entries =
        await (db.select(db.frontEntries)
              ..where((f) => f.systemId.equals(1))
              ..where((f) => f.endTime.isNotNull()))
            .get();

    final Map<int, Duration> totals = {};
    final Map<int, int> counts = {};
    for (final entry in entries) {
      if (entry.endTime == null) continue;
      final duration = entry.endTime!.difference(entry.startTime);
      totals[entry.alterId] =
          (totals[entry.alterId] ?? Duration.zero) + duration;
      counts[entry.alterId] = (counts[entry.alterId] ?? 0) + 1;
    }

    final stats = <_AlterStat>[];
    for (final alterId in totals.keys) {
      final alter = await (db.select(
        db.alters,
      )..where((a) => a.alterId.equals(alterId))).getSingleOrNull();
      if (alter != null) {
        stats.add(
          _AlterStat(
            alter: alter,
            totalDuration: totals[alterId]!,
            frontCount: counts[alterId]!,
          ),
        );
      }
    }
    stats.sort((a, b) => b.totalDuration.compareTo(a.totalDuration));
    return stats;
  }

  Future<Map<String, int>> _getDailyFronting() async {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final entries = await (db.select(
      db.frontEntries,
    )..where((f) => f.systemId.equals(1))).get();

    final Map<String, int> daily = {};
    for (int i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: i));
      daily['${day.month}/${day.day}'] = 0;
    }
    for (final entry in entries) {
      if (entry.startTime.isAfter(weekAgo)) {
        final key = '${entry.startTime.month}/${entry.startTime.day}';
        daily[key] = (daily[key] ?? 0) + 1;
      }
    }
    return daily;
  }

  Future<List<int>> _getPeakHours() async {
    final entries = await (db.select(
      db.frontEntries,
    )..where((f) => f.systemId.equals(1))).get();
    final counts = List<int>.filled(24, 0);
    for (final entry in entries) {
      counts[entry.startTime.hour]++;
    }
    return counts;
  }

  Future<List<int>> _getDayOfWeek() async {
    final entries = await (db.select(
      db.frontEntries,
    )..where((f) => f.systemId.equals(1))).get();
    final counts = List<int>.filled(7, 0);
    for (final entry in entries) {
      counts[entry.startTime.weekday - 1]++;
    }
    return counts;
  }

  String _formatDuration(Duration d) {
    if (d.inDays > 0) return '${d.inDays}d ${d.inHours % 24}h';
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes % 60}m';
    return '${d.inMinutes}m';
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final a11y = context.watch<AccessibilityService>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Fronting Time', a11y),
        const SizedBox(height: 8),
        FutureBuilder<List<_AlterStat>>(
          future: _getFrontingStats(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(color: a11y.primaryColor),
              );
            }
            final stats = snapshot.data!;
            if (stats.isEmpty) return _emptyCard('No fronting data yet.', a11y);
            final maxDuration = stats.first.totalDuration;
            return Column(
              children: stats.take(10).map((stat) {
                final colour = _parseColour(stat.alter.colour);
                final ratio = maxDuration.inMinutes > 0
                    ? stat.totalDuration.inMinutes / maxDuration.inMinutes
                    : 0.0;
                ImageProvider? avatarImg;
                if (stat.alter.avatarPath != null &&
                    File(stat.alter.avatarPath!).existsSync()) {
                  avatarImg = FileImage(File(stat.alter.avatarPath!));
                } else if (stat.alter.avatarUrl != null &&
                    stat.alter.avatarUrl!.isNotEmpty) {
                  avatarImg = NetworkImage(stat.alter.avatarUrl!);
                }
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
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
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: colour,
                            backgroundImage: avatarImg is FileImage
                                ? avatarImg
                                : null,
                            child: avatarImg is NetworkImage
                                ? ClipOval(
                                    child: Image(
                                      image: avatarImg,
                                      width: 28,
                                      height: 28,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const SizedBox(),
                                    ),
                                  )
                                : avatarImg == null
                                ? Text(
                                    stat.alter.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              stat.alter.displayName ?? stat.alter.name,
                              style: TextStyle(
                                color: a11y.primaryText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            _formatDuration(stat.totalDuration),
                            style: TextStyle(
                              color: a11y.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${stat.frontCount}x',
                            style: TextStyle(color: colour, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          backgroundColor: a11y.cardBackground2,
                          valueColor: AlwaysStoppedAnimation<Color>(colour),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),

        const SizedBox(height: 24),

        _sectionTitle('Last 7 Days', a11y),
        const SizedBox(height: 8),
        FutureBuilder<Map<String, int>>(
          future: _getDailyFronting(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            final daily = snapshot.data!;
            final maxCount = daily.values.isEmpty
                ? 1
                : daily.values.reduce((a, b) => a > b ? a : b);
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: a11y.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: daily.entries.toList().reversed.map((e) {
                  final ratio = maxCount > 0 ? e.value / maxCount : 0.0;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${e.value}',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 28,
                        height: 60 * ratio + 4,
                        decoration: BoxDecoration(
                          color: ratio > 0
                              ? a11y.primaryColor
                              : a11y.cardBackground2,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        e.key,
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        _sectionTitle('Peak Hours', a11y),
        const SizedBox(height: 8),
        FutureBuilder<List<int>>(
          future: _getPeakHours(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            final counts = snapshot.data!;
            final maxCount = counts.reduce((a, b) => a > b ? a : b);
            if (maxCount == 0) return _emptyCard('No data yet.', a11y);
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              decoration: BoxDecoration(
                color: a11y.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(24, (h) {
                      final ratio = maxCount > 0 ? counts[h] / maxCount : 0.0;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Container(
                            height: 48 * ratio + 2,
                            decoration: BoxDecoration(
                              color: counts[h] > 0
                                  ? Color.lerp(
                                      a11y.primaryColor.withValues(alpha: 0.3),
                                      a11y.primaryColor,
                                      ratio,
                                    )
                                  : a11y.cardBackground2,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '12am',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        '6am',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        '12pm',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        '6pm',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        '11pm',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        _sectionTitle('Day of Week', a11y),
        const SizedBox(height: 8),
        FutureBuilder<List<int>>(
          future: _getDayOfWeek(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            final counts = snapshot.data!;
            final maxCount = counts.reduce((a, b) => a > b ? a : b);
            const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: a11y.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(7, (i) {
                  final ratio = maxCount > 0 ? counts[i] / maxCount : 0.0;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${counts[i]}',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 32,
                        height: 60 * ratio + 4,
                        decoration: BoxDecoration(
                          color: ratio > 0
                              ? const Color(0xFF3498DB)
                              : a11y.cardBackground2,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        days[i],
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        _sectionTitle('System Overview', a11y),
        const SizedBox(height: 8),
        FutureBuilder<List<dynamic>>(
          future: Future.wait([
            db.select(db.alters).get(),
            db.select(db.frontEntries).get(),
            db.select(db.journalEntries).get(),
          ]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            final alters = snapshot.data![0] as List<Alter>;
            final fronts = snapshot.data![1] as List<FrontEntry>;
            final journals = snapshot.data![2] as List<JournalEntry>;
            return Row(
              children: [
                _statCard(
                  'Members',
                  '${alters.where((a) => !a.isArchived).length}',
                  Icons.people_outlined,
                  a11y,
                ),
                const SizedBox(width: 8),
                _statCard(
                  'Front Logs',
                  '${fronts.length}',
                  Icons.swap_horiz_outlined,
                  a11y,
                ),
                const SizedBox(width: 8),
                _statCard(
                  'Journal Entries',
                  '${journals.length}',
                  Icons.book_outlined,
                  a11y,
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _sectionTitle(String title, AccessibilityService a11y) => Text(
    title,
    style: TextStyle(
      color: a11y.primaryColor,
      fontWeight: FontWeight.w800,
      fontSize: 13,
      letterSpacing: 1.2,
    ),
  );

  Widget _emptyCard(String message, AccessibilityService a11y) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: a11y.cardBackground,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Center(
      child: Text(message, style: TextStyle(color: a11y.secondaryText)),
    ),
  );

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    AccessibilityService a11y,
  ) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: a11y.primaryColor, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: a11y.primaryText,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: a11y.secondaryText, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

// ── Mood & Energy Tab ──────────────────────────────────────────────────────

class _MoodEnergyTab extends StatefulWidget {
  const _MoodEnergyTab();

  @override
  State<_MoodEnergyTab> createState() => _MoodEnergyTabState();
}

class _MoodEnergyTabState extends State<_MoodEnergyTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _show30Days = false;

  Future<List<_AlterMoodStat>> _getAlterAverages() async {
    final entries = await (db.select(
      db.frontEntries,
    )..where((f) => f.systemId.equals(1))).get();

    final Map<int, List<int>> moods = {};
    final Map<int, List<int>> energies = {};

    for (final e in entries) {
      if (e.mood != null) {
        moods.putIfAbsent(e.alterId, () => []).add(e.mood!);
      }
      if (e.energy != null) {
        energies.putIfAbsent(e.alterId, () => []).add(e.energy!);
      }
    }

    final result = <_AlterMoodStat>[];
    final allIds = {...moods.keys, ...energies.keys};

    for (final alterId in allIds) {
      final alter = await (db.select(
        db.alters,
      )..where((a) => a.alterId.equals(alterId))).getSingleOrNull();
      if (alter == null) continue;

      final mList = moods[alterId] ?? [];
      final eList = energies[alterId] ?? [];
      final avgMood = mList.isEmpty
          ? null
          : mList.reduce((a, b) => a + b) / mList.length;
      final avgEnergy = eList.isEmpty
          ? null
          : eList.reduce((a, b) => a + b) / eList.length;

      result.add(
        _AlterMoodStat(
          alter: alter,
          avgMood: avgMood,
          avgEnergy: avgEnergy,
          sampleCount: (mList.length + eList.length) ~/ 2,
        ),
      );
    }

    result.sort((a, b) {
      final am = a.avgMood ?? 0;
      final bm = b.avgMood ?? 0;
      return bm.compareTo(am);
    });
    return result;
  }

  Future<List<_DayTrend>> _getTrend() async {
    final days = _show30Days ? 30 : 7;
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));

    final entries = await (db.select(
      db.frontEntries,
    )..where((f) => f.systemId.equals(1))).get();

    final Map<String, List<int>> moodsByDay = {};
    final Map<String, List<int>> energiesByDay = {};

    for (final e in entries) {
      if (e.startTime.isBefore(cutoff)) continue;
      final key = '${e.startTime.month}/${e.startTime.day}';
      if (e.mood != null) {
        moodsByDay.putIfAbsent(key, () => []).add(e.mood!);
      }
      if (e.energy != null) {
        energiesByDay.putIfAbsent(key, () => []).add(e.energy!);
      }
    }

    final result = <_DayTrend>[];
    for (int i = days - 1; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final key = '${day.month}/${day.day}';
      final mList = moodsByDay[key] ?? [];
      final eList = energiesByDay[key] ?? [];
      result.add(
        _DayTrend(
          label: key,
          avgMood: mList.isEmpty
              ? null
              : mList.reduce((a, b) => a + b) / mList.length,
          avgEnergy: eList.isEmpty
              ? null
              : eList.reduce((a, b) => a + b) / eList.length,
        ),
      );
    }
    return result;
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final a11y = context.watch<AccessibilityService>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text(
              'TREND',
              style: TextStyle(
                color: a11y.primaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            _ToggleChip(
              label: '7 days',
              selected: !_show30Days,
              onTap: () => setState(() => _show30Days = false),
              a11y: a11y,
            ),
            const SizedBox(width: 8),
            _ToggleChip(
              label: '30 days',
              selected: _show30Days,
              onTap: () => setState(() => _show30Days = true),
              a11y: a11y,
            ),
          ],
        ),
        const SizedBox(height: 8),

        FutureBuilder<List<_DayTrend>>(
          key: ValueKey(_show30Days),
          future: _getTrend(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(color: a11y.primaryColor),
              );
            }
            final trends = snapshot.data!;
            final hasAnyData = trends.any(
              (t) => t.avgMood != null || t.avgEnergy != null,
            );

            if (!hasAnyData) {
              return _emptyCard(
                'No mood/energy data yet.\nLog some fronts with mood & energy first!',
                a11y,
              );
            }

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
                      _LegendDot(color: a11y.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        'Mood',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const _LegendDot(color: Color(0xFF3498DB)),
                      const SizedBox(width: 4),
                      Text(
                        'Energy',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: trends.map((t) {
                        final mRatio = t.avgMood != null
                            ? (t.avgMood! - 1) / 4
                            : null;
                        final eRatio = t.avgEnergy != null
                            ? (t.avgEnergy! - 1) / 4
                            : null;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (mRatio != null)
                                      Container(
                                        width: 5,
                                        height: 60 * mRatio + 4,
                                        decoration: BoxDecoration(
                                          color: a11y.primaryColor,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    if (mRatio != null && eRatio != null)
                                      const SizedBox(width: 2),
                                    if (eRatio != null)
                                      Container(
                                        width: 5,
                                        height: 60 * eRatio + 4,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF3498DB),
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    if (mRatio == null && eRatio == null)
                                      Container(
                                        width: 10,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: a11y.cardBackground2,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                  ],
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        trends.first.label,
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        trends.last.label,
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        Text(
          'PER ALTER',
          style: TextStyle(
            color: a11y.primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),

        FutureBuilder<List<_AlterMoodStat>>(
          future: _getAlterAverages(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(color: a11y.primaryColor),
              );
            }
            final stats = snapshot.data!;
            if (stats.isEmpty) {
              return _emptyCard(
                'No mood/energy data yet.\nLog some fronts with mood & energy first!',
                a11y,
              );
            }

            return Column(
              children: stats.map((stat) {
                final colour = _parseColour(stat.alter.colour);
                ImageProvider? avatarImg;
                if (stat.alter.avatarPath != null &&
                    File(stat.alter.avatarPath!).existsSync()) {
                  avatarImg = FileImage(File(stat.alter.avatarPath!));
                } else if (stat.alter.avatarUrl != null &&
                    stat.alter.avatarUrl!.isNotEmpty) {
                  avatarImg = NetworkImage(stat.alter.avatarUrl!);
                }
                final moodRatio = stat.avgMood != null
                    ? (stat.avgMood! - 1) / 4
                    : 0.0;
                final energyRatio = stat.avgEnergy != null
                    ? (stat.avgEnergy! - 1) / 4
                    : 0.0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: a11y.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: colour,
                        backgroundImage: avatarImg is FileImage
                            ? avatarImg
                            : null,
                        child: avatarImg is NetworkImage
                            ? ClipOval(
                                child: Image(
                                  image: avatarImg,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox(),
                                ),
                              )
                            : avatarImg == null
                            ? Text(
                                stat.alter.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stat.alter.displayName ?? stat.alter.name,
                              style: TextStyle(
                                color: a11y.primaryText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (stat.avgMood != null) ...[
                              Row(
                                children: [
                                  const Text(
                                    '😊',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: moodRatio,
                                        backgroundColor: a11y.cardBackground2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              a11y.primaryColor,
                                            ),
                                        minHeight: 5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    stat.avgMood!.toStringAsFixed(1),
                                    style: TextStyle(
                                      color: a11y.primaryColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                            ],
                            if (stat.avgEnergy != null) ...[
                              Row(
                                children: [
                                  const Text(
                                    '⚡',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: energyRatio,
                                        backgroundColor: a11y.cardBackground2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              const Color(0xFF3498DB),
                                            ),
                                        minHeight: 5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    stat.avgEnergy!.toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Color(0xFF3498DB),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          '${stat.sampleCount}x',
                          style: TextStyle(
                            color: a11y.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _emptyCard(String message, AccessibilityService a11y) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: a11y.cardBackground,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: a11y.secondaryText),
      ),
    ),
  );
}

// ── Helpers ────────────────────────────────────────────────────────────────

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AccessibilityService a11y;
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? a11y.primaryColor : a11y.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : a11y.secondaryText,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

// ── Data classes ───────────────────────────────────────────────────────────

class _AlterStat {
  final Alter alter;
  final Duration totalDuration;
  final int frontCount;
  _AlterStat({
    required this.alter,
    required this.totalDuration,
    required this.frontCount,
  });
}

class _AlterMoodStat {
  final Alter alter;
  final double? avgMood;
  final double? avgEnergy;
  final int sampleCount;
  _AlterMoodStat({
    required this.alter,
    required this.avgMood,
    required this.avgEnergy,
    required this.sampleCount,
  });
}

class _DayTrend {
  final String label;
  final double? avgMood;
  final double? avgEnergy;
  _DayTrend({
    required this.label,
    required this.avgMood,
    required this.avgEnergy,
  });
}
