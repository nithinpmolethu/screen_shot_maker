import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/editor/design_element.dart';
import '../../../../data/models/screenshot_project.dart';
import '../../../../data/models/styling/background_config.dart';
import '../../../../services/image_service.dart';
import '../../providers/editor_provider.dart';
import '../../../projects/providers/projects_provider.dart';

class CanvasPreview extends ConsumerStatefulWidget {
  final ScreenshotProject project;

  const CanvasPreview({super.key, required this.project});

  @override
  ConsumerState<CanvasPreview> createState() => _CanvasPreviewState();
}

class _CanvasPreviewState extends ConsumerState<CanvasPreview> {
  final Map<String, ui.Image> _loadedImages = {};

  @override
  void initState() {
    super.initState();
    _loadAllImages();
  }

  @override
  void didUpdateWidget(CanvasPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.design.elements != widget.project.design.elements) {
      _loadAllImages();
    }
  }

  Future<void> _loadAllImages() async {
    final elements = widget.project.design.elements;
    for (final element in elements) {
      String? screenshotId;

      if (element is ScreenshotElement) {
        screenshotId = element.screenshotId;
      } else if (element is DeviceElement) {
        screenshotId = element.screenshotId;
      }

      if (screenshotId != null && !_loadedImages.containsKey(screenshotId)) {
        try {
          final screenshot = widget.project.screenshots.firstWhere((s) => s.id == screenshotId);
          final image = await ImageService.loadUiImage(screenshot.originalPath, id: screenshotId);
          if (mounted) {
            setState(() {
              _loadedImages[screenshotId!] = image;
            });
          }
        } catch (e) {
          debugPrint('Error loading image $screenshotId: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedId = ref.watch(editorStateProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvas = widget.project.design.canvas;

        return InteractiveViewer(
          boundaryMargin: const EdgeInsets.all(1000),
          minScale: 0.1,
          maxScale: 5.0,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: GestureDetector(
                onTapDown: (details) {
                  final localPos = details.localPosition;
                  final hitElement = _hitTest(localPos);
                  ref.read(editorStateProvider.notifier).selectElement(hitElement?.id);
                },
                child: Container(
                  width: canvas.width,
                  height: canvas.height,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRect(
                    child: Stack(
                      children: [
                        CustomPaint(
                          painter: _CanvasPainter(
                            project: widget.project,
                            selectedId: selectedId,
                            loadedImages: _loadedImages,
                          ),
                          size: Size(canvas.width, canvas.height),
                        ),
                        if (selectedId != null)
                          ..._buildHandles(context, ref, selectedId),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  DesignElement? _hitTest(Offset localPos) {
    final elements = List<DesignElement>.from(widget.project.design.elements.reversed);
    for (final element in elements) {
      final rect = Offset(element.x, element.y) & Size(element.width, element.height);
      if (rect.contains(localPos)) return element;
    }
    return null;
  }

  List<Widget> _buildHandles(BuildContext context, WidgetRef ref, String selectedId) {
    DesignElement? element;
    try {
      element = widget.project.design.elements.firstWhere((e) => e.id == selectedId);
    } catch (_) {
      return [];
    }

    return [
      Positioned(
        left: element.x,
        top: element.y,
        width: element.width,
        height: element.height,
        child: GestureDetector(
          onPanUpdate: (details) {
            final updated = _moveElement(element!, details.delta);
            ref.read(projectsProvider.notifier).updateElement(widget.project.id, updated);
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
            ),
          ),
        ),
      ),
    ];
  }

  DesignElement _moveElement(DesignElement element, Offset delta) {
    if (element is TextElement) {
      return element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    } else if (element is ShapeElement) {
      return element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    } else if (element is ScreenshotElement) {
      return element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    } else if (element is DeviceElement) {
      return element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    }
    return element;
  }
}

class _CanvasPainter extends CustomPainter {
  final ScreenshotProject project;
  final String? selectedId;
  final Map<String, ui.Image> loadedImages;

  _CanvasPainter({
    required this.project,
    this.selectedId,
    required this.loadedImages,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final design = project.design;
    _paintBackground(canvas, size, design.background);

    final sortedElements = List<DesignElement>.from(design.elements)
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

    for (final element in sortedElements) {
      if (!element.visible) continue;
      canvas.save();
      canvas.translate(element.x, element.y);
      canvas.rotate(element.rotation);
      final rect = Offset.zero & Size(element.width, element.height);

      if (element is TextElement) {
        _paintText(canvas, rect, element);
      } else if (element is ShapeElement) {
        _paintShape(canvas, rect, element);
      } else if (element is ScreenshotElement) {
        _paintScreenshot(canvas, rect, element);
      } else if (element is DeviceElement) {
        _paintDevice(canvas, rect, element);
      }
      canvas.restore();
    }
  }

  void _paintBackground(Canvas canvas, Size size, BackgroundConfig config) {
    final rect = Offset.zero & size;
    final paint = Paint();
    if (config is SolidBackground) {
      paint.color = Color(config.color);
      canvas.drawRect(rect, paint);
    } else if (config is LinearGradientBackground) {
      paint.shader = LinearGradient(
        colors: config.colors.map((c) => Color(c)).toList(),
        stops: config.stops,
        begin: config.begin,
        end: config.end,
      ).createShader(rect);
      canvas.drawRect(rect, paint);
    } else if (config is RadialGradientBackground) {
      paint.shader = RadialGradient(
        colors: config.colors.map((c) => Color(c)).toList(),
        stops: config.stops,
        center: config.center,
        radius: config.radius,
      ).createShader(rect);
      canvas.drawRect(rect, paint);
    }
  }

  void _paintText(Canvas canvas, Rect rect, TextElement element) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: element.text,
        style: TextStyle(
          color: Color(element.color).withValues(alpha: element.opacity),
          fontSize: element.fontSize,
          fontWeight: element.fontWeight,
          fontFamily: element.fontFamily,
          letterSpacing: element.letterSpacing,
          height: element.lineHeight,
          shadows: element.shadowBlur > 0
              ? [
                  Shadow(
                    color: Color(element.shadowColor),
                    blurRadius: element.shadowBlur,
                    offset: Offset(element.shadowOffsetX, element.shadowOffsetY),
                  ),
                ]
              : null,
        ),
      ),
      textAlign: element.textAlign,
      textDirection: TextDirection.ltr,
      maxLines: element.maxLines,
      ellipsis: element.maxLines != null ? '...' : null,
    );
    textPainter.layout(maxWidth: rect.width);
    textPainter.paint(canvas, rect.topLeft);
  }

  void _paintShape(Canvas canvas, Rect rect, ShapeElement element) {
    final paint = Paint()
      ..color = Color(element.color).withValues(alpha: element.opacity)
      ..style = PaintingStyle.fill;
    switch (element.shapeType) {
      case ShapeType.rectangle:
        canvas.drawRect(rect, paint);
        break;
      case ShapeType.circle:
        canvas.drawOval(rect, paint);
        break;
      case ShapeType.roundedRect:
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(element.cornerRadius)),
          paint,
        );
        break;
    }
  }

  void _paintScreenshot(Canvas canvas, Rect rect, ScreenshotElement element) {
    final image = loadedImages[element.screenshotId];
    if (image != null) {
      _drawImageClipped(canvas, rect, image, element.borderRadius);
    } else {
      _drawPlaceholder(canvas, rect, element.borderRadius);
    }
  }

  void _paintDevice(Canvas canvas, Rect rect, DeviceElement element) {
    final framePaint = Paint()..color = Color(element.frameColor);
    final frameRRect = RRect.fromRectAndRadius(rect, Radius.circular(element.cornerRadius));
    canvas.drawRRect(frameRRect, framePaint);

    final screenRect = rect.deflate(element.bezelWidth);
    final screenRRect = RRect.fromRectAndRadius(
      screenRect,
      Radius.circular(element.cornerRadius - element.bezelWidth),
    );
    canvas.drawRRect(screenRRect, Paint()..color = Colors.black);

    if (element.screenshotId != null) {
      final image = loadedImages[element.screenshotId!];
      if (image != null) {
        canvas.save();
        canvas.clipRRect(screenRRect);
        _drawImageInRect(canvas, screenRect, image);
        canvas.restore();
      }
    }

    if (element.deviceType == DeviceType.phone) {
      final speakerWidth = rect.width * 0.2;
      final speakerHeight = element.bezelWidth * 0.2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rect.center.dx, rect.top + element.bezelWidth / 2),
            width: speakerWidth,
            height: speakerHeight,
          ),
          Radius.circular(speakerHeight / 2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.2),
      );
    }
  }

  void _drawImageClipped(Canvas canvas, Rect rect, ui.Image image, double radius) {
    canvas.save();
    if (radius > 0) {
      canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    }
    _drawImageInRect(canvas, rect, image);
    canvas.restore();
  }

  void _drawImageInRect(Canvas canvas, Rect rect, ui.Image image) {
    final paint = Paint()..filterQuality = ui.FilterQuality.high;
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, src, rect, paint);
  }

  void _drawPlaceholder(Canvas canvas, Rect rect, double radius) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) {
    return oldDelegate.project != project ||
        oldDelegate.selectedId != selectedId ||
        oldDelegate.loadedImages.length != loadedImages.length;
  }
}
