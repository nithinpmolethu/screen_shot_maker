# Implementation Plan — CP-11: Undo / Redo

This plan covers the implementation of a robust Undo/Redo system for the editor, allowing users to revert and re-apply design changes.

## User Review Required

> [!IMPORTANT]
> **State Decoupling:** To support Undo/Redo efficiently, I will decouple the editor's *active* design state from the global project list. The design will be persisted to the main project model when the user performs a significant action or leaves the editor.
> [!NOTE]
> **History Depth:** I will limit the history stack to the last 50 actions to ensure optimal memory usage on both mobile and web.

## Proposed Changes

### [Component] State Management

#### [NEW] [editor_history_provider.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/providers/editor_history_provider.dart)
- Define `EditorHistoryState` class to hold `past`, `present`, and `future` states of the `DesignDocument`.
- Implement `EditorHistory` notifier:
    - `undo()`: Move present to future, pop from past to present.
    - `redo()`: Move present to past, pop from future to present.
    - `record(DesignDocument next)`: Push current present to past, set new present, clear future.
    - `initialize(DesignDocument initial)`: Set the starting point.

---

### [Component] Editor Logic

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart)
- Update to watch `editorHistoryProvider` instead of `projectDetailProvider` for the design document during active editing.
- Initialize the history provider when the editor opens using the project's current design.
- Wrap movement/property updates to use `history.record()`.

#### [MODIFY] [canvas_preview.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/widgets/canvas_preview.dart)
- Ensure drag operations (onPanUpdate) only record the *final* position on `onPanEnd` to avoid flooding the history with intermediate steps.

---

### [Component] User Interface

#### [MODIFY] [editor_screen.dart](file:///Users/admin/AndroidStudioProjects/screen_shot_maker/lib/features/editor/presentation/editor_screen.dart) (UI)
- Add **Undo** and **Redo** icon buttons to the AppBar.
- Visually disable buttons when no actions are available in the respective stacks.
- (Bonus) Implement basic keyboard listener for `Ctrl+Z` / `Cmd+Z`.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure state logic is correct.

### Manual Verification
- **Record:** Add an element, move it, and change its color.
- **Undo:** Tap Undo; verify the color reverts. Tap Undo again; verify the element moves back.
- **Redo:** Tap Redo; verify the element moves forward.
- **Persistence:** Undo some changes, then leave the editor and return. Verify the state matches where you left off.
- **Keyboard:** Use `Cmd+Z` / `Ctrl+Z` to verify shortcuts work on Web/Desktop.
