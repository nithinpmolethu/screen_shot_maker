import '../../../data/models/editor/design_document.dart';
import '../../../data/models/editor/design_element.dart';
import '../../../data/models/styling/background_config.dart';
import '../../../data/models/templates/template.dart';

class TemplateRepository {
  static final List<Template> builtInTemplates = [
    Template(
      id: 'minimal_white',
      name: 'Minimal White',
      category: TemplateCategory.minimal,
      design: DesignDocument(
        background: const SolidBackground(color: 0xFFFFFFFF),
        elements: [
          const DeviceElement(
            id: 'slot_1',
            x: 321, // Center (1242 - 600) / 2
            y: 744, // Roughly middle (2688 - 1200) / 2
            width: 600,
            height: 1200,
            deviceType: DeviceType.phone,
            cornerRadius: 40,
            bezelWidth: 20,
          ),
        ],
      ),
    ),
    Template(
      id: 'minimal_black',
      name: 'Minimal Black',
      category: TemplateCategory.minimal,
      design: DesignDocument(
        background: const SolidBackground(color: 0xFF121212),
        elements: [
          const DeviceElement(
            id: 'slot_1',
            x: 321,
            y: 744,
            width: 600,
            height: 1200,
            deviceType: DeviceType.phone,
            frameColor: 0xFFFFFFFF,
            cornerRadius: 40,
            bezelWidth: 20,
          ),
        ],
      ),
    ),
    Template(
      id: 'ocean_blue',
      name: 'Ocean Blue',
      category: TemplateCategory.colorful,
      design: DesignDocument(
        background: const LinearGradientBackground(
          colors: [0xFF2196F3, 0xFF0D47A1],
        ),
        elements: [
          const DeviceElement(
            id: 'slot_1',
            x: 321,
            y: 744,
            width: 600,
            height: 1200,
            rotation: 0.15,
            deviceType: DeviceType.phone,
            cornerRadius: 40,
            bezelWidth: 20,
          ),
        ],
      ),
    ),
    Template(
      id: 'dual_phone',
      name: 'Dual Phone',
      category: TemplateCategory.multiDevice,
      design: DesignDocument(
        background: const SolidBackground(color: 0xFFF5F5F5),
        elements: [
          const DeviceElement(
            id: 'slot_1',
            x: 50,
            y: 744,
            width: 550,
            height: 1100,
            deviceType: DeviceType.phone,
            cornerRadius: 40,
            bezelWidth: 20,
          ),
          const DeviceElement(
            id: 'slot_2',
            x: 642,
            y: 744,
            width: 550,
            height: 1100,
            deviceType: DeviceType.phone,
            cornerRadius: 40,
            bezelWidth: 20,
          ),
        ],
      ),
    ),
  ];
}
