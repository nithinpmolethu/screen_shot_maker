import 'package:flutter/material.dart';

sealed class BackgroundConfig {
  final bool isContinuous;

  const BackgroundConfig({this.isContinuous = true});

  Map<String, dynamic> toJson();

  factory BackgroundConfig.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    return switch (type) {
      'solid' => SolidBackground.fromJson(json),
      'linear_gradient' => LinearGradientBackground.fromJson(json),
      'radial_gradient' => RadialGradientBackground.fromJson(json),
      'image' => ImageBackground.fromJson(json),
      _ => const SolidBackground(color: 0xFFFFFFFF),
    };
  }
}

class SolidBackground extends BackgroundConfig {
  final int color; // ARGB hex

  const SolidBackground({
    required this.color,
    super.isContinuous = true,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'solid',
        'color': color,
        'isContinuous': isContinuous,
      };

  factory SolidBackground.fromJson(Map<String, dynamic> json) => SolidBackground(
        color: json['color'] as int,
        isContinuous: json['isContinuous'] as bool? ?? true,
      );
}

class LinearGradientBackground extends BackgroundConfig {
  final List<int> colors;
  final List<double> stops;
  final Alignment begin;
  final Alignment end;

  const LinearGradientBackground({
    required this.colors,
    this.stops = const [0.0, 1.0],
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    super.isContinuous = true,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'linear_gradient',
        'colors': colors,
        'stops': stops,
        'begin_x': begin.x,
        'begin_y': begin.y,
        'end_x': end.x,
        'end_y': end.y,
        'isContinuous': isContinuous,
      };

  factory LinearGradientBackground.fromJson(Map<String, dynamic> json) => LinearGradientBackground(
        colors: (json['colors'] as List<dynamic>).cast<int>(),
        stops: (json['stops'] as List<dynamic>).cast<double>(),
        begin: Alignment(json['begin_x'] as double, json['begin_y'] as double),
        end: Alignment(json['end_x'] as double, json['end_y'] as double),
        isContinuous: json['isContinuous'] as bool? ?? true,
      );

  LinearGradientBackground copyWith({
    List<int>? colors,
    List<double>? stops,
    Alignment? begin,
    Alignment? end,
    bool? isContinuous,
  }) {
    return LinearGradientBackground(
      colors: colors ?? this.colors,
      stops: stops ?? this.stops,
      begin: begin ?? this.begin,
      end: end ?? this.end,
      isContinuous: isContinuous ?? this.isContinuous,
    );
  }
}

class RadialGradientBackground extends BackgroundConfig {
  final List<int> colors;
  final List<double> stops;
  final Alignment center;
  final double radius;

  const RadialGradientBackground({
    required this.colors,
    this.stops = const [0.0, 1.0],
    this.center = Alignment.center,
    this.radius = 0.5,
    super.isContinuous = true,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'radial_gradient',
        'colors': colors,
        'stops': stops,
        'center_x': center.x,
        'center_y': center.y,
        'radius': radius,
        'isContinuous': isContinuous,
      };

  factory RadialGradientBackground.fromJson(Map<String, dynamic> json) => RadialGradientBackground(
        colors: (json['colors'] as List<dynamic>).cast<int>(),
        stops: (json['stops'] as List<dynamic>).cast<double>(),
        center: Alignment(json['center_x'] as double, json['center_y'] as double),
        radius: json['radius'] as double,
        isContinuous: json['isContinuous'] as bool? ?? true,
      );

  RadialGradientBackground copyWith({
    List<int>? colors,
    List<double>? stops,
    Alignment? center,
    double? radius,
    bool? isContinuous,
  }) {
    return RadialGradientBackground(
      colors: colors ?? this.colors,
      stops: stops ?? this.stops,
      center: center ?? this.center,
      radius: radius ?? this.radius,
      isContinuous: isContinuous ?? this.isContinuous,
    );
  }
}

class ImageBackground extends BackgroundConfig {
  final String path;
  final BoxFit fit;

  const ImageBackground({
    required this.path,
    this.fit = BoxFit.cover,
    super.isContinuous = true,
  });

  @override
  Map<String, dynamic> toJson() => {
        'type': 'image',
        'path': path,
        'fit_index': fit.index,
        'isContinuous': isContinuous,
      };

  factory ImageBackground.fromJson(Map<String, dynamic> json) => ImageBackground(
        path: json['path'] as String,
        fit: BoxFit.values[json['fit_index'] as int],
        isContinuous: json['isContinuous'] as bool? ?? true,
      );

  ImageBackground copyWith({
    String? path,
    BoxFit? fit,
    bool? isContinuous,
  }) {
    return ImageBackground(
      path: path ?? this.path,
      fit: fit ?? this.fit,
      isContinuous: isContinuous ?? this.isContinuous,
    );
  }
}
