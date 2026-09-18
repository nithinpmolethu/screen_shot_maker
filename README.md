# Screenshot Maker

A Flutter-based screenshot design and generation tool for creating polished, store-ready app screenshots for Google Play and other app stores.

The goal is to make screenshot creation fast for developers: upload multiple real app screenshots, choose a visual template, customize typography/backgrounds/device frames, preview the complete set, and export high-resolution images.

The product is inspired by the general workflow of tools such as AppScreens: template-based screenshot creation, bulk importing, reusable styles, responsive layouts, and store-ready exports. It should have its own UI, templates, visual language, and implementation.

## Platforms

- Android
- Web

## Product Vision

Screenshot Maker should allow a developer to go from:

`App screenshots → Template → Customize → Preview → Export`

without needing Photoshop, Figma, or other design software.

The editor should feel like a lightweight visual design tool rather than a normal form-based Flutter app.

---

# Core Features

## 1. Project Management

Users can create and manage screenshot projects.

Each project contains:

- Project name
- App name
- App icon
- App screenshots
- Selected template
- Canvas/device configuration
- Typography settings
- Background settings
- Screenshot layout settings
- Export settings
- Optional localized variants

Example:

```text
WarrantyVault
├── Screenshot 01
├── Screenshot 02
├── Screenshot 03
├── Screenshot 04
├── Screenshot 05
├── Template: Modern Gradient
├── Font: Inter
├── Background: Purple Gradient
└── Export: Google Play Phone
```

---

# 2. Bulk Screenshot Upload

Users should be able to upload multiple screenshots at once.

Supported sources:

- File picker
- Drag and drop on Web
- Android gallery/file picker

Supported formats:

- PNG
- JPG
- JPEG
- WEBP

Example workflow:

```text
Upload Screenshots
        ↓
Select 1–20 images
        ↓
Analyze dimensions
        ↓
Create screenshot items
        ↓
Assign each image to a template/layout
```

The editor should automatically detect:

- Width
- Height
- Aspect ratio
- Orientation
- File type

Images should be preserved at high quality.

---

# 3. Screenshot Organizer

After upload, show all screenshots in a visual list/grid.

Users can:

- Reorder screenshots
- Rename screenshots
- Replace screenshot
- Duplicate screenshot
- Delete screenshot
- Hide/show screenshot
- Drag to reorder

Example:

```text
┌────────────┐ ┌────────────┐ ┌────────────┐
│ Screenshot │ │ Screenshot │ │ Screenshot │
│     01     │ │     02     │ │     03     │
└────────────┘ └────────────┘ └────────────┘
      ↕              ↕              ↕
    Drag           Drag           Drag
```

---

# 4. Template System

Templates are the main feature.

A template should define:

- Canvas
- Background
- Device position
- Device scale
- Text position
- Text alignment
- Text size
- Text color
- Screenshot position
- Screenshot clipping
- Shadows
- Decorative elements
- Spacing
- Optional badges
- Optional app icon
- Optional logo

Templates should be data-driven instead of hardcoded widgets.

Example template JSON:

```json
{
  "id": "modern_gradient_01",
  "name": "Modern Gradient",
  "category": "modern",
  "canvas": {
    "width": 1080,
    "height": 1920
  },
  "background": {
    "type": "gradient",
    "colors": [
      "#6C63FF",
      "#9C7CFF"
    ],
    "angle": 135
  },
  "elements": [
    {
      "type": "title",
      "x": 80,
      "y": 100,
      "width": 920,
      "fontSize": 76,
      "fontWeight": 700,
      "alignment": "center"
    },
    {
      "type": "device",
      "x": 140,
      "y": 420,
      "width": 800,
      "height": 1450,
      "rotation": 0
    }
  ]
}
```

Templates should be reusable and editable.

---

# 5. Template Categories

Initial template categories:

## Minimal

- White background
- Black typography
- Simple device
- Large headline
- Lots of whitespace

## Gradient

