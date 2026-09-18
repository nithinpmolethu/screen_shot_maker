import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/editor/design_element.dart';
import '../../../data/models/screenshot_project.dart';
import '../../../data/models/styling/background_config.dart';
import '../../../data/models/styling/font_config.dart';
import '../../../data/models/templates/template.dart';
import '../../styling/data/styling_presets.dart';
import '../../templates/data/template_repository.dart';
import '../../projects/providers/projects_provider.dart';
import '../providers/editor_provider.dart';
import 'widgets/canvas_preview.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final String projectId;

  const EditorScreen({
    super.key,
    required this.projectId,
  });

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(
        title: projectAsync.when(
          data: (p) => Text('Editing: ${p?.name ?? ""}'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Error'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow_outlined),
            tooltip: 'Preview',
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export',
            onPressed: () {},
          ),
        ],
      ),
      body: projectAsync.when(
        data: (project) {
          if (project == null) return const Center(child: Text('Project not found'));

          return Row(
            children: [
              // Left Sidebar (Elements/Tools)
              Container(
                width: 250,
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                child: _buildSidebar(project),
              ),
              const VerticalDivider(width: 1),
              // Main Editor Area
              Expanded(
                child: Container(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  child: CanvasPreview(project: project),
                ),
              ),
              const VerticalDivider(width: 1),
              // Right Sidebar (Properties)
              Container(
                width: 250,
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                child: _buildProperties(project),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSidebar(ScreenshotProject project) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Layers', icon: Icon(Icons.layers_outlined)),
              Tab(text: 'Templates', icon: Icon(Icons.auto_awesome_motion_outlined)),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildLayersList(project),
                _buildTemplatesList(project),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Quick Add', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ToolButton(
                  icon: Icons.title,
                  label: 'Text',
                  onTap: () {
                    final element = TextElement(
                      id: const Uuid().v4(),
                      x: 100,
                      y: 100,
                      width: 300,
                      height: 100,
                      text: 'New Text',
                    );
                    ref.read(projectsProvider.notifier).addElement(project.id, element);
                  },
                ),
                _ToolButton(
                  icon: Icons.rectangle_outlined,
                  label: 'Shape',
                  onTap: () {
                    final element = ShapeElement(
                      id: const Uuid().v4(),
                      x: 150,
                      y: 150,
                      width: 200,
                      height: 200,
                      shapeType: ShapeType.rectangle,
                      color: Colors.blue.withValues(alpha: 0.5).toARGB32(),
                    );
                    ref.read(projectsProvider.notifier).addElement(project.id, element);
                  },
                ),
                _ToolButton(
                  icon: Icons.smartphone,
                  label: 'Device',
                  onTap: () {
                    final element = DeviceElement(
                      id: const Uuid().v4(),
                      x: 200,
                      y: 200,
                      width: 600,
                      height: 1200,
                      deviceType: DeviceType.phone,
                      screenshotId:
                          project.screenshots.isNotEmpty ? project.screenshots.first.id : null,
                    );
                    ref.read(projectsProvider.notifier).addElement(project.id, element);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayersList(ScreenshotProject project) {
    return project.design.elements.isEmpty
        ? const Center(child: Text('No elements yet', style: TextStyle(color: Colors.grey)))
        : ListView.builder(
            itemCount: project.design.elements.length,
            itemBuilder: (context, index) {
              final element = project.design.elements[index];
              return ListTile(
                dense: true,
                leading: Icon(_getElementIcon(element), size: 18),
                title: Text(_getElementName(element), style: const TextStyle(fontSize: 12)),
                onTap: () {
                  ref.read(editorStateProvider.notifier).selectElement(element.id);
                },
                selected: ref.watch(editorStateProvider) == element.id,
              );
            },
          );
  }

  Widget _buildTemplatesList(ScreenshotProject project) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: TemplateRepository.builtInTemplates.length,
      itemBuilder: (context, index) {
        final template = TemplateRepository.builtInTemplates[index];
        return InkWell(
          onTap: () {
            ref.read(projectsProvider.notifier).applyTemplate(project.id, template);
          },
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: template.design.background is LinearGradientBackground
                          ? LinearGradient(
                              colors: (template.design.background as LinearGradientBackground)
                                  .colors
                                  .map((c) => Color(c))
                                  .toList(),
                            )
                          : null,
                      color: template.design.background is SolidBackground
                          ? Color((template.design.background as SolidBackground).color)
                          : Colors.grey.shade200,
                    ),
                    child: const Center(
                      child: Icon(Icons.auto_awesome_motion, color: Colors.white, size: 24),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    template.name,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getElementIcon(DesignElement element) {
    if (element is TextElement) return Icons.title;
    if (element is ShapeElement) return Icons.rectangle_outlined;
    if (element is ScreenshotElement) return Icons.smartphone;
    return Icons.help_outline;
  }

  String _getElementName(DesignElement element) {
    if (element is TextElement) return 'Text: ${element.text}';
    if (element is ShapeElement) return 'Shape';
    if (element is ScreenshotElement) return 'Screenshot';
    return 'Element';
  }

  Widget _buildProperties(ScreenshotProject project) {
    final selectedId = ref.watch(editorStateProvider);
    if (selectedId == null) {
      return const Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Properties', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Center(child: Text('Select an element'))),
        ],
      );
    }

    DesignElement? element;
    try {
      element = project.design.elements.firstWhere((e) => e.id == selectedId);
    } catch (_) {
      return const Center(child: Text('Element not found'));
    }

    final DesignElement selectedElement = element;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Properties', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('ID: ${selectedElement.id.substring(0, 8)}...',
                  style: const TextStyle(fontSize: 10)),
              const SizedBox(height: 16),
              _PropertySlider(
                label: 'X',
                value: selectedElement.x,
                max: project.design.canvas.width,
                onChanged: (v) => _updateElement(project.id, selectedElement, x: v),
              ),
              _PropertySlider(
                label: 'Y',
                value: selectedElement.y,
                max: project.design.canvas.height,
                onChanged: (v) => _updateElement(project.id, selectedElement, y: v),
              ),
              _PropertySlider(
                label: 'Width',
                value: selectedElement.width,
                max: project.design.canvas.width * 2,
                onChanged: (v) => _updateElement(project.id, selectedElement, width: v),
              ),
              _PropertySlider(
                label: 'Height',
                value: selectedElement.height,
                max: project.design.canvas.height * 2,
                onChanged: (v) => _updateElement(project.id, selectedElement, height: v),
              ),
              _PropertySlider(
                label: 'Rotation',
                value: selectedElement.rotation,
                min: -3.14,
                max: 3.14,
                onChanged: (v) => _updateElement(project.id, selectedElement, rotation: v),
              ),
              _PropertySlider(
                label: 'Opacity',
                value: selectedElement.opacity,
                min: 0.0,
                max: 1.0,
                onChanged: (v) => _updateElement(project.id, selectedElement, opacity: v),
              ),
              if (selectedElement is TextElement) ...[
                const SizedBox(height: 16),
                const Divider(),
                const Text('Typography', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(labelText: 'Content'),
                  controller: TextEditingController(text: selectedElement.text),
                  onSubmitted: (v) => _updateElement(project.id, selectedElement, text: v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedElement.fontFamily ?? 'Roboto',
                  decoration: const InputDecoration(labelText: 'Font Family'),
                  items: StylingPresets.fonts.map((f) {
                    final config = f['config'] as FontConfig;
                    return DropdownMenuItem(
                      value: f['name'] as String,
                      child: Text(f['name'] as String,
                          style: TextStyle(fontFamily: config.family)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) _updateElement(project.id, selectedElement, fontFamily: v);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<FontWeight>(
                        value: selectedElement.fontWeight,
                        decoration: const InputDecoration(labelText: 'Weight'),
                        items: const [
                          DropdownMenuItem(value: FontWeight.w300, child: Text('Light')),
                          DropdownMenuItem(value: FontWeight.w400, child: Text('Normal')),
                          DropdownMenuItem(value: FontWeight.w700, child: Text('Bold')),
                          DropdownMenuItem(value: FontWeight.w900, child: Text('Black')),
                        ],
                        onChanged: (v) {
                          if (v != null) _updateElement(project.id, selectedElement, fontWeight: v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ToggleButtons(
                      isSelected: [
                        selectedElement.textAlign == TextAlign.left,
                        selectedElement.textAlign == TextAlign.center,
                        selectedElement.textAlign == TextAlign.right,
                      ],
                      onPressed: (index) {
                        final align = [TextAlign.left, TextAlign.center, TextAlign.right][index];
                        _updateElement(project.id, selectedElement, textAlign: align);
                      },
                      children: const [
                        Icon(Icons.format_align_left),
                        Icon(Icons.format_align_center),
                        Icon(Icons.format_align_right),
                      ],
                    ),
                  ],
                ),
                _PropertySlider(
                  label: 'Font Size',
                  value: selectedElement.fontSize,
                  min: 8,
                  max: 200,
                  onChanged: (v) => _updateElement(project.id, selectedElement, fontSize: v),
                ),
                _PropertySlider(
                  label: 'Letter Spacing',
                  value: selectedElement.letterSpacing,
                  min: -5,
                  max: 20,
                  onChanged: (v) => _updateElement(project.id, selectedElement, letterSpacing: v),
                ),
                _PropertySlider(
                  label: 'Line Height',
                  value: selectedElement.lineHeight,
                  min: 0.5,
                  max: 3.0,
                  onChanged: (v) => _updateElement(project.id, selectedElement, lineHeight: v),
                ),
                const SizedBox(height: 16),
                const Text('Color', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    0xFF000000,
                    0xFFFFFFFF,
                    0xFFF44336,
                    0xFF2196F3,
                    0xFF4CAF50,
                    0xFFFFEB3B,
                    0xFF9C27B0,
                  ].map((c) {
                    final isSelected = selectedElement.color == c;
                    return InkWell(
                      onTap: () => _updateElement(project.id, selectedElement, color: c),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              if (selectedElement is DeviceElement) ...[
                const SizedBox(height: 16),
                const Divider(),
                const Text('Device Settings', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<DeviceType>(
                  value: selectedElement.deviceType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: DeviceType.phone, child: Text('Phone')),
                    DropdownMenuItem(value: DeviceType.tablet, child: Text('Tablet')),
                  ],
                  onChanged: (v) {
                    if (v != null) _updateElement(project.id, selectedElement, deviceType: v);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  value: selectedElement.screenshotId,
                  decoration: const InputDecoration(labelText: 'Screenshot'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('None')),
                    ...project.screenshots.map((s) {
                      return DropdownMenuItem(value: s.id, child: Text(s.name));
                    }),
                  ],
                  onChanged: (v) => _updateElement(project.id, selectedElement, screenshotId: v),
                ),
                _PropertySlider(
                  label: 'Bezel',
                  value: selectedElement.bezelWidth,
                  min: 0,
                  max: 100,
                  onChanged: (v) => _updateElement(project.id, selectedElement, bezelWidth: v),
                ),
                _PropertySlider(
                  label: 'Corners',
                  value: selectedElement.cornerRadius,
                  min: 0,
                  max: 200,
                  onChanged: (v) => _updateElement(project.id, selectedElement, cornerRadius: v),
                ),
                const SizedBox(height: 16),
                const Text('Frame Color', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    0xFF000000,
                    0xFFFFFFFF,
                    0xFFCCCCCC,
                    0xFF1A1A1A,
                    0xFF333333,
                  ].map((c) {
                    final isSelected = selectedElement.frameColor == c;
                    return InkWell(
                      onTap: () => _updateElement(project.id, selectedElement, frameColor: c),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(projectsProvider.notifier).removeElement(project.id, selectedElement.id);
                  ref.read(editorStateProvider.notifier).selectElement(null);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _updateElement(String projectId, DesignElement element,
      {double? x,
      double? y,
      double? width,
      double? height,
      double? rotation,
      double? opacity,
      String? text,
      double? fontSize,
      String? fontFamily,
      FontWeight? fontWeight,
      TextAlign? textAlign,
      double? letterSpacing,
      double? lineHeight,
      int? color,
      DeviceType? deviceType,
      String? screenshotId,
      double? bezelWidth,
      double? cornerRadius,
      int? frameColor}) {
    DesignElement updated = element;
    if (element is TextElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
        width: width ?? element.width,
        height: height ?? element.height,
        rotation: rotation ?? element.rotation,
        opacity: opacity ?? element.opacity,
        text: text ?? element.text,
        fontSize: fontSize ?? element.fontSize,
        fontFamily: fontFamily ?? element.fontFamily,
        fontWeight: fontWeight ?? element.fontWeight,
        textAlign: textAlign ?? element.textAlign,
        letterSpacing: letterSpacing ?? element.letterSpacing,
        lineHeight: lineHeight ?? element.lineHeight,
        color: color ?? element.color,
      );
    } else if (element is ShapeElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
        width: width ?? element.width,
        height: height ?? element.height,
        rotation: rotation ?? element.rotation,
        opacity: opacity ?? element.opacity,
        color: color ?? element.color,
      );
    } else if (element is ScreenshotElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
        width: width ?? element.width,
        height: height ?? element.height,
        rotation: rotation ?? element.rotation,
        opacity: opacity ?? element.opacity,
      );
    } else if (element is DeviceElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
        width: width ?? element.width,
        height: height ?? element.height,
        rotation: rotation ?? element.rotation,
        opacity: opacity ?? element.opacity,
        deviceType: deviceType ?? element.deviceType,
        screenshotId: screenshotId ?? element.screenshotId,
        bezelWidth: bezelWidth ?? element.bezelWidth,
        cornerRadius: cornerRadius ?? element.cornerRadius,
        frameColor: frameColor ?? element.frameColor,
      );
    }
    ref.read(projectsProvider.notifier).updateElement(projectId, updated);
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Icon(icon),
            Text(label, style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _PropertySlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _PropertySlider({
    required this.label,
    required this.value,
    this.min = 0,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(0)}'),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
