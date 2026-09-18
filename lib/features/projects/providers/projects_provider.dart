import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/screenshot_project.dart';
import '../../../data/repositories/local_project_repository.dart';
import '../../../data/repositories/project_repository.dart';

part 'projects_provider.g.dart';

@riverpod
ProjectRepository projectRepository(ProjectRepositoryRef ref) {
  return LocalProjectRepository();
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
}
