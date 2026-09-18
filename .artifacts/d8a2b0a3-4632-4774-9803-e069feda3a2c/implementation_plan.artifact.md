# Implementation Plan — CP-07: Design Elements

This checkpoint focuses on implementing the actual elements that make up a design (Text, Screenshots, Shapes) and the core interactions required to manipulate them on the canvas.

## User Review Required

> [!IMPORTANT]
> **Rendering Approach:** I will continue using `CustomPainter` for rendering elements to ensure consistency between the editor preview and future image exports.
> **Interaction Model:** I will implement a "Bounding Box" with handles for selected elements to allow moving, resizing, and rotating.

## Proposed Changes

### [Component] Element Data Models

#### [MODIFY] [design_element.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/editor/design_element.dart)
- Update `fromJson` to support concrete subclasses.
- Add `copyWith` and common fields if missing.

#### [NEW] Concrete Element Classes
- `TextElement`: Stores text content, font settings, and colors.
- `ScreenshotElement`: Reference to a `ScreenshotItem` ID.
- `ShapeElement`: Stores shape type (Rectangle/Circle/RoundedRect) and styling.
- `ImageElement`: Reference to a generic image asset/file.

---

### [Component] Rendering Engine

#### [MODIFY] [canvas_preview.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/widgets/canvas_preview.dart)
- Update `_CanvasPainter` to render each element type.
- Implement text rendering using `TextPainter`.
- Implement image rendering for screenshots (using a cache for performance).

---

### [Component] Interaction & State

#### [NEW] [editor_state.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/providers/editor_provider.dart) (Update)
- Add `selectedElementId` to the state.
- Add methods: `addElement`, `updateElement`, `removeElement`, `reorderElement` (zIndex).

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart)
- Implement `GestureDetector` over the canvas to handle:
    - **Tapping:** Select an element.
    - **Dragging:** Move the selected element.
- Add a "Toolbar" to the sidebar to add new elements (Text, Shapes).
- Implement a "Property Panel" (right sidebar) that updates based on the selected element type (e.g., Change font size for Text, Color for Shapes).

---

### [Component] Layer Management

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart)
- Implement the "Layers" list in the left sidebar.
- Allow users to toggle visibility and lock/unlock elements.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure model integrity.

### Manual Verification
- Add a Text element and verify it appears on the canvas.
- Add a Screenshot element and verify it renders the selected image.
- Move an element by dragging it.
- Resize an element using corner handles.
- Change an element's properties (e.g., color, text) and verify immediate updates.
- Toggle visibility in the layers panel.
