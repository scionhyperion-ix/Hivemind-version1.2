import 'dart:math' as math;
import 'dart:async';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'edit_front_sheet.dart';

class FrontTimeline extends StatefulWidget {
  const FrontTimeline({super.key});
  @override
  State<FrontTimeline> createState() => _FrontTimelineState();
}

class _FrontTimelineState extends State<FrontTimeline> {
  Timer? _refresh;
  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  DateTime _day = DateUtils.dateOnly(DateTime.now());
  DateTime get _next => DateTime(_day.year, _day.month, _day.day + 1);

  Future<void> _pickDay() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (value != null && mounted) setState(() => _day = value);
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Front timeline')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous day',
                      onPressed: !_day.isAfter(DateTime(1900))
                          ? null
                          : () => setState(
                              () => _day = DateTime(
                                _day.year,
                                _day.month,
                                _day.day - 1,
                              ),
                            ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: _pickDay,
                        child: Text(
                          MaterialLocalizations.of(
                            context,
                          ).formatFullDate(_day),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next day',
                      onPressed:
                          _next.isAfter(DateUtils.dateOnly(DateTime.now()))
                          ? null
                          : () => setState(() => _day = _next),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Each bar shows one session within this day. Overlapping bars are simultaneous fronts. Tap a session to edit it.',
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('00:00')),
                      Expanded(child: Text('24:00', textAlign: TextAlign.end)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<List<FrontEntry>>(
            stream:
                (db.select(db.frontEntries)
                      ..where(
                        (f) =>
                            f.systemId.equals(1) &
                            f.startTime.isSmallerThanValue(_next.toUtc()) &
                            (f.endTime.isNull() |
                                f.endTime.isBiggerThanValue(_day.toUtc())),
                      )
                      ..orderBy([
                        (f) => OrderingTerm.asc(f.startTime),
                        (f) => OrderingTerm.asc(f.entryId),
                      ]))
                    .watch(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Text(
                      'Could not load this day. Please reopen the timeline.',
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final entries = snapshot.data!;
              if (entries.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(child: Text('No fronts on this day.')),
                );
              }
              return StreamBuilder<List<Alter>>(
                stream: (db.select(
                  db.alters,
                )..where((a) => a.systemId.equals(1))).watch(),
                builder: (context, members) {
                  if (members.hasError) {
                    return const SliverToBoxAdapter(
                      child: Center(child: Text('Could not load members.')),
                    );
                  }
                  if (!members.hasData) {
                    return const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final map = {for (final a in members.data!) a.alterId: a};
                  return SliverList.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final member = map[entry.alterId];
                      final name =
                          member?.displayName ??
                          member?.name ??
                          'Deleted member';
                      final hex = member?.colour?.replaceFirst('#', '');
                      final parsed = hex != null && hex.length == 6
                          ? int.tryParse('FF$hex', radix: 16)
                          : null;
                      final colour = a11y.highContrast || parsed == null
                          ? a11y.primaryColor
                          : Color(parsed);
                      final end = entry.endTime ?? DateTime.now();
                      final span = _next.difference(_day).inMilliseconds;
                      final left =
                          (entry.startTime.difference(_day).inMilliseconds /
                                  span)
                              .clamp(0.0, 1.0);
                      final right = (end.difference(_day).inMilliseconds / span)
                          .clamp(left, 1.0);
                      final label =
                          '${TimeOfDay.fromDateTime(entry.startTime.toLocal()).format(context)} to ${entry.endTime == null ? 'now' : TimeOfDay.fromDateTime(end.toLocal()).format(context)}';
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        color: a11y.cardBackground,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => entry.endTime == null
                              ? showEditFrontSheet(context, entry)
                              : showPastFrontSheet(context, entry: entry),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    color: a11y.primaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  label,
                                  style: TextStyle(color: a11y.secondaryText),
                                ),
                                if (entry.startTime.isBefore(_day))
                                  const Text('Continues from the previous day'),
                                if (end.isAfter(_next))
                                  const Text('Continues into the next day'),
                                if (entry.status?.isNotEmpty == true)
                                  Text(entry.status!),
                                const SizedBox(height: 8),
                                Semantics(
                                  label: '$name, $label',
                                  child: LayoutBuilder(
                                    builder: (context, constraints) => SizedBox(
                                      height: 16,
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: a11y.dividerColor
                                                    .withValues(alpha: 0.25),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: math.min(
                                              left * constraints.maxWidth,
                                              math.max(
                                                0,
                                                constraints.maxWidth - 3,
                                              ),
                                            ),
                                            width: math.min(
                                              constraints.maxWidth,
                                              math.max(
                                                3,
                                                (right - left) *
                                                    constraints.maxWidth,
                                              ),
                                            ),
                                            top: 0,
                                            bottom: 0,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: colour,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
