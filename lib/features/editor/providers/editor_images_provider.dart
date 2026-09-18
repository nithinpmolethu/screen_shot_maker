import 'dart:ui' as ui;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../services/image_service.dart';
import '../../projects/providers/projects_provider.dart';

part 'editor_images_provider.g.dart';

@riverpod
class EditorImages extends _$EditorImages {
  @override
  Map<String, ui.Image> build() => {};

  Future<void> loadImagesForProject(String projectId) async {
    final project = await ref.read(projectDetailProvider(projectId).future);
    if (project == null) return;

    final Map<String, ui.Image> newImages = {};
    for (final screenshot in project.screenshots) {
      if (!state.containsKey(screenshot.id)) {
        try {
          final image = await ImageService.loadUiImage(screenshot.originalPath, id: screenshot.id);
          newImages[screenshot.id] = image;
        } catch (e) {
          // Log error
        }
      }
    }

    if (newImages.isNotEmpty) {
      state = {...state, ...newImages};
    }
  }
}
