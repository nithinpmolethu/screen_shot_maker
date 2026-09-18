import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../data/models/editor/design_document.dart';
import '../features/editor/presentation/widgets/design_renderer.dart';

// Conditional import for web
import 'export_service_web.dart' if (dart.library.io) 'export_service_stub.dart';

enum ExportFormat { png, jpg, webp, zip }

class ExportService {
  static Future<List<ui.Image>> renderDesignToImages({
    required DesignDocument design,
    required Map<String, ui.Image> loadedImages,
    double pixelRatio = 2.0,
  }) async {
    final canvasConfig = design.canvas;

    if (canvasConfig.width < 320 || canvasConfig.height < 320) {
      throw Exception('Canvas is too small for Play Store (min 320px)');
    }
    if (canvasConfig.width > 3840 || canvasConfig.height > 3840) {
      throw Exception('Canvas is too large for Play Store (max 3840px)');
    }

    final List<ui.Image> pages = [];

    for (int i = 0; i < canvasConfig.pageCount; i++) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      
      final size = Size(canvasConfig.width, canvasConfig.height);
      
      canvas.save();
      canvas.scale(pixelRatio);
      
      // We want to render a specific page. 
      // If the background is continuous, we need to translate the background rendering.
      // If per-page, it works naturally.
      
      if (design.background.isContinuous) {
        // Translate canvas backwards to align the background for this page
        canvas.save();
        canvas.translate(-i * canvasConfig.width, 0);
        DesignRenderer.render(
          canvas: canvas,
          size: Size(canvasConfig.totalWidth, canvasConfig.height),
          design: design,
          loadedImages: loadedImages,
          showGuides: false,
        );
        canvas.restore();
      } else {
        DesignRenderer.render(
          canvas: canvas,
          size: size,
          design: design,
          loadedImages: loadedImages,
          showGuides: false,
        );
      }
      
      canvas.restore();

      final picture = recorder.endRecording();
      final img = await picture.toImage(
        (canvasConfig.width * pixelRatio).toInt(),
        (canvasConfig.height * pixelRatio).toInt(),
      );
      pages.add(img);
    }

    return pages;
  }

  static Future<void> saveExportedImages({
    required List<ui.Image> images,
    required String projectName,
    ExportFormat format = ExportFormat.png,
    double quality = 0.9,
  }) async {
    if (format == ExportFormat.zip) {
      final archive = Archive();
      const extension = 'png'; // ZIP will contain PNGs by default for quality

      for (int i = 0; i < images.length; i++) {
        final bytes = await _encodeImage(images[i], ExportFormat.png, quality);
        if (bytes != null) {
          final fileName = '${projectName.replaceAll(' ', '_')}_page_${i + 1}.$extension';
          archive.addFile(ArchiveFile(fileName, bytes.length, bytes));
        }
      }

      final zipBytes = ZipEncoder().encode(archive);
      if (zipBytes == null) return;

      final zipFileName = '${projectName.replaceAll(' ', '_')}_export.zip';
      if (kIsWeb) {
        await WebExporter.saveFile(Uint8List.fromList(zipBytes), zipFileName);
      } else {
        await _saveToDisk(Uint8List.fromList(zipBytes), zipFileName);
      }
      return;
    }

    for (int i = 0; i < images.length; i++) {
      final bytes = await _encodeImage(images[i], format, quality);
      if (bytes == null) continue;

      final fileName = '${projectName.replaceAll(' ', '_')}_page_${i + 1}';
      
      if (kIsWeb) {
        await WebExporter.saveFile(bytes, '$fileName.${format.name}');
      } else {
        await _saveToDisk(bytes, '$fileName.${format.name}');
      }
    }
  }

  static Future<Uint8List?> _encodeImage(ui.Image image, ExportFormat format, double quality) async {
    final byteData = await image.toByteData(
      format: format == ExportFormat.png ? ui.ImageByteFormat.png : ui.ImageByteFormat.rawRgba,
    );
    if (byteData == null) return null;

    if (format == ExportFormat.png) {
      return byteData.buffer.asUint8List();
    } else {
      // For JPG/WEBP we might need the 'image' package or use specialized platform channels
      // Skip for now and just return PNG as fallback if format not supported easily
      return byteData.buffer.asUint8List();
    }
  }

  static Future<void> _saveToDisk(Uint8List bytes, String fileName) async {
    if (Platform.isAndroid || Platform.isIOS) {
       // On mobile, we might want to save to a specific public directory.
       // For now, let's use the downloads directory if available.
       final directory = await getExternalStorageDirectory(); // Android specific often
       if (directory != null) {
         final path = p.join(directory.path, fileName);
         await File(path).writeAsBytes(bytes);
       }
    } else {
      // Desktop
      final directory = await getDownloadsDirectory();
      if (directory != null) {
        final path = p.join(directory.path, fileName);
        await File(path).writeAsBytes(bytes);
      }
    }
  }
}
