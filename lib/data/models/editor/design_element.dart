import 'package:flutter/material.dart';

sealed class DesignElement {
  final String id;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final double opacity;
  final int zIndex;
  final bool visible;
  final bool locked;

  const DesignElement({
    required this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0,
    this.opacity = 1.0,
    this.zIndex = 0,
    this.visible = true,
    this.locked = false,
  });

  Map<String, dynamic> toJson();

  static DesignElement fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    return switch (type) {
      'text' => TextElement.fromJson(json),
      'screenshot' => ScreenshotElement.fromJson(json),
      'shape' => ShapeElement.fromJson(json),
      'device' => DeviceElement.fromJson(json),
      _ => throw Exception('Unknown element type: $type'),
    };
  }
}

class TextElement extends DesignElement {
  final String text;
  final double fontSize;
  final int color;
  final String? fontFamily;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final double letterSpacing;
  final double lineHeight;
  final int? maxLines;
  final int shadowColor;
  final double shadowBlur;
  final double shadowOffsetX;
  final double shadowOffsetY;

  const TextElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.opacity,
    super.zIndex,
    super.visible,
    super.locked,
    required this.text,
    this.fontSize = 24.0,
    this.color = 0xFF000000,
    this.fontFamily,
    this.fontWeight = FontWeight.normal,
    this.textAlign = TextAlign.center,
    this.letterSpacing = 0.0,
    this.lineHeight = 1.2,
    this.maxLines,
    this.shadowColor = 0x00000000,
    this.shadowBlur = 0.0,
    this.shadowOffsetX = 0.0,
    this.shadowOffsetY = 0.0,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'text',
        'id': id,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'opacity': opacity,
        'zIndex': zIndex,
        'visible': visible,
        'locked': locked,
        'text': text,
        'fontSize': fontSize,
        'color': color,
        'fontFamily': fontFamily,
        'fontWeight': fontWeight.value,
        'textAlign': textAlign.index,
        'letterSpacing': letterSpacing,
        'lineHeight': lineHeight,
        'maxLines': maxLines,
        'shadowColor': shadowColor,
        'shadowBlur': shadowBlur,
        'shadowOffsetX': shadowOffsetX,
        'shadowOffsetY': shadowOffsetY,
      };

  factory TextElement.fromJson(Map<String, dynamic> json) => TextElement(
        id: json['id'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
        opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
        zIndex: json['zIndex'] as int? ?? 0,
        visible: json['visible'] as bool? ?? true,
        locked: json['locked'] as bool? ?? false,
        text: json['text'] as String,
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 24.0,
        color: json['color'] as int? ?? 0xFF000000,
        fontFamily: json['fontFamily'] as String?,
        fontWeight: FontWeight.values.firstWhere(
          (w) => w.value == (json['fontWeight'] as int? ?? 400),
          orElse: () => FontWeight.normal,
        ),
        textAlign: TextAlign.values[json['textAlign'] as int? ?? 1],
        letterSpacing: (json['letterSpacing'] as num?)?.toDouble() ?? 0.0,
        lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.2,
        maxLines: json['maxLines'] as int?,
        shadowColor: json['shadowColor'] as int? ?? 0x00000000,
        shadowBlur: (json['shadowBlur'] as num?)?.toDouble() ?? 0.0,
        shadowOffsetX: (json['shadowOffsetX'] as num?)?.toDouble() ?? 0.0,
        shadowOffsetY: (json['shadowOffsetY'] as num?)?.toDouble() ?? 0.0,
      );

  TextElement copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? opacity,
    int? zIndex,
    bool? visible,
    bool? locked,
    String? text,
    double? fontSize,
    int? color,
    String? fontFamily,
    FontWeight? fontWeight,
    TextAlign? textAlign,
    double? letterSpacing,
    double? lineHeight,
    int? maxLines,
    int? shadowColor,
    double? shadowBlur,
    double? shadowOffsetX,
    double? shadowOffsetY,
  }) {
    return TextElement(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      zIndex: zIndex ?? this.zIndex,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      text: text ?? this.text,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      fontFamily: fontFamily ?? this.fontFamily,
      fontWeight: fontWeight ?? this.fontWeight,
      textAlign: textAlign ?? this.textAlign,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      lineHeight: lineHeight ?? this.lineHeight,
      maxLines: maxLines ?? this.maxLines,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffsetX: shadowOffsetX ?? this.shadowOffsetX,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
    );
  }
}

class ScreenshotElement extends DesignElement {
  final String screenshotId;
  final double borderRadius;
  final bool hasShadow;

