import 'screenshot_item.dart';
import 'styling/background_config.dart';
import 'styling/font_config.dart';

class ScreenshotProject {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? appName;
  final List<ScreenshotItem> screenshots;
  final BackgroundConfig background;
  final FontConfig font;

  const ScreenshotProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.appName,
    this.screenshots = const [],
    this.background = const SolidBackground(color: 0xFFF5F5F5),
    this.font = const FontConfig(family: 'Roboto', isGoogleFont: false),
  });

  ScreenshotProject copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? appName,
    List<ScreenshotItem>? screenshots,
    BackgroundConfig? background,
    FontConfig? font,
  }) {
    return ScreenshotProject(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      appName: appName ?? this.appName,
      screenshots: screenshots ?? this.screenshots,
      background: background ?? this.background,
      font: font ?? this.font,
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
      'background': background.toJson(),
      'font': font.toJson(),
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
      background: json['background'] != null
          ? BackgroundConfig.fromJson(json['background'] as Map<String, dynamic>)
          : const SolidBackground(color: 0xFFF5F5F5),
      font: json['font'] != null
          ? FontConfig.fromJson(json['font'] as Map<String, dynamic>)
          : const FontConfig(family: 'Roboto', isGoogleFont: false),
    );
  }
}
