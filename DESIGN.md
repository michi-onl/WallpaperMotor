---
name: WallpaperMachine
description: A quiet macOS gallery where the wallpapers are the exhibits.
colors:
  accent: "#0063d6"
  accent-dark: "#80bbff"
  primary: "#006ff0"
  primary-hover: "#0062d4"
  primary-active: "#0055b8"
  on-primary: "#ffffff"
  focus: "#097bff"
  focus-dark: "#80bbff"
  background: "#ffffff"
  background-dark: "#1d1d1f"
  surface: "#f7f7f8"
  surface-dark: "#222224"
  card: "#ffffff"
  card-dark: "#2a2a2c"
  well: "#f2f2f4"
  well-dark: "#2a2a2c"
  media-well: "#e9e9ed"
  media-well-dark: "#151517"
  text: "#1d1d1f"
  text-dark: "#f2f2f4"
  muted: "#6e6e73"
  muted-dark: "#a1a1a7"
  tag-ink: "#4a4a4f"
  tag-ink-dark: "#d1d1d6"
  badge: "#e3e3e8"
  badge-dark: "#48484c"
  hover: "rgba(0, 0, 0, 0.05)"
  hover-dark: "rgba(255, 255, 255, 0.07)"
  pressed: "rgba(0, 0, 0, 0.09)"
  pressed-dark: "rgba(255, 255, 255, 0.12)"
  danger: "#c4161c"
  danger-dark: "#ff7b72"
  warning: "#915200"
  warning-dark: "#ffcf66"
  approved: "#248a3d"
  approved-dark: "#4cd964"
  heart: "#e0245e"
  heart-dark: "#ff5c86"
  mark-fill: "rgba(0, 0, 0, 0.58)"
  mark-glyph: "#ffffff"
typography:
  page-title:
    fontFamily: "system-ui"
    fontSize: "22px"
    fontWeight: 700
  title:
    fontFamily: "system-ui"
    fontSize: "17px"
    fontWeight: 700
  headline:
    fontFamily: "system-ui"
    fontSize: "15px"
    fontWeight: 600
  section-header:
    fontFamily: "system-ui"
    fontSize: "13px"
    fontWeight: 600
  body:
    fontFamily: "system-ui"
    fontSize: "13px"
    fontWeight: 400
  control:
    fontFamily: "system-ui"
    fontSize: "13px"
    fontWeight: 500
  label:
    fontFamily: "system-ui"
    fontSize: "12.5px"
    fontWeight: 500
  callout:
    fontFamily: "system-ui"
    fontSize: "12px"
    fontWeight: 400
  callout-strong:
    fontFamily: "system-ui"
    fontSize: "12px"
    fontWeight: 600
  footnote:
    fontFamily: "system-ui"
    fontSize: "11.5px"
    fontWeight: 400
  caption:
    fontFamily: "system-ui"
    fontSize: "11px"
    fontWeight: 400
  control-small:
    fontFamily: "system-ui"
    fontSize: "11px"
    fontWeight: 500
  badge:
    fontFamily: "system-ui"
    fontSize: "11px"
    fontWeight: 600
  eyebrow:
    fontFamily: "system-ui"
    fontSize: "10px"
    fontWeight: 600
    letterSpacing: "0.4px"
  mark:
    fontFamily: "system-ui"
    fontSize: "9.5px"
    fontWeight: 700
rounded:
  button-small: "5px"
  button-compact: "7px"
  card: "10px"
  settings-group: "12px"
  capsule: "9999px"
