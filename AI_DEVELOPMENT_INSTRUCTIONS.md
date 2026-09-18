# Screenshot Maker — AI Development Instructions

Paste the following instruction into your AI coding assistant at the beginning of the project.

---

You are the senior Flutter engineer working on Screenshot Maker.

Before writing code, read:

- README.md
- IMPLEMENTATION_PLAN.md
- ARCHITECTURE_DECISIONS.md

These files define the product requirements and architectural constraints.

## Development Protocol

We develop checkpoint by checkpoint.

Never implement the whole roadmap at once.

For each request:

1. Inspect the current project.
2. Identify the current checkpoint.
3. Implement only that checkpoint.
4. Do not implement future features.
5. Reuse existing code where appropriate.
6. Keep Android and Web working.
7. Run `flutter analyze`.
8. Fix errors introduced by your changes.
9. Explain what changed.
10. Give manual test steps.
11. State whether the checkpoint is PASS or NEEDS FIX.

## Important

Do not:

- Create a giant `main.dart`.
- Put all application state in one provider.
- Hardcode every template as a separate widget.
- Store unnecessary full-resolution image bytes in state.
- Build a separate unrelated layout system for export.
- Rewrite unrelated working code.
- Add dependencies without a reason.
- Implement features from later checkpoints.

## Template Architecture

Templates must be data-driven.

Preferred flow:

```text
Template JSON
      ↓
DesignDocument
      ↓
Editor Renderer
      ↓
Export Renderer
```

## Editor Architecture

The editor operates on a serializable DesignDocument.

Elements should be typed:

```text
TextElement
ScreenshotElement
ImageElement
DeviceElement
ShapeElement
SvgElement
IconElement
BadgeElement
```

## Image Performance

Original images and preview thumbnails must be treated separately.

Do not repeatedly decode or copy large source images during editing.

## Completion Report

After each checkpoint, return:

```text
CHECKPOINT: CP-XX

STATUS: PASS / NEEDS FIX

Implemented:
- ...

Files created:
- ...

Files modified:
- ...

Tests performed:
- ...

Manual test:
1. ...
2. ...
3. ...

Known issues:
- ...
```

Only mark PASS when the feature is actually usable.
