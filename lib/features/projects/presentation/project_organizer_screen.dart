import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reorderable_grid_view/reorderable_grid_view.dart';
import 'package:uuid/uuid.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../data/models/editor/design_element.dart';
import '../../../services/image_service.dart';
import '../providers/projects_provider.dart';
import '../../styling/presentation/styling_bottom_sheet.dart';
import '../../../data/models/screenshot_project.dart';
import '../../../data/models/screenshot_item.dart';

class ProjectOrganizerScreen extends ConsumerStatefulWidget {
  final String projectId;

  const ProjectOrganizerScreen({
    super.key,
    required this.projectId,
  });

  @override
  ConsumerState<ProjectOrganizerScreen> createState() => _ProjectOrganizerScreenState();
}

class _ProjectOrganizerScreenState extends ConsumerState<ProjectOrganizerScreen> {
  bool _isImporting = false;
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) _selectedIds.clear();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
    });
  }

  Future<void> _importScreenshots() async {
    final files = await ImageService.pickScreenshots();
    if (files.isEmpty) return;

    setState(() => _isImporting = true);

    try {
      final List<ScreenshotItem> results = await Future.wait(
        files.map((file) => ImageService.processScreenshot(file)),
      );
      
      await ref.read(projectsProvider.notifier).addScreenshots(
            widget.projectId,
            results,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error importing screenshots: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _deleteSelected() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Screenshots?'),
        content: Text('Are you sure you want to delete ${_selectedIds.length} screenshots?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(projectsProvider.notifier).removeScreenshots(
            widget.projectId,
            Set.from(_selectedIds),
          );
      _clearSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));
    final hasSelection = _selectedIds.isNotEmpty;

    return Scaffold(
      appBar: _isSelectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _toggleSelectionMode,
              ),
              title: Text(hasSelection ? '${_selectedIds.length} Selected' : 'Select Items'),
              actions: [
                if (hasSelection)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _deleteSelected,
                  ),
              ],
            )
          : AppBar(
              title: projectAsync.when(
                data: (p) => Text(p?.name ?? 'Project'),
                loading: () => const Text('Loading...'),
                error: (_, __) => const Text('Error'),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_note),
                  tooltip: 'Open Editor',
                  onPressed: () {
                    context.pushNamed(
                      'editor',
                      pathParameters: {'id': widget.projectId},
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.palette_outlined),
                  tooltip: 'Style project',
                  onPressed: () {
                    projectAsync.whenData((p) {
                      if (p != null) {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (context) => StylingBottomSheet(project: p),
                        );
                      }
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.checklist_rtl),
                  tooltip: 'Select multiple',
                  onPressed: _toggleSelectionMode,
                ),
              ],
            ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: projectAsync.when(
          data: (project) {
            if (project == null) {
              return const ErrorView(
                key: ValueKey('not_found'),
                message: 'Project not found',
              );
            }

            return Column(
              key: const ValueKey('data'),
              children: [
                if (_isImporting) const LinearProgressIndicator(),
                Expanded(
                  child: project.screenshots.isEmpty
                      ? _buildEmptyState()
                      : _buildScreenshotGrid(project),
                ),
              ],
            );
          },
          loading: () => const LoadingView(
            key: ValueKey('loading'),
            message: 'Opening project...',
          ),
          error: (err, _) => ErrorView(
            key: const ValueKey('error'),
            message: err.toString(),
            onRetry: () => ref.invalidate(projectDetailProvider(widget.projectId)),
          ),
        ),
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton.extended(
              onPressed: _isImporting ? null : _importScreenshots,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Add Screenshots'),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No screenshots yet',
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload your app screenshots to get started',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenshotGrid(ScreenshotProject project) {
    return ReorderableGridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.6,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: project.screenshots.length,
      onReorder: (oldIndex, newIndex) {
        if (_isSelectionMode) return;
        ref.read(projectsProvider.notifier).reorderScreenshots(
              widget.projectId,
              oldIndex,
              newIndex,
            );
      },
      itemBuilder: (context, index) {
        final screenshot = project.screenshots[index];
        return _ScreenshotCard(
          key: ValueKey(screenshot.id),
          screenshot: screenshot,
          isSelected: _selectedIds.contains(screenshot.id),
          isSelectionMode: _isSelectionMode,
          onTap: () {
            if (_isSelectionMode) {
              _toggleSelection(screenshot.id);
            } else {
              // Add to design as a Device Mockup and navigate to editor
              final element = DeviceElement(
                id: const Uuid().v4(),
                x: 300,
                y: 300,
                width: 600,
                height: 1200,
                deviceType: DeviceType.phone,
                screenshotId: screenshot.id,
              );
              ref.read(projectsProvider.notifier).addElement(widget.projectId, element);
              
              context.pushNamed(
                'editor',
                pathParameters: {'id': widget.projectId},
              );
            }
          },
          onDelete: () => ref.read(projectsProvider.notifier).removeScreenshot(
                widget.projectId,
                screenshot.id,
              ),
          onDuplicate: () => ref.read(projectsProvider.notifier).duplicateScreenshot(
                widget.projectId,
                screenshot.id,
              ),
          onRename: (newName) => ref.read(projectsProvider.notifier).renameScreenshot(
                widget.projectId,
                screenshot.id,
                newName,
              ),
          onReplace: () async {
            final files = await ImageService.pickScreenshots();
            if (files.isNotEmpty) {
              final newItem = await ImageService.processScreenshot(files.first);
              await ref.read(projectsProvider.notifier).replaceScreenshot(
                    widget.projectId,
                    screenshot.id,
                    newItem,
                  );
            }
          },
        );
      },
    );
  }
}

