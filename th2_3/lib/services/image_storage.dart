import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageStorageService {
  final ImagePicker _picker = ImagePicker();

  Future<List<String>> pickMultipleFromGallery() async {
    final images = await _picker.pickMultiImage(imageQuality: 85);
    if (images.isEmpty) return <String>[];
    return savePickedFiles(images);
  }

  Future<String?> takePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (photo == null) return null;
    final paths = await savePickedFiles(<XFile>[photo]);
    return paths.isEmpty ? null : paths.first;
  }

  Future<List<String>> savePickedFiles(List<XFile> files) async {
    final dir = await _imagesDir();
    final List<String> saved = <String>[];
    for (final file in files) {
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
      final File dest = File(p.join(dir.path, fileName));
      await File(file.path).copy(dest.path);
      saved.add(dest.path);
    }
    return saved;
  }

  Future<void> deleteByPaths(List<String> imagePaths) async {
    for (final path in imagePaths) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<Directory> _imagesDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, 'images'));
    if (!(await dir.exists())) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}


