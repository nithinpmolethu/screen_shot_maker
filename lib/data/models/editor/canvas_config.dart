class CanvasConfig {
  final double width;
  final double height;
  final double devicePixelRatio;

  const CanvasConfig({
    this.width = 1242,
    this.height = 2688,
    this.devicePixelRatio = 1.0,
  });

  double get aspectRatio => width / height;

  Map<String, dynamic> toJson() => {
        'width': width,
        'height': height,
        'devicePixelRatio': devicePixelRatio,
      };

  factory CanvasConfig.fromJson(Map<String, dynamic> json) => CanvasConfig(
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        devicePixelRatio: (json['devicePixelRatio'] as num?)?.toDouble() ?? 1.0,
      );

  CanvasConfig copyWith({
    double? width,
    double? height,
    double? devicePixelRatio,
  }) {
    return CanvasConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      devicePixelRatio: devicePixelRatio ?? this.devicePixelRatio,
    );
  }
}
