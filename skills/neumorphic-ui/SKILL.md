---
name: neumorphic-ui
description: Applies a neumorphic (soft UI) design system to web apps, with one shared surface color, depth from paired light and dark shadows, light and dark themes, and an accessible palette derived from a single accent color. Use when building, styling, or restyling an HTML/CSS/JS, React, or other web UI, including when no visual style is specified, and when the user mentions neumorphic, neumorphism, soft UI, or an accent color for their app.
argument-hint: "[accent color, e.g. '#B469E2']"
user-invocable: true
---

# Neumorphic UI

Everything in a neumorphic interface looks molded from one sheet of material. Elements share the page's color and are told apart only by shadow: a light shadow toward the top-left and a dark shadow toward the bottom-right make an element look raised, and the same pair inset makes it look pressed in.

## Workflow

1. Copy [assets/tokens.css](assets/tokens.css) into the project, as its own file or at the top of the main stylesheet. It holds every token for both themes plus the base rules (page background, focus outline, transitions, reduced motion).
2. Set the accent (see "Accent"). With no accent to go on, the file works as shipped in amethyst.
3. Style components from the tokens (see "Components").
4. For light/dark switching, use the `neumorphic-toggle` skill. It follows the same theme contract, so it drops in without extra wiring.
5. Check the result (see "Check your work").

Theme contract: light is the default on `:root`; dark applies when `<html data-theme="dark">`. Put the attribute on `<html>`, because the composed shadow tokens are resolved there.

## Accent

Take the accent from the skill argument or the user's message; failing that, from the project's existing brand or accent color; failing that, keep amethyst. This is not worth stopping to ask about.

One hex cannot serve every job. A light accent such as yellow is invisible as text on a light surface, and white text on it is unreadable. So derive three roles per theme and compute each contrast ratio (WCAG relative luminance) instead of judging by eye:

| Token | Job | How to derive |
|---|---|---|
| `--accent` | Fills and glows | Light theme: the color as given. Dark theme: the same color, lightened only as far as needed to reach 4.5:1 on the dark `--surface` and `--accent-tint`. |
| `--accent-text` | Accent-colored text, icons, focus outline | Light theme: keep hue and saturation, lower lightness until 4.5:1 on both `--surface` and `--accent-tint` (selected rows put it on the tint). Dark theme: same as `--accent`. |
| `--on-accent` | Text and icons on an accent fill | White or a near-black ink in the accent's hue (`hsl(H 20% 12%)`), whichever has the higher ratio on `--accent`. If the winner is under 4.5:1 (mid-tone accents), use `#000000`. |

Then carry the accent's hue into the neutrals, keeping the default lightness and low saturation so they stay quiet:

- `--surface`: about `hsl(H 15% 92%)` light and `hsl(H 18% 19%)` dark.
- Text tokens and the `--neu-dark` / dark-theme `--neu-light` shadow colors: same lightness and alpha as the defaults, hue `H`.
- Re-check `--text-secondary`, `--text-muted` and the status colors at 4.5:1 on the new surface, and darken or lighten any that fall short. HSL lightness is not luminance: a yellow-tinted grey is brighter than a violet-tinted one at the same lightness.

Worked values, both computed:

| | Amethyst `#B469E2` (default) | Yellow `#FFDD14` |
|---|---|---|
| Light `--surface` | `#e8e8ee` | `#eeece8` |
| Light `--accent-text` | `#8f28cf` (4.6:1 on the tint, 5.1:1 on the surface) | `#7a6800` (4.6:1 on the tint, 4.7:1 on the surface) |
| Light `--on-accent` | `#1a1824` (5.1:1; white is 3.5:1) | `#252218` (11.8:1; white is 1.4:1) |
| Dark `--accent` | `#c38ce9` (lightened; 4.55:1 on the tint, 5.6:1 on the surface) | `#ffdd14` (as given; 6.7:1 on the tint, 9.1:1 on the surface) |

## Principles

