import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/screenshot_project.dart';
import '../../../data/models/screenshot_item.dart';
import '../../../data/models/editor/design_document.dart';
import '../../../data/models/editor/design_element.dart';
import '../../../data/models/styling/background_config.dart';
import '../../../data/models/styling/font_config.dart';
import '../../../data/models/templates/template.dart';
import '../../../data/repositories/local_project_repository.dart';
import '../../../data/repositories/project_repository.dart';

part 'projects_provider.g.dart';

@riverpod
ProjectRepository projectRepository(ProjectRepositoryRef ref) {
  return LocalProjectRepository();
}

@riverpod
FutureOr<ScreenshotProject?> projectDetail(ProjectDetailRef ref, String id) async {
  final projects = await ref.watch(projectsProvider.future);
  try {
    return projects.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
}

@riverpod
class Projects extends _$Projects {
  @override
  Future<List<ScreenshotProject>> build() async {
    final repository = ref.watch(projectRepositoryProvider);
    return repository.getAllProjects();
  }

  Future<ScreenshotProject> createProject(String name) async {
    final repository = ref.read(projectRepositoryProvider);
    final now = DateTime.now();
    final project = ScreenshotProject(
      id: const Uuid().v4(),
      name: name,
      createdAt: now,
      updatedAt: now,
    );

    await repository.saveProject(project);
    
    // Refresh the list
    ref.invalidateSelf();
    await future;
    
    return project;
  }

  Future<void> renameProject(String id, String newName) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(id);
    
    if (project != null) {
      final updatedProject = project.copyWith(
        name: newName,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> deleteProject(String id) async {
    final repository = ref.read(projectRepositoryProvider);
    await repository.deleteProject(id);
    ref.invalidateSelf();
  }

  Future<void> addScreenshots(String projectId, List<ScreenshotItem> screenshots) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedProject = project.copyWith(
        screenshots: [...project.screenshots, ...screenshots],
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> removeScreenshot(String projectId, String screenshotId) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedScreenshots =
          project.screenshots.where((s) => s.id != screenshotId).toList();
      final updatedProject = project.copyWith(
        screenshots: updatedScreenshots,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> reorderScreenshots(String projectId, int oldIndex, int newIndex) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final screenshots = List<ScreenshotItem>.from(project.screenshots);
      final item = screenshots.removeAt(oldIndex);
      screenshots.insert(newIndex, item);

      final updatedProject = project.copyWith(
        screenshots: screenshots,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> duplicateScreenshot(String projectId, String screenshotId) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final index = project.screenshots.indexWhere((s) => s.id == screenshotId);
      if (index != -1) {
        final original = project.screenshots[index];
        final duplicate = original.copyWith(
          id: const Uuid().v4(),
          name: '${original.name} (copy)',
        );

        final screenshots = List<ScreenshotItem>.from(project.screenshots);
        screenshots.insert(index + 1, duplicate);

        final updatedProject = project.copyWith(
          screenshots: screenshots,
          updatedAt: DateTime.now(),
        );
        await repository.saveProject(updatedProject);
        ref.invalidateSelf();
      }
    }
  }

  Future<void> renameScreenshot(String projectId, String screenshotId, String newName) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final screenshots = project.screenshots.map((s) {
        if (s.id == screenshotId) {
          return s.copyWith(name: newName);
        }
        return s;
      }).toList();

      final updatedProject = project.copyWith(
        screenshots: screenshots,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> replaceScreenshot(String projectId, String screenshotId, ScreenshotItem newItem) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final screenshots = project.screenshots.map((s) {
        if (s.id == screenshotId) {
          return newItem.copyWith(id: s.id); // Keep the same ID
        }
        return s;
      }).toList();

      final updatedProject = project.copyWith(
        screenshots: screenshots,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> removeScreenshots(String projectId, Set<String> screenshotIds) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedScreenshots =
          project.screenshots.where((s) => !screenshotIds.contains(s.id)).toList();
      final updatedProject = project.copyWith(
        screenshots: updatedScreenshots,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> updateBackground(String projectId, BackgroundConfig background) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedProject = project.copyWith(
        design: project.design.copyWith(background: background),
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> updateFont(String projectId, FontConfig font) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedProject = project.copyWith(
        design: project.design.copyWith(font: font),
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> addElement(String projectId, DesignElement element) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedProject = project.copyWith(
        design: project.design.copyWith(
          elements: [...project.design.elements, element],
        ),
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> updateElement(String projectId, DesignElement element) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedElements = project.design.elements.map((e) {
        return e.id == element.id ? element : e;
      }).toList();

      final updatedProject = project.copyWith(
        design: project.design.copyWith(elements: updatedElements),
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> removeElement(String projectId, String elementId) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedElements =
          project.design.elements.where((e) => e.id != elementId).toList();

      final updatedProject = project.copyWith(
        design: project.design.copyWith(elements: updatedElements),
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> updateDesign(String projectId, DesignDocument design) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final updatedProject = project.copyWith(
        design: design,
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }

  Future<void> applyTemplate(String projectId, Template template) async {
    final repository = ref.read(projectRepositoryProvider);
    final project = await repository.getProject(projectId);

    if (project != null) {
      final List<DesignElement> mappedElements = [];
      int slotIndex = 0;

      for (final element in template.design.elements) {
        if (element is DeviceElement) {
          // Map a screenshot if available
          String? screenshotId;
          if (slotIndex < project.screenshots.length) {
            screenshotId = project.screenshots[slotIndex].id;
            slotIndex++;
          }
          
          mappedElements.add(element.copyWith(
            id: const Uuid().v4(), // Give it a real ID for manipulation
            screenshotId: screenshotId,
          ));
        } else {
          mappedElements.add(element);
        }
      }

      final updatedProject = project.copyWith(
        design: template.design.copyWith(elements: mappedElements),
        updatedAt: DateTime.now(),
      );
      await repository.saveProject(updatedProject);
      ref.invalidateSelf();
    }
  }
}