- Purple
- Blue
- Pink
- Orange
- Green
- Multi-color gradients

## Dark

- Black
- Dark gray
- Neon accents
- Glass effects

## 3D

- Perspective device
- Large shadows
- Floating screenshots

## Editorial

- Large typography
- Asymmetric layouts
- Magazine-style composition

## Playful

- Rounded shapes
- Bubbles
- Bright colors
- Fun typography

## Professional

- Corporate
- Finance
- Business
- Productivity

## App Category

Templates can later be grouped into:

- Finance
- Health
- Fitness
- Food
- Shopping
- Productivity
- Education
- Travel
- Social
- Photo & Video
- Utility
- Developer Tools
- Lifestyle

---

# 6. Canvas Editor

The editor should provide a visual canvas.

Users should be able to:

- Move elements
- Resize elements
- Rotate elements
- Align elements
- Duplicate elements
- Delete elements
- Change layer order
- Lock elements
- Hide elements

Recommended editor structure:

```text
┌─────────────────────────────────────────────┐
│ Toolbar                                     │
├──────────────┬──────────────────┬───────────┤
│              │                  │           │
│  Templates   │                  │ Properties│
│              │      Canvas      │           │
│  Elements    │                  │           │
│              │                  │           │
│  Assets      │                  │           │
│              │                  │           │
├──────────────┴──────────────────┴───────────┤
│ Screenshot thumbnails                       │
└─────────────────────────────────────────────┘
```

---

# 7. Device Frames

Support device mockups around screenshots.

Initial styles:

- Frameless
- Simple phone
- Rounded phone
- Modern Android phone
- Tablet
- Outline phone
- Dark phone
- Light phone

Device configuration:

```text
Device
├── Type
├── Width
├── Height
├── Corner radius
├── Scale
├── Rotation
├── Position
├── Frame color
├── Shadow
└── Screen image
```

The device should support:

- Screenshot clipping
- Rounded corners
- Drop shadow
- Optional reflection
- Optional bezel

---

# 8. Fonts

Support both built-in and custom fonts.

Initial font sources:

- Google Fonts
- Bundled fonts
- User-uploaded fonts

Typography controls:

- Font family
- Font size
- Font weight
- Letter spacing
- Line height
- Text alignment
- Text color
- Gradient text
- Shadow
- Stroke
- Opacity

Example:

```text
Headline
Font: Inter
Weight: 800
Size: 76
Line height: 0.95
Letter spacing: -1.5
Alignment: Center
```

Custom fonts should be optional and loaded safely.

---

# 9. Background System

Support:

### Solid

```text
#FFFFFF
#000000
#F5F5F7
```

### Gradients

- Linear
- Radial
- Multi-stop

### Images

- Local image
- Uploaded image
- Template image

### Decorative backgrounds

- Blobs
- Circles
- Waves
- Grid
- Dots
- Noise
- Abstract shapes

Background controls:

- Color
- Gradient colors
- Angle
- Opacity
- Blur
- Scale
- Position
- Overlay

---

# 10. Connected / Panoramic Backgrounds

Allow a screenshot set to visually connect across multiple images.

Example:

```text
Screenshot 1       Screenshot 2       Screenshot 3

┌───────────┐      ┌───────────┐      ┌───────────┐
│   ↘       │      │      ↘    │      │       ↘   │
│     BACK  │ ---> │   GROUND  │ ---> │    IMAGE  │
│           │      │           │      │           │
└───────────┘      └───────────┘      └───────────┘
```

The same background coordinate system should be used across the entire screenshot set.

---

# 11. Text / Caption System

Each screenshot can have:

- Headline
- Subtitle
- Badge
- Small label
- Feature text
- App name
- Logo

Example:

```text
POWERFUL
WARRANTY
TRACKING

Keep every receipt
and warranty in one place.
```

Text should support:

- Auto wrapping
- Auto sizing
- Max lines
- Text overflow handling
- Rich text spans
- Emoji
- Highlighted words

---

