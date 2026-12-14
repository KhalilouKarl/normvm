/* NormVM Shared Accessibility Controller (WCAG 2.2 AA)
 * Zero-dependency vanilla JS helpers for roving tabindex, canvas keyboard cursors,
 * and polite live-region readouts across static HTML and air-gapped explorers.
 */
(function (global) {
  "use strict";

  const SVG_NS = "http://www.w3.org/2000/svg";

  function isSvgNode(el) {
    return Boolean(el && el.namespaceURI === SVG_NS);
  }

  function clamp(n, min, max) {
    if (max < min) return min;
    return Math.max(min, Math.min(max, n));
  }

  function normalizeText(value) {
    return String(value || "").replace(/\s+/g, " ").trim();
  }

  function isVisibleSvgText(node) {
    if (!node) return false;
    if (node.getAttribute("aria-hidden") === "true" || node.hasAttribute("hidden")) {
      return false;
    }
    const dispAttr = (node.getAttribute("display") || "").trim().toLowerCase();
    const visAttr = (node.getAttribute("visibility") || "").trim().toLowerCase();
    if (dispAttr === "none" || visAttr === "hidden" || visAttr === "collapse") {
      return false;
    }
    if (node.style) {
      if (node.style.display === "none" || node.style.visibility === "hidden" || node.style.visibility === "collapse") {
        return false;
      }
    }
    return true;
  }

  /**
   * Synchronizes an interactive SVG control's aria-label from its visible child <text>
   * elements (WCAG 2.2 SC 2.5.3 Label in Name, G208 / G211).
   * Leaves non-SVG elements and SVG controls without visible child <text> untouched.
   */
  function syncSvgControlName(element, options) {
    if (!element || !isSvgNode(element)) return null;
    const textNodes = Array.from(element.querySelectorAll("text"));
    if (!textNodes.length) return null;

    const visibleNodes = [];
    const parts = [];
    for (let i = 0; i < textNodes.length; i++) {
      const node = textNodes[i];
      if (!isVisibleSvgText(node)) continue;
      const text = normalizeText(node.textContent);
      if (!text) continue;
      visibleNodes.push(node);
      parts.push(text);
    }
    if (!parts.length) return null;

    // Ensure a whitespace text node separates consecutive visible <text> elements
    // so DOM textContent / assistive technologies do not concatenate adjacent tokens.
    const doc = element.ownerDocument;
    if (doc && visibleNodes.length > 1) {
      for (let i = 1; i < visibleNodes.length; i++) {
        const node = visibleNodes[i];
        const prev = node.previousSibling;
        const hasSpace = prev && prev.nodeType === 3 && /\s/.test(prev.nodeValue || "");
        if (!hasSpace && node.parentNode) {
          node.parentNode.insertBefore(doc.createTextNode(" "), node);
        }
      }
    }

    const visibleLabel = parts.join(" ");
    let rawSuffix = "";
    let separator = " \u2014 ";

    if (typeof options === "string") {
      rawSuffix = options;
    } else if (options && typeof options === "object") {
      if (typeof options.separator === "string") {
        separator = options.separator;
      }
      if (typeof options.getSuffix === "function") {
        rawSuffix = options.getSuffix(element, options.index);
      } else if (options.suffix !== undefined && options.suffix !== null) {
        rawSuffix = options.suffix;
      } else {
        rawSuffix = element.getAttribute("data-a11y-suffix") || "";
      }
    } else {
      rawSuffix = element.getAttribute("data-a11y-suffix") || "";
    }

    const suffix = normalizeText(rawSuffix);
    const composed = suffix ? visibleLabel + separator + suffix : visibleLabel;
    element.setAttribute("aria-label", composed);
    return composed;
  }

  /**
   * Marks a readout container as a polite live status region (WCAG 4.1.3 / ARIA22).
   */
  function bindLiveReadout(element) {
    if (!element) return element;
    if (!element.getAttribute("role")) {
      element.setAttribute("role", "status");
    }
    element.setAttribute("aria-live", "polite");
    return element;
  }

  /**
   * Binds a roving-tabindex group (WCAG G202 / G90) to interactive children.
   * Exposes exactly 1 Tab stop per group (tabindex="0" on active item, "-1" on siblings).
   */
  function bindRovingGroup(container, itemSelector, options) {
    if (!container) return null;
    const opts = options || {};
    const pageStep = Number(opts.pageStep || 10);
    if (isSvgNode(container) && !container.hasAttribute("tabindex")) {
      container.setAttribute("tabindex", "-1");
      container.setAttribute("focusable", "false");
    }
    const items = Array.from(container.querySelectorAll(itemSelector));
    if (!items.length) return null;

    if (opts.syncSvgNames !== false) {
      const suffixFn = typeof opts.getAccessibleSuffix === "function"
        ? opts.getAccessibleSuffix
        : (typeof opts.getSuffix === "function" ? opts.getSuffix : null);
      for (let i = 0; i < items.length; i++) {
        const el = items[i];
        if (isSvgNode(el)) {
          syncSvgControlName(el, {
            suffix: suffixFn ? suffixFn(el, i) : undefined,
            separator: opts.accessibleNameSeparator,
            index: i,
          });
        }
      }
    }

    let activeIdx = 0;
    if (typeof opts.isSelected === "function") {
      const found = items.findIndex((el, i) => Boolean(opts.isSelected(el, i)));
      if (found >= 0) activeIdx = found;
    } else if (typeof opts.initialIndex === "number") {
      activeIdx = clamp(opts.initialIndex, 0, items.length - 1);
    }

    function applyTabIndexes(idx) {
      activeIdx = clamp(idx, 0, items.length - 1);
      for (let i = 0; i < items.length; i++) {
        const el = items[i];
        const isActive = i === activeIdx;
        el.setAttribute("tabindex", isActive ? "0" : "-1");
        if (isSvgNode(el)) {
          el.setAttribute("focusable", "true");
        }
        if (el.tagName !== "BUTTON" && el.tagName !== "A" && !el.getAttribute("role")) {
          el.setAttribute("role", "button");
        }
      }
    }

    function focusItem(nextIdx, triggerActivate) {
      const idx = clamp(nextIdx, 0, items.length - 1);
      applyTabIndexes(idx);
      const target = items[idx];
      if (!target) return;
      try {
        target.focus({ preventScroll: Boolean(opts.preventScroll) });
      } catch (_) {
        target.focus();
      }
      if (typeof opts.onFocus === "function") {
        opts.onFocus(target, idx);
      }
      if (triggerActivate && opts.activateOnFocus) {
        if (typeof opts.onActivate === "function") opts.onActivate(target, idx);
      }
    }

    applyTabIndexes(activeIdx);

    if (container._a11yRovingKeydown) {
      container.removeEventListener("keydown", container._a11yRovingKeydown);
    }
    if (container._a11yRovingFocusIn) {
      container.removeEventListener("focusin", container._a11yRovingFocusIn);
    }

    const onFocusIn = function (e) {
      const currentItems = Array.from(container.querySelectorAll(itemSelector));
      const idx = currentItems.indexOf(e.target);
      if (idx < 0) return;
      activeIdx = idx;
      for (let i = 0; i < currentItems.length; i++) {
        currentItems[i].setAttribute("tabindex", i === idx ? "0" : "-1");
      }
      if (typeof opts.onFocus === "function") {
        opts.onFocus(currentItems[idx], idx);
      }
      if (opts.activateOnFocus && typeof opts.onActivate === "function") {
        opts.onActivate(currentItems[idx], idx);
      }
    };

    const onKeyDown = function (e) {
      const currentItems = Array.from(container.querySelectorAll(itemSelector));
      if (!currentItems.length) return;
      const curIdx = currentItems.indexOf(e.target);
      if (curIdx < 0) return;

      let nextIdx = null;
      switch (e.key) {
        case "ArrowRight":
        case "ArrowDown":
          nextIdx = (curIdx + 1) % currentItems.length;
          break;
        case "ArrowLeft":
        case "ArrowUp":
          nextIdx = (curIdx - 1 + currentItems.length) % currentItems.length;
          break;
        case "Home":
          nextIdx = 0;
          break;
        case "End":
          nextIdx = currentItems.length - 1;
          break;
        case "PageDown":
          nextIdx = clamp(curIdx + pageStep, 0, currentItems.length - 1);
          break;
        case "PageUp":
          nextIdx = clamp(curIdx - pageStep, 0, currentItems.length - 1);
          break;
        case "Enter":
        case " ":
        case "Spacebar": {
          e.preventDefault();
          const el = currentItems[curIdx];
          if (typeof opts.onActivate === "function") {
            opts.onActivate(el, curIdx);
          } else if (typeof el.click === "function") {
            el.click();
          } else {
            el.dispatchEvent(new MouseEvent("click", { bubbles: true, cancelable: true }));
          }
          return;
        }
        default:
          return;
      }

      if (nextIdx !== null) {
        e.preventDefault();
        activeIdx = nextIdx;
        for (let i = 0; i < currentItems.length; i++) {
          currentItems[i].setAttribute("tabindex", i === nextIdx ? "0" : "-1");
        }
        const target = currentItems[nextIdx];
        if (target) {
          try {
            target.focus({ preventScroll: Boolean(opts.preventScroll) });
          } catch (_) {
            target.focus();
          }
        }
      }
    };

    container._a11yRovingKeydown = onKeyDown;
    container._a11yRovingFocusIn = onFocusIn;
    container.addEventListener("keydown", onKeyDown);
    container.addEventListener("focusin", onFocusIn);

    if (opts.restoreFocus && items[activeIdx]) {
      try {
        items[activeIdx].focus({ preventScroll: true });
      } catch (_) {
        items[activeIdx].focus();
      }
    }

    return {
      focusItem: focusItem,
      getActiveIndex: function () { return activeIdx; },
    };
  }

  function isDeLocale() {
    return (
      typeof document !== "undefined" &&
      Boolean(document.documentElement) &&
      (document.documentElement.lang || "en").toLowerCase().startsWith("de")
    );
  }

  /**
   * Adds keyboard cursor stepping, focus highlighting hooks, and dynamic G92 fallback
   * text to an interactive <canvas> element (WCAG SCR31 / G92).
   */
  function bindCanvasKeyboardCursor(canvas, options) {
    if (!canvas) return null;
    const opts = options || {};
    const pageStep = Number(opts.pageStep || 10);
    const rowStep = Number(opts.rowStep || 1);

    function resolveRoleDescription() {
      if (typeof opts.roleDescription === "function") {
        const val = opts.roleDescription();
        if (typeof val === "string" && val.trim()) return val;
      } else if (typeof opts.roleDescription === "string" && opts.roleDescription.trim()) {
        return opts.roleDescription;
      }
      return isDeLocale() ? "interaktive Visualisierung" : "interactive visualization";
    }

    function updateRoleDescription() {
      canvas.setAttribute("aria-roledescription", resolveRoleDescription());
    }

    canvas.setAttribute("tabindex", "0");
    if (!canvas.getAttribute("role")) {
      canvas.setAttribute("role", "group");
    }
    if (!canvas.getAttribute("aria-roledescription") || typeof opts.roleDescription === "function") {
      updateRoleDescription();
    }

    let index = Number(opts.initialIndex || 0);
    let focused = false;

    function getCount() {
      return typeof opts.getCount === "function" ? Math.max(0, Number(opts.getCount()) || 0) : 0;
    }

    function updateFallback() {
      if (typeof opts.getFallbackText === "function") {
        const txt = opts.getFallbackText(index, focused);
        if (typeof txt === "string") {
          canvas.textContent = txt;
        }
      }
    }

    function setIndex(nextIdx, meta) {
      const count = getCount();
      if (count <= 0) {
        index = 0;
        updateFallback();
        return;
      }
      index = clamp(nextIdx, 0, count - 1);
      if (typeof opts.onFocusChange === "function") {
        opts.onFocusChange(index, Object.assign({ focused: focused }, meta || {}));
      }
      updateFallback();
    }

    if (canvas._a11yCanvasKeydown) {
      canvas.removeEventListener("keydown", canvas._a11yCanvasKeydown);
      canvas.removeEventListener("focus", canvas._a11yCanvasFocus);
      canvas.removeEventListener("blur", canvas._a11yCanvasBlur);
    }

    const onFocus = function () {
      focused = true;
      const count = getCount();
      if (count > 0) {
        if (typeof opts.getInitialFocusIndex === "function") {
          const preferred = opts.getInitialFocusIndex();
          if (typeof preferred === "number" && preferred >= 0) {
            index = clamp(preferred, 0, count - 1);
          }
        }
        index = clamp(index, 0, count - 1);
        if (typeof opts.onFocusChange === "function") {
          opts.onFocusChange(index, { focused: true, keyboard: true });
        }
      }
      updateFallback();
    };

    const onBlur = function () {
      focused = false;
      if (typeof opts.onBlur === "function") {
        opts.onBlur(index);
      }
      updateFallback();
    };

    const onKeyDown = function (e) {
      const count = getCount();
      if (count <= 0) return;

      let nextIdx = null;
      switch (e.key) {
        case "ArrowRight":
          nextIdx = (index + 1) % count;
          break;
        case "ArrowLeft":
          nextIdx = (index - 1 + count) % count;
          break;
        case "ArrowDown":
          nextIdx = clamp(index + rowStep, 0, count - 1);
          break;
        case "ArrowUp":
          nextIdx = clamp(index - rowStep, 0, count - 1);
          break;
        case "PageDown":
          nextIdx = clamp(index + pageStep, 0, count - 1);
          break;
        case "PageUp":
          nextIdx = clamp(index - pageStep, 0, count - 1);
          break;
        case "Home":
          nextIdx = 0;
          break;
        case "End":
          nextIdx = count - 1;
          break;
        case "Enter":
        case " ":
        case "Spacebar":
          e.preventDefault();
          if (typeof opts.onActivate === "function") {
            opts.onActivate(index);
          }
          updateFallback();
          return;
        default:
          return;
      }

      if (nextIdx !== null) {
        e.preventDefault();
        setIndex(nextIdx, { keyboard: true });
      }
    };

    canvas._a11yCanvasKeydown = onKeyDown;
    canvas._a11yCanvasFocus = onFocus;
    canvas._a11yCanvasBlur = onBlur;
    canvas.addEventListener("keydown", onKeyDown);
    canvas.addEventListener("focus", onFocus);
    canvas.addEventListener("blur", onBlur);

    updateFallback();

    return {
      setIndex: setIndex,
      getIndex: function () { return index; },
      isFocused: function () { return focused; },
      updateFallback: updateFallback,
      updateRoleDescription: updateRoleDescription,
      refreshLocale: function () {
        updateRoleDescription();
        updateFallback();
      },
    };
  }

  const api = {
    bindRovingGroup: bindRovingGroup,
    bindCanvasKeyboardCursor: bindCanvasKeyboardCursor,
    bindLiveReadout: bindLiveReadout,
    syncSvgControlName: syncSvgControlName,
  };

  global.NormVmA11y = api;
  global.bindRovingGroup = bindRovingGroup;
  global.bindCanvasKeyboardCursor = bindCanvasKeyboardCursor;
  global.bindLiveReadout = bindLiveReadout;
  global.syncSvgControlName = syncSvgControlName;
})(typeof window !== "undefined" ? window : globalThis);
