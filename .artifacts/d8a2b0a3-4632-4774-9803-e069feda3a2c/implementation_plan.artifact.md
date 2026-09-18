# Implementation Plan — Upgrade AGP and Kotlin Versions

This plan addresses the warnings regarding outdated Android Gradle Plugin (AGP) and Kotlin versions.

## Proposed Changes

### [Component] Android Build Configuration

#### [MODIFY] [settings.gradle.kts](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/android/settings.gradle.kts)
- Upgrade `com.android.application` to version `8.11.1`.
- Upgrade `org.jetbrains.kotlin.android` to version `2.2.20`.

#### [MODIFY] [app/build.gradle.kts](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/android/app/build.gradle.kts)
- Ensure `compileSdk` and `targetSdk` are aligned with the new versions (36 is already set in `local.properties`).

## Verification Plan

### Automated Tests
- Run `flutter analyze` to verify configuration validity.

### Manual Verification
- Run `flutter run` on an Android device to confirm the build warnings are gone and the app builds successfully.
