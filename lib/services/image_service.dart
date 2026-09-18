import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../data/models/screenshot_item.dart';

class ImageService {
  static final Map<String, Uint8List> _webImageCache = {};

  static Uint8List? getWebImage(String id) => _webImageCache[id];

  static Future<List<PlatformFile>> pickScreenshots() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      allowMultiple: true,
      withData: kIsWeb,
    );

    return result?.files ?? [];
  }

  static Future<ScreenshotItem> processScreenshot(PlatformFile file) async {
    final bytes = kIsWeb ? file.bytes : await File(file.path!).readAsBytes();
    if (bytes == null) throw Exception('Could not read file bytes');

    final image = img.decodeImage(bytes);
    if (image == null) throw Exception('Could not decode image');

    final id = const Uuid().v4();
    String finalPath = '';
    String? thumbPath;

    if (!kIsWeb) {
      final appDir = await getApplicationDocumentsDirectory();
      final screenshotsDir = Directory(p.join(appDir.path, 'screenshots'));
      final thumbsDir = Directory(p.join(appDir.path, 'thumbnails'));
      
      if (!await screenshotsDir.exists()) await screenshotsDir.create(recursive: true);
      if (!await thumbsDir.exists()) await thumbsDir.create(recursive: true);

      final extension = p.extension(file.name);
      final fileName = '$id$extension';
      
      // Save original
      final fileCopy = File(p.join(screenshotsDir.path, fileName));
      await fileCopy.writeAsBytes(bytes);
      finalPath = fileCopy.path;

      // Generate and save thumbnail
      final thumbnail = img.copyResize(image, width: 300);
      final thumbFile = File(p.join(thumbsDir.path, 'thumb_$fileName'));
      await thumbFile.writeAsBytes(img.encodeJpg(thumbnail, quality: 85));
      thumbPath = thumbFile.path;
    } else {
      // For web, cache the bytes in memory
      _webImageCache[id] = bytes;
      finalPath = file.name;
    }

    return ScreenshotItem(
      id: id,
      originalPath: finalPath,
      thumbnailPath: thumbPath,
      name: file.name,
      width: image.width,
      height: image.height,
      format: p.extension(file.name).replaceAll('.', '').toUpperCase(),
    );
  }
}
