class ScreenshotItem {
  final String id;
  final String originalPath;
  final String? thumbnailPath;
  final String name;
  final int width;
  final int height;
  final String format;

  const ScreenshotItem({
    required this.id,
    required this.originalPath,
    this.thumbnailPath,
    required this.name,
    required this.width,
    required this.height,
    required this.format,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalPath': originalPath,
      'thumbnailPath': thumbnailPath,
      'name': name,
      'width': width,
      'height': height,
      'format': format,
    };
  }

  factory ScreenshotItem.fromJson(Map<String, dynamic> json) {
    return ScreenshotItem(
      id: json['id'] as String,
      originalPath: json['originalPath'] as String,
      thumbnailPath: json['thumbnailPath'] as String?,
      name: json['name'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
      format: json['format'] as String,
    );
  }

  ScreenshotItem copyWith({
    String? id,
    String? originalPath,
    String? thumbnailPath,
    String? name,
    int? width,
    int? height,
    String? format,
  }) {
    return ScreenshotItem(
      id: id ?? this.id,
      originalPath: originalPath ?? this.originalPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      name: name ?? this.name,
      width: width ?? this.width,
      height: height ?? this.height,
      format: format ?? this.format,
    );
  }
}
