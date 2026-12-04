import 'dart:io';
import 'package:gif/gif.dart';
import 'package:flutter/material.dart';
import '../widgets/markdown_renderer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';
import '../widgets/colour_picker.dart';
import '../widgets/text_template_picker.dart';
import '../services/url_resolver_service.dart';

class SystemProfilePage extends StatefulWidget {
  const SystemProfilePage({super.key});

  @override
  State<SystemProfilePage> createState() => _SystemProfilePageState();
}

class _SystemProfilePageState extends State<SystemProfilePage>
    with TickerProviderStateMixin {
  static const _kName = 'sys_name';
  static const _kUsername = 'sys_username';
  static const _kPronouns = 'sys_pronouns';
  static const _kDescription = 'sys_description';
  static const _kAvatar = 'sys_avatar_path';
  static const _kBanner = 'sys_banner_path';
  static const _kAccent = 'sys_accent_color';
  static const _kCreated = 'sys_created_date';

  bool _editing = false;
  bool _loading = true;

  String _name = '';
  String _username = '';
  String _pronouns = '';
  String _description = '';
  String? _avatarPath;
  String? _bannerPath;
  Color? _accent;
  late DateTime _createdDate;

  late TextEditingController _nameCtrl;
  late TextEditingController _usernameCtrl;
  late TextEditingController _pronounsCtrl;
  late TextEditingController _descCtrl;

  String? _editAvatarPath;
  String? _editBannerPath;
  Color? _editAccent;

  final Map<String, GifController> _gifControllers = {};

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _usernameCtrl = TextEditingController();
    _pronounsCtrl = TextEditingController();
    _descCtrl = TextEditingController();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _pronounsCtrl.dispose();
    _descCtrl.dispose();
    for (final c in _gifControllers.values) c.dispose();
    super.dispose();
  }

  Widget _buildImage(
    String path, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    if (path.toLowerCase().endsWith('.gif')) {
      final controller = _gifControllers.putIfAbsent(
        path,
        () => GifController(vsync: this),
      );
      return Gif(
        image: FileImage(File(path)),
        controller: controller,
        autostart: Autostart.loop,
        fit: fit,
        width: width,
        height: height,
        placeholder: (context) => const SizedBox(),
      );
    }
    return Image.file(
      File(path),
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
    );
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final createdMs = prefs.getInt(_kCreated);
    setState(() {
      _name = prefs.getString(_kName) ?? '';
      _username = prefs.getString(_kUsername) ?? '';
      _pronouns = prefs.getString(_kPronouns) ?? '';
      _description = prefs.getString(_kDescription) ?? '';
      _avatarPath = prefs.getString(_kAvatar);
      _bannerPath = prefs.getString(_kBanner);
      final accentInt = prefs.getInt(_kAccent);
      _accent = accentInt != null ? Color(accentInt) : null;
      _createdDate = createdMs != null
          ? DateTime.fromMillisecondsSinceEpoch(createdMs)
          : DateTime.now();
      if (createdMs == null) {
        prefs.setInt(_kCreated, _createdDate.millisecondsSinceEpoch);
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, _nameCtrl.text.trim());
    await prefs.setString(_kUsername, _usernameCtrl.text.trim());
    await prefs.setString(_kPronouns, _pronounsCtrl.text.trim());
    await prefs.setString(_kDescription, _descCtrl.text.trim());
    if (_editAvatarPath != null)
      await prefs.setString(_kAvatar, _editAvatarPath!);
    if (_editBannerPath != null) {
      await prefs.setString(_kBanner, _editBannerPath!);
    } else if (_bannerPath == null) {
      await prefs.remove(_kBanner);
    }
    if (_editAccent != null) await prefs.setInt(_kAccent, _editAccent!.value);

    setState(() {
      _name = _nameCtrl.text.trim();
      _username = _usernameCtrl.text.trim();
      _pronouns = _pronounsCtrl.text.trim();
      _description = _descCtrl.text.trim();
      if (_editAvatarPath != null) _avatarPath = _editAvatarPath;
      if (_editBannerPath != null) _bannerPath = _editBannerPath;
      if (_editAccent != null) _accent = _editAccent;
      _editing = false;
    });
  }

  void _startEditing() {
    _nameCtrl.text = _name;
    _usernameCtrl.text = _username;
    _pronounsCtrl.text = _pronouns;
    _descCtrl.text = _description;
    _editAvatarPath = _avatarPath;
    _editBannerPath = _bannerPath;
    _editAccent = _accent;
    setState(() => _editing = true);
  }

  void _cancelEditing() => setState(() => _editing = false);

  Future<void> _showImageSourceSheet({
    required Future<void> Function() onGallery,
    required Future<void> Function(String url) onUrl,
  }) async {
    if (!mounted) return;
    final a11y = context.read<AccessibilityService>();
    await showModalBottomSheet(
      context: context,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) => _SystemImageSourceSheet(
        colour: (_editAccent ?? _accent) ?? a11y.primaryColor,
        onGallery: onGallery,
        onUrl: onUrl,
      ),
    );
  }

  Future<void> _pickImage({required bool isBanner}) async {
    await _showImageSourceSheet(
      onGallery: () async {
        final path = await ImageService.instance.pickAndSaveImage(
          isBanner ? 'banners' : 'avatars',
          context: context,
          cropAspectRatio: isBanner ? 3.0 : 1.0,
        );
        if (path != null) {
          setState(() {
            if (isBanner)
              _editBannerPath = path;
            else
              _editAvatarPath = path;
          });
        }
      },
      onUrl: (url) async {
        setState(() {
          if (isBanner) {
            _editBannerPath = url;
          } else {
            _editAvatarPath = url;
          }
        });
      },
    );
  }

  Future<void> _showColourPicker() async {
    const presets = [
      Color(0xFF9B59B6),
      Color(0xFF6C3483),
      Color(0xFF2980B9),
      Color(0xFF1ABC9C),
      Color(0xFF27AE60),
      Color(0xFFE74C3C),
      Color(0xFFE67E22),
      Color(0xFFF39C12),
      Color(0xFFEC407A),
      Color(0xFF5C6BC0),
      Color(0xFF00ACC1),
      Color(0xFF8D6E63),
    ];
    final picked = await showCustomColourPicker(
      context,
      currentColour:
          _editAccent ?? context.read<AccessibilityService>().primaryColor,
      presets: presets,
    );
    if (picked != null) setState(() => _editAccent = picked);
  }

  String _formatDate(DateTime d) => '${d.day} ${_monthName(d.month)} ${d.year}';
  String _monthName(int m) => const [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][m];

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    if (_loading) {
      return Scaffold(
        backgroundColor: a11y.scaffoldBackground,
        body: Center(
          child: CircularProgressIndicator(color: a11y.primaryColor),
        ),
      );
    }

    final currentAccent =
        (_editing ? _editAccent : _accent) ?? a11y.primaryColor;
    final currentAvatar = _editing ? _editAvatarPath : _avatarPath;
    final currentBanner = _editing ? _editBannerPath : _bannerPath;
    final hasAvatar = currentAvatar != null && File(currentAvatar).existsSync();
    final hasBanner = currentBanner != null && File(currentBanner).existsSync();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: a11y.cardBackground2,
            iconTheme: IconThemeData(color: a11y.primaryText),
            actions: [
              if (!_editing)
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: currentAccent),
                  onPressed: _startEditing,
                  tooltip: 'Edit Profile',
                )
              else ...[
                TextButton(
                  onPressed: _cancelEditing,
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                ),
                TextButton(
                  onPressed: _save,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: currentAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Banner — GIF-aware
                  hasBanner
                      ? _buildImage(currentBanner, fit: BoxFit.cover)
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                currentAccent.withValues(alpha: 0.6),
                                currentAccent.withValues(alpha: 0.2),
                                a11y.cardBackground2,
                              ],
                            ),
                          ),
                        ),
                  if (_editing)
                    Positioned(
                      bottom: 88,
                      right: 16,
                      child: Row(
                        children: [
                          if (_editBannerPath != null || _bannerPath != null)
                            ElevatedButton.icon(
                              onPressed: () => setState(() {
                                _editBannerPath = null;
                                _bannerPath = null;
                              }),
                              icon: const Icon(
                                Icons.hide_image_outlined,
                                size: 16,
                              ),
                              label: const Text('Remove'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black54,
                                foregroundColor: Colors.white,
                                textStyle: const TextStyle(fontSize: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          if (_editBannerPath != null || _bannerPath != null)
                            const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () => _pickImage(isBanner: true),
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 16,
                            ),
                            label: const Text('Change Banner'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(fontSize: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 80,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, a11y.scaffoldBackground],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: _editing
                            ? () => _pickImage(isBanner: false)
                            : null,
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: a11y.cardBackground,
                            border: Border.all(
                              color: a11y.scaffoldBackground,
                              width: 4,
                            ),
                          ),
                          child: ClipOval(
                            child: hasAvatar
                                ? _buildImage(
                                    currentAvatar,
                                    fit: BoxFit.cover,
                                    width: 88,
                                    height: 88,
                                  )
                                : Container(
                                    color: currentAccent.withValues(alpha: 0.2),
                                    child: Icon(
                                      Icons.person_outline,
                                      color: currentAccent,
                                      size: 40,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      if (_editing) ...[
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SmallEditButton(
                              label: 'Change avatar',
                              icon: Icons.photo_camera_outlined,
                              accent: currentAccent,
                              onTap: () => _pickImage(isBanner: false),
                            ),
                            const SizedBox(height: 6),
                            _SmallEditButton(
                              label: 'Accent colour',
                              icon: Icons.palette_outlined,
                              accent: currentAccent,
                              onTap: _showColourPicker,
                            ),
                          ],
                        ),
                      ] else ...[
                        const Spacer(),
                        Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: currentAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (_editing)
                    _EditField(
                      controller: _nameCtrl,
                      label: 'System Name',
                      accent: currentAccent,
                    )
                  else
                    Text(
                      _name.isNotEmpty ? _name : 'Unnamed System',
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                  const SizedBox(height: 6),

                  if (_editing) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _EditField(
                            controller: _usernameCtrl,
                            label: 'Username',
                            accent: currentAccent,
                            prefixText: '@',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _EditField(
                            controller: _pronounsCtrl,
                            label: 'Pronouns',
                            accent: currentAccent,
                          ),
                        ),
                      ],
                    ),
                  ] else
                    Row(
                      children: [
                        if (_username.isNotEmpty) ...[
                          Text(
                            '@$_username',
                            style: TextStyle(
                              color: currentAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_pronouns.isNotEmpty)
                            Text(
                              '  ·  ',
                              style: TextStyle(color: a11y.secondaryText),
                            ),
                        ],
                        if (_pronouns.isNotEmpty)
                          Text(
                            _pronouns,
                            style: TextStyle(
                              color: a11y.accentText,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: a11y.secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'System since ${_formatDate(_createdDate)}',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Divider(color: a11y.cardBackground, height: 1),
                  const SizedBox(height: 24),

                  Text(
                    'About',
                    style: TextStyle(
                      color: currentAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_editing)
                    _EditField(
                      controller: _descCtrl,
                      label: 'Description (Markdown supported)',
                      accent: currentAccent,
                      maxLines: 8,
                      showTemplateButton: true,
                    )
                  else if (_description.isNotEmpty)
                    MdRenderer(
                      data: _description,
                      accentOverride: currentAccent,
                    )
                  else
                    Text(
                      'No description yet.',
                      style: TextStyle(
                        color: a11y.secondaryText,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final Color accent;
  final int maxLines;
  final String? prefixText;
  final bool showTemplateButton;

  const _EditField({
    required this.controller,
    required this.label,
    required this.accent,
    this.maxLines = 1,
    this.prefixText,
    this.showTemplateButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final field = TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: a11y.primaryText),
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefixText,
        prefixStyle: TextStyle(color: accent),
        labelStyle: TextStyle(color: a11y.secondaryText),
        filled: true,
        fillColor: a11y.cardBackground2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent),
        ),
      ),
    );

    if (!showTemplateButton) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        UseTemplateButton(controller: controller, colour: accent),
        const SizedBox(height: 4),
        field,
      ],
    );
  }
}

class _SmallEditButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _SmallEditButton({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: accent, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: accent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SystemImageSourceSheet extends StatefulWidget {
  final Future<void> Function() onGallery;
  final Future<void> Function(String url) onUrl;
  final Color colour;

  const _SystemImageSourceSheet({
    required this.onGallery,
    required this.onUrl,
    required this.colour,
  });

  @override
  State<_SystemImageSourceSheet> createState() =>
      _SystemImageSourceSheetState();
}

class _SystemImageSourceSheetState extends State<_SystemImageSourceSheet> {
  final _urlController = TextEditingController();
  bool _isResolving = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = widget.colour;
    return Padding(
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
            'Set Image',
            style: TextStyle(
              color: a11y.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colour.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.photo_library_outlined, color: colour),
            ),
            title: Text(
              'Choose from gallery',
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Supports GIF, PNG, JPG',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12),
            ),
            onTap: () async {
              Navigator.pop(context);
              await widget.onGallery();
            },
          ),
          Divider(color: a11y.dividerColor),
          const SizedBox(height: 4),
          Text(
            'Or paste any image URL or share link',
            style: TextStyle(color: a11y.secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            'Pinterest, Tumblr, short links all work!',
            style: TextStyle(color: a11y.secondaryText, fontSize: 11),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            style: TextStyle(color: a11y.primaryText),
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: 'https://pin.it/... or any image link',
              hintStyle: TextStyle(color: a11y.secondaryText),
              filled: true,
              fillColor: a11y.inputFill,
              prefixIcon: Icon(Icons.link, color: colour, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colour),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isResolving
                  ? null
                  : () async {
                      final raw = _urlController.text.trim();
                      if (raw.isEmpty) return;
                      setState(() => _isResolving = true);
                      final resolved = await UrlResolverService.instance
                          .resolve(raw);
                      if (mounted) Navigator.pop(context);
                      await widget.onUrl(resolved);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: colour,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isResolving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Use URL',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
