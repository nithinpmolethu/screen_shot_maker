import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/editor/design_element.dart';
import '../../../../data/models/screenshot_project.dart';
import '../../../../data/models/styling/background_config.dart';
import '../../providers/editor_provider.dart';
import '../../../projects/providers/projects_provider.dart';

class CanvasPreview extends ConsumerWidget {
  final ScreenshotProject project;

  const CanvasPreview({super.key, required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(editorStateProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvas = project.design.canvas;

        return InteractiveViewer(
          boundaryMargin: const EdgeInsets.all(1000),
          minScale: 0.1,
          maxScale: 5.0,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: GestureDetector(
                onTapDown: (details) {
                  // Basic hit testing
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
                          painter: _CanvasPainter(project: project, selectedId: selectedId),
                          size: Size(canvas.width, canvas.height),
                        ),
                        // Overlay interactive handles for selected element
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
    // Reverse order for hit testing (topmost first)
    final elements = List<DesignElement>.from(project.design.elements.reversed);
    for (final element in elements) {
      final rect = Offset(element.x, element.y) & Size(element.width, element.height);
      if (rect.contains(localPos)) return element;
    }
    return null;
  }

  List<Widget> _buildHandles(BuildContext context, WidgetRef ref, String selectedId) {
    DesignElement? element;
    try {
      element = project.design.elements.firstWhere((e) => e.id == selectedId);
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
            ref.read(projectsProvider.notifier).updateElement(project.id, updated);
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
    }
    return element;
  }
}

class _CanvasPainter extends CustomPainter {
  final ScreenshotProject project;
  final String? selectedId;

  _CanvasPainter({required this.project, this.selectedId});

  @override
  void paint(Canvas canvas, Size size) {
    final design = project.design;
    
    // 1. Draw Background
    _paintBackground(canvas, size, design.background);

    // 2. Draw Elements
    final sortedElements = List<DesignElement>.from(design.elements)
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

    for (final element in sortedElements) {
      if (!element.visible) continue;
      
      canvas.save();
      
      // Apply transformations
      canvas.translate(element.x, element.y);
      canvas.rotate(element.rotation);
      
      final rect = Offset.zero & Size(element.width, element.height);
      
      if (element is TextElement) {
        _paintText(canvas, rect, element);
      } else if (element is ShapeElement) {
        _paintShape(canvas, rect, element);
      } else if (element is ScreenshotElement) {
        _paintScreenshot(canvas, rect, element);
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
    
    if (element.borderWidth > 0 && element.borderColor != null) {
      final borderPaint = Paint()
        ..color = Color(element.borderColor!)
        ..strokeWidth = element.borderWidth
        ..style = PaintingStyle.stroke;
        
      switch (element.shapeType) {
        case ShapeType.rectangle:
          canvas.drawRect(rect, borderPaint);
          break;
        case ShapeType.circle:
          canvas.drawOval(rect, borderPaint);
          break;
        case ShapeType.roundedRect:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, Radius.circular(element.cornerRadius)),
            borderPaint,
          );
          break;
      }
    }
  }

  void _paintScreenshot(Canvas canvas, Rect rect, ScreenshotElement element) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(element.borderRadius)),
      paint,
    );
    
    // Draw placeholder icon
    const icon = Icons.image_outlined;
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 40,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      rect.center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) {
    return oldDelegate.project != project || oldDelegate.selectedId != selectedId;
  }
}
