import 'dart:io';
import 'package:flutter/material.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';

Future<String?> showLocalImagePickerSheet(
  BuildContext context,
  AccessibilityService a11y,
) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: a11y.cardBackground2,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _LocalImagePickerSheet(a11y: a11y),
  );
}

class _LocalImagePickerSheet extends StatefulWidget {
  final AccessibilityService a11y;
  const _LocalImagePickerSheet({required this.a11y});

  @override
  State<_LocalImagePickerSheet> createState() => _LocalImagePickerSheetState();
}

class _LocalImagePickerSheetState extends State<_LocalImagePickerSheet> {
  List<MarkdownImageInfo>? _images;

  @override
  void initState() {
    super.initState();
    ImageService.instance.listMarkdownImages().then((images) {
      if (mounted) setState(() => _images = images);
    });
  }

  @override
  Widget build(BuildContext context) {
    final a11y = widget.a11y;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose a local image',
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            if (_images == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_images!.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No local images saved yet. Use "New photo" instead.',
                  style: TextStyle(color: a11y.secondaryText),
                ),
              )
            else
              SizedBox(
                height: 320,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _images!.length,
                  itemBuilder: (context, index) {
                    final image = _images![index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.pop(context, image.path),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(image.path),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: a11y.cardBackground,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: a11y.secondaryText,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