spacing:
  tight: "4px"
  related: "6px"
  default: "8px"
  row-inset: "12px"
  grid-gap: "14px"
  page-inset: "20px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.body}"
    rounded: "{rounded.capsule}"
    padding: "0 14px"
    height: "28px"
  button-primary-active:
    backgroundColor: "{colors.primary-active}"
  button-secondary:
    backgroundColor: "{colors.hover}"
    textColor: "{colors.text}"
    typography: "{typography.body}"
    rounded: "{rounded.capsule}"
    padding: "0 14px"
    height: "28px"
  button-secondary-active:
    backgroundColor: "{colors.pressed}"
  toolbar-capsule:
    backgroundColor: "{colors.hover}"
    textColor: "{colors.text}"
    typography: "{typography.label}"
    rounded: "{rounded.capsule}"
    padding: "0 10px"
    height: "26px"
  tag-chip:
    backgroundColor: "{colors.badge}"
    textColor: "{colors.tag-ink}"
    typography: "{typography.control-small}"
    rounded: "{rounded.capsule}"
    padding: "3px 8px"
  card:
    backgroundColor: "{colors.card}"
    rounded: "{rounded.card}"
  settings-group:
    backgroundColor: "{colors.well}"
    rounded: "{rounded.settings-group}"
  tile-mark:
    backgroundColor: "{colors.mark-fill}"
    textColor: "{colors.mark-glyph}"
    rounded: "{rounded.capsule}"
    size: "20px"
---

# Design System: WallpaperMachine

This file says which part of the design system to use and when. The Swift code is the source
of truth for values: [`Theme/`](App/Views/ControlPanel/Theme) for color and type,
[`Components/`](App/Views/ControlPanel/Components) for controls. The tokens above are a
snapshot of the Neutral tone with the default accent. `-dark` marks the dark-appearance value,
and 1 px stands for 1 pt. What each appearance setting does is in
[docs/features/appearance.md](docs/features/appearance.md).

## Overview

**Creative North Star: "The Quiet Gallery"**

The wallpapers are the exhibits. The interface is the wall they hang on, the frame around them
and the caption beside them. It supplies almost no color of its own, so the strongest color on
screen is normally somebody's artwork.

The gallery is a Mac app first. Window chrome, menus, symbols and keyboard behavior are the
system's. The layout borrows Wallpaper Engine's image-first browsing and right-hand property
inspector, but not its Windows decorations. Controls are small, rows are dense and text is
short, because people come here to pick and adjust a wallpaper.

Seasonal looks are the one deliberate exception: a temporary costume over the same layout and
components.

**Key Characteristics:**
- Artwork carries the color; surfaces stay neutral.
- One accent, chosen by the user and fitted for contrast.
- Compact system type, from 9.5 to 22 pt.
- Depth comes from surface steps and hairlines, rarely from shadows.
- Light, dark, every tone, Solid and Liquid Glass are equal citizens.

## Colors

Neutral surfaces, one adjustable accent and a few colors with fixed meanings. Views read them
from `@Environment(\.panelTheme)`.

### Primary
- **Accent** (`theme.accent.accent`): links, selected text and active toolbar capsules.
- **Accent fill** (`theme.accent.primary`, label in `onPrimary`): the main action, a required
  tag and an attention badge. The label is white or ink, whichever the accent needs.
- **Accent line and focus** (`primaryLine`, `focus`): selection rings and keyboard focus.
- **Raw accent** (`base`): swatches only. It is not fitted for contrast.

### Neutral
- **Background, surface, card** (`background`, `surface`, `card`): the page; bars and side
  columns; grouped rows.
- **Wells** (`well`, `mediaWell`): Settings groups; the space behind artwork while it loads.
- **Text and muted** (`text`, `muted`): content; secondary lines, notes and group headings.
- **Hairlines** (`line`, `divider`): the stronger and the quieter separator.
- **States** (`hover`, `pressed`, `selected`): translucent, so they work on any surface.

### Semantic
- **Danger** (`danger`): destructive actions, errors and excluded tags.
- **Warning** (`warning`): something needs attention but still works.
- **Approved** (`approved`) and **heart** (`heart`): Wallpaper Engine approval; favorites.

### Named Rules
**The Earned Accent Rule.** Filled accent is reserved for primary actions, selection and status.
Filter must never compete with Apply or Download.

**The Any Picture Rule.** Anything drawn over artwork uses the `mark…`, `scrim…` and `control…`
colors. They are the same in every look, because the picture underneath can be any color.

**The Fitted Color Rule.** Never derive a shade from the accent by hand. Users can pick any hex
value, and `AccentPalette` is what keeps it readable.

## Typography

**Font:** the macOS system font, through the `PanelFont` roles.

The scale is compact and separates levels by weight more than by size. Roles are named for what
the text is, and they are the same in every look.