1. **One surface.** The page, cards, inputs and default buttons all use `background: var(--surface)`. The shadows only read as depth when an element and what it sits on are the same color; a different fill turns the soft edge into a visible outline. For the same reason, hover and pressed states change the shadow and leave the background alone. The only other fills are `--accent` (primary buttons, selected chips) and `--accent-tint` (selected rows and nav items).
2. **Shadows in pairs, opaque fills.** Raised, hover and inset each combine a light and a dark shadow from one top-left light source. A single shadow looks like an ordinary drop shadow, and a transparent element has nothing for the shadows to wrap.
3. **Shadow for depth, divider for lines.** An outline border on a shadowed element reads as a drawn edge and flattens it, so give elements `border: 0`. Where sections inside a panel need separating, a real line is the right tool: `border-top: 1px solid var(--divider)`. Thin stacked shadows are a poor imitation of one.
4. **Medium-dark dark theme.** The dark surface sits near 19% lightness so there is room for a darker shadow below it and a lighter one above. On a near-black surface the dark shadow disappears and everything goes flat.
5. **Focus stays visible.** `tokens.css` gives every focusable element a solid `--accent-text` outline on keyboard focus. Leave it in place, including on inputs.

## Components

Every element uses `background: var(--surface)` and `border: 0` unless the Fill column says otherwise.

| Component | Fill | Resting shadow | Radius | Notes |
|---|---|---|---|---|
| Card, panel | surface | raised | `--radius-lg` | |
| Header, toolbar, sidebar | surface | raised | none | Full-bleed; give it a `z-index` above the content |
| Button | surface | raised | `--radius-sm` | Hover: hover shadow. Pressed: inset |
| Primary button | `--accent` | raised | `--radius-sm` | Text `--on-accent`. One per view at most |
| Icon button | surface | raised-sm | `--radius-sm` or 50% | Needs an `aria-label` |
| Input, select, textarea | surface | inset | `--radius-md` | Recessed reads as "type here" |
| Chip, tag | surface | raised-sm | `--radius-pill` | Selected: `--accent` fill, `--on-accent` text, inset plus glow |
| Nav item, list row | none | none | `--radius-sm` | Hover: raised-sm. Selected: `--accent-tint` fill, `--accent-text` text, inset |
| Badge, count | surface | inset | `--radius-pill` | |
| Modal | surface | hover | `--radius-xl` | Over a dimmed backdrop |

The states, shown once on a button; other components follow the same pattern:

```css
.btn {
  background: var(--surface);
  color: var(--text-primary);
  border: 0;
  border-radius: var(--radius-sm);
  box-shadow: var(--neu-shadow-raised);
}
.btn:hover { box-shadow: var(--neu-shadow-hover); }
.btn:active,
.btn[aria-pressed="true"] { box-shadow: var(--neu-shadow-inset); }

.btn-primary {
  background: var(--accent);
  color: var(--on-accent);
}
.btn-primary:hover { box-shadow: var(--neu-shadow-hover), 0 0 16px var(--accent-glow); }

.chip[aria-selected="true"] {
  background: var(--accent);
  color: var(--on-accent);
  box-shadow: var(--neu-shadow-inset), 0 0 12px var(--accent-glow);
}
```

Colors used in component rules come from tokens, so they switch with the theme. For a one-off shade, mix from a token (`color-mix(in srgb, var(--error) 15%, var(--surface))`) instead of writing a raw hex or `rgba()`.

## Typography

Outfit for interface text and JetBrains Mono for code and data values, at a 14px base. When restyling an app that already has a brand font, keep that font and change `--font-display`.

```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
```

## Restyling an existing app

Change how the app looks and leave its layout, markup and behavior as they are.

- **Map onto the contract.** Point the app's existing page, card and input backgrounds at `--surface` and remove its hover-background variables, instead of keeping a second set of tokens beside these.
- **Keep the app's theme switch if it has one.** If dark mode is already driven by a class such as `.dark`, change the `[data-theme="dark"]` selector in `tokens.css` to match it.
- **Borders.** Outline borders become shadows. Borders that were dividers become `var(--divider)`.
- **Hardcoded colors.** Move each raw hex and `rgba()` in component rules into a token, or it will stay the same in both themes. Accent-colored glows and code-block backgrounds are the usual leftovers.
- **Near-black dark themes.** Lift the dark background to the medium-dark surface (principle 4); the existing value will not show shadows.

## Check your work

Open the page in a browser, using the browser tool if one is available, and look at both themes.

- The page and its cards are the same color: panels show soft shadow edges and no visible rectangle of a different shade.
- Tabbing through the page shows a clear outline on every button, link and input.
- The text tokens on `--surface`, `--accent-text` on `--surface` and on `--accent-tint`, and `--on-accent` on `--accent` are all at least 4.5:1 in both themes, by calculation.
- A search of the stylesheet finds no raw hex or `rgba()` values outside the token blocks.
