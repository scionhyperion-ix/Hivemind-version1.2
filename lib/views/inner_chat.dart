import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart'
    show Value, OrderingTerm, BooleanExpressionOperators;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';

class InnerChatPage extends StatefulWidget {
  const InnerChatPage({super.key});

  @override
  State<InnerChatPage> createState() => _InnerChatPageState();
}

class _InnerChatPageState extends State<InnerChatPage> {
  Stream<List<ChatRoom>> get _roomsStream =>
      (db.select(db.chatRooms)
            ..where((r) => r.systemId.equals(1))
            ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
          .watch();

  void _createRoom(AccessibilityService a11y) {
    final nameCtrl = TextEditingController();
    final emojiCtrl = TextEditingController(text: '💬');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Chat Room',
              style: TextStyle(
                color: a11y.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 64,
                  child: TextField(
                    controller: emojiCtrl,
                    style: TextStyle(color: a11y.primaryText, fontSize: 22),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: a11y.cardBackground2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    style: TextStyle(color: a11y.primaryText),
                    decoration: InputDecoration(
                      hintText: 'Room name...',
                      hintStyle: TextStyle(color: a11y.secondaryText),
                      filled: true,
                      fillColor: a11y.cardBackground2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  await db
                      .into(db.chatRooms)
                      .insert(
                        ChatRoomsCompanion.insert(
                          systemId: 1,
                          name: name,
                          emoji: Value(
                            emojiCtrl.text.trim().isEmpty
                                ? '💬'
                                : emojiCtrl.text.trim(),
                          ),
                        ),
                      );
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: a11y.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Create Room',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteRoom(ChatRoom room, AccessibilityService a11y) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text(
          'Delete "${room.name}"?',
          style: TextStyle(color: a11y.primaryText),
        ),
        content: Text(
          'All messages in this room will be permanently deleted.',
          style: TextStyle(color: a11y.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFFF6B6B)),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await (db.delete(
      db.chatMessages,
    )..where((m) => m.roomId.equals(room.roomId))).go();
    await (db.delete(
      db.chatRooms,
    )..where((r) => r.roomId.equals(room.roomId))).go();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      floatingActionButton: FloatingActionButton(
        backgroundColor: a11y.primaryColor,
        foregroundColor: Colors.white,
        heroTag: 'chat_fab',
        tooltip: 'New room',
        onPressed: () => _createRoom(a11y),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<ChatRoom>>(
        stream: _roomsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(
              child: CircularProgressIndicator(color: a11y.primaryColor),
            );
          final rooms = snapshot.data!;
          if (rooms.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    color: a11y.secondaryText,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No chat rooms yet.',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap + to create one!',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: rooms.length,
            itemBuilder: (context, i) {
              final room = rooms[i];
              return _RoomTile(
                room: room,
                a11y: a11y,
                onDelete: () => _deleteRoom(room, a11y),
              );
            },
          );
        },
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  final ChatRoom room;
  final AccessibilityService a11y;
  final VoidCallback onDelete;
  const _RoomTile({
    required this.room,
    required this.a11y,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChatMessage>>(
      stream:
          (db.select(db.chatMessages)
                ..where((m) => m.roomId.equals(room.roomId))
                ..orderBy([(m) => OrderingTerm.desc(m.createdAt)])
                ..limit(1))
              .watch(),
      builder: (context, snap) {
        final lastMsg = snap.data?.firstOrNull;
        return GestureDetector(
          onLongPress: onDelete,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _ChatRoomPage(room: room, a11y: a11y),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: a11y.primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      room.emoji ?? '💬',
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.name,
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        lastMsg?.content ?? 'No messages yet',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: a11y.secondaryText),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChatRoomPage extends StatefulWidget {
  final ChatRoom room;
  final AccessibilityService a11y;
  const _ChatRoomPage({required this.room, required this.a11y});
  @override
  State<_ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<_ChatRoomPage> {
  final _controller = TextEditingController();
  final _authorSearchController = TextEditingController();
  final _scrollController = ScrollController();
  late final Stream<List<ChatMessage>> _chatMessages;
  int? _lastMessageId;
  bool _receivedMessages = false;
  bool _sending = false;
  Alter? _selectedAlter;
  List<Alter> _alters = [];
  Set<int> _frontingIds = {};

  @override
  void initState() {
    super.initState();
    _chatMessages = _messagesStream;
    _loadAlters();
  }

  @override
  void dispose() {
    _controller.dispose();
    _authorSearchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAlters() async {
    final fronts =
        await (db.select(db.frontEntries)..where(
              (f) =>
                  f.systemId.equals(widget.room.systemId) & f.endTime.isNull(),
            ))
            .get();
    final frontingIds = fronts.map((f) => f.alterId).toSet();
    final alters =
        await (db.select(db.alters)
              ..where(
                (a) =>
                    a.systemId.equals(widget.room.systemId) &
                    a.isArchived.equals(false),
              )
              ..orderBy([(a) => OrderingTerm.asc(a.name)]))
            .get();
    alters.sort((a, b) {
      final priority =
          (frontingIds.contains(b.alterId) ? 1 : 0) -
          (frontingIds.contains(a.alterId) ? 1 : 0);
      if (priority != 0) return priority;
      final name = (a.displayName ?? a.name).toLowerCase().compareTo(
        (b.displayName ?? b.name).toLowerCase(),
      );
      return name != 0 ? name : a.alterId.compareTo(b.alterId);
    });
    if (mounted)
      setState(() {
        _alters = alters;
        _frontingIds = frontingIds;
      });
  }

  Stream<List<ChatMessage>> get _messagesStream =>
      (db.select(db.chatMessages)
            ..where((m) => m.roomId.equals(widget.room.roomId))
            ..orderBy([
              (m) => OrderingTerm.asc(m.createdAt),
              (m) => OrderingTerm.asc(m.messageId),
            ]))
          .watch();

  Future<void> _send() async {
    final draft = _controller.text;
    final text = draft.trim();
    final author = _selectedAlter;
    if (_sending || text.isEmpty || author == null) return;
    setState(() => _sending = true);
    try {
      await db
          .into(db.chatMessages)
          .insert(
            ChatMessagesCompanion(
              systemId: Value(widget.room.systemId),
              roomId: Value(widget.room.roomId),
              alterId: Value(author.alterId),
              content: Value(text),
            ),
          );
      if (!mounted) return;
      if (_controller.text == draft) _controller.clear();
      _scrollToBottom();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to send. Your draft has been kept. Please retry.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _deleteMessage(ChatMessage message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this message?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await (db.delete(
      db.chatMessages,
    )..where((m) => m.messageId.equals(message.messageId))).go();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Color _parseColour(String? hex, Color fallback) {
    if (hex == null) return fallback;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return fallback;
    }
  }

  Future<void> _showAlterPicker() async {
    await _loadAlters();
    if (!mounted) return;
    final a11y = widget.a11y;
    final searchCtrl = _authorSearchController..clear();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final q = searchCtrl.text.trim().toLowerCase();
          final filtered = q.isEmpty
              ? _alters
              : _alters
                    .where(
                      (a) =>
                          (a.displayName ?? a.name).toLowerCase().contains(q) ||
                          a.name.toLowerCase().contains(q),
                    )
                    .toList();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: a11y.dividerColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Who is speaking?',
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: searchCtrl,
                        autofocus: false,
                        onChanged: (_) => setSheet(() {}),
                        style: TextStyle(color: a11y.primaryText),
                        decoration: InputDecoration(
                          hintText: 'Search members...',
                          hintStyle: TextStyle(color: a11y.secondaryText),
                          prefixIcon: Icon(
                            Icons.search,
                            color: a11y.secondaryText,
                            size: 18,
                          ),
                          suffixIcon: searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: a11y.secondaryText,
                                    size: 16,
                                  ),
                                  onPressed: () =>
                                      setSheet(() => searchCtrl.clear()),
                                )
                              : null,
                          filled: true,
                          fillColor: a11y.cardBackground2,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final alter = filtered[i];
                        final colour = _parseColour(
                          alter.colour,
                          a11y.primaryColor,
                        );
                        final isSelected =
                            _selectedAlter?.alterId == alter.alterId;
                        ImageProvider? img;
                        if (alter.avatarPath != null &&
                            File(alter.avatarPath!).existsSync()) {
                          img = FileImage(File(alter.avatarPath!));
                        } else if (alter.avatarUrl != null &&
                            alter.avatarUrl!.isNotEmpty) {
                          img = NetworkImage(alter.avatarUrl!);
                        }
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 2,
                          ),
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: colour,
                            backgroundImage: img is FileImage ? img : null,
                            child: img is NetworkImage
                                ? ClipOval(
                                    child: Image(
                                      image: img,
                                      width: 36,
                                      height: 36,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, _e) => Text(
                                        (alter.displayName ?? alter.name)[0]
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  )
                                : img == null
                                ? Text(
                                    (alter.displayName ?? alter.name)[0]
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                          title: Text(
                            alter.displayName ?? alter.name,
                            style: TextStyle(
                              color: a11y.primaryText,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                          subtitle:
                              _frontingIds.contains(alter.alterId) ||
                                  alter.pronouns != null
                              ? Text(
                                  [
                                    if (_frontingIds.contains(alter.alterId))
                                      'Fronting now',
                                    if (alter.pronouns != null) alter.pronouns!,
                                  ].join(' · '),
                                  style: TextStyle(
                                    color: a11y.secondaryText,
                                    fontSize: 11,
                                  ),
                                )
                              : null,
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: colour,
                                  size: 20,
                                )
                              : null,
                          onTap: () {
                            setState(() => _selectedAlter = alter);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<Map<int, Alter>> _buildAlterMap(List<ChatMessage> messages) async {
    final ids = messages
        .where((m) => m.alterId != null)
        .map((m) => m.alterId!)
        .toSet()
        .toList();
    if (ids.isEmpty) return {};
    final alters = await (db.select(
      db.alters,
    )..where((a) => a.alterId.isIn(ids))).get();
    return {for (final a in alters) a.alterId: a};
  }

  @override
  Widget build(BuildContext context) {
    final a11y = widget.a11y;
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground2,
        title: Row(
          children: [
            Text(
              widget.room.emoji ?? '💬',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.room.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        iconTheme: IconThemeData(color: a11y.primaryColor),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep_outlined, color: a11y.secondaryText),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: a11y.cardBackground,
                  title: Text(
                    'Clear all messages?',
                    style: TextStyle(color: a11y.primaryText),
                  ),
                  content: Text(
                    'This cannot be undone.',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: a11y.secondaryText),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Color(0xFFFF6B6B)),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true)
                await (db.delete(
                  db.chatMessages,
                )..where((m) => m.roomId.equals(widget.room.roomId))).go();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _chatMessages,
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return Center(
                    child: CircularProgressIndicator(color: a11y.primaryColor),
                  );
                final messages = snapshot.data!;
                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          color: a11y.secondaryText,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No messages yet.',
                          style: TextStyle(color: a11y.secondaryText),
                        ),
                      ],
                    ),
                  );
                }
                final latestId = messages.last.messageId;
                final follow =
                    !_receivedMessages ||
                    (_lastMessageId != latestId &&
                        (!_scrollController.hasClients ||
                            _scrollController.position.extentAfter < 80));
                _receivedMessages = true;
                _lastMessageId = latestId;
                if (follow) _scrollToBottom();
                return FutureBuilder<Map<int, Alter>>(
                  future: _buildAlterMap(messages),
                  builder: (context, alterSnap) {
                    final alterMap = alterSnap.data ?? {};
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      itemCount: messages.length,
                      itemBuilder: (context, i) {
                        final msg = messages[i];
                        final alter = msg.alterId != null
                            ? alterMap[msg.alterId]
                            : null;
                        final isMe = _selectedAlter?.alterId == msg.alterId;
                        return _ChatBubble(
                          message: msg,
                          alter: alter,
                          isMe: isMe,
                          colour: _parseColour(
                            alter?.colour,
                            a11y.primaryColor,
                          ),
                          a11y: a11y,
                          onLongPress: () => _deleteMessage(msg),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              border: Border(
                top: BorderSide(color: a11y.dividerColor, width: 1),
              ),
            ),
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              top: 10,
              bottom: MediaQuery.of(context).padding.bottom + 10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _showAlterPicker,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        if (_selectedAlter != null) ...[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _parseColour(
                                _selectedAlter!.colour,
                                a11y.primaryColor,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ] else ...[
                          Icon(
                            Icons.person_outline,
                            color: a11y.secondaryText,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            _selectedAlter == null
                                ? 'Who is speaking?'
                                : 'Sending as ${_selectedAlter!.displayName ?? _selectedAlter!.name}',
                            style: TextStyle(
                              color: _selectedAlter == null
                                  ? a11y.secondaryText
                                  : a11y.primaryText,
                              fontSize: 13,
                              fontWeight: _selectedAlter == null
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_up,
                          color: a11y.secondaryText,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(color: a11y.primaryText),
                        maxLines: null,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: _selectedAlter == null
                              ? 'Pick a member first...'
                              : 'Message as ${_selectedAlter!.displayName ?? _selectedAlter!.name}...',
                          hintStyle: TextStyle(color: a11y.secondaryText),
                          filled: true,
                          fillColor: a11y.cardBackground2,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _sending ? null : _send,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _selectedAlter != null
                              ? _parseColour(
                                  _selectedAlter!.colour,
                                  a11y.primaryColor,
                                )
                              : a11y.cardBackground2,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.send_rounded,
                          color: _selectedAlter != null
                              ? Colors.white
                              : a11y.secondaryText,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final Alter? alter;
  final bool isMe;
  final Color colour;
  final AccessibilityService a11y;
  final VoidCallback onLongPress;

  const _ChatBubble({
    required this.message,
    required this.alter,
    required this.isMe,
    required this.colour,
    required this.a11y,
    required this.onLongPress,
  });

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final date =
        '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) {
    final name = alter?.displayName ?? alter?.name ?? 'Unknown';
    return GestureDetector(
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!isMe) ...[
              Builder(
                builder: (context) {
                  ImageProvider? img;
                  if (alter?.avatarPath != null &&
                      File(alter!.avatarPath!).existsSync()) {
                    img = FileImage(File(alter!.avatarPath!));
                  } else if (alter?.avatarUrl != null &&
                      alter!.avatarUrl!.isNotEmpty) {
                    img = NetworkImage(alter!.avatarUrl!);
                  }
                  return CircleAvatar(
                    radius: 16,
                    backgroundColor: colour,
                    backgroundImage: img is FileImage ? img : null,
                    child: img is NetworkImage
                        ? ClipOval(
                            child: Image(
                              image: img,
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, _e) => Text(
                                name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        : img == null
                        ? Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          )
                        : null,
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 3),
                      child: Text(
                        name,
                        style: TextStyle(
                          color: colour,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isMe
                          ? colour.withValues(alpha: 0.25)
                          : a11y.cardBackground,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: isMe
                            ? const Radius.circular(18)
                            : const Radius.circular(4),
                        bottomRight: isMe
                            ? const Radius.circular(4)
                            : const Radius.circular(18),
                      ),
                      border: isMe
                          ? Border.all(
                              color: colour.withValues(alpha: 0.4),
                              width: 1,
                            )
                          : null,
                    ),
                    child: Text(
                      message.content,
                      style: TextStyle(color: a11y.primaryText, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      _formatTime(message.createdAt),
                      style: TextStyle(color: a11y.secondaryText, fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
