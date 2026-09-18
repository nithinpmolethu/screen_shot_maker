class FontConfig {
  final String family;
  final bool isGoogleFont;
  final double defaultSize;

  const FontConfig({
    required this.family,
    this.isGoogleFont = true,
    this.defaultSize = 16.0,
  });

  Map<String, dynamic> toJson() => {
        'family': family,
        'isGoogleFont': isGoogleFont,
        'defaultSize': defaultSize,
      };

  factory FontConfig.fromJson(Map<String, dynamic> json) => FontConfig(
        family: json['family'] as String,
        isGoogleFont: json['isGoogleFont'] as bool? ?? true,
        defaultSize: (json['defaultSize'] as num?)?.toDouble() ?? 16.0,
      );
}
