import 'dart:async';
import 'package:flutter/foundation.dart';

class WebExporter {
  static Future<void> saveFile(Uint8List bytes, String fileName) async {
    // No-op on non-web
    throw UnsupportedError('WebExporter is only for web');
  }
}
