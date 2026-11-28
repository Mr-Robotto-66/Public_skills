---
name: neumorphic-toggle
description: Adds a light/dark theme toggle styled as a neumorphic window onto a sky scene, with a sun and drifting clouds by day and a textured moon and twinkling stars by night, plus saved preference and keyboard support. Use when the user asks for a light/dark mode toggle, dark mode switch, theme switcher, day/night toggle, or dark mode support in a web app, including when no toggle style is specified, and when they mention the sky toggle or the sun/moon toggle.
---

# Neumorphic Light/Dark Toggle

A theme switch that looks like a small recessed window. In light mode it shows a blue sky with a sun and drifting clouds; switched to dark, the sun slides across and becomes a raised, cratered moon over a starry night sky.

The component ships as finished files. Copy them instead of rewriting them: the look depends on shadow stacks and gradients that were tuned by eye.

| File | What it is |
|---|---|
| [assets/toggle.css](assets/toggle.css) | All styles. Every selector is scoped under `.theme-switch`. |
| [assets/toggle.html](assets/toggle.html) | The markup: a `<label>` wrapping a checkbox and the scene. |
| [assets/toggle.js](assets/toggle.js) | Sets the theme, saves it, and follows the OS setting until the user chooses. |
| [assets/demo.html](assets/demo.html) | A working page using the three files above. Open it to see the intended result. |

## Integrate

1. Copy `toggle.css` and `toggle.js` into the project and link them, or inline their contents in a single-file app. Load the script after the markup, at the end of `<body>` or with `defer`.
2. Paste the markup from `toggle.html` where the toggle belongs, usually the right end of a header or navbar.
3. Add the pre-paint snippet below to `<head>`, before the stylesheets. It sets the theme before the first render, so a page saved as dark never flashes light.

   ```html
   <script>
     (function () {
       var theme = null;
       try { theme = localStorage.getItem('theme'); } catch (e) {}
       if (theme !== 'dark' && theme !== 'light') {
         theme = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
       }
       document.documentElement.setAttribute('data-theme', theme);
     })();
   </script>
   ```

4. Rename the storage key `'theme'` to something app-specific (for example `'myapp-theme'`) in both the snippet and `STORAGE_KEY` in `toggle.js`. Apps served from the same origin, such as several GitHub Pages projects or files opened from disk, otherwise share one setting.
5. Make the app respond to the theme (next section), then size the toggle and check it.

## Theme contract

`toggle.js` sets `data-theme="dark"` or `data-theme="light"` on `<html>`. The app's dark styles hang off `[data-theme="dark"]`.

- **App built with the `neumorphic-ui` skill:** nothing more to do. Its tokens use the same attribute, and the toggle's outer shadows pick up the app's `--neu-light` and `--neu-dark` so it sits in the surface like every other element.
- **App with no theming yet:** define the app's colors as custom properties on `:root` and override them under `[data-theme="dark"]`.
- **App that already switches themes another way** (a `.dark` class, as Tailwind uses, or a different attribute): keep the app's mechanism. Change the one line in `applyTheme()` in `toggle.js`, the matching line in the pre-paint snippet, and the `[data-theme="dark"] .theme-switch` selector in `toggle.css`. For Tailwind that line becomes `root.classList.toggle('dark', theme === 'dark')`.

## Size and placement

The toggle is 148 x 66px. To resize it, set `--toggle-scale` on `.theme-switch`; about `0.5` suits a navbar. The scale shrinks the layout box as well as the drawing, so the toggle takes only the space it appears to. Leave the pixel dimensions in `toggle.css` alone, because every shadow offset is proportioned to them.

```css
.site-header .theme-switch { --toggle-scale: 0.5; }
```

The outer shadow extends about 20px past the track at full size, so give it a little room from the edges of its container.

## Frameworks

- **React, Vue, Svelte:** keep `toggle.css` as a plain stylesheet and render the markup from `toggle.html` as a component (`class` becomes `className` in JSX). Bind the checkbox's `checked` to theme state and, on change, do what `toggle.js` does: set the attribute on `document.documentElement` and save the value. Read the initial state from `document.documentElement.dataset.theme`, which the pre-paint snippet in `index.html` has already set.
- **Tailwind, CSS-in-JS:** still import `toggle.css` as it is. Translating the shadow stacks into utilities or style objects is where they get simplified and lose their depth.

## What makes it look right

Keep these when adapting the component:

- **Window depth.** The track's six stacked inset shadows build the thick wall of the window. With fewer layers it reads as a flat pill.
- **Puffy clouds.** Each cloud is three or four overlapping `radial-gradient` ellipses. A plain white rounded shape loses the effect.
- **Raised moon, sunken craters.** The moon has directional drop shadows and an inner highlight so it stands out from the scene; the craters are shaded the opposite way so they sink into it.
- **Spring easing.** The knob's `cubic-bezier(0.68, -0.25, 0.32, 1.25)` gives a small overshoot as it lands. Transitions run 0.5 to 0.6s so the sky, knob and stars change together.
- **Two ambient animations only.** Clouds drift and stars twinkle. Extra effects such as sun rays, shooting stars or pulsing make it busy. Both animations and the overshoot switch off under `prefers-reduced-motion`.
- **Accessibility.** The checkbox is visually hidden but still focusable, carries `role="switch"` and an `aria-label`, and shows a focus outline on the track. Hiding it with `display: none` would remove it from keyboard and screen-reader use.

## Check your work

Open the page in a browser, using the browser tool if one is available.

- Clicking the toggle switches the whole page, not only the toggle.
- After a reload the chosen theme is still applied, and the page does not flash the other theme first.
- Tab reaches the toggle and shows an outline around it, and Space switches it.
- Next to `demo.html`, the toggle looks the same in both states.
