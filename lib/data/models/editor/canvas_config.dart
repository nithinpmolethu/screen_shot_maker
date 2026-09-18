class CanvasConfig {
  final double width; // Width of a single page
  final double height;
  final int pageCount;
  final double devicePixelRatio;

  const CanvasConfig({
    this.width = 1242,
    this.height = 2688,
    this.pageCount = 1,
    this.devicePixelRatio = 1.0,
  });

  double get aspectRatio => (width * pageCount) / height;
  double get totalWidth => width * pageCount;

  Map<String, dynamic> toJson() => {
        'width': width,
        'height': height,
        'pageCount': pageCount,
        'devicePixelRatio': devicePixelRatio,
      };

  factory CanvasConfig.fromJson(Map<String, dynamic> json) => CanvasConfig(
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        pageCount: json['pageCount'] as int? ?? 1,
        devicePixelRatio: (json['devicePixelRatio'] as num?)?.toDouble() ?? 1.0,
      );

  CanvasConfig copyWith({
    double? width,
    double? height,
    int? pageCount,
    double? devicePixelRatio,
  }) {
    return CanvasConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      pageCount: pageCount ?? this.pageCount,
      devicePixelRatio: devicePixelRatio ?? this.devicePixelRatio,
    );
  }
}
