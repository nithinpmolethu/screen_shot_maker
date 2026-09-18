import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/editor/canvas_config.dart';
import '../../../../data/models/editor/design_document.dart';
import '../../../../data/models/editor/design_element.dart';
import '../../../../data/models/screenshot_project.dart';
import '../../../../data/models/styling/background_config.dart';
import '../../../../services/image_service.dart';
import '../../providers/editor_history_provider.dart';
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
  final TransformationController _transformationController = TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _fitToScreen(Size canvasSize, Size containerSize) {
    const double padding = 40.0;
    final double scaleX = (containerSize.width - padding) / canvasSize.width;
    final double scaleY = (containerSize.height - padding) / canvasSize.height;
    final double scale = scaleX < scaleY ? scaleX : scaleY;

    final double offsetX = (containerSize.width - canvasSize.width * scale) / 2;
    final double offsetY = (containerSize.height - canvasSize.height * scale) / 2;

    _transformationController.value = Matrix4.translationValues(offsetX, offsetY, 0.0)
      ..multiply(Matrix4.diagonal3Values(scale, scale, 1.0));
  }

  @override
  void initState() {
    super.initState();
    _loadAllImages();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Initial fit will happen on first build via LayoutBuilder
      }
    });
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
    final workingDesign = ref.watch(editorHistoryProvider).present;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvas = workingDesign.canvas;
        final containerSize = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _transformationController,
                boundaryMargin: const EdgeInsets.all(2000),
                minScale: 0.05,
                maxScale: 10.0,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(200.0), // Large padding for easier panning
                    child: GestureDetector(
                      onTapDown: (details) {
                        final localPos = details.localPosition;
                        final hitElement = _hitTest(workingDesign, localPos);
                        ref.read(editorStateProvider.notifier).selectElement(hitElement?.id);
                      },
                      child: Container(
                        width: canvas.totalWidth,
                        height: canvas.height,
                        decoration: BoxDecoration(
                          color: Colors.white,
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
                                  project: widget.project.copyWith(design: workingDesign),
                                  selectedId: selectedId,
                                  loadedImages: _loadedImages,
                                ),
                                size: Size(canvas.totalWidth, canvas.height),
                              ),
                              if (selectedId != null)
                                ..._buildHandles(context, ref, workingDesign, selectedId, isMobile),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'zoom_in',
                    onPressed: () {
                      _transformationController.value = _transformationController.value.clone()
                        ..multiply(Matrix4.diagonal3Values(1.2, 1.2, 1.0));
                    },
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'zoom_out',
                    onPressed: () {
                      _transformationController.value = _transformationController.value.clone()
                        ..multiply(Matrix4.diagonal3Values(0.8, 0.8, 1.0));
                    },
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'fit_screen',
                    onPressed: () => _fitToScreen(Size(canvas.width, canvas.height), containerSize),
                    child: const Icon(Icons.fullscreen_exit),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  DesignElement? _hitTest(DesignDocument design, Offset localPos) {
    final elements = List<DesignElement>.from(design.elements.reversed);
    for (final element in elements) {
      // Basic hit test with rotation support would be better, but for now simple rect
      final rect = Offset(element.x, element.y) & Size(element.width, element.height);
      if (rect.contains(localPos)) return element;
    }
    return null;
  }

  List<Widget> _buildHandles(BuildContext context, WidgetRef ref, DesignDocument workingDesign,
      String selectedId, bool isMobile) {
    DesignElement? element;
    try {
      element = workingDesign.elements.firstWhere((e) => e.id == selectedId);
    } catch (_) {
      return [];
    }

    final borderColor = Theme.of(context).colorScheme.primary;

    return [
      Positioned(
        left: element.x,
        top: element.y,
        width: element.width,
        height: element.height,
        child: GestureDetector(
          onPanUpdate: (details) {
            _updateElementLive(workingDesign, element!, details.delta);
          },
          onPanEnd: (_) {
            _recordDesign(workingDesign);
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: borderColor, width: 2),
            ),
          ),
        ),
      ),
      // Future: Add resize handles here
    ];
  }

  void _updateElementLive(DesignDocument workingDesign, DesignElement element, Offset delta) {
    DesignElement updated = element;
    if (element is TextElement) {
      updated = element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    } else if (element is ShapeElement) {
      updated = element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    } else if (element is ScreenshotElement) {
      updated = element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    } else if (element is DeviceElement) {
      updated = element.copyWith(x: element.x + delta.dx, y: element.y + delta.dy);
    }

    final updatedElements = workingDesign.elements.map((e) {
      return e.id == updated.id ? updated : e;
    }).toList();

    ref
        .read(editorHistoryProvider.notifier)
        .updatePresent(workingDesign.copyWith(elements: updatedElements));
  }

  void _recordDesign(DesignDocument design) {
    ref.read(editorHistoryProvider.notifier).record(design);
    ref.read(projectsProvider.notifier).updateDesign(widget.project.id, design);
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
    final canvasConfig = design.canvas;

    if (design.background.isContinuous) {
      _paintBackground(canvas, size, design.background);
    } else {
      for (int i = 0; i < canvasConfig.pageCount; i++) {
        canvas.save();
        canvas.translate(i * canvasConfig.width, 0);
        _paintBackground(canvas, Size(canvasConfig.width, canvasConfig.height), design.background);
        canvas.restore();
      }
    }

    _drawPageBoundaries(canvas, size, canvasConfig);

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

  void _drawPageBoundaries(Canvas canvas, Size size, CanvasConfig config) {
    if (config.pageCount <= 1) return;

    final dashPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 1; i < config.pageCount; i++) {
      final x = i * config.width;
      // Draw dashed line
      double startY = 0;
      const dashWidth = 10.0;
      const dashSpace = 10.0;
      while (startY < config.height) {
        canvas.drawLine(Offset(x, startY), Offset(x, startY + dashWidth), dashPaint);
        startY += dashWidth + dashSpace;
      }
    }

    // Draw page labels
    for (int i = 0; i < config.pageCount; i++) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'PAGE ${i + 1}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          i * config.width + (config.width - textPainter.width) / 2,
          20,
        ),
      );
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
