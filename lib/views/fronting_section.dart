import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'alter_profile.dart';
import 'package:provider/provider.dart';

class FrontingSection extends StatelessWidget {
  final List<FrontEntry> entries;
  final Map<int, Alter> alters;
  final Future<void> Function(FrontEntry)? onEndFront;

  const FrontingSection({
    super.key,
    required this.entries,
    required this.alters,
    this.onEndFront,
  });

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDuration(DateTime start) {
    final diff = DateTime.now().difference(start);
    if (diff.inDays > 0) return '${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) return '${diff.inHours}h ${diff.inMinutes % 60}m';
    return '${diff.inMinutes}m';
  }

  bool _isMainFront(FrontEntry entry) => entry.isMainFronter;

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final mainEntries = entries.where(_isMainFront).toList();
    final otherEntries = entries.where((e) => !_isMainFront(e)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...mainEntries.map((entry) {
          final alter = alters[entry.alterId];
          if (alter == null) return const SizedBox();
          return _FullWidthCard(
            alter: alter,
            entry: entry,
            parseColour: _parseColour,
            formatTime: _formatTime,
            formatDuration: _formatDuration,
            onEndFront: onEndFront,
            a11y: a11y,
          );
        }),
        if (otherEntries.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: otherEntries.length,
              itemBuilder: (context, i) {
                final entry = otherEntries[i];
                final alter = alters[entry.alterId];
                if (alter == null) return const SizedBox();
                return _MiniCard(
                  alter: alter,
                  entry: entry,
                  parseColour: _parseColour,
                  formatTime: _formatTime,
                  formatDuration: _formatDuration,
                  onEndFront: onEndFront,
                  a11y: a11y,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

// ── Shared banner widget ──────────────────────────────────────────────────────

Widget _buildBanner(Alter alter, Color colour, BoxFit fit) {
  final hasLocalBanner =
      alter.bannerPath != null && File(alter.bannerPath!).existsSync();
  final hasNetworkBanner =
      !hasLocalBanner && (alter.bannerUrl?.isNotEmpty == true);

  Widget fallback = Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          colour.withValues(alpha: 0.6),
          colour.withValues(alpha: 0.1),
        ],
      ),
    ),
  );

  if (hasLocalBanner) {
    return Image.file(File(alter.bannerPath!), fit: fit);
  } else if (hasNetworkBanner) {
    return CachedNetworkImage(
      imageUrl: alter.bannerUrl!,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
  return fallback;
}

// ── Mood / energy helpers ─────────────────────────────────────────────────────

void _showMoodEnergySheet(
    BuildContext context, FrontEntry entry, AccessibilityService a11y) {
  int mood = entry.mood ?? 3;
  int energy = entry.energy ?? 3;

  showModalBottomSheet(
    context: context,
    backgroundColor: a11y.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Mood & Energy',
                style: TextStyle(
                    color: a11y.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            _moodSliderRow('😊  Mood', mood, a11y.primaryColor, context,
                (v) => setState(() => mood = v)),
            const SizedBox(height: 8),
            _moodSliderRow('⚡  Energy', energy, const Color(0xFF3498DB),
                context, (v) => setState(() => energy = v)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await (db.update(db.frontEntries)
                        ..where((f) => f.entryId.equals(entry.entryId)))
                      .write(FrontEntriesCompanion(
                        mood: Value(mood),
                        energy: Value(energy),
                      ));
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: a11y.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Save',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

Widget _moodSliderRow(String label, int value, Color colour,
    BuildContext context, ValueChanged<int> onChanged) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(label,
              style:
                  const TextStyle(color: Color(0xFF888888), fontSize: 13)),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colour.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('$value / 5',
                style: TextStyle(
                    color: colour,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
        ],
      ),
      SliderTheme(
        data: SliderTheme.of(context).copyWith(
          activeTrackColor: colour,
          inactiveTrackColor: colour.withValues(alpha: 0.15),
          thumbColor: colour,
          overlayColor: colour.withValues(alpha: 0.1),
          trackHeight: 4,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        ),
        child: Slider(
          value: value.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          onChanged: (v) => onChanged(v.round()),
        ),
      ),
    ],
  );
}

Widget _dotRow(int value, Color filledColor) => Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
          5,
          (i) => Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < value ? filledColor : Colors.white24,
                ),
              )),
    );

// ── Full width card ───────────────────────────────────────────────────────────

class _FullWidthCard extends StatelessWidget {
  final Alter alter;
  final FrontEntry entry;
  final Color Function(String?) parseColour;
  final String Function(DateTime) formatTime;
  final String Function(DateTime) formatDuration;
  final Future<void> Function(FrontEntry)? onEndFront;
  final AccessibilityService a11y;

  const _FullWidthCard({
    required this.alter,
    required this.entry,
    required this.parseColour,
    required this.formatTime,
    required this.formatDuration,
    required this.a11y,
    this.onEndFront,
  });

  String _initial(String name) {
    for (final c in name.runes) {
      final ch = String.fromCharCode(c);
      if (RegExp(r'[a-zA-Z0-9À-ɏЀ-ӿ]').hasMatch(ch)) return ch.toUpperCase();
    }
    return name.isNotEmpty ? name[0] : '?';
  }

