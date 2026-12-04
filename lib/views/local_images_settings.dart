import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';

class LocalImagesSettingsPage extends StatefulWidget {
  const LocalImagesSettingsPage({super.key});

  @override
  State<LocalImagesSettingsPage> createState() =>
      _LocalImagesSettingsPageState();
}

class _LocalImagesSettingsPageState extends State<LocalImagesSettingsPage> {
  List<MarkdownImageInfo>? _images;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final images = await ImageService.instance.listMarkdownImages();
    if (!mounted) return;
    setState(() {
      _images = images;
      _loading = false;
    });
  }

  int get _totalBytes => _images?.fold<int>(0, (sum, i) => sum + i.bytes) ?? 0;

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  Future<void> _confirmDelete(
    AccessibilityService a11y,
    MarkdownImageInfo image,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Delete image?', style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'This frees up the slot, but anywhere this image was inserted '
          'will show as missing afterwards.',
          style: TextStyle(color: a11y.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFFF6B6B)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ImageService.instance.deleteMarkdownImage(image.path);
    _load();
  }

  Future<void> _addImage() async {
    final result = await ImageService.instance.pickAndSaveMarkdownImage();
    if (!mounted || result.isCancelled) return;
    if (result.error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error!)));
      return;
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final count = _images?.length ?? 0;
    final max = ImageService.maxMarkdownImageCount;

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Local Images')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addImage,
        backgroundColor: a11y.primaryColor,
        child: const Icon(
          Icons.add_photo_alternate_outlined,
          color: Colors.white,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: a11y.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: a11y.primaryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.image_outlined,
                            color: a11y.primaryColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$count / $max slots used',
                                style: TextStyle(
                                  color: a11y.primaryText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_formatBytes(_totalBytes)} used on this '
                                'device',
                                style: TextStyle(
                                  color: a11y.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Images inserted into journal entries, alter bios, '
                      'and other markdown fields are saved here, on your '
                      'device. Each is capped at '
                      '${ImageService.maxMarkdownImageBytes ~/ (1024 * 1024)}'
                      'MB, with up to $max stored locally.',
                      style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (count == 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No local images yet.',
                          style: TextStyle(color: a11y.secondaryText),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.85,
                          ),
                      itemCount: count,
                      itemBuilder: (context, index) {
                        final image = _images![index];
                        return _ImageTile(
                          image: image,
                          a11y: a11y,
                          formatBytes: _formatBytes,
                          onDelete: () => _confirmDelete(a11y, image),
                        );
                      },
                    ),
                  const SizedBox(height: 72),
                ],
              ),
            ),
    );
  }
}

class _ImageTile extends StatelessWidget {
  final MarkdownImageInfo image;
  final AccessibilityService a11y;
  final String Function(int) formatBytes;
  final VoidCallback onDelete;

  const _ImageTile({
    required this.image,
    required this.a11y,
    required this.formatBytes,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.expand(
                  child: Image.file(
                    File(image.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: a11y.cardBackground2,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: a11y.secondaryText,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          formatBytes(image.bytes),
          style: TextStyle(color: a11y.secondaryText, fontSize: 11),
        ),
      ],
    );
  }
}
