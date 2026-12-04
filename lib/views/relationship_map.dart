import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/relationship_service.dart';
import 'direct_relationships.dart';

class RelationshipMapPage extends StatefulWidget {
  const RelationshipMapPage({super.key, this.memberId});
  final int? memberId;
  @override
  State<RelationshipMapPage> createState() => _RelationshipMapPageState();
}

class _RelationshipMapPageState extends State<RelationshipMapPage> {
  late final _relationships = RelationshipService(db).watch();
  late final _members = (db.select(
    db.alters,
  )..where((a) => a.systemId.equals(1))).watch();
  late int? _focusId = widget.memberId;
  String _query = '';
  bool _archived = false;
  final _transform = TransformationController();
  Size? _scene;
  Size? _viewport;
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _fit() {
    if (_scene == null || _viewport == null) return;
    final scale = math
        .min(
          _viewport!.width / _scene!.width,
          _viewport!.height / _scene!.height,
        )
        .clamp(0.02, 1.0);
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        (_viewport!.width - _scene!.width * scale) / 2,
        (_viewport!.height - _scene!.height * scale) / 2,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _zoom(double factor) {
    final current = _transform.value.getMaxScaleOnAxis();
    final ratio = (current * factor).clamp(0.02, 4.0) / current;
    final center = Offset(
      (_viewport?.width ?? 0) / 2,
      (_viewport?.height ?? 0) / 2,
    );
    _transform.value =
        (Matrix4.identity()
          ..translateByDouble(center.dx, center.dy, 0, 1)
          ..scaleByDouble(ratio, ratio, 1, 1)
          ..translateByDouble(-center.dx, -center.dy, 0, 1)) *
        _transform.value;
  }

  Color _colour(Alter member, Color fallback) {
    final value = int.tryParse(
      member.colour?.replaceFirst('#', '') ?? '',
      radix: 16,
    );
    return value == null ? fallback : Color(0xff000000 | value);
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Relationship map'),
        actions: [
          IconButton(
            tooltip: 'Relationship list',
            icon: const Icon(Icons.list),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DirectRelationshipsPage(memberId: _focusId),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: SizedBox(
            height: math.max(
              constraints.maxHeight,
              400 + MediaQuery.textScalerOf(context).scale(100),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search members or relationships',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() {
                      _query = value.trim().toLowerCase();
                      _scene = null;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      FilterChip(
                        label: const Text('Archived members'),
                        selected: _archived,
                        onSelected: (value) => setState(() {
                          _archived = value;
                          _scene = null;
                        }),
                      ),
                      if (_focusId != null)
                        TextButton(
                          onPressed: () => setState(() {
                            _focusId = null;
                            _scene = null;
                          }),
                          child: const Text('Show all'),
                        ),
                      IconButton(
                        tooltip: 'Zoom in',
                        onPressed: () => _zoom(1.3),
                        icon: const Icon(Icons.zoom_in),
                      ),
                      IconButton(
                        tooltip: 'Zoom out',
                        onPressed: () => _zoom(1 / 1.3),
                        icon: const Icon(Icons.zoom_out),
                      ),
                      IconButton(
                        tooltip: 'Fit map',
                        onPressed: _fit,
                        icon: const Icon(Icons.fit_screen),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Arrows show direction; arrows at both ends mean mutual. Tap a member to focus, or a label to edit.',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<Alter>>(
                    stream: _members,
                    builder: (context, memberSnapshot) =>
                        StreamBuilder<List<DirectRelationship>>(
                          stream: _relationships,
                          builder: (context, snapshot) {
                            if (snapshot.hasError || memberSnapshot.hasError)
                              return const Center(
                                child: Text(
                                  'Unable to load the map. Please reopen this page.',
                                ),
                              );
                            if (!snapshot.hasData || !memberSnapshot.hasData)
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            final members = {
                              for (final a in memberSnapshot.data!)
                                if (_archived || !a.isArchived) a.alterId: a,
                            };
                            final edges = snapshot.data!.where((r) {
                              final from = members[r.fromAlterId];
                              final to = members[r.toAlterId];
                              if (from == null || to == null) return false;
                              if (_focusId != null &&
                                  r.fromAlterId != _focusId &&
                                  r.toAlterId != _focusId)
                                return false;
                              return _query.isEmpty ||
                                  r.label.toLowerCase().contains(_query) ||
                                  [
                                    from.name,
                                    from.displayName ?? '',
                                    to.name,
                                    to.displayName ?? '',
                                  ].any(
                                    (name) =>
                                        name.toLowerCase().contains(_query),
                                  );
                            }).toList();
                            if (edges.isEmpty)
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Text(
                                    'No direct relationships match this view. Add connections in Direct relationships, or adjust the filters.',
                                  ),
                                ),
                              );
                            final ids =
                                edges
                                    .expand((r) => [r.fromAlterId, r.toAlterId])
                                    .toSet()
                                    .toList()
                                  ..sort();
                            final radius = math.max(160.0, ids.length * 32.0);
                            final size = Size.square(radius * 2 + 180);
                            final center = Offset(
                              size.width / 2,
                              size.height / 2,
                            );
                            final ring = ids
                                .where((id) => id != _focusId)
                                .toList();
                            final positions = <int, Offset>{
                              if (_focusId != null) _focusId!: center,
                            };
                            for (var i = 0; i < ring.length; i++) {
                              final angle =
                                  -math.pi / 2 + 2 * math.pi * i / ring.length;
                              positions[ring[i]] =
                                  center +
                                  Offset(math.cos(angle), math.sin(angle)) *
                                      radius;
                            }
                            final lines = <_MapLine>[];
                            final pairs = <String, List<DirectRelationship>>{};
                            for (final edge in edges) {
                              final pair = [edge.fromAlterId, edge.toAlterId]
                                ..sort();
                              pairs
                                  .putIfAbsent(pair.join(':'), () => [])
                                  .add(edge);
                            }
                            for (final group in pairs.values) {
                              for (var i = 0; i < group.length; i++) {
                                final edge = group[i];
                                lines.add(
                                  _MapLine(
                                    edge,
                                    positions[edge.fromAlterId]!,
                                    positions[edge.toAlterId]!,
                                    (i - (group.length - 1) / 2) * 100 +
                                        (_focusId == null ? 60 : 0),
                                  ),
                                );
                              }
                            }
                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final viewport = Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                );
                                if (_scene != size || _viewport != viewport) {
                                  _scene = size;
                                  _viewport = viewport;
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    if (mounted) _fit();
                                  });
                                }
                                return InteractiveViewer(
                                  transformationController: _transform,
                                  constrained: false,
                                  minScale: 0.02,
                                  maxScale: 4,
                                  boundaryMargin: EdgeInsets.all(size.width),
                                  child: SizedBox(
                                    width: size.width,
                                    height: size.height,
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: CustomPaint(
                                            painter: _RelationshipPainter(
                                              lines,
                                              a11y.secondaryText,
                                            ),
                                          ),
                                        ),
                                        for (final line in lines)
                                          Positioned(
                                            left: line.label.dx - 75,
                                            top: line.label.dy - 22,
                                            width: 150,
                                            height: 44,
                                            child: Tooltip(
                                              message:
                                                  '${members[line.edge.fromAlterId]!.name} ${line.edge.mutual ? 'and' : 'to'} ${members[line.edge.toAlterId]!.name}: ${line.edge.label}',
                                              child: FilledButton.tonal(
                                                style: FilledButton.styleFrom(
                                                  backgroundColor:
                                                      a11y.cardBackground2,
                                                  foregroundColor:
                                                      a11y.primaryText,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                      ),
                                                ),
                                                onPressed: () =>
                                                    showModalBottomSheet<void>(
                                                      context: context,
                                                      isScrollControlled: true,
                                                      useSafeArea: true,
                                                      backgroundColor:
                                                          a11y.cardBackground,
                                                      builder: (_) =>
                                                          DirectRelationshipEditor(
                                                            entry: line.edge,
                                                          ),
                                                    ),
                                                child: Text(
                                                  line.edge.label,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ),
                                        for (final id in ids)
                                          Positioned(
                                            left: positions[id]!.dx - 70,
                                            top: positions[id]!.dy - 36,
                                            width: 140,
                                            height: 72,
                                            child: Tooltip(
                                              message:
                                                  members[id]!.displayName ??
                                                  members[id]!.name,
                                              child: OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  backgroundColor:
                                                      a11y.cardBackground,
                                                  foregroundColor:
                                                      a11y.primaryText,
                                                  side: BorderSide(
                                                    color: _colour(
                                                      members[id]!,
                                                      a11y.primaryColor,
                                                    ),
                                                    width: _focusId == id
                                                        ? 3
                                                        : 2,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: () => setState(() {
                                                  _focusId = id;
                                                  _scene = null;
                                                }),
                                                child: Text(
                                                  members[id]!.displayName ??
                                                      members[id]!.name,
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapLine {
  final DirectRelationship edge;
  final Offset from;
  final Offset to;
  final double bend;
  _MapLine(this.edge, this.from, this.to, this.bend);
  Offset get direction => (to - from) / (to - from).distance;
  Offset get normal =>
      Offset(-direction.dy, direction.dx) *
      (edge.fromAlterId < edge.toAlterId ? 1 : -1);
  Offset get control => (from + to) / 2 + normal * bend;
  Offset get label => (from + to) / 2 + normal * bend / 2;
  Offset boundary(Offset origin, Offset toward) {
    final delta = toward - origin;
    final fraction = math.min(
      delta.dx == 0 ? double.infinity : 72 / delta.dx.abs(),
      delta.dy == 0 ? double.infinity : 38 / delta.dy.abs(),
    );
    return origin + delta * fraction;
  }

  Offset get start => boundary(from, control);
  Offset get end => boundary(to, control);
}

class _RelationshipPainter extends CustomPainter {
  final List<_MapLine> lines;
  final Color colour;
  _RelationshipPainter(this.lines, this.colour);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colour
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final line in lines) {
      canvas.drawPath(
        Path()
          ..moveTo(line.start.dx, line.start.dy)
          ..quadraticBezierTo(
            line.control.dx,
            line.control.dy,
            line.end.dx,
            line.end.dy,
          ),
        paint,
      );
      void arrow(Offset tip, Offset origin) {
        final angle = math.atan2(tip.dy - origin.dy, tip.dx - origin.dx);
        canvas.drawPath(
          Path()
            ..moveTo(
              tip.dx - 12 * math.cos(angle - .45),
              tip.dy - 12 * math.sin(angle - .45),
            )
            ..lineTo(tip.dx, tip.dy)
            ..lineTo(
              tip.dx - 12 * math.cos(angle + .45),
              tip.dy - 12 * math.sin(angle + .45),
            ),
          paint,
        );
      }

      arrow(line.end, line.control);
      if (line.edge.mutual) arrow(line.start, line.control);
    }
  }

  @override
  bool shouldRepaint(covariant _RelationshipPainter oldDelegate) => true;
}