class _ScreenshotCard extends StatelessWidget {
  final ScreenshotItem screenshot;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;
  final ValueChanged<String> onRename;
  final VoidCallback onReplace;

  const _ScreenshotCard({
    super.key,
    required this.screenshot,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onTap,
    required this.onDelete,
    required this.onDuplicate,
    required this.onRename,
    required this.onReplace,
  });

  @override
  Widget build(BuildContext context) {
    final webBytes = kIsWeb ? ImageService.getWebImage(screenshot.id) : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected || (isSelectionMode && isSelected)
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 3)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        // No onLongPress here: ReorderableGridView will handle long-press for reordering
        child: Stack(
          fit: StackFit.expand,
          children: [
            kIsWeb
                ? (webBytes != null
                    ? Image.memory(webBytes, fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.image_not_supported_outlined)))
                : Image.file(
                    File(screenshot.thumbnailPath ?? screenshot.originalPath),
                    fit: BoxFit.cover,
                  ),
            if (isSelectionMode)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    isSelected ? Icons.check : null,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            if (!isSelectionMode)
              Positioned(
                top: 4,
                right: 4,
                child: _ScreenshotMenu(
                  onDelete: onDelete,
                  onDuplicate: onDuplicate,
                  onRename: () => _showRenameDialog(context),
                  onReplace: onReplace,
                ),
              ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: Colors.black.withValues(alpha: 0.6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      screenshot.name,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${screenshot.width}x${screenshot.height}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRenameDialog(BuildContext context) async {
    final controller = TextEditingController(text: screenshot.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Screenshot'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Rename'),
          ),
        ],
      ),
    );

    if (newName != null && newName.trim().isNotEmpty) {
      onRename(newName.trim());
    }
  }
}

class _ScreenshotMenu extends StatelessWidget {
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;
  final VoidCallback onRename;
  final VoidCallback onReplace;

  const _ScreenshotMenu({
    required this.onDelete,
    required this.onDuplicate,
    required this.onRename,
    required this.onReplace,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: PopupMenuButton<String>(
        icon: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.more_vert, size: 16, color: Colors.white),
        ),
        padding: EdgeInsets.zero,
        onSelected: (value) {
          switch (value) {
            case 'duplicate':
              onDuplicate();
              break;
            case 'rename':
              onRename();
              break;
            case 'replace':
              onReplace();
              break;
            case 'delete':
              onDelete();
              break;
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'duplicate',
            child: Row(
              children: [
                Icon(Icons.copy, size: 20),
                SizedBox(width: 8),
                Text('Duplicate'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'rename',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 20),
                SizedBox(width: 8),
                Text('Rename'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'replace',
            child: Row(
              children: [
                Icon(Icons.swap_horiz, size: 20),
                SizedBox(width: 8),
                Text('Replace'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 20, color: Colors.red),
                SizedBox(width: 8),
                Text('Delete', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
