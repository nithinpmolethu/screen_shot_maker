# Implementation Plan — CP-09: Device Mockups

This plan covers the implementation of device frames (mockups) for screenshots, including phone and tablet frames with clipping and styling.

## User Review Required

> [!IMPORTANT]
> **Device Frames:** I will implement device frames using `CustomPainter` to draw the bezels and handles. This ensures they are fully resolution-independent and serializable.
> **Clipping:** Screenshots will be clipped to fit within the device frame's screen area using `canvas.clipRRect`.

## Proposed Changes

### [Component] Data Models

#### [MODIFY] [design_element.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/editor/design_element.dart)
- Add `DeviceElement` class.
- Include `deviceType` (Phone, Tablet), `screenshotId`, `frameColor`, and `bezelWidth`.
- Update `DesignElement.fromJson` to support `device`.

---

### [Component] Rendering Engine

#### [MODIFY] [canvas_preview.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/widgets/canvas_preview.dart)
- Update `_CanvasPainter` to render `DeviceElement`.
- Implement `_paintDevice` which:
    - Draws the device frame (outer bezel).
    - Draws the device screen area.
    - Clips and draws the screenshot (if `screenshotId` is provided).
    - Adds subtle details like a speaker grille or notch (optional/basic for now).

---

### [Component] User Interface

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart)
- Add a "Device" tool to the sidebar.
- Implement a **Device Selection** dialog or dropdown in the property panel.
- Allow users to pick which screenshot (from the project's imported list) to display in the frame.
- Add sliders for `bezelWidth` and `cornerRadius` in the property panel for devices.

---

### [Component] Asset Handling

#### [MODIFY] [canvas_preview.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/widgets/canvas_preview.dart) (Update)
- Implement an image cache/provider to load and render the actual screenshot bytes in the `CustomPainter` instead of just a placeholder. This is necessary for the "Export" match requirement.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure model and UI logic are sound.

### Manual Verification
- Add a **Device** element to the canvas.
- Select a screenshot to be displayed inside it.
- Verify the screenshot is correctly clipped to the frame's rounded corners.
- Change the device type (Phone vs Tablet) and verify the frame updates.
- Adjust the device position, rotation, and scale on the canvas.
