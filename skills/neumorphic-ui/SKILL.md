---
name: neumorphic-ui
description: Apply neumorphic (soft UI) design to any web app — uses dual shadows for depth instead of borders, with configurable accent color palette. Use when building or styling HTML/CSS/JS apps.
argument-hint: "[accent-color or palette name, e.g. '#B469E2' or 'amethyst']"
user-invocable: true
---

# Neumorphic UI Design System

## Step 1: Determine Accent Color

Before generating any CSS, ask the user for their accent color — a single hex value (e.g. `#B469E2`). If the user provided one as the skill argument, use that. If not provided, default to amethyst `#B469E2`.

From the single accent hex, derive the full palette:

| Variable | Derivation |
|---|---|
| `--accent-primary` | The given color (light theme) / lighter +15% variant (dark theme) |
| `--accent-secondary` | Slightly darker, +5% saturation |
| `--accent-tertiary` | Darkest variant, +10% saturation |
| `--accent-glow` | accent-primary at 12-15% opacity |
| `--accent-light` | accent-primary at 10-12% opacity |
| `--accent-glow-strong` | accent-primary at 35% opacity |
| Light text colors | Tinted toward the accent hue (not pure gray) |
| Dark theme accent | Lighter variant of accent for contrast on dark backgrounds |

## Step 2: Core Neumorphic Design Principles

These rules are non-negotiable — they make neumorphism work:

1. **Matching backgrounds**: `--bg-primary` and `--bg-secondary` must be the same color (or within 1-2 lightness steps). Shadows blend seamlessly only when the element background matches its container.

2. **Dual shadows**: Every raised element gets two shadows — a light shadow (top-left) and a dark shadow (bottom-right). This simulates a single top-left light source.

3. **Three shadow states**:
   - **Raised** (default resting state): element appears to float above the surface
   - **Inset** (pressed/active/inputs): element appears recessed into the surface
   - **Hover** (elevated): raised with larger offsets and stronger shadows

4. **No borders**: Replace `border: 1px solid` with shadow-based depth everywhere. The only exceptions are:
   - Accent-colored left-border as a "selected" indicator (e.g. `border-left: 3px solid var(--accent-primary)`)
   - Subtle rgba dividers for section breaks (`1px solid rgba(0,0,0,0.05)`)

5. **Soft dark mode**: Dark theme backgrounds should be medium-dark (e.g. `#2d2839`) — NOT near-black. Both shadow directions must remain visible.

6. **Light as default**: Neumorphism reads best on light surfaces. Default to light theme. The light background should be a soft off-white tinted toward the accent hue (e.g. `#e8e8ee` for amethyst).

## Step 3: CSS Variable System

### Light Theme (default — neumorphism reads best here)

```css
[data-theme="light"] {
    /* Backgrounds — primary and secondary MUST match for seamless shadows */
    --bg-primary: #e8e8ee;
    --bg-secondary: #e8e8ee;
    --bg-tertiary: #dfdfe5;
    --bg-hover: #d8d8de;
    --bg-active: #d0d0d8;

    /* Accent scale — derived from single accent hex */
    --accent-primary: {accent};
    --accent-secondary: {accent-darker-5};
    --accent-tertiary: {accent-darker-15};
    --accent-glow: rgba({accent-rgb}, 0.12);
    --accent-light: rgba({accent-rgb}, 0.10);
    --accent-glow-strong: rgba({accent-rgb}, 0.35);

    /* Text — tinted toward accent hue, NOT pure gray */
    --text-primary: #2d2b3d;
    --text-secondary: #5a5870;
    --text-muted: #8e8ca0;

    /* Borders (used sparingly) */
    --border-color: rgba(255, 255, 255, 0.5);
    --border-active: rgba(255, 255, 255, 0.6);

    /* Semantic */
    --success: #059669;
    --warning: #d97706;
    --error: #dc2626;

    /* Traditional shadows */
    --shadow-sm: 0 1px 2px rgba(163, 163, 175, 0.2);
    --shadow-md: 0 4px 6px -1px rgba(163, 163, 175, 0.25);
    --shadow-lg: 0 10px 15px -3px rgba(163, 163, 175, 0.3);

    /* Neumorphic shadows — the core of the design */
    --neu-shadow-raised: -6px -6px 12px rgba(255, 255, 255, 0.8),
                          6px 6px 12px rgba(163, 163, 175, 0.4);
    --neu-shadow-inset: inset -4px -4px 8px rgba(255, 255, 255, 0.6),
                        inset 4px 4px 8px rgba(163, 163, 175, 0.3);
    --neu-shadow-hover: -8px -8px 16px rgba(255, 255, 255, 0.9),
                         8px 8px 16px rgba(163, 163, 175, 0.5);

    /* Subtle accent gradient wash */
    --gradient-bg:
        radial-gradient(ellipse at 0% 0%, rgba({accent-rgb}, 0.04) 0%, transparent 50%),
        radial-gradient(ellipse at 100% 100%, rgba({accent-secondary-rgb}, 0.04) 0%, transparent 50%);
}
```

