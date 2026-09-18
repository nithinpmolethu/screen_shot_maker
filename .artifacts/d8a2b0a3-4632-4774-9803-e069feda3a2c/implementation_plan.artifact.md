# Implementation Plan — Fix Web Assets & Icons

This plan addresses the issues visible in the web screenshot: icons not loading and screenshots appearing as placeholders.

## User Review Required

> [!NOTE]
> **Web Persistence:** On the web, screenshots will be kept in memory. This means if you refresh the browser page, the screenshot images will disappear (placeholder will show) until you re-import them. A permanent solution (e.g., IndexedDB) is scheduled for later phases.

## Proposed Changes

### [Component] Flutter Configuration

#### [MODIFY] [pubspec.yaml](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/pubspec.yaml)
- Add the `flutter:` section with `uses-material-design: true` to enable Material Icons on all platforms.

---

### [Component] Services

#### [MODIFY] [image_service.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/services/image_service.dart)
- Implement an in-memory cache (`_webImageCache`) specifically for the Web platform.
- Store the picked image bytes in this cache during `processScreenshot`.
- Provide a static method `getWebImage(String id)` to retrieve these bytes.

---

### [Component] User Interface

#### [MODIFY] [project_organizer_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/projects/presentation/project_organizer_screen.dart)
- Update the screenshot grid to check for cached web images.
- Use `Image.memory` to display the screenshot if it exists in the `ImageService` cache.
- Fall back to a descriptive placeholder (e.g., "Image in memory") only if the cache is empty.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure no syntax errors.

### Manual Verification
- Run `flutter run -d chrome` (or refresh the existing session).
- Verify that icons in the sidebar and buttons (Home, Settings, Add) are now visible.
- Import a screenshot and verify it renders in the grid immediately.
