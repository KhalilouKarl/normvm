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

  function escapeAttr(value) {
    return String(value == null ? "" : value)
      .replace(/&/g, "&amp;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;");
  }

  function normalizePressedState(value) {
    if (value === true || value === "true") return "true";
    if (value === false || value === "false") return "false";
    if (value === "mixed") return "mixed";
    return null;
  }

  function roleSupportsPressed(role) {
    return String(role || "").trim().toLowerCase() === "button";
  }

  /**
   * Returns an attribute string (prefixed with a leading space when non-empty)
   * for string-built SVG elements so role, focusable, aria-label, and optional
   * aria-pressed stay synchronized atomically (WCAG 2.2 SC 4.1.2).
   * When interactive is false, omits all interactive ARIA attributes while
   * storing data-a11y-label / data-a11y-pressed for lossless resize restoration.
   */
  function svgInteractiveAttrs(options) {
    const opts = options || {};
    const interactive = Boolean(opts.interactive);
    const role = String(opts.role || "button").trim() || "button";
    const label = opts.label != null ? String(opts.label) : "";
    const pressed = normalizePressedState(opts.pressed);
    let out = "";
    if (label) {
      out += ` data-a11y-label="${escapeAttr(label)}"`;
    }
    if (pressed !== null) {
      out += ` data-a11y-pressed="${pressed}"`;
    }
    if (!interactive) {
      return out;
    }
    out += ` role="${escapeAttr(role)}" focusable="true"`;
    if (label) {
      out += ` aria-label="${escapeAttr(label)}"`;
    }
    if (pressed !== null && roleSupportsPressed(role)) {
      out += ` aria-pressed="${pressed}"`;
    }
    return out;
  }

  /**
   * Atomically toggles interactive ARIA semantics on an existing SVG DOM element.
   * When interactive is false, removes role, focusable, tabindex, aria-label,
   * and aria-pressed together while preserving label/pressed in data-a11y-*
   * attributes so returning to interactive mode is lossless.
   */
  function setSvgInteractiveSemantics(element, interactive, options) {
    if (!element) return element;
    const opts = options || {};
    const role = String(opts.role || "button").trim() || "button";

    let label = "";
    if (opts.label !== undefined) {
      label = opts.label == null ? "" : String(opts.label);
      if (label) {
        element.setAttribute("data-a11y-label", label);
      } else {
        element.removeAttribute("data-a11y-label");
      }
    } else {
      label = element.getAttribute("data-a11y-label") || element.getAttribute("aria-label") || "";
      if (label && !element.hasAttribute("data-a11y-label")) {
        element.setAttribute("data-a11y-label", label);
      }
    }

    let pressed = null;
    if (opts.pressed !== undefined) {
      pressed = normalizePressedState(opts.pressed);
      if (pressed !== null) {
        element.setAttribute("data-a11y-pressed", pressed);
      } else {
        element.removeAttribute("data-a11y-pressed");
      }
    } else {
      pressed = normalizePressedState(element.getAttribute("data-a11y-pressed"));
      if (pressed === null) {
        pressed = normalizePressedState(element.getAttribute("aria-pressed"));
      }
      if (pressed !== null && !element.hasAttribute("data-a11y-pressed")) {
        element.setAttribute("data-a11y-pressed", pressed);
      }
    }

    if (interactive) {
      element.setAttribute("role", role);
      element.setAttribute("focusable", "true");
      if (label) {
        element.setAttribute("aria-label", label);
      } else {
        element.removeAttribute("aria-label");
      }
      if (pressed !== null && roleSupportsPressed(role)) {
        element.setAttribute("aria-pressed", pressed);
      } else {
        element.removeAttribute("aria-pressed");
      }
    } else {
      element.removeAttribute("role");
      element.removeAttribute("focusable");
      element.removeAttribute("tabindex");
      element.removeAttribute("aria-label");
      element.removeAttribute("aria-pressed");
    }
    return element;
  }

  /**
   * Guarded pressed-state updater for interactive SVG elements.
   * Always records the normalized state in data-a11y-pressed, but writes
   * aria-pressed only when the element currently has a role that permits it
   * (role="button"); otherwise removes aria-pressed to prevent prohibited ARIA.
   */
  function setSvgInteractivePressed(element, pressed) {
    if (!element) return false;
    const normalized = normalizePressedState(pressed);
    if (normalized === null) {
      element.removeAttribute("data-a11y-pressed");
      element.removeAttribute("aria-pressed");
      return false;
    }
    element.setAttribute("data-a11y-pressed", normalized);
    if (roleSupportsPressed(element.getAttribute("role"))) {
      element.setAttribute("aria-pressed", normalized);
      return true;
    }
    element.removeAttribute("aria-pressed");
    return false;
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

  /**
   * Binds a 2D roving-tabindex grid controller (WCAG G202 / G90) to a grid container.
   * Exposes exactly 1 Tab stop on the active cell, supports Arrow keys, Home/End,
   * PageUp/PageDown, and Enter/Space activation, and preserves focus across re-renders.
   */
  function bindRovingGrid2D(container, options) {
    if (!container) return null;
    const opts = options || {};
    const rows = Math.max(0, Number(opts.rows || 0));
    const cols = Math.max(0, Number(opts.cols || 0));
    if (rows <= 0 || cols <= 0) return null;

    const cellSelector = opts.cellSelector || '[role="gridcell"]';
    const pageStep = Math.max(1, Number(opts.pageStep || 4));

    if (isSvgNode(container)) {
      container.setAttribute("tabindex", "-1");
      container.setAttribute("focusable", "false");
    }

    function getCells() {
      return Array.from(container.querySelectorAll(cellSelector));
    }

    function readCoords(el) {
      if (!el) return null;
      if (typeof opts.getCoords === "function") {
        const coords = opts.getCoords(el);
        if (coords && typeof coords.row === "number" && typeof coords.col === "number") {
          return coords;
        }
      }
      const r = Number(el.getAttribute("data-row"));
      const c = Number(el.getAttribute("data-col"));
      if (Number.isFinite(r) && Number.isFinite(c)) {
        return { row: r, col: c };
      }
      return null;
    }

    function findCell(row, col) {
      const cells = getCells();
      for (let i = 0; i < cells.length; i++) {
        const coords = readCoords(cells[i]);
        if (coords && coords.row === row && coords.col === col) {
          return cells[i];
        }
      }
      return cells[clamp(row * cols + col, 0, cells.length - 1)] || null;
    }

    let activeRow = clamp(Number(opts.initialRow || 0), 0, rows - 1);
    let activeCol = clamp(Number(opts.initialCol || 0), 0, cols - 1);

    function applyTabIndexes(row, col) {
      activeRow = clamp(row, 0, rows - 1);
      activeCol = clamp(col, 0, cols - 1);
      const cells = getCells();
      for (let i = 0; i < cells.length; i++) {
        const el = cells[i];
        const coords = readCoords(el);
        const isActive = coords
          ? (coords.row === activeRow && coords.col === activeCol)
          : (i === activeRow * cols + activeCol);
        el.setAttribute("tabindex", isActive ? "0" : "-1");
        if (isSvgNode(el)) {
          el.setAttribute("focusable", "true");
        }
        if (!el.getAttribute("role")) {
          el.setAttribute("role", "gridcell");
        }
      }
    }

    function focusCell(row, col, focusOpts) {
      const r = clamp(row, 0, rows - 1);
      const c = clamp(col, 0, cols - 1);
      applyTabIndexes(r, c);
      const target = findCell(r, c);
      if (!target) return null;
      const shouldFocus = !focusOpts || focusOpts.focus !== false;
      if (shouldFocus) {
        try {
          target.focus({ preventScroll: Boolean(opts.preventScroll) });
        } catch (_) {
          target.focus();
        }
      }
      if (!shouldFocus && typeof opts.onFocus === "function") {
        opts.onFocus(target, r, c);
      }
      return target;
    }

    applyTabIndexes(activeRow, activeCol);

    if (container._a11yGrid2DKeydown) {
      container.removeEventListener("keydown", container._a11yGrid2DKeydown);
    }
    if (container._a11yGrid2DFocusIn) {
      container.removeEventListener("focusin", container._a11yGrid2DFocusIn);
    }

    const onFocusIn = function (e) {
      const target = e.target && e.target.closest ? e.target.closest(cellSelector) : e.target;
      if (!target || !container.contains(target)) return;
      const coords = readCoords(target);
      if (!coords) return;
      applyTabIndexes(coords.row, coords.col);
      if (typeof opts.onFocus === "function") {
        opts.onFocus(target, activeRow, activeCol);
      }
    };

    const onKeyDown = function (e) {
      const target = e.target && e.target.closest ? e.target.closest(cellSelector) : e.target;
      if (!target || !container.contains(target)) return;
      const coords = readCoords(target);
      if (!coords) return;

      let nextRow = coords.row;
      let nextCol = coords.col;
      let handled = false;

      switch (e.key) {
        case "ArrowRight":
          nextCol = clamp(coords.col + 1, 0, cols - 1);
          handled = true;
          break;
        case "ArrowLeft":
          nextCol = clamp(coords.col - 1, 0, cols - 1);
          handled = true;
          break;
        case "ArrowDown":
          nextRow = clamp(coords.row + 1, 0, rows - 1);
          handled = true;
          break;
        case "ArrowUp":
          nextRow = clamp(coords.row - 1, 0, rows - 1);
          handled = true;
          break;
        case "Home":
          if (e.ctrlKey) nextRow = 0;
          nextCol = 0;
          handled = true;
          break;
        case "End":
          if (e.ctrlKey) nextRow = rows - 1;
          nextCol = cols - 1;
          handled = true;
          break;
        case "PageUp":
          nextRow = clamp(coords.row - pageStep, 0, rows - 1);
          handled = true;
          break;
        case "PageDown":
          nextRow = clamp(coords.row + pageStep, 0, rows - 1);
          handled = true;
          break;
        case "Enter":
        case " ":
        case "Spacebar": {
          e.preventDefault();
          if (typeof opts.onActivate === "function") {
            opts.onActivate(target, coords.row, coords.col);
          } else if (typeof target.click === "function") {
            target.click();
          } else {
            target.dispatchEvent(new MouseEvent("click", { bubbles: true, cancelable: true }));
          }
          return;
        }
        default:
          return;
      }

      if (handled) {
        e.preventDefault();
        focusCell(nextRow, nextCol, { focus: true });
      }
    };

    container._a11yGrid2DKeydown = onKeyDown;
    container._a11yGrid2DFocusIn = onFocusIn;
    container.addEventListener("keydown", onKeyDown);
    container.addEventListener("focusin", onFocusIn);

    if (opts.restoreFocus) {
      const target = findCell(activeRow, activeCol);
      if (target) {
        try {
          target.focus({ preventScroll: true });
        } catch (_) {
          target.focus();
        }
      }
    }

    return {
      focusCell: focusCell,
      setActiveCoords: function (row, col, shouldFocus) {
        return focusCell(row, col, { focus: Boolean(shouldFocus) });
      },
      getActiveCoords: function () {
        return { row: activeRow, col: activeCol };
      },
    };
  }

  /**
   * Shared non-color SVG pattern definitions & legend swatch generator (WCAG G111 / G14).
   * Ensures all four legal phase states remain visually distinct in grayscale.
   */
  const PHASE_PATTERNS = {
    safe: {
      base: "#059669",
      border: "#34d399",
      desc: "dotted stipple",
    },
    contested: {
      base: "#b45309",
      border: "#fbbf24",
      desc: "diagonal stripes",
    },
    strict: {
      base: "#b91c1c",
      border: "#f87171",
      desc: "cross-hatch",
    },
    exposure: {
      base: "#4338ca",
      border: "#818cf8",
      desc: "vertical stripes",
    },
  };

  function createPhasePatternDefs(prefix) {
    const p = prefix || "phase-pat";
    return (
      "<defs>" +
      `<pattern id="${p}-safe" width="6" height="6" patternUnits="userSpaceOnUse">` +
        `<rect width="6" height="6" fill="${PHASE_PATTERNS.safe.base}"/>` +
        `<circle cx="3" cy="3" r="1.05" fill="#ffffff" fill-opacity="0.62"/>` +
      "</pattern>" +
      `<pattern id="${p}-contested" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(-45)">` +
        `<rect width="6" height="6" fill="${PHASE_PATTERNS.contested.base}"/>` +
        `<line x1="0" y1="0" x2="0" y2="6" stroke="#ffffff" stroke-width="1.6" stroke-opacity="0.45"/>` +
      "</pattern>" +
      `<pattern id="${p}-strict" width="6" height="6" patternUnits="userSpaceOnUse">` +
        `<rect width="6" height="6" fill="${PHASE_PATTERNS.strict.base}"/>` +
        `<path d="M0 0 L6 6 M6 0 L0 6" stroke="#ffffff" stroke-width="1.05" stroke-opacity="0.48"/>` +
      "</pattern>" +
      `<pattern id="${p}-exposure" width="5" height="5" patternUnits="userSpaceOnUse">` +
        `<rect width="5" height="5" fill="${PHASE_PATTERNS.exposure.base}"/>` +
        `<line x1="2" y1="0" x2="2" y2="5" stroke="#ffffff" stroke-width="1.5" stroke-opacity="0.5"/>` +
      "</pattern>" +
      "</defs>"
    );
  }

  function createPatternSwatchSvg(kind, prefix) {
    const spec = PHASE_PATTERNS[kind] || PHASE_PATTERNS.safe;
    const p = (prefix || "swatch-pat") + "-" + kind;
    let body = "";
    if (kind === "safe") {
      body = `<circle cx="3" cy="3" r="1.05" fill="#ffffff" fill-opacity="0.68"/>`;
    } else if (kind === "contested") {
      body = `<line x1="0" y1="0" x2="0" y2="6" stroke="#ffffff" stroke-width="1.6" stroke-opacity="0.52"/>`;
    } else if (kind === "strict") {
      body = `<path d="M0 0 L6 6 M6 0 L0 6" stroke="#ffffff" stroke-width="1.05" stroke-opacity="0.55"/>`;
    } else {
      body = `<line x1="2" y1="0" x2="2" y2="5" stroke="#ffffff" stroke-width="1.5" stroke-opacity="0.55"/>`;
    }
    const size = kind === "exposure" ? 5 : 6;
    const xform = kind === "contested" ? ' patternTransform="rotate(-45)"' : "";
    return (
      `<svg class="phase-swatch-svg" width="13" height="13" viewBox="0 0 13 13" aria-hidden="true" focusable="false" style="vertical-align:-2px;margin-right:4px;border-radius:2px;flex-shrink:0;">` +
        `<defs><pattern id="${p}" width="${size}" height="${size}" patternUnits="userSpaceOnUse"${xform}>` +
          `<rect width="${size}" height="${size}" fill="${spec.base}"/>${body}` +
        `</pattern></defs>` +
        `<rect x="0.5" y="0.5" width="12" height="12" rx="2" fill="url(#${p})" stroke="${spec.border}" stroke-width="1"/>` +
      `</svg>`
    );
  }

  const api = {
    bindRovingGroup: bindRovingGroup,
    bindRovingGrid2D: bindRovingGrid2D,
    bindCanvasKeyboardCursor: bindCanvasKeyboardCursor,
    bindLiveReadout: bindLiveReadout,
    syncSvgControlName: syncSvgControlName,
    svgInteractiveAttrs: svgInteractiveAttrs,
    setSvgInteractiveSemantics: setSvgInteractiveSemantics,
    setSvgInteractivePressed: setSvgInteractivePressed,
    PHASE_PATTERNS: PHASE_PATTERNS,
    createPhasePatternDefs: createPhasePatternDefs,
    createPatternSwatchSvg: createPatternSwatchSvg,
  };

  global.NormVmA11y = api;
  global.bindRovingGroup = bindRovingGroup;
  global.bindRovingGrid2D = bindRovingGrid2D;
  global.bindCanvasKeyboardCursor = bindCanvasKeyboardCursor;
  global.bindLiveReadout = bindLiveReadout;
  global.syncSvgControlName = syncSvgControlName;
  global.svgInteractiveAttrs = svgInteractiveAttrs;
  global.setSvgInteractiveSemantics = setSvgInteractiveSemantics;
  global.setSvgInteractivePressed = setSvgInteractivePressed;
  global.createPhasePatternDefs = createPhasePatternDefs;
  global.createPatternSwatchSvg = createPatternSwatchSvg;
})(typeof window !== "undefined" ? window : globalThis);
