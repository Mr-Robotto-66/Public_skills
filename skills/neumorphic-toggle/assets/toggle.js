/* Theme switching for the neumorphic sky toggle.

   Contract: <html data-theme="dark"> is dark, <html data-theme="light"> is light.
   The choice is saved in localStorage; until the user chooses, the OS setting applies.
   Load this after the toggle markup (end of <body>, or with defer). */
(function () {
  'use strict';

  // Use an app-specific key when several apps share one origin (file://, GitHub Pages).
  // The pre-paint snippet in <head> must read the same key.
  const STORAGE_KEY = 'theme';

  const root = document.documentElement;
  const switches = document.querySelectorAll('.theme-switch');
  const inputs = document.querySelectorAll('.theme-switch input');
  const osDark = window.matchMedia('(prefers-color-scheme: dark)');

  function savedTheme() {
    try {
      const value = localStorage.getItem(STORAGE_KEY);
      return value === 'dark' || value === 'light' ? value : null;
    } catch (error) {
      return null; // storage blocked: fall back to the OS setting
    }
  }

  function applyTheme(theme) {
    root.setAttribute('data-theme', theme);
    inputs.forEach((input) => { input.checked = theme === 'dark'; });
  }

  // Initial state, applied without transitions.
  switches.forEach((el) => el.classList.add('is-syncing'));
  applyTheme(savedTheme() || (osDark.matches ? 'dark' : 'light'));
  void root.offsetWidth; // flush styles before transitions are switched back on
  switches.forEach((el) => el.classList.remove('is-syncing'));

  inputs.forEach((input) => {
    input.addEventListener('change', () => {
      const theme = input.checked ? 'dark' : 'light';
      applyTheme(theme);
      try {
        localStorage.setItem(STORAGE_KEY, theme);
      } catch (error) {
        // storage blocked: the theme still applies for this page view
      }
    });
  });

  // Follow the OS while the user has not chosen for themselves.
  osDark.addEventListener('change', (event) => {
    if (!savedTheme()) applyTheme(event.matches ? 'dark' : 'light');
  });
})();
