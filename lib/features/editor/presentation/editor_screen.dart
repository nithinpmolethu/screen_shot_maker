import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/editor/design_element.dart';
import '../../../data/models/screenshot_project.dart';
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
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Add Elements', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Row(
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
                  text: 'Double tap to edit',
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
          ],
        ),
        const Divider(),
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Layers', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: project.design.elements.isEmpty
              ? const Center(child: Text('No elements yet', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  itemCount: project.design.elements.length,
                  itemBuilder: (context, index) {
                    final element = project.design.elements[index];
                    return ListTile(
                      leading: Icon(_getElementIcon(element)),
                      title: Text(_getElementName(element)),
                      onTap: () {
                        ref.read(editorStateProvider.notifier).selectElement(element.id);
                      },
                      selected: ref.watch(editorStateProvider) == element.id,
                    );
                  },
                ),
        ),
      ],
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
              Text('ID: ${element.id.substring(0, 8)}...', style: const TextStyle(fontSize: 10)),
              const SizedBox(height: 16),
              _PropertySlider(
                label: 'X',
                value: element.x,
                max: project.design.canvas.width,
                onChanged: (v) => _updateElement(project.id, element!, x: v),
              ),
              _PropertySlider(
                label: 'Y',
                value: element.y,
                max: project.design.canvas.height,
                onChanged: (v) => _updateElement(project.id, element!, y: v),
              ),
              if (element is TextElement) ...[
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(labelText: 'Content'),
                  controller: TextEditingController(text: element.text),
                  onSubmitted: (v) => _updateElement(project.id, element!, text: v),
                ),
                _PropertySlider(
                  label: 'Font Size',
                  value: element.fontSize,
                  min: 8,
                  max: 200,
                  onChanged: (v) => _updateElement(project.id, element!, fontSize: v),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(projectsProvider.notifier).removeElement(project.id, element!.id);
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
      {double? x, double? y, String? text, double? fontSize}) {
    DesignElement updated = element;
    if (element is TextElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
        text: text ?? element.text,
        fontSize: fontSize ?? element.fontSize,
      );
    } else if (element is ShapeElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
      );
    } else if (element is ScreenshotElement) {
      updated = element.copyWith(
        x: x ?? element.x,
        y: y ?? element.y,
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
