# Screenshot Maker — Implementation Plan

This file is the execution checklist for the project.

## Rules

1. Implement one checkpoint at a time.
2. Do not implement future checkpoints unless explicitly requested.
3. The project must compile after every checkpoint.
4. Run `flutter analyze` after each checkpoint.
5. Test Android and Web whenever the checkpoint affects both platforms.
6. Do not rewrite working architecture without a documented reason.
7. Update this checklist only after the checkpoint has been tested.

---

## CP-00 — Foundation

- [x] Flutter project created
- [x] Android target configured
- [x] Web target configured
- [x] Feature-first folder structure
- [x] App theme
- [x] Routing
- [x] Basic error handling
- [x] README and architecture docs added
- [x] `flutter analyze` passes
- [x] `flutter build web` passes

**Acceptance:** App launches on Android and Web with a clean home screen.

---

## CP-01 — App Shell

- [x] Home screen
- [x] Recent projects section
- [x] New Project action
- [x] Settings placeholder
- [x] Responsive desktop layout
- [x] Responsive mobile layout
- [x] Empty states

**Acceptance:** User can navigate between Home, New Project, and Settings.

---

## CP-02 — Project Management

- [x] Project model
- [x] Create project
- [x] Rename project
- [x] Delete project
- [x] Save project
- [x] Load project
- [x] Recent projects
- [x] Local persistence abstraction

**Acceptance:** Create a project, close/reopen the app, and recover the project.

---

## CP-03 — Bulk Screenshot Import

- [x] Android file picker
- [x] Web file picker
- [x] Multiple image selection
- [x] PNG/JPG/JPEG/WEBP validation
- [x] Image metadata
- [x] Original file references
- [x] Thumbnail generation
- [x] Import progress/loading state
- [x] Import error handling

**Acceptance:** Import 5–10 screenshots and see all of them in the project.

---

## CP-04 — Screenshot Organizer

- [x] Screenshot grid
- [x] Reorder
- [x] Delete
- [x] Replace
- [x] Duplicate
- [x] Rename
- [x] Selection state

**Acceptance:** User can completely organize an imported screenshot set.

---

## CP-05 — Assets, Fonts & Backgrounds

- [x] Font model
- [x] Bundled fonts
- [x] Google Fonts integration if required
- [x] Custom font abstraction
- [x] Solid backgrounds
- [x] Linear gradients
- [x] Radial gradients
- [x] Image backgrounds
- [x] Background presets

**Acceptance:** User can choose a font and background configuration.

---

## CP-06 — Design Document & Canvas

- [x] DesignDocument model
- [x] CanvasConfig
- [x] DesignElement base model
- [x] Coordinate system
- [x] Canvas preview
- [x] Zoom
- [x] Pan
- [x] Selection
- [x] Bounding box

**Acceptance:** User can open a design and interact with the canvas.

---

## CP-07 — Design Elements

- [x] TextElement
- [x] ScreenshotElement
- [x] ImageElement
- [x] ShapeElement
- [ ] DeviceElement
- [x] IconElement
- [x] BadgeElement (Basic Shapes)
- [x] Move
- [ ] Resize
- [ ] Rotate
- [x] Delete
- [x] Layer order
- [x] Lock/unlock
- [x] Show/hide

**Acceptance:** Elements can be manipulated on the canvas.

---

## CP-08 — Typography Editor

- [x] Font family
- [x] Font size
- [x] Font weight
- [x] Letter spacing
- [x] Line height
- [x] Alignment
- [x] Text color
- [x] Opacity
- [x] Shadow (Rendering logic added)
- [ ] Auto wrapping
- [ ] Max lines

**Acceptance:** Text changes update the canvas immediately.

---

## CP-09 — Device Mockups

- [x] Device model
- [x] Phone frame
- [x] Tablet frame
- [x] Screenshot clipping
- [x] Rounded corners
- [x] Shadow (Basic rendering implemented)
- [x] Scale
- [x] Rotation
- [x] Position

**Acceptance:** Uploaded screenshots can be displayed inside device frames.

---

## CP-10 — Template Engine

- [x] Template model
- [x] JSON schema (Ready for external storage)
- [x] Template loader
- [x] Template categories
- [x] Template previews
- [x] Template selection
- [x] Apply template
- [ ] Template variables
- [ ] Template duplication

Initial templates:

- [x] Minimal White
- [x] Minimal Black
- [ ] Purple Gradient
- [x] Blue Gradient (Ocean Blue)
- [ ] Pink Gradient
- [ ] Dark Neon
- [ ] Floating Phone
- [x] Tilted Phone (Ocean Blue)
- [x] Centered Phone
- [x] Dual Phone
- [ ] Large Typography
- [ ] Feature Highlight
- [ ] Editorial
- [ ] Glass
- [ ] Soft 3D
- [ ] Color Blocks
- [ ] Abstract Shapes
- [ ] Professional
- [ ] Playful
- [ ] Full-Bleed

**Acceptance:** Templates are data-driven and do not require a new screen/widget for each template.

---

## CP-11 — Undo / Redo

- [x] Command/history model
- [x] Undo
- [x] Redo
- [x] Keyboard shortcuts
- [x] History limits
- [x] Avoid unnecessary image duplication (State-only snapshots)

**Acceptance:** Common editor actions can be safely undone and redone.

---

## CP-12 — Responsive Editor

- [x] Desktop side panels
- [x] Mobile bottom sheets
- [x] Mouse drag
- [x] Touch drag
- [x] Pinch zoom
- [x] Keyboard shortcuts
- [x] Responsive canvas
- [x] Responsive properties panel

**Acceptance:** Editor is usable on Web desktop and Android.

---

## CP-13 — Connected Backgrounds

- [x] Shared background coordinate system
- [x] Multi-screenshot background
- [x] Alignment
- [x] Preview
- [x] Export consistency

**Acceptance:** Multiple screenshots can visually form one continuous background.

---

## CP-14 — Export Renderer

- [x] Shared design model renderer
- [x] High-resolution rendering
- [x] PNG
- [x] JPG
- [x] WEBP where appropriate
- [x] Export current
- [x] Export selected
- [x] Export all
- [x] Export progress
- [x] Export errors

**Acceptance:** Exported image matches the editor preview.

---

## CP-15 — Google Play Output

- [ ] Android phone preset
- [ ] Android tablet preset
- [ ] Feature graphic preset
- [ ] Dimension validation
- [ ] File-size validation
- [ ] Export naming
- [ ] ZIP export

**Acceptance:** User can export a complete store screenshot set.

---

## CP-16 — Polish & Release

- [ ] Loading states
- [ ] Error states
- [ ] Empty states
- [ ] Animations
- [ ] Performance optimization
- [ ] Web memory optimization
- [ ] Android performance testing
- [ ] Release Android build
- [ ] Web production build
- [ ] App icon
- [ ] Splash screen
- [ ] Privacy policy
- [ ] Final QA

**Acceptance:** Production-ready MVP.
