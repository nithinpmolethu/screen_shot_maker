# Implementation Plan - CP-01: App Shell

This checkpoint implements the main application shell, dashboard, and navigation. It establishes the responsive layout for both desktop and mobile and provides placeholders for future project management features.

## User Review Required

> [!NOTE]
> This checkpoint focuses on the visual shell and navigation. Project persistence and actual project creation will be handled in CP-02. We will use mock data or empty states for the "Recent Projects" section.

## Proposed Changes

### Navigation & Routing

#### [MODIFY] [router.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/app/router.dart)
- Add a `ShellRoute` to wrap the main application screens if a shared navigation component (like a sidebar or bottom bar) is needed.
- Add `/settings` route.
- Add a placeholder `/editor/:projectId` route for future use (triggered by "New Project").

### Feature: App Shell (Home & Dashboard)

#### [MODIFY] [home_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/home/presentation/home_screen.dart)
- Enhance the home screen to match the suggested layout in README.md.
- Implement sections: "Create something beautiful" (Hero/CTA), "Recent Projects", and "Templates".
- Ensure responsiveness: grid layouts for projects and templates that adapt to screen width.

#### [NEW] [settings_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/settings/presentation/settings_screen.dart)
- A simple placeholder screen for application settings.

#### [NEW] [app_shell.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/app/app_shell.dart)
- A responsive wrapper widget.
- **Desktop:** Sidebar or top navigation.
- **Mobile:** Bottom navigation or Drawer.
- Acceptance criteria says "User can navigate between Home, New Project, and Settings".

#### [NEW] Shared Dashboard Widgets
- `RecentProjectCard`: A placeholder card for project previews.
- `SectionHeader`: Standardized title for dashboard sections.

### Core Utilities

#### [NEW] [responsive_layout.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/core/utils/responsive_layout.dart)
- Breakpoints and helper methods for determining screen size (Mobile, Tablet, Desktop).

## Verification Plan

### Automated Tests
- Run `flutter analyze`.
- Run `flutter build web` to ensure responsive layouts compile correctly.

### Manual Verification
- **Web (Desktop):** Verify the sidebar/navigation appears correctly and navigation works.
- **Android (Mobile):** Verify the mobile-optimized navigation (Bottom bar or Drawer) works.
- **Resizing:** On Web, resize the browser to see the transition between mobile and desktop layouts.
- **Empty States:** Verify that "Recent Projects" shows a clear empty state (since no projects exist yet).
