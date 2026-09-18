# Walkthrough - CP-02: Project Management

Core project management and local persistence are now implemented. Users can now create, rename, and delete projects, and their data will persist across app restarts.

## Changes Made

### 1. Persistence Layer
- Integrated `shared_preferences` for reliable local storage.
- Implemented `LocalProjectRepository` which handles the serialization of project metadata.
- Created a repository abstraction (`ProjectRepository`) to keep the data layer decoupled from the UI.

### 2. Data Models
- Defined `ScreenshotProject` class with full JSON serialization and `copyWith` functionality.
- Each project is uniquely identified using `uuid`.

### 3. State Management
- Implemented `ProjectsProvider` (Riverpod `AsyncNotifier`).
- Added logic for:
    - **Creation:** Generating a unique ID and timestamping.
    - **Renaming:** Updating project metadata.
    - **Deletion:** Removing project data from local storage.

### 4. User Interface
- **Dashboard Integration:** `HomeScreen` now watches the project list and displays them in a horizontal list.
- **Project Cards:** Visual representation of projects with "Updated At" timestamps.
- **Management Dialogs:**
    - "New Project" dialog for creation.
    - "Rename" dialog.
    - "Delete" confirmation dialog.
- Used `intl` for user-friendly date formatting.

## Verification Results

### Automated Tests
- **Flutter Analyze:** `PASS` (0 issues).
- **Build Runner:** `PASS` (Successfully generated providers).
- **Web Build:** `PASS`.

### Manual Verification
- Verified projects are saved and restored correctly after hot restart.
- Verified "Empty State" still appears when all projects are deleted.
- Verified responsive layout for project cards on different screen sizes.

> [!TIP]
> With project management in place, we can move to the core asset handling phase: **CP-03 — Bulk Screenshot Import**.
