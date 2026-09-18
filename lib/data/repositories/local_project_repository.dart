import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/screenshot_project.dart';
import 'project_repository.dart';

class LocalProjectRepository implements ProjectRepository {
  static const _key = 'screenshot_projects';

  @override
  Future<List<ScreenshotProject>> getAllProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? projectsJson = prefs.getStringList(_key);
    
    if (projectsJson == null) return [];

    return projectsJson
        .map((json) => ScreenshotProject.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<ScreenshotProject?> getProject(String id) async {
    final projects = await getAllProjects();
    try {
      return projects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveProject(ScreenshotProject project) async {
    final prefs = await SharedPreferences.getInstance();
    final projects = await getAllProjects();
    
    final index = projects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      projects[index] = project;
    } else {
      projects.add(project);
    }

    final projectsJson = projects
        .map((p) => jsonEncode(p.toJson()))
        .toList();
    
    await prefs.setStringList(_key, projectsJson);
  }

  @override
  Future<void> deleteProject(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final projects = await getAllProjects();
    
    projects.removeWhere((p) => p.id == id);

    final projectsJson = projects
        .map((p) => jsonEncode(p.toJson()))
        .toList();
    
    await prefs.setStringList(_key, projectsJson);
  }
}
