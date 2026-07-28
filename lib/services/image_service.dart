import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ImageService {
  static ImageService? _instance;
  static ImageService get instance => _instance ??= ImageService._();
  ImageService._();

  final _picker = ImagePicker();

  Future<String?> pickAndSaveImage(String folder) async {
    final picked = await _picker.pickMedia(
      imageQuality: 100,
    );
    if (picked == null) return null;

    final sourcePath = picked.path;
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