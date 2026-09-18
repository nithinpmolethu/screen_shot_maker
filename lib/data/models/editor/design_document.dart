import '../styling/background_config.dart';
import '../styling/font_config.dart';
import 'canvas_config.dart';
import 'design_element.dart';

class DesignDocument {
  final CanvasConfig canvas;
  final BackgroundConfig background;
  final FontConfig font;
  final List<DesignElement> elements;

  const DesignDocument({
    this.canvas = const CanvasConfig(),
    this.background = const SolidBackground(color: 0xFFF5F5F5),
    this.font = const FontConfig(family: 'Roboto', isGoogleFont: false),
    this.elements = const [],
  });

  Map<String, dynamic> toJson() => {
        'canvas': canvas.toJson(),
        'background': background.toJson(),
        'font': font.toJson(),
        'elements': elements.map((e) => e.toJson()).toList(),
      };

  factory DesignDocument.fromJson(Map<String, dynamic> json) => DesignDocument(
        canvas: CanvasConfig.fromJson(json['canvas'] as Map<String, dynamic>),
        background: BackgroundConfig.fromJson(json['background'] as Map<String, dynamic>),
        font: json['font'] != null
            ? FontConfig.fromJson(json['font'] as Map<String, dynamic>)
            : const FontConfig(family: 'Roboto', isGoogleFont: false),
        elements: (json['elements'] as List<dynamic>?)
                ?.map((e) => DesignElement.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  DesignDocument copyWith({
    CanvasConfig? canvas,
    BackgroundConfig? background,
    FontConfig? font,
    List<DesignElement>? elements,
  }) {
    return DesignDocument(
      canvas: canvas ?? this.canvas,
      background: background ?? this.background,
      font: font ?? this.font,
      elements: elements ?? this.elements,
    );
  }
}
