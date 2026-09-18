# Implementation Plan — CP-10: Template Engine

This plan covers the implementation of a data-driven template system that allows users to apply pre-configured layouts to their screenshot projects.

## User Review Required

> [!IMPORTANT]
> **Template Logic:** Applying a template will overwrite the current `DesignDocument` of the project. We'll implement a mapping logic that assigns the project's imported screenshots to the template's designated "slots" (e.g., Slot 1, Slot 2).
> [!NOTE]
> **Built-in Templates:** Initially, templates will be defined in code as objects. In later stages, we can move these to JSON files in assets for easier updates.

## Proposed Changes

### [Component] Data Models

#### [NEW] [template.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/templates/template.dart)
- Define `Template` class with properties: `id`, `name`, `category`, `previewIcon`, and a `DesignDocument` (which may contain placeholders).
- Define `TemplateCategory` enum or string constants.

---

### [Component] Template Feature

#### [NEW] [template_repository.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/templates/data/template_repository.dart)
- Provide a collection of built-in templates.
- Implement initial templates:
    - **Minimal White:** White background, centered phone.
    - **Minimal Black:** Dark background, centered phone.
    - **Ocean Blue:** Blue gradient, tilted phone.
    - **Dual Phone:** Two phones side-by-side.

#### [NEW] [template_service.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/templates/services/template_service.dart)
- Logic to "apply" a template to a project:
    - Iterates through `DesignElement`s in the template.
    - If a `DeviceElement` has a slot index, it assigns the corresponding `screenshotId` from the project's list.
    - Updates the project's design document via `ProjectsProvider`.

---

### [Component] User Interface

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart)
- Update the left sidebar to include a **"Templates"** tab.
- Display a grid of template previews (using icons or basic renderings for now).
- On selection, call the template service to apply the layout.

---

### [Component] Project Model

#### [MODIFY] [screenshot_project.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/screenshot_project.dart)
- (Optional) Track the `templateId` if we want to know which template is currently active, although the design document itself becomes the source of truth once modified.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure model integrity.

### Manual Verification
- Open the editor for a project with 2+ screenshots.
- Open the "Templates" tab.
- Select "Minimal White"; verify the background turns white and a single phone appears with the first screenshot.
- Select "Dual Phone"; verify two phones appear with different screenshots.
- Select "Ocean Blue"; verify the background changes to a gradient and the phone rotates.
- Verify that changes persist after applying a template.
