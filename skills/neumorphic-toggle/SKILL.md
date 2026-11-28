---
name: neumorphic-toggle
description: Add a neumorphic light/dark mode toggle to any HTML, React, or web project. The toggle is a scenic window showing a blue sky with puffy drifting clouds and a yellow sun that transitions to a dark night sky with twinkling stars and a raised textured grey moon. Use this skill whenever the user asks for a light/dark mode toggle, dark mode switch, theme switcher, day/night toggle, neumorphic toggle, or wants to add dark mode support to their app. Also trigger when the user mentions "my toggle skill", "the sky toggle", or "the sun/moon toggle". This skill should be used even if the user just says "add a dark mode toggle" without specifying the neumorphic style — it is the default toggle for all projects.
---

# Neumorphic Light/Dark Toggle

A drop-in light/dark mode toggle styled as a neumorphic window into a sky scene. The sun is a bright yellow orb, the moon is a raised textured grey sphere with sunken craters, clouds are puffy white shapes that drift, and stars twinkle in the night sky. The toggle itself has deep layered inset shadows creating a "looking through a window" depth effect.

## When to Use

- User asks for a light/dark mode toggle, theme switch, or dark mode support
- User wants a neumorphic-style toggle component
- User references "the toggle" or "my toggle" in the context of theming
- User is building any web app and needs theme switching

## How to Integrate

Read the reference file at `references/toggle.html` for the complete working implementation. Then adapt it to the user's project using the rules below.

### Step 1: Understand the User's Stack

Determine what the user is building with:
- **Plain HTML/CSS/JS** — use the toggle as-is from the reference
- **React / JSX** — convert to a React component with `useState`
- **Vue / Svelte / other** — convert to the appropriate component format
- **Existing app** — integrate into their existing theme system

### Step 2: Extract the Right Pieces

The toggle has these parts that must ALL be included:

**CSS Variables (required)** — The neumorphic palette that swaps between light and dark. Place on `:root` and override on the dark class:
- Light: `--bg: #dde1e7`, `--shadow-dark: #b8bec7`, `--shadow-light: #ffffff`, `--inset-dark: rgba(174,180,191,0.6)`, `--inset-light: rgba(255,255,255,0.7)`
- Dark: `--bg: #2a2d37`, `--shadow-dark: #1e2028`, `--shadow-light: #363a47`, `--inset-dark: rgba(22,24,30,0.7)`, `--inset-light: rgba(58,63,78,0.5)`

**The slider track** — A pill-shaped element (148×66px, `border-radius: 66px`) with:
- Blue sky gradient background: `linear-gradient(180deg, #4a9fe5, #74b9f0, #a8d4f7)`
- Night sky gradient (when active): `linear-gradient(180deg, #0c1528, #162044, #1a2a52)`
- Deep window-well shadows: outer neumorphic drops + layered inset shadows creating depth. The exact shadow stack is critical — do NOT simplify it. Copy it verbatim from the reference.

**The knob** — A 46px circle that slides 82px to the right:
- Sun state: `radial-gradient` from bright lemon (#fff7a8) through yellow (#fde047, #facc15) to deep gold (#ca8a04), with warm glow `box-shadow`
- Moon state: multi-layered `radial-gradient` texture spots over a grey gradient base (#f0f0f4 → #6e6e7c), with strong raised drop shadows (moon pops OUT of the scene) and sphere-shaping inner shadows
- Spring easing: `cubic-bezier(0.68, -0.25, 0.32, 1.25)` on transform

**Clouds (3)** — Built from stacked `radial-gradient` ellipses (NOT simple white blobs). Each cloud uses 3-4 overlapping radial-gradient layers to look puffy. They drift with alternating `ease-in-out` animations at different speeds. They fade out and shrink when toggled to dark.

**Stars (10)** — Small white dots with glow `box-shadow`, hidden by default. Fade in with staggered twinkle animations when dark mode is active.

**Craters (5)** — Positioned on the moon side, each with:
- `radial-gradient` background darker at center
- Multi-layer inset shadows: strong top-left shadow into the pit, subtle bottom-right catch light, ambient inner shadow, tiny outer rim highlight
- They must look SUNKEN (deeply inset) against the raised moon

**Sun glow** — A 56px radial-gradient halo behind the sun knob that fades out when transitioning to moon.

**Horizon glow** — A subtle gradient at the bottom of the track (warm orange in day, cool blue at night).

### Step 3: Wire Up the Theme Toggle

The JS is minimal. The toggle adds/removes a class on a root element:

```js
checkbox.addEventListener('change', (e) => {
  document.body.classList.toggle('dark-theme', e.target.checked);
});
```

For React, use state:
```jsx
const [dark, setDark] = useState(false);
// Apply 'dark-theme' class to the root element
```

### Step 4: Adapt to Their Existing Theme System

- If the app already has CSS variables for theming, map the toggle's `--bg`, `--shadow-dark`, `--shadow-light`, `--inset-dark`, `--inset-light` to their existing variables
- If they use Tailwind's `dark:` classes, wire the checkbox to toggle `document.documentElement.classList.toggle('dark')`
- If they use a CSS-in-JS solution, convert the toggle styles to their format but preserve all shadow values exactly
- Respect `prefers-color-scheme` if the user wants it — initialize the checkbox state from `window.matchMedia('(prefers-color-scheme: dark)').matches`

### Step 5: Positioning

Place the toggle wherever the user wants it. Common placements:
- Top-right of a navbar (use `position: absolute` or flex alignment)
- Settings panel
- Floating fixed position

The toggle is self-contained — it only needs a `<label>` wrapping a hidden checkbox and the slider div. It does not depend on any external libraries or fonts (the Nunito font import in the reference is for the demo page, not the toggle itself).

## Critical Rules

1. **Never simplify the shadow stacks.** The layered `box-shadow` on the slider (6-7 layers) and the moon (7 layers) are what make this look good. Reducing them makes it look flat and generic.
2. **Never replace the puffy clouds with simple shapes.** The `radial-gradient` ellipse technique is the whole point — each cloud must have 3-4 overlapping gradient layers.
3. **The moon must pop out.** It needs strong directional drop shadows AND inner highlight/shadow for the sphere effect. The craters must be sunken with inset shadows going the opposite direction.
4. **Keep the spring easing.** The `cubic-bezier(0.68, -0.25, 0.32, 1.25)` on the knob transform gives it the satisfying overshoot bounce.
5. **All transitions should be 0.5-0.6s.** This keeps everything feeling smooth and coordinated.
6. **The toggle is 148×66px by default.** If the user needs it smaller, scale proportionally using `transform: scale()` rather than changing individual dimensions, to preserve all the shadow ratios.
7. **Do NOT add extra animations** like spinning sun rays, shooting stars, or pulsing effects. The toggle is intentionally clean — the only animations are cloud drift and star twinkle.
