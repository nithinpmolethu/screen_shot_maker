import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'design_renderer.dart';
import '../../../../data/models/editor/design_document.dart';
import '../../../../data/models/editor/design_element.dart';
import '../../../../data/models/screenshot_project.dart';
import '../../providers/editor_images_provider.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(editorImagesProvider.notifier).loadImagesForProject(widget.project.id);
    });
  }

  @override
  void didUpdateWidget(CanvasPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.screenshots != widget.project.screenshots) {
      ref.read(editorImagesProvider.notifier).loadImagesForProject(widget.project.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedId = ref.watch(editorStateProvider);
    final workingDesign = ref.watch(editorHistoryProvider).present;
    final loadedImages = ref.watch(editorImagesProvider);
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
                              RepaintBoundary(
                                child: CustomPaint(
                                  painter: _CanvasPainter(
                                    project: widget.project.copyWith(design: workingDesign),
                                    selectedId: selectedId,
                                    loadedImages: loadedImages,
                                  ),
                                  size: Size(canvas.totalWidth, canvas.height),
                                ),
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
    DesignRenderer.render(
      canvas: canvas,
      size: size,
      design: project.design,
      loadedImages: loadedImages,
      showGuides: true,
    );
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) {
    return oldDelegate.project != project ||
        oldDelegate.selectedId != selectedId ||
        oldDelegate.loadedImages.length != loadedImages.length;
  }
}