### Dark Theme

```css
[data-theme="dark"] {
    /* Backgrounds — medium-dark, NOT near-black */
    --bg-primary: #2d2839;
    --bg-secondary: #352f45;
    --bg-tertiary: #3d3652;
    --bg-hover: #453d5c;
    --bg-active: #4d4566;

    /* Accent — lighter variant for dark bg contrast */
    --accent-primary: {accent-lighter-15};
    --accent-secondary: {accent};
    --accent-tertiary: {accent-darker-5};
    --accent-glow: rgba({accent-lighter-rgb}, 0.15);
    --accent-light: rgba({accent-lighter-rgb}, 0.12);
    --accent-glow-strong: rgba({accent-lighter-rgb}, 0.35);

    /* Text — light with accent tint */
    --text-primary: #ede8f5;
    --text-secondary: #b0a8c4;
    --text-muted: #8a82a0;

    /* Borders */
    --border-color: #3d3656;
    --border-active: #524a6e;

    /* Semantic */
    --success: #10b981;
    --warning: #f59e0b;
    --error: #ef4444;

    /* Traditional shadows */
    --shadow-sm: 0 1px 2px rgba(18, 14, 28, 0.3);
    --shadow-md: 0 4px 6px -1px rgba(18, 14, 28, 0.3);
    --shadow-lg: 0 10px 15px -3px rgba(18, 14, 28, 0.4);

    /* Neumorphic shadows — lighter color derived from bg + 15% lightness */
    --neu-shadow-raised: -4px -4px 8px rgba(60, 52, 78, 0.7),
                          4px 4px 8px rgba(18, 14, 28, 0.5);
    --neu-shadow-inset: inset -3px -3px 6px rgba(60, 52, 78, 0.5),
                        inset 3px 3px 6px rgba(18, 14, 28, 0.4);
    --neu-shadow-hover: -5px -5px 10px rgba(60, 52, 78, 0.8),
                         5px 5px 10px rgba(18, 14, 28, 0.6);

    /* Subtle accent gradient wash */
    --gradient-bg:
        radial-gradient(ellipse at 0% 0%, rgba({accent-rgb}, 0.05) 0%, transparent 50%),
        radial-gradient(ellipse at 100% 100%, rgba({accent-secondary-rgb}, 0.05) 0%, transparent 50%);
}
```

### Deriving Shadow Colors from Background

For the neumorphic shadows to work on any palette:
- **Light theme light shadow**: pure white at 80-90% opacity
- **Light theme dark shadow**: bg-primary desaturated and darkened, at 40-50% opacity
- **Dark theme light shadow**: bg-primary lightened by ~15%, at 70-80% opacity
- **Dark theme dark shadow**: bg-primary darkened by ~30%, at 50-60% opacity

### Adapting Backgrounds to a New Accent

When deriving backgrounds for a non-amethyst accent:
- Light theme `--bg-primary`: start from `#e8e8e8` and shift the hue slightly toward the accent color
- Dark theme `--bg-primary`: start from `#2d2d39` and shift the hue toward the accent color
- Keep saturation very low (5-10%) — backgrounds should whisper the accent, not shout it

## Step 4: Component Pattern Reference

