import '../editor/design_document.dart';

enum TemplateCategory { minimal, colorful, multiDevice, professional }

class Template {
  final String id;
  final String name;
  final TemplateCategory category;
  final DesignDocument design;
  final String? previewAsset;

  const Template({
    required this.id,
    required this.name,
    required this.category,
    required this.design,
    this.previewAsset,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.index,
        'design': design.toJson(),
        'previewAsset': previewAsset,
      };

  factory Template.fromJson(Map<String, dynamic> json) => Template(
        id: json['id'] as String,
        name: json['name'] as String,
        category: TemplateCategory.values[json['category'] as int? ?? 0],
        design: DesignDocument.fromJson(json['design'] as Map<String, dynamic>),
        previewAsset: json['previewAsset'] as String?,
      );
}
