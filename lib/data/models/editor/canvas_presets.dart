import 'canvas_config.dart';

class CanvasPreset {
  final String name;
  final double width;
  final double height;
  final String description;

  const CanvasPreset({
    required this.name,
    required this.width,
    required this.height,
    required this.description,
  });

  CanvasConfig toConfig({int pageCount = 1}) {
    return CanvasConfig(
      width: width,
      height: height,
      pageCount: pageCount,
    );
  }

  static const List<CanvasPreset> playStorePresets = [
    CanvasPreset(
      name: 'Android Phone',
      width: 1080,
      height: 2400,
      description: 'Standard 20:9 ratio (e.g. Pixel 7)',
    ),
    CanvasPreset(
      name: 'Android Phone (Legacy)',
      width: 1080,
      height: 1920,
      description: 'Classic 16:9 ratio',
    ),
    CanvasPreset(
      name: '7" Tablet',
      width: 1200,
      height: 1920,
      description: 'Required for Play Store Tablet presence',
    ),
    CanvasPreset(
      name: '10" Tablet',
      width: 2048,
      height: 2732,
      description: 'High-res tablet (Large screens)',
    ),
    CanvasPreset(
      name: 'Feature Graphic',
      width: 1024,
      height: 500,
      description: 'Store listing header image',
    ),
  ];
}
