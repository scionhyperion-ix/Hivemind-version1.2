import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:image/image.dart' as img;
import 'package:pointycastle/export.dart';
import 'image_crop_screen.dart';

class MarkdownImageResult {
  final String? path;
  final String? error;
  const MarkdownImageResult._({this.path, this.error});

  factory MarkdownImageResult.success(String path) =>
      MarkdownImageResult._(path: path);
  factory MarkdownImageResult.error(String message) =>
      MarkdownImageResult._(error: message);
  factory MarkdownImageResult.cancelled() => const MarkdownImageResult._();

  bool get isCancelled => path == null && error == null;
}

class MarkdownImageInfo {
  final String path;
  final int bytes;
  final DateTime modified;
  const MarkdownImageInfo({
    required this.path,
    required this.bytes,
    required this.modified,
  });
}

class ImageService {
  static ImageService? _instance;
  static ImageService get instance => _instance ??= ImageService._();
  ImageService._();

  final _picker = ImagePicker();

  static const String markdownImagesFolder = 'markdown_images';
  static const int maxMarkdownImageCount = 50;
  static const int maxMarkdownImageBytes = 15 * 1024 * 1024;
  static const int _maxDimension = 1600;
  static const int _jpegQuality = 85;

  Future<Directory> _markdownImagesDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, markdownImagesFolder));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<int> markdownImageCount() async {
    final dir = await _markdownImagesDir();
    var count = 0;
    await for (final entity in dir.list()) {
      if (entity is File) count++;
    }
    return count;
  }

  Future<List<MarkdownImageInfo>> listMarkdownImages() async {
    final dir = await _markdownImagesDir();
    final infos = <MarkdownImageInfo>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final stat = await entity.stat();
      infos.add(
        MarkdownImageInfo(
          path: entity.path,
          bytes: stat.size,
          modified: stat.modified,
        ),
      );
    }
    infos.sort((a, b) => b.modified.compareTo(a.modified));
    return infos;
  }

  Future<MarkdownImageResult> pickAndSaveMarkdownImage() async {
    final picked = await _picker.pickMedia(imageQuality: 100);
    if (picked == null) return MarkdownImageResult.cancelled();
    return saveMarkdownImageFile(File(picked.path));
  }

  Future<MarkdownImageResult> saveMarkdownImageFile(File sourceFile) async {
    final sizeBytes = await sourceFile.length();
    if (sizeBytes > maxMarkdownImageBytes) {
      final mb = (sizeBytes / (1024 * 1024)).toStringAsFixed(1);
      return MarkdownImageResult.error(
        'That image is ${mb}MB — the local limit is '
        '${maxMarkdownImageBytes ~/ (1024 * 1024)}MB per image.',
      );
    }

    final bytes = await sourceFile.readAsBytes();
    final hash = _sha256Hex(bytes);

    final existing = await _findByHash(hash);
    if (existing != null) return MarkdownImageResult.success(existing);

    final currentCount = await markdownImageCount();
    if (currentCount >= maxMarkdownImageCount) {
      return MarkdownImageResult.error(
        "You've used all $maxMarkdownImageCount local image slots. "
        'Delete an existing image, or use online storage once available.',
      );
    }

    try {
      final savedPath = await _resizeAndSave(bytes, hash, sourceFile.path);
      return MarkdownImageResult.success(savedPath);
    } catch (_) {
      return MarkdownImageResult.error('Couldn\'t process that image.');
    }
  }

  String _sha256Hex(List<int> bytes) {
    final digest = SHA256Digest();
    final input = Uint8List.fromList(bytes);
    final output = Uint8List(32);
    digest.update(input, 0, input.length);
    digest.doFinal(output, 0);
    return output.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<String?> _findByHash(String hash) async {
    final dir = await _markdownImagesDir();
    await for (final entity in dir.list()) {
      if (entity is File && p.basenameWithoutExtension(entity.path) == hash) {
        return entity.path;
      }
    }
    return null;
  }

  Future<String> _resizeAndSave(
    List<int> sourceBytes,
    String hash,
    String originalPath,
  ) async {
    final decoded = img.decodeImage(Uint8List.fromList(sourceBytes));
    final dir = await _markdownImagesDir();

    if (decoded == null) {
      final ext = p.extension(originalPath);
      final fallback = File(p.join(dir.path, '$hash$ext'));
      await fallback.writeAsBytes(sourceBytes);
      return fallback.path;
    }

    var resized = decoded;
    if (decoded.width > _maxDimension || decoded.height > _maxDimension) {
      resized = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: _maxDimension)
          : img.copyResize(decoded, height: _maxDimension);
    }

    final encoded = img.encodeJpg(resized, quality: _jpegQuality);
    final savedFile = File(p.join(dir.path, '$hash.jpg'));
    await savedFile.writeAsBytes(encoded);
    return savedFile.path;
  }

  Future<void> deleteMarkdownImage(String? path) => deleteImage(path);

  Future<String?> pickAndSaveImage(
    String folder, {
    BuildContext? context,
    double? cropAspectRatio,
  }) async {
    final picked = await _picker.pickMedia(imageQuality: 100);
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
    final savedFile = await File(
      sourcePath,
    ).copy(p.join(saveDir.path, fileName));
    return savedFile.path;
  }

  Future<void> deleteImage(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