  @override
  Widget build(BuildContext context) {
    final colour = parseColour(alter.colour);
    final displayName = alter.displayName ?? alter.name;
    final initial = _initial(displayName);

    ImageProvider? avatarImg;
    if (alter.avatarPath != null && File(alter.avatarPath!).existsSync()) {
      avatarImg = FileImage(File(alter.avatarPath!));
    } else if (alter.avatarUrl != null && alter.avatarUrl!.isNotEmpty) {
      avatarImg = NetworkImage(alter.avatarUrl!);
    }

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => AlterProfilePage(alter: alter))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 80,
        decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Banner (local file OR network URL) ────────────────
              _buildBanner(alter, colour, BoxFit.cover),
              // ── Dark scrim ────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.55),
                      Colors.black.withValues(alpha: 0.15),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colour,
                      backgroundImage:
                          avatarImg is FileImage ? avatarImg : null,
                      child: avatarImg is NetworkImage
                          ? ClipOval(
                              child: Image(
                                image: avatarImg,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Text(initial,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16)),
                              ),
                            )
                          : avatarImg == null
                              ? Text(initial,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16))
                              : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alter.displayName ?? alter.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                shadows: [
                                  Shadow(
                                      color: Colors.black54, blurRadius: 4)
                                ]),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: [
                              Text(
                                'Since ${formatTime(entry.startTime)} · ${formatDuration(entry.startTime)}',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                              if (entry.status != null &&
                                  entry.status!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border:
                                        Border.all(color: Colors.white24),
                                  ),
                                  child: Text(entry.status!,
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ],
                          ),
                          if (entry.notes != null &&
                              entry.notes!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              entry.notes!,
                              style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                          if (entry.mood != null ||
                              entry.energy != null) ...[
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                if (entry.mood != null) ...[
                                  const Text('😊',
                                      style: TextStyle(fontSize: 10)),
                                  _dotRow(entry.mood!, Colors.white),
                                  const SizedBox(width: 8),
                                ],
                                if (entry.energy != null) ...[
                                  const Text('⚡',
                                      style: TextStyle(fontSize: 10)),
                                  _dotRow(entry.energy!,
                                      const Color(0xFF3498DB)),
                                ],
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (entry.isMainFronter)
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(Icons.star,
                            color: Color(0xFFFFAA26), size: 16),
                      ),
                    GestureDetector(
                      onTap: () =>
                          _showMoodEnergySheet(context, entry, a11y),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.mood,
                            color: Colors.white70, size: 18),
                      ),
                    ),
                    if (onEndFront != null)
                      GestureDetector(
                        onTap: () => onEndFront!(entry),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black38,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.stop_circle_outlined,
                              color: Color(0xFFFF6B6B), size: 18),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Mini card ─────────────────────────────────────────────────────────────────

class _MiniCard extends StatelessWidget {
  final Alter alter;
  final FrontEntry entry;
  final Color Function(String?) parseColour;
  final String Function(DateTime) formatTime;
  final String Function(DateTime) formatDuration;
  final Future<void> Function(FrontEntry)? onEndFront;
  final AccessibilityService a11y;

  const _MiniCard({
    required this.alter,
    required this.entry,
    required this.parseColour,
    required this.formatTime,
    required this.formatDuration,
    required this.a11y,
    this.onEndFront,
  });

  String _initial(String name) {
    for (final c in name.runes) {
      final ch = String.fromCharCode(c);
      if (RegExp(r'[a-zA-Z0-9À-ɏЀ-ӿ]').hasMatch(ch)) return ch.toUpperCase();
    }
    return name.isNotEmpty ? name[0] : '?';
  }

  @override
  Widget build(BuildContext context) {
    final colour = parseColour(alter.colour);
    final displayName = alter.displayName ?? alter.name;
    final initial = _initial(displayName);

    ImageProvider? avatarImg;
    if (alter.avatarPath != null && File(alter.avatarPath!).existsSync()) {
      avatarImg = FileImage(File(alter.avatarPath!));
    } else if (alter.avatarUrl != null && alter.avatarUrl!.isNotEmpty) {
      avatarImg = NetworkImage(alter.avatarUrl!);
    }

    final hasMoodEnergy = entry.mood != null || entry.energy != null;

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => AlterProfilePage(alter: alter))),
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              // ── Banner (local file OR network URL) ────────────────
              Positioned.fill(
                child: _buildBanner(alter, colour, BoxFit.cover),
              ),
              // ── Dark gradient overlay ──────────────────────────────
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.82),
                      ],
                    ),
                  ),
                ),
              ),
              // ── Content ───────────────────────────────────────────
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: colour,
                      backgroundImage:
                          avatarImg is FileImage ? avatarImg : null,
                      child: avatarImg is NetworkImage
                          ? ClipOval(
                              child: Image(
                                image: avatarImg,
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Text(initial,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12)),
                              ),
                            )
                          : avatarImg == null
                              ? Text(initial,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12))
                              : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alter.displayName ?? alter.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 4)
                          ]),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (entry.status != null)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colour.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(entry.status!,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w600)),
                      ),
                    const SizedBox(height: 3),
                    Text(
                      '${formatTime(entry.startTime)} · ${formatDuration(entry.startTime)}',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 9),
                    ),
                    if (hasMoodEnergy) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          if (entry.mood != null) ...[
                            const Text('😊',
                                style: TextStyle(fontSize: 8)),
                            const SizedBox(width: 2),
                            _dotRow(entry.mood!, Colors.white),
                            const SizedBox(width: 4),
                          ],
                          if (entry.energy != null) ...[
                            const Text('⚡',
                                style: TextStyle(fontSize: 8)),
                            const SizedBox(width: 2),
                            _dotRow(
                                entry.energy!, const Color(0xFF3498DB)),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (onEndFront != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () => onEndFront!(entry),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.stop_circle_outlined,
                          color: Color(0xFFFF6B6B), size: 14),
                    ),
                  ),
                ),
              Positioned(
                top: 6,
                left: 6,
                child: GestureDetector(
                  onTap: () => _showMoodEnergySheet(context, entry, a11y),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.mood,
                        color: Colors.white54, size: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}