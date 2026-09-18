import '../models/screenshot_project.dart';

abstract class ProjectRepository {
  Future<List<ScreenshotProject>> getAllProjects();
  Future<ScreenshotProject?> getProject(String id);
  Future<void> saveProject(ScreenshotProject project);
  Future<void> deleteProject(String id);
}
