/* NormVM Shared Explorer Chrome & Theme Sync (Zero-Dependency, Air-Gapped)
 * Synchronizes light/dark theme via localStorage["normvm_theme"] and
 * document.documentElement.dataset.theme across all standalone explorers
 * and the main showcase, and binds or mounts the slim top utility bar.
 */
(function () {
  "use strict";

  const STORAGE_KEY = "normvm_theme";
  const root = document.documentElement;
  const isDe = (root.lang || "").toLowerCase().startsWith("de");

  function readSavedTheme() {
    try {
      const val = window.localStorage.getItem(STORAGE_KEY);
      if (val === "dark" || val === "light") return val;
    } catch (_) {}
    return null;
  }

  function writeSavedTheme(theme) {
    try {
      window.localStorage.setItem(STORAGE_KEY, theme);
    } catch (_) {}
  }

  function getDefaultTheme() {
    const attr = root.dataset.theme || root.getAttribute("data-theme");
    return attr === "dark" ? "dark" : "light";
  }

  function themeButtonLabel(isDark) {
    if (isDe) return isDark ? "Hellmodus" : "Dunkelmodus";
    return isDark ? "Light Mode" : "Dark Mode";
  }

  function themeAnnouncement(isDark) {
    if (isDe) {
      return isDark ? "Dunkles Design aktiviert." : "Helles Design aktiviert.";
    }
    return isDark ? "Dark theme enabled." : "Light theme enabled.";
  }

  function iconSvg(isDark) {
    if (isDark) {
      return (
        '<svg class="explorer-theme-icon" viewBox="0 0 24 24" width="14" height="14" ' +
        'fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" ' +
        'stroke-linejoin="round" aria-hidden="true">' +
        '<circle cx="12" cy="12" r="4"></circle>' +
        '<path d="M12 2v2m0 16v2M4.93 4.93l1.41 1.41m11.32 11.32l1.41 1.41M2 12h2m16 0h2M4.93 19.07l1.41-1.41m11.32-11.32l1.41-1.41"></path>' +
        "</svg>"
      );
    }
    return (
      '<svg class="explorer-theme-icon" viewBox="0 0 24 24" width="14" height="14" ' +
      'fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" ' +
      'stroke-linejoin="round" aria-hidden="true">' +
      '<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"></path>' +
      "</svg>"
    );
  }

  function updateToggleButton(btn, isDark) {
    if (!btn) return;
    const label = themeButtonLabel(isDark);
    const labelEl = btn.querySelector("[data-theme-label]");
    const iconEl = btn.querySelector("[data-theme-icon]");
    if (labelEl) {
      labelEl.textContent = label;
    } else {
      btn.textContent = label;
    }
    if (iconEl) {
      iconEl.innerHTML = iconSvg(isDark);
    }
    if (window.NORMVM_A11Y && typeof window.NORMVM_A11Y.setPressed === "function") {
      window.NORMVM_A11Y.setPressed(btn, isDark);
    } else {
      btn.setAttribute("aria-pressed", isDark ? "true" : "false");
    }
  }

  function applyTheme(theme, options) {
    const opts = options || {};
    const normalized = theme === "dark" ? "dark" : "light";
    const isDark = normalized === "dark";
    root.dataset.theme = normalized;

    const btn = document.querySelector("[data-explorer-theme-toggle]");
    updateToggleButton(btn, isDark);

    if (opts.persist) {
      writeSavedTheme(normalized);
    }
    if (opts.announce) {
      if (window.NORMVM_A11Y && typeof window.NORMVM_A11Y.announcePolite === "function") {
        window.NORMVM_A11Y.announcePolite(themeAnnouncement(isDark), 0);
      }
    }
  }

  function ensureTopbar() {
    let nav = document.querySelector("[data-explorer-topbar]");
    if (nav) return nav;
    if (!document.body) return null;

    const backHref = root.dataset.explorerBackHref || "../index.html#dilemmas";
    const backLabel =
      root.dataset.explorerBackLabel ||
      (isDe ? "← Zurück zur Übersicht" : "← Back to Showcase");
    const contextLabel =
      root.dataset.explorerContext ||
      "NormVM Standalone Explorer · Offline Air-Gapped";
    const isDark = root.dataset.theme === "dark";

    nav = document.createElement("nav");
    nav.className = "explorer-topbar";
    nav.setAttribute("data-explorer-topbar", "");
    nav.setAttribute("aria-label", isDe ? "Explorer-Navigation" : "Explorer navigation");
    nav.innerHTML =
      '<div class="explorer-topbar-inner">' +
      '<div class="explorer-topbar-left">' +
      '<a class="explorer-back-link" href="' + backHref + '">' + backLabel + "</a>" +
      '<span class="explorer-context-label">' + contextLabel + "</span>" +
      "</div>" +
      '<div class="explorer-topbar-right">' +
      '<button type="button" class="explorer-theme-btn" data-explorer-theme-toggle aria-pressed="' +
      (isDark ? "true" : "false") +
      '">' +
      '<span data-theme-icon aria-hidden="true">' + iconSvg(isDark) + "</span>" +
      '<span data-theme-label>' + themeButtonLabel(isDark) + "</span>" +
      "</button>" +
      "</div>" +
      "</div>";

    const skip = document.body.querySelector(".skip-link");
    if (skip && skip.nextSibling) {
      document.body.insertBefore(nav, skip.nextSibling);
    } else if (document.body.firstChild) {
      document.body.insertBefore(nav, document.body.firstChild);
    } else {
      document.body.appendChild(nav);
    }
    return nav;
  }

  function bindChrome() {
    const nav = ensureTopbar();
    if (!nav) return;
    const btn = nav.querySelector("[data-explorer-theme-toggle]");
    if (!btn || btn.dataset.chromeBound === "1") return;
    btn.dataset.chromeBound = "1";

    const current = root.dataset.theme === "dark" ? "dark" : "light";
    updateToggleButton(btn, current === "dark");

    btn.addEventListener("click", function () {
      const next = root.dataset.theme === "dark" ? "light" : "dark";
      applyTheme(next, { persist: true, announce: true });
    });

    window.addEventListener("storage", function (e) {
      if (e.key === STORAGE_KEY && (e.newValue === "dark" || e.newValue === "light")) {
        applyTheme(e.newValue, { persist: false, announce: false });
      }
    });
  }

  // Apply theme immediately before first paint to prevent flash or layout shift.
  const initialTheme = readSavedTheme() || getDefaultTheme();
  root.dataset.theme = initialTheme;

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", bindChrome, { once: true });
  } else {
    bindChrome();
  }

  window.NORMVM_EXPLORER_CHROME = {
    applyTheme: applyTheme,
    getTheme: function () {
      return root.dataset.theme === "dark" ? "dark" : "light";
    },
  };
})();
