import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'image_crop_screen.dart';

class ImageService {
  static ImageService? _instance;
  static ImageService get instance => _instance ??= ImageService._();
  ImageService._();

  final _picker = ImagePicker();

  /// Picks an image, optionally lets the user crop it (when [context] is
  /// given), then copies the result into [folder] under the app's
  /// documents directory and returns the saved path.
  ///
  /// [cropAspectRatio] locks the crop box to a ratio (e.g. 1.0 for a square
  /// avatar). Pass null for a freeform crop. Ignored if [context] is null.
  Future<String?> pickAndSaveImage(
    String folder, {
    BuildContext? context,
    double? cropAspectRatio,
  }) async {
    final picked = await _picker.pickMedia(
      imageQuality: 100,
    );
    if (picked == null) return null;

    var sourcePath = picked.path;

    if (context != null && context.mounted) {
      final croppedPath = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => ImageCropScreen(
            imagePath: sourcePath,
            aspectRatio: cropAspectRatio,
          ),
        ),
      );
      if (croppedPath == null) return null;
      sourcePath = croppedPath;
    }

    final ext = p.extension(sourcePath).toLowerCase();

    final appDir = await getApplicationDocumentsDirectory();
    final saveDir = Directory(p.join(appDir.path, folder));
    if (!await saveDir.exists()) await saveDir.create(recursive: true);

    final fileName = '${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedFile =
        await File(sourcePath).copy(p.join(saveDir.path, fileName));
    return savedFile.path;
  }

  Future<void> deleteImage(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}