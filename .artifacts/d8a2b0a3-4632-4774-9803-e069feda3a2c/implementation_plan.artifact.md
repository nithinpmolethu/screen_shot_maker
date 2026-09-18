# Implementation Plan — CP-08: Typography Editor

This plan covers the implementation of advanced typography controls for text elements, including font family selection, spacing, alignment, and styling.

## Proposed Changes

### [Component] Data Models

#### [MODIFY] [design_element.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/editor/design_element.dart)
- Update `TextElement` to include:
    - `letterSpacing` (double)
    - `lineHeight` (double)
    - `maxLines` (int?)
    - `shadows` (List of shadow parameters, simplified for now as a single shadow config)

---

### [Component] Rendering Engine

#### [MODIFY] [canvas_preview.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/widgets/canvas_preview.dart)
- Update `_paintText` to utilize the new properties:
    - Apply `letterSpacing` and `height` (line height) to the `TextStyle`.
    - Apply `maxLines` to `TextPainter`.
    - Implement basic text shadow rendering.

---

### [Component] User Interface

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart)
- Expand the **Properties Panel** for `TextElement`:
    - Add sliders for **Letter Spacing** and **Line Height**.
    - Add a dropdown for **Alignment** (Left, Center, Right).
    - Add a weight picker (Light, Normal, Bold, Extra Bold).
    - Add a font family picker (integrating with Google Fonts presets from CP-05).
    - Add a color picker (simplified for now as a set of presets or a hex field).

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure model and UI logic are sound.

### Manual Verification
- Select a text element on the canvas.
- Change its **Font Family** and verify the canvas updates.
- Adjust **Letter Spacing** and **Line Height** sliders; verify the text layout changes in real-time.
- Toggle between **Left, Center, and Right alignment**.
- Change the **Text Color** and verify immediate feedback.
