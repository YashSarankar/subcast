import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class FileService {
  Future<String?> saveSrtFile(String content, String fileName) async {
    try {
      // 1. Request Storage Permissions
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          print('Storage permission denied');
          return null;
        }
      }

      // 2. Get Directory
      Directory? baseDir;
      if (Platform.isAndroid) {
        // Try to get external storage Documents folder
        baseDir = Directory('/storage/emulated/0/Documents');
        if (!await baseDir.exists()) {
          baseDir = await getExternalStorageDirectory();
        }
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }

      if (baseDir == null) return null;

      final subCastDir = Directory('${baseDir.path}/SubCast');
      if (!await subCastDir.exists()) {
        await subCastDir.create(recursive: true);
      }

      // 3. Save File
      final filePath = '${subCastDir.path}/$fileName.srt';
      final file = File(filePath);
      await file.writeAsString(content);

      print('File saved successfully at: $filePath');
      return filePath;
    } catch (e) {
      print('Error saving file: $e');
      return null;
    }
  }
}
