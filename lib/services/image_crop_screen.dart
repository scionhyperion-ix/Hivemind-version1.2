import 'dart:io';
import 'dart:typed_data';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Image Crop Screen — full-screen pinch-to-zoom / pan / rotate crop tool,
// shown after picking an avatar or banner image, before it's saved.
// ══════════════════════════════════════════════════════════════════════════════

class ImageCropScreen extends StatefulWidget {
  final String imagePath;

  /// Fixed aspect ratio (width / height) for the crop box.
  /// Pass null to allow a freeform crop rectangle.
  final double? aspectRatio;

  const ImageCropScreen({
    super.key,
    required this.imagePath,
    this.aspectRatio,
  });

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  final ImageEditorController _controller = ImageEditorController();
  bool _isSaving = false;

  Future<void> _done() async {
    final state = _controller.state;
    if (state == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final Rect? cropRect = _controller.getCropRect();
      final EditActionDetails? action = state.editAction;

      final job = _CropJob(
        data: state.rawImageData,
        left: cropRect?.left ?? 0,
        top: cropRect?.top ?? 0,
        width: cropRect?.width ?? 0,
        height: cropRect?.height ?? 0,
        needCrop: cropRect != null && (action?.needCrop ?? true),
        hasRotate: action?.hasRotateDegrees ?? false,
        rotateDegrees:
            (action?.hasRotateDegrees ?? false) ? action!.rotateDegrees : 0,
        flipY: action?.flipY ?? false,
      );

      final croppedBytes = await compute(_cropAndEncode, job);
      if (croppedBytes == null) {
        if (mounted) Navigator.pop(context);
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final fileName = 'crop_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(p.join(tempDir.path, fileName));
      await file.writeAsBytes(croppedBytes);

      if (mounted) Navigator.pop(context, file.path);
    } catch (_) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Cancel',
        ),
        title: const Text('Crop Image', style: TextStyle(color: Colors.white)),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check, color: Colors.white),
              onPressed: _done,
              tooltip: 'Done',
            ),
        ],
      ),
      body: Center(
        child: ExtendedImage.file(
          File(widget.imagePath),
          cacheRawData: true,
          fit: BoxFit.contain,
          mode: ExtendedImageMode.editor,
          initEditorConfigHandler: (state) => EditorConfig(
            maxScale: 8.0,
            cropRectPadding: const EdgeInsets.all(20.0),
            hitTestSize: 20.0,
            cropAspectRatio: widget.aspectRatio,
            initCropRectType: InitCropRectType.layoutRect,
            controller: _controller,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.rotate_left, color: Colors.white),
                tooltip: 'Rotate left',
                onPressed: () => _controller.rotate(degree: -90),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: 'Reset',
                onPressed: () => _controller.reset(),
              ),
              IconButton(
                icon: const Icon(Icons.rotate_right, color: Colors.white),
                tooltip: 'Rotate right',
                onPressed: () => _controller.rotate(degree: 90),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plain-data bundle so the crop/rotate/encode work can run on a background
/// isolate via [compute] without blocking the UI thread on large images.
class _CropJob {
  final Uint8List data;
  final double left;
  final double top;
  final double width;
  final double height;
  final bool needCrop;
  final bool hasRotate;
  final double rotateDegrees;
  final bool flipY;

  const _CropJob({
    required this.data,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.needCrop,
    required this.hasRotate,
    required this.rotateDegrees,
    required this.flipY,
  });
}

Uint8List? _cropAndEncode(_CropJob job) {
  img.Image? image = img.decodeImage(job.data);
  if (image == null) return null;

  // Clear any EXIF rotation so the crop rect (measured against the
  // displayed orientation) lines up with the pixel data.
  image = img.bakeOrientation(image);

  if (job.hasRotate) {
    image = img.copyRotate(image, angle: job.rotateDegrees);
  }
  if (job.flipY) {
    image = img.flip(image, direction: img.FlipDirection.horizontal);
  }
  if (job.needCrop && job.width > 0 && job.height > 0) {
    final x = job.left.toInt().clamp(0, image.width - 1);
    final y = job.top.toInt().clamp(0, image.height - 1);
    final w = job.width.toInt().clamp(1, image.width - x);
    final h = job.height.toInt().clamp(1, image.height - y);
    image = img.copyCrop(image, x: x, y: y, width: w, height: h);
  }

  return Uint8List.fromList(img.encodeJpg(image, quality: 92));
}
