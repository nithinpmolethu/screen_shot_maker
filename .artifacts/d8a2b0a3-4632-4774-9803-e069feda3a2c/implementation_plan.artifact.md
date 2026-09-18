# Implementation Plan — CP-04: Screenshot Organizer

This checkpoint focuses on providing users with tools to organize their imported screenshots. This includes reordering, duplicating, renaming, replacing, and multi-selection for bulk actions.

## User Review Required

> [!IMPORTANT]
> **Reordering UI:** I will use the `reorderable_grid_view` package to provide a smooth drag-and-drop experience. This requires adding a new dependency.
> **Selection Model:** I will implement a local selection state in the `ProjectOrganizerScreen` to handle multi-select actions.

## Proposed Changes

### [Component] Dependencies

#### [MODIFY] [pubspec.yaml](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/pubspec.yaml)
- Add `reorderable_grid_view: ^2.3.1` (or latest stable compatible version).

---

### [Component] State Management

#### [MODIFY] [projects_provider.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/projects/providers/projects_provider.dart)
- Add `reorderScreenshots(String projectId, int oldIndex, int newIndex)`
- Add `duplicateScreenshot(String projectId, String screenshotId)`
- Add `renameScreenshot(String projectId, String screenshotId, String newName)`
- Add `replaceScreenshot(String projectId, String screenshotId, ScreenshotItem newItem)`

---

### [Component] User Interface

#### [MODIFY] [project_organizer_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/projects/presentation/project_organizer_screen.dart)
- Replace `GridView.builder` with `ReorderableGridView.builder`.
- Implement selection state (`Set<String> _selectedIds`).
- Add an `AppBar` that changes when items are selected (showing count and bulk actions like Delete).
- Enhance the `_ScreenshotCard` with:
    - Long press to enter selection mode.
    - Checkbox/Overlay for selection.
    - Context menu (Rename, Replace, Duplicate, Delete).
- Implement "Rename" dialog.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure no regressions.
- Run `flutter build web` to verify web compatibility.

### Manual Verification
- Import multiple screenshots.
- Drag and drop to reorder them; verify the order persists after a reload.
- Long press to select multiple items and delete them at once.
- Duplicate a screenshot and verify it appears in the grid.
- Rename a screenshot and verify the change is reflected.
- Replace a screenshot with a new file.
