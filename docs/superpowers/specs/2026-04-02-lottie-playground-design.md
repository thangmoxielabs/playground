# Lottie Playground — Design Spec

## Overview
A single-page Flutter web app for loading and debugging Lottie animations, styled with shadcn_ui. Hosted on GitHub Pages.

## Input Methods
Two tabs (ShadTabs) at the top:
1. **Upload File** — drag-and-drop zone + file picker button for `.json` Lottie files
2. **Paste JSON** — ShadTextarea for pasting raw Lottie JSON + "Load" button

## Animation Display
- Lottie animation rendered via `lottie: ^3.3.2`, centered in a ShadCard
- Reasonable max size, responsive to viewport

## Debug Controls
Below the animation display:
- **Play / Pause / Stop** — ShadButton row
- **Speed** — ShadSlider (0.25x to 3x, default 1x)
- **Loop** — ShadSwitch (default on)
- **Frame scrubber** — ShadSlider to seek to any frame
- **Info panel** — ShadCard showing: duration, frame count, frame rate, JSON size

## UI Framework
- `shadcn_ui: ^0.52.0` as the UI library
- `ShadApp` root widget
- `ShadSlateColorScheme` for neutral look
- Dark/light mode toggle via ShadButton in top-right corner

## Dependencies
```yaml
shadcn_ui: ^0.52.0
lottie: ^3.3.2
file_picker: ^8.0.0
```

## Hosting
- GitHub Pages via `gh-pages` branch
- Build: `flutter build web --base-href /playground/`
- Deploy: push `build/web` contents to `gh-pages` branch

## Out of Scope
- No multiple animations side-by-side
- No Lottie editing capabilities
- No dotLottie (.lottie) support
- No backend — everything client-side
