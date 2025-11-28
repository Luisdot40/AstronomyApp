import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StorageService {
  static Future<String> appMediaDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(p.join(dir.path, 'media'));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir.path;
  }

  static Future<String> saveFileCopy(File src) async {
    final folder = await appMediaDir();
    final fileName = p.basename(src.path);
    final target = File(p.join(folder, '${DateTime.now().millisecondsSinceEpoch}_$fileName'));
    final saved = await src.copy(target.path);
    return saved.path;
  }

  static Future<void> wipeMedia() async {
    final folder = await appMediaDir();
    final dir = Directory(folder);
    if (await dir.exists()) {
      await for (final f in dir.list()) {
        try { await f.delete(recursive: true); } catch (_) {}
      }
    }
  }
}
