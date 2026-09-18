import 'screenshot_item.dart';

class ScreenshotProject {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? appName;
  final List<ScreenshotItem> screenshots;

  const ScreenshotProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.appName,
    this.screenshots = const [],
  });

  ScreenshotProject copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? appName,
    List<ScreenshotItem>? screenshots,
  }) {
    return ScreenshotProject(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      appName: appName ?? this.appName,
      screenshots: screenshots ?? this.screenshots,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'appName': appName,
      'screenshots': screenshots.map((e) => e.toJson()).toList(),
    };
  }

  factory ScreenshotProject.fromJson(Map<String, dynamic> json) {
    return ScreenshotProject(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      appName: json['appName'] as String?,
      screenshots: (json['screenshots'] as List<dynamic>?)
              ?.map((e) => ScreenshotItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
