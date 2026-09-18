# Implementation Plan — CP-05: Assets, Fonts & Backgrounds

This checkpoint focuses on building the foundational styling system for the screenshots. We will implement models and providers for backgrounds (colors, gradients, images) and fonts.

## Proposed Changes

### [Component] Data Models

#### [NEW] [background_config.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/styling/background_config.dart)
- Define a sealed class `BackgroundConfig`.
- Implement sub-classes: `SolidBackground`, `GradientBackground` (Linear/Radial), and `ImageBackground`.
- Include JSON serialization for persistence.

#### [NEW] [font_config.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/styling/font_config.dart)
- Define `FontConfig` to store font family, source (Google Fonts/System), and default weights.

---

### [Component] Styling Feature

#### [NEW] [styling_presets.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/styling/data/styling_presets.dart)
- Provide a set of curated background and font presets (e.g., "Minimal Blue", "Sunset Gradient", "Modern Sans").

#### [NEW] [styling_provider.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/styling/providers/styling_provider.dart)
- Create a provider to manage the currently selected background and font for a project.

---

### [Component] User Interface

#### [MODIFY] [project_organizer_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/projects/presentation/project_organizer_screen.dart)
- Add a "Styling" tab or a section in the UI where users can pick a background and font.
- For now, this could be a simple BottomSheet or a secondary view in the organizer.

---

### [Component] Project Model

#### [MODIFY] [screenshot_project.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/data/models/screenshot_project.dart)
- Add `BackgroundConfig background` and `FontConfig font` to the project model to persist styling choices.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure model and JSON logic are correct.

### Manual Verification
- Open a project in the organizer.
- Select a background preset (e.g., a linear gradient).
- Select a font preset.
- Verify the choices are saved (by navigating back and forth).
- (Visuals will be fully rendered in CP-06/CP-07, but CP-05 ensures the selection logic works).
