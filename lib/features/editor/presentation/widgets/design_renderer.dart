import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../data/models/editor/canvas_config.dart';
import '../../../../data/models/editor/design_document.dart';
import '../../../../data/models/editor/design_element.dart';
import '../../../../data/models/styling/background_config.dart';

class DesignRenderer {
  static void render({
    required Canvas canvas,
    required Size size,
    required DesignDocument design,
    required Map<String, ui.Image> loadedImages,
    bool showGuides = false,
  }) {
    final canvasConfig = design.canvas;

    // 1. Paint Background
    if (design.background.isContinuous) {
      _paintBackground(canvas, size, design.background);
    } else {
      for (int i = 0; i < canvasConfig.pageCount; i++) {
        canvas.save();
        canvas.translate(i * canvasConfig.width, 0);
        _paintBackground(
          canvas,
          Size(canvasConfig.width, canvasConfig.height),
          design.background,
        );
        canvas.restore();
      }
    }

    // 2. Paint Guides (if requested)
    if (showGuides) {
      _drawPageBoundaries(canvas, size, canvasConfig);
    }

    // 3. Paint Elements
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
        _paintScreenshot(canvas, rect, element, loadedImages);
      } else if (element is DeviceElement) {
        _paintDevice(canvas, rect, element, loadedImages);
      }
      canvas.restore();
    }
  }

  static void _drawPageBoundaries(Canvas canvas, Size size, CanvasConfig config) {
    if (config.pageCount <= 1) return;

    final dashPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 1; i < config.pageCount; i++) {
      final x = i * config.width;
      double startY = 0;
      const dashWidth = 10.0;
      const dashSpace = 10.0;
      while (startY < config.height) {
        canvas.drawLine(Offset(x, startY), Offset(x, startY + dashWidth), dashPaint);
        startY += dashWidth + dashSpace;
      }
    }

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

  static void _paintBackground(Canvas canvas, Size size, BackgroundConfig config) {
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

  static void _paintText(Canvas canvas, Rect rect, TextElement element) {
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

  static void _paintShape(Canvas canvas, Rect rect, ShapeElement element) {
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

  static void _paintScreenshot(
    Canvas canvas,
    Rect rect,
    ScreenshotElement element,
    Map<String, ui.Image> loadedImages,
  ) {
    final image = loadedImages[element.screenshotId];
    if (image != null) {
      _drawImageClipped(canvas, rect, image, element.borderRadius);
    } else {
      _drawPlaceholder(canvas, rect, element.borderRadius);
    }
  }

  static void _paintDevice(
    Canvas canvas,
    Rect rect,
    DeviceElement element,
    Map<String, ui.Image> loadedImages,
  ) {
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

  static void _drawImageClipped(Canvas canvas, Rect rect, ui.Image image, double radius) {
    canvas.save();
    if (radius > 0) {
      canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    }
    _drawImageInRect(canvas, rect, image);
    canvas.restore();
  }

  static void _drawImageInRect(Canvas canvas, Rect rect, ui.Image image) {
    final paint = Paint()..filterQuality = ui.FilterQuality.high;
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, src, rect, paint);
  }

  static void _drawPlaceholder(Canvas canvas, Rect rect, double radius) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
  }
}