# 12. Shapes and Design Elements

Allow:

- Rectangle
- Rounded rectangle
- Circle
- Line
- Blob
- Triangle
- Star
- SVG
- Icon
- Image

Each element should support:

- Position
- Size
- Rotation
- Fill
- Stroke
- Opacity
- Shadow
- Blur
- Layer order

---

# 13. Screenshot Variants

A project should support multiple visual variants.

Example:

```text
WarrantyVault
│
├── Purple Gradient
├── Dark Neon
├── Minimal White
└── Blue Professional
```

Users can duplicate an entire project or template configuration and create variants without re-uploading screenshots.

Useful for:

- ASO testing
- Different campaigns
- Different app categories
- Seasonal designs
- Different branding

---

# 14. Localization

Future feature.

Support:

```text
English
German
French
Spanish
Italian
Portuguese
Hindi
Arabic
Japanese
Korean
```

The same screenshot layout should be reusable while changing:

- Caption
- Font
- Text size
- Direction
- Spacing

RTL support should be considered from the beginning.

---

# 15. Google Play Export

The primary target is Google Play.

The export engine should support configurable output sizes rather than hardcoding one size.

Example configuration:

```json
{
  "platform": "google_play",
  "device": "android_phone",
  "width": 1080,
  "height": 1920,
  "format": "png"
}
```

Also support:

- Android phone
- Android tablet
- Feature graphic
- Custom dimensions

The application should validate:

- Width
- Height
- Aspect ratio
- File format
- File size
- Number of screenshots

Store requirements should be represented by versioned configuration so they can be updated without redesigning the editor.

---

# 16. Export

Export options:

- PNG
- JPG
- WEBP where appropriate

Quality:

- High resolution
- Configurable compression
- Transparent background where supported by the design

Export modes:

```text
Export Current
Export All
Export Selected
Export Variant
Export ZIP
```

Example:

```text
screenshot-01.png
screenshot-02.png
screenshot-03.png
screenshot-04.png
screenshot-05.png
```

---

# 17. ZIP Export

For bulk export:

```text
ScreenshotMaker/
├── android-phone/
│   ├── screenshot-01.png
│   ├── screenshot-02.png
│   └── screenshot-03.png
│
├── android-tablet/
│   ├── screenshot-01.png
│   └── screenshot-02.png
│
└── feature-graphic/
    └── feature-graphic.png
```

---

# 18. Project Persistence

Projects should be saved locally.

For Flutter:

- Android: app storage
- Web: IndexedDB / browser storage

Potential future backend:

- Firebase
- Supabase
- Custom API

Project data should be serializable.

Example:

```text
Project
├── Metadata
├── Screenshots
├── Template
├── Elements
├── Fonts
├── Background
├── Export profiles
└── Variants
```

---

# 19. Recommended Flutter Architecture

Use a feature-first architecture.

```text
lib/
├── main.dart
│
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
│
├── core/
│   ├── constants/
│   ├── extensions/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── home/
│   ├── projects/
│   ├── editor/
│   ├── templates/
│   ├── assets/
│   ├── fonts/
│   ├── backgrounds/
│   ├── export/
│   └── settings/
│
├── data/
│   ├── models/
│   ├── repositories/
│   └── datasources/
│
└── services/
    ├── image_service.dart
    ├── export_service.dart
    ├── font_service.dart
    └── storage_service.dart
```

---

# 20. Recommended State Management

Use a predictable state-management architecture.

Possible choice:

- Riverpod

Use separate state for:

```text
ProjectState
EditorState
TemplateState
AssetState
ExportState
SettingsState
```

Avoid putting the entire editor state into one giant provider.

---

# 21. Editor Data Model

The editor should use a scene/layer model.

Example:

```dart
class DesignDocument {
  final String id;
  final CanvasConfig canvas;
  final BackgroundConfig background;
  final List<DesignElement> elements;
}
```

Elements:

```dart
sealed class DesignElement {
  String get id;
}
```

