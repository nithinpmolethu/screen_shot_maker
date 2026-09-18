# Screenshot Maker — Architecture Decisions

This document records decisions that should remain stable unless there is a strong technical reason to change them.

## 1. Platforms

Target platforms:

- Android
- Web

The architecture must avoid unnecessary platform-specific logic.

---

## 2. Architecture

Use feature-first architecture.

```text
lib/
├── app/
├── core/
├── data/
├── services/
└── features/
    ├── home/
    ├── projects/
    ├── editor/
    ├── templates/
    ├── assets/
    ├── fonts/
    ├── backgrounds/
    ├── export/
    └── settings/
```

---

## 3. State Management

Use Riverpod unless a later documented decision changes this.

Keep state separated by responsibility:

```text
ProjectState
EditorState
TemplateState
AssetState
ExportState
SettingsState
```

Do not create one global state object containing the entire application.

---

## 4. Design Document

The editor must be driven by a serializable design document.

```text
DesignDocument
├── canvas
├── background
├── elements
├── metadata
└── export configuration
```

The design document must not depend on Flutter widgets.

---

## 5. Elements

Use typed design elements.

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

Each element should support, where applicable:

```text
id
x
y
width
height
rotation
opacity
zIndex
visible
locked
```

---

## 6. Template System

Templates must be data-driven.

Prefer:

```text
JSON template
    ↓
DesignDocument
    ↓
Renderer
```

Do not create a separate Flutter screen for every template.

Adding a template should normally require:

```text
template JSON
+
preview asset
```

rather than new application code.

---

## 7. Rendering

The editor preview and export renderer must use the same design model and coordinate system.

```text
                 DesignDocument
                       |
              +--------+--------+
              |                 |
        Editor Renderer    Export Renderer
              |                 |
          Preview UI        PNG/JPG/etc.
```

The exported result should match the editor preview as closely as possible.

---

## 8. Image Handling

Original screenshots and preview thumbnails are separate concepts.

Rules:

- Keep original images at source quality.
- Generate smaller previews/thumbnails for UI.
- Do not put large image byte arrays unnecessarily into state.
- Avoid copying image bytes during normal editing.
- Cache previews.
- Load large images lazily where possible.
- Export from the original/high-resolution source.
- Keep image processing separate from interactive UI where possible.

---

## 9. Persistence

Use a repository abstraction.

The UI should not directly depend on the storage implementation.

```text
UI
 ↓
Repository
 ↓
Storage implementation
```

Android and Web storage can use different implementations behind the same interface.

---

## 10. Responsive Design

The product has two major editor modes:

### Desktop Web

- Left toolbar
- Central canvas
- Right properties panel
- Bottom screenshot strip
- Mouse/keyboard interactions

### Mobile Android

- Canvas
- Bottom sheets
- Touch gestures
- Compact controls

Do not simply shrink the desktop editor onto a phone.

---

## 11. Performance

High-resolution screenshots are expected.

Avoid:

- Rebuilding the entire canvas unnecessarily.
- Full-resolution image decoding for thumbnails.
- Duplicating image bytes.
- Recreating unchanged painters/renderers.
- Loading all template assets at startup.

Prefer:

- Lazy loading
- Thumbnail caching
- Repaint boundaries
- Fine-grained state updates
- Background/isolated processing where appropriate

---

## 12. Export

Export should be treated as a separate service.

```text
ExportService
```

It should accept a design document and output configuration.

The editor should not contain export implementation details.

---

## 13. File Naming

Use Dart's standard:

```text
lowercase_with_underscores.dart
```

Examples:

```text
design_document.dart
template_repository.dart
export_service.dart
screenshot_element.dart
```

---

## 14. Naming

Use clear domain names.

Prefer:

```text
ScreenshotProject
DesignDocument
Template
DesignElement
ExportProfile
DeviceFrame
```

Avoid generic names such as:

```text
Data
Manager
Helper
Utils
Thing
Item
```

unless their purpose is genuinely generic.

---

## 15. Dependencies

Do not add packages simply because they are popular.

Before adding a package:

1. Check whether Flutter/Dart already provides the functionality.
2. Check Android/Web compatibility.
3. Check maintenance status.
4. Add the smallest dependency that solves the problem.

Document important dependency decisions here.

---

## 16. AI Coding Rules

When using an AI coding assistant:

- Read README.md first.
- Read IMPLEMENTATION_PLAN.md.
- Read this file.
- Inspect existing code before changing it.
- Implement only the requested checkpoint.
- Do not implement future checkpoints.
- Do not rewrite unrelated files.
- Preserve working functionality.
- Explain architectural changes.
- Run `flutter analyze`.
- Fix compilation/analyzer errors before declaring success.
- Provide manual testing steps.
- Report the checkpoint as PASS only when it is testable.

---

## 17. Product Scope

The initial product is a screenshot generator, not a general-purpose design application.

Prioritize:

```text
Import
→ Template
→ Customize
→ Preview
→ Export
```

Do not allow secondary features to delay this core workflow.