### Hierarchy
- **Page title** (bold, 22 pt): a Settings or About page.
- **Title** (bold, 17 pt): the wallpaper or work an inspector shows.
- **Headline** (semibold, 15 pt): compact page titles and the Now Playing title.
- **Section header** (semibold, 13 pt): the heading over a group of rows.
- **Body** (regular, 13 pt): running text, row labels, regular and compact buttons.
- **Control** (medium, 13 pt): tab names and the title over the filters.
- **Label** (medium, 12.5 pt): toolbar capsules and standalone card links.
- **Callout** (regular or semibold, 12 pt): facts, notices and comments; tile titles are semibold.
- **Footnote** (regular, 11.5 pt): the muted explanation under a control.
- **Caption** (regular, 11 pt): a tile's second line, dates and small buttons.
- **Control small and badge** (medium and semibold, 11 pt): chips; capsule badges.
- **Eyebrow** (semibold, 10 pt, capitals, 0.4 pt tracking): the line over a title.
- **Mark** (bold, 9.5 pt): glyphs only.

### Named Rules
**The Role Rule.** New text uses `.font(.panel(.body))`, or `.panelFont(.eyebrow)` where the role
sets case and tracking. Older views still contain raw `.system(size:)` calls; do not copy them.
[`test_panel_design_tokens.py`](scripts/tests/test_panel_design_tokens.py) rejects raw sizes and
colors in new files and lists the old ones, and that list only shrinks.
A glyph sized by its container uses `.proportional(to:ratio:weight:)`.

**The Steady Figures Rule.** Numbers that change in place use `.monospacedDigit()`.

## Layout

The window is a row of columns above a Now Playing bar that stays on every page. It opens at
1240 × 800 pt and its content never gets smaller than 760 × 560 pt.

| Part | Size |
| --- | --- |
| Navigation | 184 pt, or a 56 pt symbol strip; toolbar buttons below 1,060 pt window width |
| Filters | 260 pt |
| Browser | at least 420 pt |
| Inspector | 260–420 pt, initially 300 pt |
| Now Playing bar | 52 pt high |

- **Grid:** square tiles prefer 140 pt with 14 pt gaps, 20 pt side insets and at least three
  columns. Zoom steps are 112, 140, 176 and 220 pt. Library cards are 12:7 landscape and one
  and a half times as wide.
- **Rows:** inspector rows are at least 36 pt high with 12 pt side insets. Settings rows are at
  least 42 pt high with 14 pt side insets.
- **Rhythm:** 8 pt is the default gap, 6 pt joins related items and 4 pt joins a glyph to its
  word. The spacing names in the frontmatter exist only in this file.
- **Long text:** labels must survive every shipped language. Let text wrap or truncate with a
  tooltip, and align form labels with `ColumnLabel` instead of a fixed width.

## Elevation & Depth

Depth is tonal. Background, surface and card are small steps apart, and a 0.5 pt hairline marks
the edge. Cards and Settings groups have no shadow.

In Liquid Glass, the same surfaces become translucent. Use `backgroundFill`, `surfaceFill` and
`cardFill` from `PanelTheme`; they apply the user's transparency and turn opaque with Reduce
Transparency.

### Shadow Vocabulary
- **Selected segment** (black 14%, radius 1, y 0.5): the raised choice in a segmented control.
- **Artwork** (black 14–18%, radius 8–10, y 3–4): the large picture in an inspector.
- **Lifted row** (black 22%, radius 8, y 3): a row being dragged.
- **Welcome guide** (black 28%, radius 36, y 14, plus a small contact shadow): the overlay card.

**The Lifted Rule.** A shadow means an object is raised, held or floating. Never use one to
decorate a resting card.

## Shapes

- **Capsules** for regular buttons, toolbar controls, chips and badges.
- **Circles** for marks and icon buttons over artwork.
- **10 pt** for cards, notices and tile pictures (`PanelCardSurface.cornerRadius`,
  `TileGridLayout.pictureCornerRadius`).
- **12 pt** for Settings groups (`SettingsRows`).
- **7 pt and 5 pt** for compact and small buttons.

