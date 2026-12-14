/* NormVM Shared ARIA State & Live-Region Helpers (Zero-Dependency)
 * Exports window.NORMVM_A11Y for WCAG 2.2 SC 4.1.2 (Name, Role, Value)
 * and SC 4.1.3 (Status Messages) across all NormVM pages and explorers.
 */
(function () {
  "use strict";

  const SR_STYLE_ID = "normvm-a11y-sr-only-style";
  const POLITE_ID = "normvm-a11y-polite";
  const ALERT_ID = "normvm-a11y-alert";

  let politeTimer = null;
  let politeRaf = null;
  let alertRaf = null;
  let autoIdSeq = 0;
  const tablistRegistry = new WeakMap();
  const sliderRegistry = new WeakMap();

  function ensureSrOnlyStyle() {
    if (document.getElementById(SR_STYLE_ID)) return;
    const style = document.createElement("style");
    style.id = SR_STYLE_ID;
    style.textContent =
      ".sr-only{position:absolute!important;width:1px!important;height:1px!important;" +
      "padding:0!important;margin:-1px!important;overflow:hidden!important;" +
      "clip:rect(0,0,0,0)!important;clip-path:inset(50%)!important;" +
      "white-space:nowrap!important;border:0!important;}";
    (document.head || document.documentElement).appendChild(style);
  }

  function ensureLiveRegion(id, role, politeness) {
    let el = document.getElementById(id);
    if (el) return el;
    if (!document.body) return null;
    ensureSrOnlyStyle();
    el = document.createElement("div");
    el.id = id;
    el.className = "sr-only";
    el.setAttribute("role", role);
    el.setAttribute("aria-live", politeness);
    el.setAttribute("aria-atomic", "true");
    document.body.appendChild(el);
    return el;
  }

  function ensureLiveRegions() {
    ensureSrOnlyStyle();
    ensureLiveRegion(POLITE_ID, "status", "polite");
    ensureLiveRegion(ALERT_ID, "alert", "assertive");
  }

  function writeLiveText(el, text, kind) {
    if (!el) return;
    const msg = String(text || "").replace(/\s+/g, " ").trim();
    if (!msg) return;
    const schedule = typeof window.requestAnimationFrame === "function"
      ? window.requestAnimationFrame.bind(window)
      : function (cb) { return window.setTimeout(cb, 16); };
    const cancel = typeof window.cancelAnimationFrame === "function"
      ? window.cancelAnimationFrame.bind(window)
      : window.clearTimeout.bind(window);

    if (kind === "polite" && politeRaf !== null) {
      cancel(politeRaf);
      politeRaf = null;
    } else if (kind === "alert" && alertRaf !== null) {
      cancel(alertRaf);
      alertRaf = null;
    }

    el.textContent = "";
    const handle = schedule(function () {
      if (kind === "polite") politeRaf = null;
      else alertRaf = null;
      el.textContent = msg;
    });
    if (kind === "polite") politeRaf = handle;
    else alertRaf = handle;
  }

  function announcePolite(text, debounceMs) {
    const msg = String(text || "").replace(/\s+/g, " ").trim();
    if (!msg) return;
    const delay = typeof debounceMs === "number" && Number.isFinite(debounceMs) && debounceMs >= 0
      ? debounceMs
      : 300;
    if (politeTimer !== null) {
      window.clearTimeout(politeTimer);
      politeTimer = null;
    }
    const emit = function () {
      politeTimer = null;
      const el = ensureLiveRegion(POLITE_ID, "status", "polite");
      writeLiveText(el, msg, "polite");
    };
    if (delay === 0) emit();
    else politeTimer = window.setTimeout(emit, delay);
  }

  function announceAlert(text) {
    const msg = String(text || "").replace(/\s+/g, " ").trim();
    if (!msg) return;
    const el = ensureLiveRegion(ALERT_ID, "alert", "assertive");
    writeLiveText(el, msg, "alert");
  }

  function toArray(list) {
    if (!list) return [];
    return Array.isArray(list) ? list.filter(Boolean) : Array.prototype.slice.call(list).filter(Boolean);
  }

  const THEME_TOGGLE_LABELS = {
    de: {
      light: {
        desktop: "Anthrazit",
        mobile: "Dunkel",
        ariaLabel: "Zu Anthrazit Dunkel wechseln",
      },
      dark: {
        desktop: "Warmes Papier",
        mobile: "Papier",
        ariaLabel: "Zu Warmes Papier wechseln",
      },
    },
    en: {
      light: {
        desktop: "Charcoal Dark",
        mobile: "Dark",
        ariaLabel: "Switch to Charcoal Dark theme",
      },
      dark: {
        desktop: "Warm Paper",
        mobile: "Paper",
        ariaLabel: "Switch to Warm Paper theme",
      },
    },
  };

  function setPressed(button, isPressed) {
    if (!button || typeof button.setAttribute !== "function") return;
    button.setAttribute("aria-pressed", isPressed ? "true" : "false");
  }

  function syncThemeToggle(button, isDark, isDe) {
    if (!button || typeof button.setAttribute !== "function") return;
    const dark = Boolean(isDark);
    const labels = THEME_TOGGLE_LABELS[isDe ? "de" : "en"][dark ? "dark" : "light"];
    const dEl = typeof button.querySelector === "function"
      ? button.querySelector(".theme-label-desktop")
      : null;
    const mEl = typeof button.querySelector === "function"
      ? button.querySelector(".theme-label-mobile")
      : null;
    if (dEl && mEl) {
      dEl.textContent = labels.desktop;
      mEl.textContent = labels.mobile;
    } else {
      button.textContent = labels.desktop;
    }
    button.setAttribute("aria-label", labels.ariaLabel);
    setPressed(button, dark);
  }

  function ensureElementId(el, prefix) {
    if (!el) return "";
    if (el.id) return el.id;
    autoIdSeq += 1;
    el.id = (prefix || "normvm-a11y") + "-" + autoIdSeq;
    return el.id;
  }

  function setPressedGroup(buttons, activeButton) {
    const arr = toArray(buttons);
    for (let i = 0; i < arr.length; i++) {
      setPressed(arr[i], Boolean(activeButton && arr[i] === activeButton));
    }
  }

  function syncPresetGroup(groupEl, buttons, activeButton, labelId) {
    if (groupEl && typeof groupEl.setAttribute === "function") {
      groupEl.setAttribute("role", "group");
      if (labelId) {
        groupEl.setAttribute("aria-labelledby", String(labelId));
      }
    }
    const arr = toArray(buttons);
    for (let i = 0; i < arr.length; i++) {
      const btn = arr[i];
      const isAct = Boolean(activeButton && btn === activeButton);
      setPressed(btn, isAct);
      if (btn.classList) {
        btn.classList.toggle("active", isAct);
      }
    }
  }

  function syncSliderValueText(slider, formatter) {
    if (!slider || typeof slider.setAttribute !== "function") {
      return function () {};
    }
    const fmt = typeof formatter === "function"
      ? formatter
      : function (v) { return String(v); };

    const update = function () {
      const entry = sliderRegistry.get(slider);
      const fn = entry ? entry.formatter : fmt;
      const text = String(fn(slider.value, slider) || "").replace(/\s+/g, " ").trim();
      if (text) {
        slider.setAttribute("aria-valuetext", text);
      }
    };

    const existing = sliderRegistry.get(slider);
    if (existing) {
      existing.formatter = fmt;
    } else {
      sliderRegistry.set(slider, { formatter: fmt, update: update });
      slider.addEventListener("input", update);
      slider.addEventListener("change", update);
    }
    update();
    return update;
  }

  function setDisclosure(button, panel, isExpanded) {
    const expanded = Boolean(isExpanded);
    if (button && typeof button.setAttribute === "function") {
      button.setAttribute("aria-expanded", expanded ? "true" : "false");
      if (panel && panel.id) {
        button.setAttribute("aria-controls", panel.id);
      }
    }
    if (panel) {
      panel.hidden = !expanded;
    }
  }

  function resolvePanel(panelOrId) {
    if (!panelOrId) return null;
    if (typeof panelOrId === "string") return document.getElementById(panelOrId);
    return panelOrId;
  }

  function setTabSelected(tabButtons, activeButton) {
    const arr = toArray(tabButtons);
    for (let i = 0; i < arr.length; i++) {
      const btn = arr[i];
      const isSelected = btn === activeButton;
      btn.setAttribute("role", "tab");
      btn.setAttribute("aria-selected", isSelected ? "true" : "false");
      btn.setAttribute("tabindex", isSelected ? "0" : "-1");
    }
    if (activeButton && typeof activeButton.getAttribute === "function") {
      const panelId = activeButton.getAttribute("aria-controls");
      const panel = panelId ? document.getElementById(panelId) : null;
      if (panel) {
        if (!panel.getAttribute("role")) {
          panel.setAttribute("role", "tabpanel");
        }
        const tabId = ensureElementId(activeButton, "normvm-tab");
        if (tabId) {
          panel.setAttribute("aria-labelledby", tabId);
        }
      }
    }
  }

  function initTablist(container, tabButtons, onSelect) {
    const arr = toArray(tabButtons);
    if (!arr.length) return null;
    if (container && typeof container.setAttribute === "function") {
      container.setAttribute("role", "tablist");
    }

    let activeBtn = arr.find(function (b) {
      return b.classList.contains("active") || b.getAttribute("aria-selected") === "true";
    }) || arr[0];

    setTabSelected(arr, activeBtn);

    const state = { tabs: arr, onSelect: typeof onSelect === "function" ? onSelect : null };
    const keyTarget = container || arr[0].parentElement;

    if (keyTarget) {
      const existing = tablistRegistry.get(keyTarget);
      if (existing) {
        existing.tabs = state.tabs;
        existing.onSelect = state.onSelect;
      } else {
        tablistRegistry.set(keyTarget, state);
        keyTarget.addEventListener("keydown", function (e) {
          const entry = tablistRegistry.get(keyTarget);
          if (!entry || !entry.tabs.length) return;
          const idx = entry.tabs.indexOf(document.activeElement);
          if (idx === -1) return;

          let nextIdx = -1;
          if (e.key === "ArrowRight") nextIdx = (idx + 1) % entry.tabs.length;
          else if (e.key === "ArrowLeft") nextIdx = (idx - 1 + entry.tabs.length) % entry.tabs.length;
          else if (e.key === "Home") nextIdx = 0;
          else if (e.key === "End") nextIdx = entry.tabs.length - 1;
          else return;

          e.preventDefault();
          const target = entry.tabs[nextIdx];
          setTabSelected(entry.tabs, target);
          target.focus();
          if (entry.onSelect) {
            entry.onSelect(target, nextIdx);
          } else {
            target.click();
          }
        });
      }
    }

    return {
      select: function (btn) {
        if (!btn) return;
        setTabSelected(arr, btn);
      },
    };
  }

  function bindTablist(container, tabButtons, options) {
    const arr = toArray(tabButtons);
    if (!arr.length) return null;
    const opts = typeof options === "function" ? { onSelect: options } : (options || {});

    if (container && typeof container.setAttribute === "function") {
      container.setAttribute("role", "tablist");
      if (opts.labelledBy) {
        container.setAttribute("aria-labelledby", String(opts.labelledBy));
      } else if (opts.label) {
        container.setAttribute("aria-label", String(opts.label));
      } else if (!container.getAttribute("aria-label") && !container.getAttribute("aria-labelledby")) {
        container.setAttribute("aria-label", "Tabs");
      }
    }

    const sharedPanel = resolvePanel(opts.panel || opts.panelId);
    for (let i = 0; i < arr.length; i++) {
      const btn = arr[i];
      const tabId = ensureElementId(btn, "normvm-tab");
      let panel = null;
      if (typeof opts.getPanel === "function") {
        panel = resolvePanel(opts.getPanel(btn, i));
      } else if (sharedPanel) {
        panel = sharedPanel;
      } else if (btn.getAttribute("aria-controls")) {
        panel = document.getElementById(btn.getAttribute("aria-controls"));
      }
      if (panel) {
        const pid = ensureElementId(panel, "normvm-tabpanel");
        btn.setAttribute("aria-controls", pid);
        panel.setAttribute("role", "tabpanel");
        if (!sharedPanel && tabId) {
          panel.setAttribute("aria-labelledby", tabId);
        }
      }
    }

    return initTablist(container, arr, opts.onSelect);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", ensureLiveRegions, { once: true });
  } else {
    ensureLiveRegions();
  }

  window.NORMVM_A11Y = {
    announcePolite: announcePolite,
    announceAlert: announceAlert,
    setPressed: setPressed,
    syncThemeToggle: syncThemeToggle,
    setPressedGroup: setPressedGroup,
    syncPresetGroup: syncPresetGroup,
    syncSliderValueText: syncSliderValueText,
    setDisclosure: setDisclosure,
    setTabSelected: setTabSelected,
    initTablist: initTablist,
    bindTablist: bindTablist,
    ensureLiveRegions: ensureLiveRegions,
  };
})();