Possible elements:

```text
TextElement
ImageElement
ScreenshotElement
DeviceElement
ShapeElement
SvgElement
BadgeElement
IconElement
```

Each element should contain:

```text
id
x
y
width
height
rotation
opacity
zIndex
locked
visible
```

---

# 22. Rendering Architecture

The editor preview and export renderer should use the same layout model.

Important principle:

```text
ONE DESIGN MODEL
      ↓
┌───────────────┐
│ Editor Preview│
└───────────────┘
      ↓
┌───────────────┐
│ Export Engine │
└───────────────┘
```

Do not build one layout for the editor and a separate unrelated layout for export.

This prevents differences between what the user sees and what gets exported.

For Flutter rendering, investigate:

- CustomPainter
- RepaintBoundary
- Canvas
- PictureRecorder
- dart:ui
- image package where appropriate

---

# 23. Responsive Editor

The editor must work on:

- Desktop Web
- Tablet
- Android

Desktop/Web should provide:

- Side panels
- Keyboard shortcuts
- Mouse drag
- Zoom
- Pan

Mobile should provide:

- Bottom sheets
- Touch drag
- Pinch zoom
- Simplified property controls

Example shortcuts:

```text
Delete       Delete selected element
Cmd/Ctrl + Z Undo
Cmd/Ctrl + Y Redo
Cmd/Ctrl + D Duplicate
Arrow Keys   Move element
Shift + Arrow Larger movement
Cmd/Ctrl + S Save
```

---

# 24. Undo / Redo

The editor should support history.

Example:

```text
Action History

Upload Screenshot
Add Title
Move Device
Change Background
Change Font
Resize Title
```

Users should be able to undo and redo changes.

The history system should avoid storing unnecessary full image copies.

---

# 25. Template Marketplace / Library

Future feature.

Template metadata:

```json
{
  "id": "template_001",
  "name": "Minimal Product",
  "category": "minimal",
  "premium": false,
  "preview": "assets/templates/minimal.png",
  "templateFile": "assets/templates/minimal.json"
}
```

Later templates could be downloaded from a remote API.

---

# 26. Home Screen

Suggested UI:

```text
Screenshot Maker

Create something beautiful.

[ + New Project ]

Recent Projects

┌──────────────┐
│ Preview      │
│              │
│ WarrantyVault│
└──────────────┘

┌──────────────┐
│ Preview      │
│              │
│ Fitness App  │
└──────────────┘

Templates

[ Minimal ] [ Gradient ] [ Dark ] [ 3D ]
```

---

# 27. New Project Flow

```text
New Project
     ↓
Choose platform
     ↓
Choose canvas/device
     ↓
Upload screenshots
     ↓
Choose template
     ↓
Customize
     ↓
Preview
     ↓
Export
```

The first version should minimize setup and get users into the editor quickly.

---

# 28. MVP

The first release should NOT attempt to implement every feature.

### MVP Phase 1

Implement:

- Android
- Web
- Project creation
- Bulk screenshot upload
- Screenshot reorder
- 10–20 templates
- Canvas editor
- Text
- Images
- Screenshot placement
- Device frame
- Solid backgrounds
- Gradient backgrounds
- Basic fonts
- Basic element positioning
- Undo/redo
- Google Play phone export
- PNG export
- ZIP export
- Local project persistence

### Phase 2

Add:

- Custom fonts
- Custom images
- Advanced shapes
- More device frames
- Android tablet
- Feature graphic
- Template duplication
- Project duplication
- Better export validation
- Panoramic backgrounds

### Phase 3

Add:

- Localization
- RTL
- AI caption generation
- AI translation
- Cloud projects
- Template marketplace
- Google Play Console integration
- App Store export
- ASO variants

---

# 29. Performance Requirements

The editor may contain several high-resolution screenshots, so performance is critical.

Rules:

