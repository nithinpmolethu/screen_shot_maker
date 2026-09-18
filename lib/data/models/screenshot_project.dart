class ScreenshotProject {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? appName;
  final List<String> screenshotPaths;

  const ScreenshotProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.appName,
    this.screenshotPaths = const [],
  });

  ScreenshotProject copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? appName,
    List<String>? screenshotPaths,
  }) {
    return ScreenshotProject(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      appName: appName ?? this.appName,
      screenshotPaths: screenshotPaths ?? this.screenshotPaths,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'appName': appName,
      'screenshotPaths': screenshotPaths,
    };
  }

  factory ScreenshotProject.fromJson(Map<String, dynamic> json) {
    return ScreenshotProject(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      appName: json['appName'] as String?,
      screenshotPaths: (json['screenshotPaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