| Component | Shadow State | Border | Border-Radius | Notes |
|---|---|---|---|---|
| Headers / toolbars | raised | none | -- | Full-width, no radius needed |
| Text inputs, selects | **inset** (recessed) | none | 12px | Recessed = ready for input |
| Buttons (default) | raised | none | 10px | |
| Buttons (active/pressed) | **inset** | none | 10px | Transition on `:active` |
| Buttons (hover) | **hover** (elevated) | none | 10px | |
| Cards / panels | raised | none | 14px | |
| Sidebar / nav panels | raised + z-index | none | -- | Usually full-height |
| Chips / tags | raised | none | 20px | Pill shape |
| Chips (selected) | **inset** + accent glow | none | 20px | `accent bg + white text + glow-strong` |
| Badges / counts | **inset** | none | 10px | Recessed counters |
| Modals / dialogs | raised + lg shadow | none | 18px | Extra depth for overlay |
| Close / icon buttons | raised | none | 10px or 50% | 50% for circular |
| Toggles / switches | raised track | none | 14px (pill) | |
| Section dividers | -- | `1px solid rgba(0,0,0,0.05)` | -- | Only place thin borders are OK |

## Step 5: Interactive State Rules

### Hover
```css
.element:hover {
    box-shadow: var(--neu-shadow-hover);
    /* Larger offset, stronger shadows — feels like lifting off the surface */
}
```

### Active / Pressed
```css
.element:active {
    box-shadow: var(--neu-shadow-inset);
    /* Recesses into surface — tactile press feedback */
}
```

### Focus (inputs)
```css
input:focus {
    box-shadow: var(--neu-shadow-inset), 0 0 0 2px var(--accent-glow);
    outline: none;
    /* Keep recessed + add accent focus ring */
}
```

### Selected (chips, list items)
```css
.chip.selected {
    background: var(--accent-primary);
    color: #ffffff;
    box-shadow: var(--neu-shadow-inset), 0 0 12px var(--accent-glow-strong);
    /* Inset + accent glow halo = unmistakably selected */
}
```

### Transitions
```css
:root {
    --transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
}
/* Apply to all interactive elements */
button, input, .card, .chip {
    transition: var(--transition);
}
```

## Step 6: Typography & Spacing

- **Display font**: `'Outfit', -apple-system, BlinkMacSystemFont, sans-serif` — clean geometric sans-serif
- **Mono font**: `'JetBrains Mono', 'Fira Code', 'Consolas', monospace` — for code and data values
- **Smooth rendering**: `-webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale;`
- **Base font size**: `14px`
- **Load from Google Fonts** (in `<head>`):
  ```html
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
  ```

## Step 7: Anti-Patterns — What NOT to Do

1. **Never use near-black backgrounds** (`#0a`-`#15` range) for dark mode. Shadows become invisible and the design falls flat. Use medium-dark (`#28`-`#35` range).

2. **Never mix `border: 1px solid` with neumorphic shadows** on the same element. Borders break the illusion that the element is part of the surface. Use shadow-only depth.

3. **Never use single-direction box-shadows** (e.g. only `4px 4px 8px`). Neumorphism requires dual-direction shadows (light top-left + dark bottom-right) to simulate a light source.

4. **Never make bg-primary and bg-secondary noticeably different colors**. The element must appear carved from the same material as its container. If backgrounds differ, the shadow edges become visible lines instead of soft gradients.

5. **Never skip the hover state**. The transition from raised to hover (larger shadow offsets) provides essential tactile feedback. Without it, buttons feel dead.

6. **Never use `box-shadow: none`** to "reset" a neumorphic element. Transition between shadow states instead (raised/inset/hover). Removing shadows entirely creates a visual hole.

7. **Never apply neumorphic shadows to transparent or semi-transparent elements**. The element needs an opaque background matching its container for the illusion to work.

## Reference: Amethyst Palette (Default)

This is the concrete implementation used in the Database Explorer app. Use it as the baseline when the user requests amethyst or provides no accent color.

**Accent hex**: `#B469E2`

| Variable | Light | Dark |
|---|---|---|
| `--bg-primary` | `#e8e8ee` | `#2d2839` |
| `--bg-secondary` | `#e8e8ee` | `#352f45` |
| `--accent-primary` | `#B469E2` | `#C38CE9` |
| `--accent-secondary` | `#AE5ADF` | `#B469E2` |
| `--accent-tertiary` | `#9B45D4` | `#A54FD9` |
| `--text-primary` | `#2d2b3d` | `#ede8f5` |
| `--text-secondary` | `#5a5870` | `#b0a8c4` |
| `--text-muted` | `#8e8ca0` | `#8a82a0` |