  const ScreenshotElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.opacity,
    super.zIndex,
    super.visible,
    super.locked,
    required this.screenshotId,
    this.borderRadius = 0.0,
    this.hasShadow = true,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'screenshot',
        'id': id,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'opacity': opacity,
        'zIndex': zIndex,
        'visible': visible,
        'locked': locked,
        'screenshotId': screenshotId,
        'borderRadius': borderRadius,
        'hasShadow': hasShadow,
      };

  factory ScreenshotElement.fromJson(Map<String, dynamic> json) => ScreenshotElement(
        id: json['id'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
        opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
        zIndex: json['zIndex'] as int? ?? 0,
        visible: json['visible'] as bool? ?? true,
        locked: json['locked'] as bool? ?? false,
        screenshotId: json['screenshotId'] as String,
        borderRadius: (json['borderRadius'] as num?)?.toDouble() ?? 0.0,
        hasShadow: json['hasShadow'] as bool? ?? true,
      );

  ScreenshotElement copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? opacity,
    int? zIndex,
    bool? visible,
    bool? locked,
    String? screenshotId,
    double? borderRadius,
    bool? hasShadow,
  }) {
    return ScreenshotElement(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      zIndex: zIndex ?? this.zIndex,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      screenshotId: screenshotId ?? this.screenshotId,
      borderRadius: borderRadius ?? this.borderRadius,
      hasShadow: hasShadow ?? this.hasShadow,
    );
  }
}

enum ShapeType { rectangle, circle, roundedRect }

class ShapeElement extends DesignElement {
  final ShapeType shapeType;
  final int color;
  final double cornerRadius;
  final double borderWidth;
  final int? borderColor;

  const ShapeElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.opacity,
    super.zIndex,
    super.visible,
    super.locked,
    required this.shapeType,
    required this.color,
    this.cornerRadius = 0.0,
    this.borderWidth = 0.0,
    this.borderColor,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'shape',
        'id': id,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'opacity': opacity,
        'zIndex': zIndex,
        'visible': visible,
        'locked': locked,
        'shapeType': shapeType.index,
        'color': color,
        'cornerRadius': cornerRadius,
        'borderWidth': borderWidth,
        'borderColor': borderColor,
      };

  factory ShapeElement.fromJson(Map<String, dynamic> json) => ShapeElement(
        id: json['id'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
        opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
        zIndex: json['zIndex'] as int? ?? 0,
        visible: json['visible'] as bool? ?? true,
        locked: json['locked'] as bool? ?? false,
        shapeType: ShapeType.values[json['shapeType'] as int? ?? 0],
        color: json['color'] as int,
        cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 0.0,
        borderWidth: (json['borderWidth'] as num?)?.toDouble() ?? 0.0,
        borderColor: json['borderColor'] as int?,
      );

  ShapeElement copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? opacity,
    int? zIndex,
    bool? visible,
    bool? locked,
    ShapeType? shapeType,
    int? color,
    double? cornerRadius,
    double? borderWidth,
    int? borderColor,
  }) {
    return ShapeElement(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      zIndex: zIndex ?? this.zIndex,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      shapeType: shapeType ?? this.shapeType,
      color: color ?? this.color,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      borderColor: borderColor ?? this.borderColor,
    );
  }
}

enum DeviceType { phone, tablet }

class DeviceElement extends DesignElement {
  final DeviceType deviceType;
  final String? screenshotId;
  final int frameColor;
  final double bezelWidth;
  final double cornerRadius;

  const DeviceElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.opacity,
    super.zIndex,
    super.visible,
    super.locked,
    required this.deviceType,
    this.screenshotId,
    this.frameColor = 0xFF000000,
    this.bezelWidth = 20.0,
    this.cornerRadius = 40.0,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'device',
        'id': id,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'opacity': opacity,
        'zIndex': zIndex,
        'visible': visible,
        'locked': locked,
        'deviceType': deviceType.index,
        'screenshotId': screenshotId,
        'frameColor': frameColor,
        'bezelWidth': bezelWidth,
        'cornerRadius': cornerRadius,
      };

  factory DeviceElement.fromJson(Map<String, dynamic> json) => DeviceElement(
        id: json['id'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
        opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
        zIndex: json['zIndex'] as int? ?? 0,
        visible: json['visible'] as bool? ?? true,
        locked: json['locked'] as bool? ?? false,
        deviceType: DeviceType.values[json['deviceType'] as int? ?? 0],
        screenshotId: json['screenshotId'] as String?,
        frameColor: json['frameColor'] as int? ?? 0xFF000000,
        bezelWidth: (json['bezelWidth'] as num?)?.toDouble() ?? 20.0,
        cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 40.0,
      );

  DeviceElement copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? opacity,
    int? zIndex,
    bool? visible,
    bool? locked,
    DeviceType? deviceType,
    String? screenshotId,
    int? frameColor,
    double? bezelWidth,
    double? cornerRadius,
  }) {
    return DeviceElement(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      zIndex: zIndex ?? this.zIndex,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      deviceType: deviceType ?? this.deviceType,
      screenshotId: screenshotId ?? this.screenshotId,
      frameColor: frameColor ?? this.frameColor,
      bezelWidth: bezelWidth ?? this.bezelWidth,
      cornerRadius: cornerRadius ?? this.cornerRadius,
    );
  }
}
