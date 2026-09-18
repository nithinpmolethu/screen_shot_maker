# Implementation Plan — Fix Gradle "Already Evaluated" Error

This plan addresses the `Cannot run Project.afterEvaluate(Action) when the project is already evaluated` error in the Android build.

## User Review Required

> [!IMPORTANT]
> This change refactors the global SDK override logic to avoid lifecycle conflicts in Gradle.

## Proposed Changes

### [Component] Android Build Configuration

#### [MODIFY] [build.gradle.kts](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/android/build.gradle.kts)
- Combine all `subprojects` logic into a single block.
- Use `plugins.withType` instead of `afterEvaluate` to configure the Android SDK version. This is more robust and avoids the "already evaluated" error because it reacts to the plugin being applied rather than a specific lifecycle stage.
- Explicitly check for and configure both `AppExtension` and `LibraryExtension`.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure no regressions.

### Manual Verification
- Execute `flutter run` on an Android device/emulator. The build should now proceed past the evaluation phase and satisfy the SDK 36 requirement.
