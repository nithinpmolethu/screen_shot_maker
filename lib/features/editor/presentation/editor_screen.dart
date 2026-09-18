import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/editor/canvas_presets.dart';
import '../../../data/models/editor/design_document.dart';
import '../../../data/models/editor/design_element.dart';
import '../../../data/models/screenshot_project.dart';
import '../../../data/models/styling/background_config.dart';
import '../../../data/models/styling/font_config.dart';
import '../../styling/data/styling_presets.dart';
import '../../templates/data/template_repository.dart';
import '../../projects/providers/projects_provider.dart';
import '../../../services/export_service.dart';
import '../providers/editor_images_provider.dart';
import '../providers/editor_history_provider.dart';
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
  bool _initialized = false;

  void _initializeHistory(DesignDocument design) {
    if (_initialized) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(editorHistoryProvider.notifier).initialize(design);
      setState(() => _initialized = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));
    final history = ref.watch(editorHistoryProvider);
    final selectedId = ref.watch(editorStateProvider);
    final isMobile = ResponsiveLayout.isMobile(context);

    return projectAsync.when(
      data: (project) {
        if (project == null) return const Scaffold(body: Center(child: Text('Project not found')));
        if (!_initialized) _initializeHistory(project.design);

        final workingDesign = history.present;

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
                ref.read(editorHistoryProvider.notifier).undo(),
            const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): () =>
                ref.read(editorHistoryProvider.notifier).undo(),
            const SingleActivator(LogicalKeyboardKey.keyY, control: true): () =>
                ref.read(editorHistoryProvider.notifier).redo(),
            const SingleActivator(LogicalKeyboardKey.keyY, meta: true): () =>
                ref.read(editorHistoryProvider.notifier).redo(),
            const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): () =>
                ref.read(editorHistoryProvider.notifier).redo(),
            const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true): () =>
                ref.read(editorHistoryProvider.notifier).redo(),
            // New shortcuts
            const SingleActivator(LogicalKeyboardKey.delete): () => _deleteSelected(project, workingDesign),
            const SingleActivator(LogicalKeyboardKey.backspace): () => _deleteSelected(project, workingDesign),
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _nudgeSelected(project, workingDesign, const Offset(-1, 0)),
            const SingleActivator(LogicalKeyboardKey.arrowRight): () => _nudgeSelected(project, workingDesign, const Offset(1, 0)),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () => _nudgeSelected(project, workingDesign, const Offset(0, -1)),
            const SingleActivator(LogicalKeyboardKey.arrowDown): () => _nudgeSelected(project, workingDesign, const Offset(0, 1)),
            const SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true): () => _nudgeSelected(project, workingDesign, const Offset(-10, 0)),
            const SingleActivator(LogicalKeyboardKey.arrowRight, shift: true): () => _nudgeSelected(project, workingDesign, const Offset(10, 0)),
            const SingleActivator(LogicalKeyboardKey.arrowUp, shift: true): () => _nudgeSelected(project, workingDesign, const Offset(0, -10)),
            const SingleActivator(LogicalKeyboardKey.arrowDown, shift: true): () => _nudgeSelected(project, workingDesign, const Offset(0, 10)),
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              appBar: AppBar(
                title: Text(isMobile ? project.name : 'Editing: ${project.name}'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.undo),
                    tooltip: 'Undo',
                    onPressed: history.canUndo
                        ? () => ref.read(editorHistoryProvider.notifier).undo()
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.redo),
                    tooltip: 'Redo',
                    onPressed: history.canRedo
                        ? () => ref.read(editorHistoryProvider.notifier).redo()
                        : null,
                  ),
                  const VerticalDivider(),
                  if (!isMobile) ...[
                    IconButton(
                      icon: const Icon(Icons.play_arrow_outlined),
                      tooltip: 'Preview',
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.file_download_outlined),
                      tooltip: 'Export',
                      onPressed: () => _showExportOptions(project, workingDesign),
                    ),
                  ],
                ],
              ),
              body: Row(
                children: [
                  if (!isMobile)
                    Container(
                      width: 250,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      child: _buildSidebar(project, workingDesign),
                    ),
                  if (!isMobile) const VerticalDivider(width: 1),
                  Expanded(
                    child: Container(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      child: CanvasPreview(
                        project: project.copyWith(design: workingDesign),
                      ),
                    ),
                  ),
                  if (!isMobile) const VerticalDivider(width: 1),
                  if (!isMobile)
                    Container(
                      width: 250,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      child: _buildProperties(project, workingDesign),
                    ),
                ],
              ),
              bottomNavigationBar: isMobile
                  ? BottomAppBar(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.layers_outlined),
                            onPressed: () => _showMobileSidebar(project, workingDesign),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => _showMobileAddMenu(project, workingDesign),
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: selectedId != null
                                ? () => _showMobileProperties(project, workingDesign)
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.file_download_outlined),
                            onPressed: () => _showExportOptions(project, workingDesign),
                          ),
                        ],
                      ),
                    )
                  : null,
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: LoadingView(message: 'Loading editor...')),
      error: (err, _) => Scaffold(
        body: ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(projectDetailProvider(widget.projectId)),
        ),
      ),
    );
  }

  Widget _buildSidebar(ScreenshotProject project, DesignDocument workingDesign) {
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
                _buildLayersList(project, workingDesign),
                _buildTemplatesList(project, workingDesign),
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
                    _recordAction(
                        project.id,
                        workingDesign.copyWith(
                          elements: [...workingDesign.elements, element],
                        ));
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
                    _recordAction(
                        project.id,
                        workingDesign.copyWith(
                          elements: [...workingDesign.elements, element],
                        ));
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
                    _recordAction(
                        project.id,
                        workingDesign.copyWith(
                          elements: [...workingDesign.elements, element],
                        ));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayersList(ScreenshotProject project, DesignDocument workingDesign) {
    return workingDesign.elements.isEmpty
        ? const Center(child: Text('No elements yet', style: TextStyle(color: Colors.grey)))
        : ListView.builder(
            itemCount: workingDesign.elements.length,
            itemBuilder: (context, index) {
              final element = workingDesign.elements[index];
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

  Widget _buildTemplatesList(ScreenshotProject project, DesignDocument workingDesign) {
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
            final List<DesignElement> mappedElements = [];
            int slotIndex = 0;
            for (final element in template.design.elements) {
              if (element is DeviceElement) {
                String? screenshotId;
                if (slotIndex < project.screenshots.length) {
                  screenshotId = project.screenshots[slotIndex].id;
                  slotIndex++;
                }
                mappedElements.add(element.copyWith(
                  id: const Uuid().v4(),
                  screenshotId: screenshotId,
                ));
              } else {
                mappedElements.add(element);
              }
            }
            _recordAction(project.id, template.design.copyWith(elements: mappedElements));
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
    if (element is DeviceElement) return Icons.smartphone;
    return Icons.help_outline;
  }

  String _getElementName(DesignElement element) {
    if (element is TextElement) return 'Text: ${element.text}';
    if (element is ShapeElement) return 'Shape';
    if (element is ScreenshotElement) return 'Screenshot';
    if (element is DeviceElement) return 'Device';
    return 'Element';
  }

  Widget _buildProperties(ScreenshotProject project, DesignDocument workingDesign) {
    final selectedId = ref.watch(editorStateProvider);
    if (selectedId == null) {
      return Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Canvas Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Canvas Presets', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<CanvasPreset>(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  hint: const Text('Choose Preset'),
                  items: CanvasPreset.playStorePresets.map((p) {
                    return DropdownMenuItem(
                      value: p,
                      child: Text(p.name, style: const TextStyle(fontSize: 12)),
                    );
                  }).toList(),
                  onChanged: (p) async {
                    if (p != null) {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Resize Canvas?'),
                          content: Text('This will resize the canvas to ${p.width.toInt()}x${p.height.toInt()}. Existing elements may need manual adjustment.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Resize')),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        final nextCanvas = workingDesign.canvas.copyWith(
                          width: p.width,
                          height: p.height,
                        );
                        _recordAction(project.id, workingDesign.copyWith(canvas: nextCanvas));
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _PropertySlider(
                  label: 'Page Count',
                  value: workingDesign.canvas.pageCount.toDouble(),
                  min: 1,
                  max: 10,
                  onChanged: (v) {
                    final nextCanvas = workingDesign.canvas.copyWith(pageCount: v.toInt());
                    _updateLive(project.id, workingDesign.copyWith(canvas: nextCanvas));
                  },
                  onChangeEnd: (v) {
                    final nextCanvas = workingDesign.canvas.copyWith(pageCount: v.toInt());
                    _recordAction(project.id, workingDesign.copyWith(canvas: nextCanvas));
                  },
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Continuous Background', style: TextStyle(fontSize: 12)),
                  value: workingDesign.background.isContinuous,
                  onChanged: (v) {
                    final current = workingDesign.background;
                    BackgroundConfig? next;
                    if (current is SolidBackground) {
                      next = SolidBackground(color: current.color, isContinuous: v);
                    } else if (current is LinearGradientBackground) {
                      next = current.copyWith(isContinuous: v);
                    } else if (current is RadialGradientBackground) {
                      next = current.copyWith(isContinuous: v);
                    } else if (current is ImageBackground) {
                      next = current.copyWith(isContinuous: v);
                    }
                    if (next != null) {
                      _recordAction(project.id, workingDesign.copyWith(background: next));
                    }
                  },
                ),
                const Divider(),
                const SizedBox(height: 16),
                const Text('Background Style', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                // Quick background presets could go here
                ElevatedButton(
                  onPressed: () {
                    // Open styling bottom sheet or dialog
                  },
                  child: const Text('Change Background'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    DesignElement? element;
    try {
      element = workingDesign.elements.firstWhere((e) => e.id == selectedId);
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
                max: workingDesign.canvas.width,
                onChanged: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, x: v, live: true),
                onChangeEnd: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, x: v),
              ),
              _PropertySlider(
                label: 'Y',
                value: selectedElement.y,
                max: workingDesign.canvas.height,
                onChanged: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, y: v, live: true),
                onChangeEnd: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, y: v),
              ),
              _PropertySlider(
                label: 'Width',
                value: selectedElement.width,
                max: workingDesign.canvas.width * 2,
                onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                    width: v, live: true),
                onChangeEnd: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, width: v),
              ),
              _PropertySlider(
                label: 'Height',
                value: selectedElement.height,
                max: workingDesign.canvas.height * 2,
                onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                    height: v, live: true),
                onChangeEnd: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, height: v),
              ),
              _PropertySlider(
                label: 'Rotation',
                value: selectedElement.rotation,
                min: -3.14,
                max: 3.14,
                onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                    rotation: v, live: true),
                onChangeEnd: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, rotation: v),
              ),
              _PropertySlider(
                label: 'Opacity',
                value: selectedElement.opacity,
                min: 0.0,
                max: 1.0,
                onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                    opacity: v, live: true),
                onChangeEnd: (v) =>
                    _updateElement(project.id, workingDesign, selectedElement, opacity: v),
              ),
              if (selectedElement is TextElement) ...[
                const SizedBox(height: 16),
                const Divider(),
                const Text('Typography', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(labelText: 'Content'),
                  controller: TextEditingController(text: selectedElement.text),
                  onSubmitted: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, text: v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedElement.fontFamily ?? 'Roboto',
                  decoration: const InputDecoration(labelText: 'Font Family'),
                  items: StylingPresets.fonts.map((f) {
                    final config = f['config'] as FontConfig;
                    return DropdownMenuItem(
                      value: f['name'] as String,
                      child: Text(f['name'] as String, style: TextStyle(fontFamily: config.family)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      _updateElement(project.id, workingDesign, selectedElement, fontFamily: v);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<FontWeight>(
                        initialValue: selectedElement.fontWeight,
                        decoration: const InputDecoration(labelText: 'Weight'),
                        items: const [
                          DropdownMenuItem(value: FontWeight.w300, child: Text('Light')),
                          DropdownMenuItem(value: FontWeight.w400, child: Text('Normal')),
                          DropdownMenuItem(value: FontWeight.w700, child: Text('Bold')),
                          DropdownMenuItem(value: FontWeight.w900, child: Text('Black')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _updateElement(project.id, workingDesign, selectedElement,
                                fontWeight: v);
                          }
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
                        _updateElement(project.id, workingDesign, selectedElement,
                            textAlign: align);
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
                  onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                      fontSize: v, live: true),
                  onChangeEnd: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, fontSize: v),
                ),
                _PropertySlider(
                  label: 'Letter Spacing',
                  value: selectedElement.letterSpacing,
                  min: -5,
                  max: 20,
                  onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                      letterSpacing: v, live: true),
                  onChangeEnd: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, letterSpacing: v),
                ),
                _PropertySlider(
                  label: 'Line Height',
                  value: selectedElement.lineHeight,
                  min: 0.5,
                  max: 3.0,
                  onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                      lineHeight: v, live: true),
                  onChangeEnd: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, lineHeight: v),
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
                      onTap: () =>
                          _updateElement(project.id, workingDesign, selectedElement, color: c),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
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
                  initialValue: selectedElement.deviceType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: DeviceType.phone, child: Text('Phone')),
                    DropdownMenuItem(value: DeviceType.tablet, child: Text('Tablet')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      _updateElement(project.id, workingDesign, selectedElement, deviceType: v);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: selectedElement.screenshotId,
                  decoration: const InputDecoration(labelText: 'Screenshot'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('None')),
                    ...project.screenshots.map((s) {
                      return DropdownMenuItem(value: s.id, child: Text(s.name));
                    }),
                  ],
                  onChanged: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, screenshotId: v),
                ),
                _PropertySlider(
                  label: 'Bezel',
                  value: selectedElement.bezelWidth,
                  min: 0,
                  max: 100,
                  onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                      bezelWidth: v, live: true),
                  onChangeEnd: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, bezelWidth: v),
                ),
                _PropertySlider(
                  label: 'Corners',
                  value: selectedElement.cornerRadius,
                  min: 0,
                  max: 200,
                  onChanged: (v) => _updateElement(project.id, workingDesign, selectedElement,
                      cornerRadius: v, live: true),
                  onChangeEnd: (v) =>
                      _updateElement(project.id, workingDesign, selectedElement, cornerRadius: v),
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
                      onTap: () =>
                          _updateElement(project.id, workingDesign, selectedElement, frameColor: c),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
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
                  final updatedElements =
                      workingDesign.elements.where((e) => e.id != selectedElement.id).toList();
                  _recordAction(project.id, workingDesign.copyWith(elements: updatedElements));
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

  void _showMobileSidebar(ScreenshotProject project, DesignDocument workingDesign) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2))),
            Expanded(child: _buildSidebar(project, workingDesign)),
          ],
        ),
      ),
    );
  }

  void _showMobileProperties(ScreenshotProject project, DesignDocument workingDesign) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2))),
            Expanded(child: _buildProperties(project, workingDesign)),
          ],
        ),
      ),
    );
  }

  void _showMobileAddMenu(ScreenshotProject project, DesignDocument workingDesign) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Add Element', style: TextStyle(fontWeight: FontWeight.bold))),
            ListTile(
              leading: const Icon(Icons.title),
              title: const Text('Text'),
              onTap: () {
                Navigator.pop(context);
                final element = TextElement(
                  id: const Uuid().v4(),
                  x: 100,
                  y: 100,
                  width: 300,
                  height: 100,
                  text: 'New Text',
                );
                _recordAction(project.id, workingDesign.copyWith(elements: [...workingDesign.elements, element]));
              },
            ),
            ListTile(
              leading: const Icon(Icons.rectangle_outlined),
              title: const Text('Shape'),
              onTap: () {
                Navigator.pop(context);
                final element = ShapeElement(
                  id: const Uuid().v4(),
                  x: 150,
                  y: 150,
                  width: 200,
                  height: 200,
                  shapeType: ShapeType.rectangle,
                  color: Colors.blue.withValues(alpha: 0.5).toARGB32(),
                );
                _recordAction(project.id, workingDesign.copyWith(elements: [...workingDesign.elements, element]));
              },
            ),
            ListTile(
              leading: const Icon(Icons.smartphone),
              title: const Text('Device'),
              onTap: () {
                Navigator.pop(context);
                final element = DeviceElement(
                  id: const Uuid().v4(),
                  x: 200,
                  y: 200,
                  width: 600,
                  height: 1200,
                  deviceType: DeviceType.phone,
                  screenshotId: project.screenshots.isNotEmpty ? project.screenshots.first.id : null,
                );
                _recordAction(project.id, workingDesign.copyWith(elements: [...workingDesign.elements, element]));
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _deleteSelected(ScreenshotProject project, DesignDocument workingDesign) {
    final selectedId = ref.read(editorStateProvider);
    if (selectedId != null) {
      final updatedElements = workingDesign.elements.where((e) => e.id != selectedId).toList();
      _recordAction(project.id, workingDesign.copyWith(elements: updatedElements));
      ref.read(editorStateProvider.notifier).selectElement(null);
    }
  }

  void _nudgeSelected(ScreenshotProject project, DesignDocument workingDesign, Offset delta) {
    final selectedId = ref.read(editorStateProvider);
    if (selectedId != null) {
      final element = workingDesign.elements.firstWhere((e) => e.id == selectedId);
      _updateElement(project.id, workingDesign, element, x: element.x + delta.dx, y: element.y + delta.dy);
    }
  }

  void _updateElement(String projectId, DesignDocument workingDesign, DesignElement element,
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
      int? frameColor,
      bool live = false}) {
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

    final updatedElements = workingDesign.elements.map((e) {
      return e.id == updated.id ? updated : e;
    }).toList();

    final nextDesign = workingDesign.copyWith(elements: updatedElements);
    if (live) {
      _updateLive(projectId, nextDesign);
    } else {
      _recordAction(projectId, nextDesign);
    }
  }

  void _updateLive(String projectId, DesignDocument design) {
    ref.read(editorHistoryProvider.notifier).updatePresent(design);
  }

  Future<void> _showExportOptions(ScreenshotProject project, DesignDocument design) async {
    final format = await showModalBottomSheet<ExportFormat>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Export Project', style: TextStyle(fontWeight: FontWeight.bold))),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('Export as PNG (Lossless)'),
              onTap: () => Navigator.pop(context, ExportFormat.png),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: const Text('Export as JPG'),
              onTap: () => Navigator.pop(context, ExportFormat.jpg),
            ),
            ListTile(
              leading: const Icon(Icons.web_outlined),
              title: const Text('Export as WEBP'),
              onTap: () => Navigator.pop(context, ExportFormat.webp),
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: const Text('Export All as ZIP (PNG)'),
              onTap: () => Navigator.pop(context, ExportFormat.zip),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );

    if (format != null && mounted) {
      _exportDesign(project, design, format);
    }
  }

  Future<void> _exportDesign(ScreenshotProject project, DesignDocument design, ExportFormat format) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      const SnackBar(content: Row(
        children: [
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 16),
          Text('Rendering high-res images...'),
        ],
      ), duration: Duration(seconds: 30)),
    );

    try {
      final loadedImages = ref.read(editorImagesProvider);
      final images = await ExportService.renderDesignToImages(
        design: design,
        loadedImages: loadedImages,
      );

      await ExportService.saveExportedImages(
        images: images,
        projectName: project.name,
        format: format,
      );

      scaffoldMessenger.clearSnackBars();
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Exported ${images.length} pages successfully!')),
      );
    } catch (e) {
      scaffoldMessenger.clearSnackBars();
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _recordAction(String projectId, DesignDocument design) {
    ref.read(editorHistoryProvider.notifier).record(design);
    ref.read(projectsProvider.notifier).updateDesign(projectId, design);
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
  final ValueChanged<double>? onChangeEnd;

  const _PropertySlider({
    required this.label,
    required this.value,
    this.min = 0,
    required this.max,
    required this.onChanged,
    this.onChangeEnd,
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
          onChangeEnd: onChangeEnd,
        ),
      ],
    );
  }
}