- Do not decode full-resolution images unnecessarily.
- Generate preview thumbnails.
- Cache decoded images.
- Avoid rebuilding the complete canvas for every small state change.
- Use repaint boundaries.
- Keep image processing off the UI thread where possible.
- Dispose image resources correctly.
- Avoid copying large byte arrays repeatedly.
- Use lazy loading for template previews.
- Keep export rendering separate from interactive editing.

Web performance is especially important because browser memory can become a limitation with multiple large screenshots.

---

# 30. Design Principles

The application itself should feel:

- Modern
- Premium
- Minimal
- Fast
- Developer-focused
- Visually rich
- Easy to understand

Avoid making it look like a generic admin dashboard.

The editor should feel closer to a lightweight design tool.

Use:

- Rounded cards
- Clean typography
- Subtle borders
- Clear hierarchy
- Smooth transitions
- Large previews
- Contextual controls

---

# 31. Important Product Principle

The application should not simply be a collection of static templates.

The core system should be:

```text
Template
   +
User Screenshots
   +
Design Variables
   ↓
Responsive Layout Engine
   ↓
Multiple Store Outputs
```

Changing the template should not require rebuilding the project.

Changing the canvas size should preserve the layout relationships.

---

# 32. Suggested Initial Templates

Create these first:

```text
01. Minimal White
02. Minimal Black
03. Purple Gradient
04. Blue Gradient
05. Pink Gradient
06. Dark Neon
07. Floating Phone
08. Tilted Phone
09. Centered Phone
10. Dual Phone
11. Large Typography
12. Feature Highlight
13. Editorial
14. Glassmorphism
15. Soft 3D
16. Color Blocks
17. Abstract Shapes
18. Professional
19. Playful
20. Full-Bleed Screenshot
```

Each template should be represented as editable configuration rather than custom code.

---

# 33. Non-Goals for Initial Version

Do not initially implement:

- Social media editor
- Full Photoshop-style image editing
- Video editing
- Complex vector drawing
- Real-time multiplayer
- AI image generation
- Full design marketplace
- Direct store publishing

Focus on one excellent workflow:

**Create app-store screenshots quickly.**

---

# 34. Development Roadmap

## Milestone 1

Flutter project setup and architecture.

## Milestone 2

Project creation + local storage.

## Milestone 3

Bulk image import and screenshot organizer.

## Milestone 4

Canvas editor.

## Milestone 5

Template engine.

## Milestone 6

Typography and background systems.

## Milestone 7

Device mockups.

## Milestone 8

Export engine.

## Milestone 9

Web optimization.

## Milestone 10

Polish, animations, onboarding and release.

---

# 35. Definition of Done for MVP

A user should be able to:

1. Open Screenshot Maker.
2. Create a project.
3. Upload 5–10 app screenshots at once.
4. Reorder the screenshots.
5. Select a template.
6. Enter a headline/subtitle for each screenshot.
7. Change the font.
8. Change the background.
9. Change the device frame.
10. Adjust screenshot position/scale.
11. Preview all screenshots.
12. Export the entire set as PNG.
13. Export the set as a ZIP.
14. Reopen the project later and continue editing.

If all of these work smoothly, the MVP is complete.

---

# Inspiration / Reference

The general product workflow is inspired by modern app-store screenshot generators such as AppScreens, which provides template-based layouts, bulk screenshot import, editable typography, device frames, backgrounds, responsive outputs, localization, and store-ready exports.

Reference:

https://appscreens.com/

Do not copy AppScreens' proprietary UI, templates, branding, text, assets, or implementation. Build an original visual system and template library.

---

# Final Goal

Screenshot Maker should make this workflow feel effortless:

```text
        YOUR APP
           ↓
   Upload Screenshots
           ↓
    Choose a Style
           ↓
     Add Captions
           ↓
    Customize Fonts
           ↓
    Change Background
           ↓
     Device Mockups
           ↓
       Preview Set
           ↓
      Export PNG/ZIP
           ↓
      Google Play
```

The product should prioritize speed, visual quality, reusable templates, and a smooth editing experience over feature count.
