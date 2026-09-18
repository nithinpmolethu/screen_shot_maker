# Implementation Plan - CP-02: Project Management

This checkpoint implements the core project management logic, including data models, local persistence, and the ability to create, rename, and delete projects.

## User Review Required

> [!IMPORTANT]
> I will be adding `shared_preferences` for local storage and `uuid` for unique ID generation.
> For this checkpoint, the "New Project" flow will be a simple dialog to get the project name, and it will navigate to the (placeholder) editor.

## Proposed Changes

### Dependencies Layer

#### [MODIFY] [pubspec.yaml](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/pubspec.yaml)
- Add `shared_preferences: ^2.2.3`
- Add `uuid: ^4.3.3`

### Data Layer (Models)

#### [NEW] [screenshot_project.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/screenshot_project.dart)
- Define `ScreenshotProject` model.
- Include fields: `id`, `name`, `createdAt`, `updatedAt`, `appName`.
- Add `toJson` and `fromJson` for persistence.

### Data Layer (Repositories)

#### [NEW] [project_repository.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/repositories/project_repository.dart)
- Define `ProjectRepository` interface.
- Methods: `getAllProjects()`, `getProject(id)`, `saveProject(project)`, `deleteProject(id)`.

#### [NEW] [local_project_repository.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/repositories/local_project_repository.dart)
- Implement `ProjectRepository` using `SharedPreferences`.

### State Management

#### [NEW] [projects_provider.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/projects/providers/projects_provider.dart)
- Create `projectsProvider` (AsyncNotifier) to manage the list of projects.
- Implement methods: `createProject(name)`, `deleteProject(id)`, `renameProject(id, newName)`.

### Presentation Layer

#### [MODIFY] [home_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/home/presentation/home_screen.dart)
- Watch `projectsProvider`.
- Replace the empty state in "Recent Projects" with a list/grid of actual projects.
- Wire up the "New Project" button to a creation dialog.

#### [NEW] [create_project_dialog.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/projects/presentation/create_project_dialog.dart)
- Simple dialog to input a project name.

## Verification Plan

### Automated Tests
- Run `flutter analyze`.

### Manual Verification
1. Open the app.
2. Click "New Project".
3. Enter a name and save.
4. Verify the new project appears in the "Recent Projects" section.
5. Close and reopen the app (or hot restart).
6. Verify the project is still there.
7. Test deleting a project.
8. Test renaming a project (via long press or options menu on the card).
