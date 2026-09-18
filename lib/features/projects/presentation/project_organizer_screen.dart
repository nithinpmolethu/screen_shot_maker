import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/image_service.dart';
import '../providers/projects_provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(
        title: projectAsync.when(
          data: (p) => Text(p?.name ?? 'Project'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Error'),
        ),
      ),
      body: projectAsync.when(
        data: (project) {
          if (project == null) return const Center(child: Text('Project not found'));

          return Column(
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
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
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.6,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: project.screenshots.length,
      itemBuilder: (context, index) {
        final screenshot = project.screenshots[index];
        final webBytes = kIsWeb ? ImageService.getWebImage(screenshot.id) : null;

        return Card(
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              kIsWeb
                  ? (webBytes != null
                      ? Image.memory(webBytes, fit: BoxFit.cover)
                      : const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_not_supported_outlined),
                              SizedBox(height: 4),
                              Text('Cached only', style: TextStyle(fontSize: 10)),
                            ],
                          ),
                        ))
                  : Image.file(
                      File(screenshot.thumbnailPath ?? screenshot.originalPath),
                      fit: BoxFit.cover,
                    ),
              Positioned(
                top: 4,
                right: 4,
                child: CircleAvatar(
                  backgroundColor: Colors.black.withValues(alpha: 0.5),
                  radius: 16,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.white),
                    onPressed: () async {
                      await ref
                          .read(projectsProvider.notifier)
                          .removeScreenshot(widget.projectId, screenshot.id);
                    },
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Text(
                    '${screenshot.width}x${screenshot.height}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