Cards and pictures use continuous corners. Text buttons use circular ones, because continuous
corners leave stray lines at the ends of a fully rounded outline.

## Components

### Buttons
Small, flat and calm: push buttons do not change under the pointer, only when pressed.

| Need | Use |
| --- | --- |
| The main action | `.panelPrimary` |
| The action beside it | `.panelSecondary` |
| A bar above a page | `.panelCapsule`, with `isActive` when it has an effect |
| An action inside text | `.panelLink` |
| A standalone action in an inspector card | `.panelCardLink` |
| A glyph in the inspector | `InspectorIconButtonStyle` |

- **Sizes:** regular 28 pt, compact 24 pt and small 20 pt. Settings rows use small.
- **Destructive:** set `role: .destructive`. The words turn red; the fill stays neutral.
- **Disabled:** 40% opacity, built into these styles. Use `panelDisabledOpacity(_:)` elsewhere.
- **Increase Contrast:** push buttons gain a 1 pt outline.

### Chips and badges
- **`FilterTagChip`, `TagChip`:** plain, required (accent fill and a check) or excluded (red and
  struck through). The state never depends on color alone.
- **`CapsuleBadge`, `CountBadge`:** a state or a number, 18 pt high. Use the accent style only for
  what is playing or needs the user.
- **`TileMarkChip`:** a 20 pt glyph disc on artwork, 16 pt when compact. Every mark has a tooltip.

### Cards and rows
- **`PanelCard`** holds inspector rows. `InspectorRow` is a label with a trailing control;
  `InspectorCardRow` holds anything else.
- **`SettingsGroup` and `SettingsRow`** build Settings pages. A long note keeps its first sentence
  under the title and moves the rest behind an info button.
- **`InspectorNotice`** is a tinted status message: info, warning or error, each with a symbol.

### Wallpaper tile
The signature component. `WallpaperTile` is a picture with a title and one muted line below it.
- **Selected:** a 2.5 pt accent ring outside the picture, separated by a 3 pt gap in the page
  color, so it shows even on artwork in the accent color.
- **Focused:** a 2 pt ring directly on the edge.
- **Checked:** the selected ring, with the picture darkened by 18%.

### Inputs
- **Search:** the large system search field at the top of a page.
- **Text fields:** the system `.roundedBorder` style.
- **Short choices:** `SettingsSegmentedControl`. Changing the selection never moves its neighbors.

### Navigation
Five destinations with SF Symbols. The current one has a card fill, a hairline and accent text.
Symbol-only forms always keep a tooltip and a VoiceOver label.

### Progress and empty states
- **`ProgressRing`, `ProgressBar`, `LoadingRing`:** they stop in a hidden window and with Reduce
  Motion, which the system spinner does not.
- **`PanelEmptyState`:** a symbol, what is missing and, where possible, the action that fixes it.
  Seasonal art may replace the symbol, except for errors.

### Motion
Motion confirms a change and then stops. Most state changes ease out over 0.15–0.2 s. With Reduce
Motion, pass `nil` as the animation. Anything that repeats also checks `\.panelIsVisible`, so a
hidden window costs no frames.

## Do's and Don'ts

### Do:
- **Do** use an existing component before drawing a new one.
- **Do** read every color from `\.panelTheme` and every font from `PanelFont`.
- **Do** keep one filled accent button per group of actions.
- **Do** give every symbol-only control a tooltip and an accessibility label.
- **Do** use the same name for a setting everywhere it appears, including Quick Settings.
- **Do** check new UI in light and dark, Warm and Cool, Liquid Glass, a seasonal look, a yellow
  accent, a 760 pt wide window and the longest translation.

### Don't:
- **Don't** use a raw hex value, `.white`, a named hue or `.secondary` in panel views. They ignore
  the user's tone.
- **Don't** use `.borderedProminent`. Its label is always white and fails on light accents.
- **Don't** use `.bordered` beside panel buttons. It disappears on a white surface.
- **Don't** show a state by color alone. Add a symbol, a label or a shape.
- **Don't** put a shadow on a resting card or Settings group.
- **Don't** change the layout, controls or meaning of a color for a seasonal look.
