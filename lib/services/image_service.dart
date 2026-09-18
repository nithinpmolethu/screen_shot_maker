import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../data/models/screenshot_item.dart';

class ImageService {
  static final Map<String, Uint8List> _webImageCache = {};
  static final Map<String, ui.Image> _uiImageCache = {};

  static Uint8List? getWebImage(String id) => _webImageCache[id];

  static Future<ui.Image> loadUiImage(String path, {String? id}) async {
    if (id != null && _uiImageCache.containsKey(id)) {
      return _uiImageCache[id]!;
    }

    final Uint8List bytes;
    if (kIsWeb) {
      bytes = _webImageCache[id] ?? Uint8List(0);
      if (bytes.isEmpty) throw Exception('Image not found in web cache');
    } else {
      bytes = await File(path).readAsBytes();
    }

    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;

    if (id != null) {
      _uiImageCache[id] = image;
    }
    return image;
  }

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
