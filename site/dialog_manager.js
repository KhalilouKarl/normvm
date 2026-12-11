// NormVM Shared Native <dialog> Manager (Zero Dependencies, Offline/CSP Safe)
(function () {
  "use strict";

  const FOCUSABLE_SELECTOR = [
    'a[href]',
    'button:not([disabled])',
    'input:not([disabled]):not([type="hidden"])',
    'select:not([disabled])',
    'textarea:not([disabled])',
    '[tabindex]:not([tabindex="-1"])',
  ].join(", ");

  const dialogState = new WeakMap();
  const boundDialogs = new WeakSet();

  function isVisible(el) {
    if (!el || typeof el.getClientRects !== "function") return false;
    return el.getClientRects().length > 0 && window.getComputedStyle(el).visibility !== "hidden";
  }

  function getFocusableElements(dialog) {
    const candidates = dialog.querySelectorAll(FOCUSABLE_SELECTOR);
    const visible = [];
    for (let i = 0; i < candidates.length; i += 1) {
      if (isVisible(candidates[i])) visible.push(candidates[i]);
    }
    return visible;
  }

  function findInitialFocusTarget(dialog, initialFocus) {
    if (initialFocus) {
      const target = typeof initialFocus === "string"
        ? dialog.querySelector(initialFocus)
        : initialFocus;
      if (target && dialog.contains(target) && typeof target.focus === "function") {
        return target;
      }
    }
    const visible = getFocusableElements(dialog);
    return visible.length > 0 ? visible[0] : dialog;
  }

  function finalizeClose(dialog) {
    const state = dialogState.get(dialog);
    if (!state) return;

    const { opener, restoreFocus, onClose, fallbackKeydown } = state;
    if (fallbackKeydown) {
      document.removeEventListener("keydown", fallbackKeydown);
      state.fallbackKeydown = null;
    }

    state.opener = null;
    state.onClose = null;
    state.restoreFocus = true;

    if (typeof onClose === "function") {
      try { onClose(dialog); } catch (_) {}
    }

    if (restoreFocus !== false && opener && opener.isConnected && typeof opener.focus === "function") {
      try { opener.focus(); } catch (_) {}
    }
  }

  function ensureBound(dialog) {
    if (boundDialogs.has(dialog)) return;
    boundDialogs.add(dialog);

    dialog.addEventListener("close", () => {
      finalizeClose(dialog);
    });

    dialog.addEventListener("click", (e) => {
      if (e.target === dialog) {
        close(dialog);
      }
    });

    dialog.addEventListener("keydown", (e) => {
      if (e.key !== "Tab" || !isOpen(dialog)) return;
      const focusable = getFocusableElements(dialog);
      if (focusable.length === 0) {
        e.preventDefault();
        dialog.focus();
        return;
      }
      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      const active = document.activeElement;
      if (e.shiftKey) {
        if (active === first || !dialog.contains(active) || active === dialog) {
          e.preventDefault();
          last.focus();
        }
      } else if (active === last || !dialog.contains(active)) {
        e.preventDefault();
        first.focus();
      }
    });
  }

  function isOpen(dialog) {
    if (!dialog) return false;
    return Boolean(dialog.open || dialog.hasAttribute("open"));
  }

  function open(dialog, options) {
    if (!dialog) return;
    const opts = options || {};
    ensureBound(dialog);

    const existing = dialogState.get(dialog);
    const active = document.activeElement;
    const inferredOpener = (active && active instanceof HTMLElement && !dialog.contains(active))
      ? active
      : null;

    const opener = opts.opener || (existing && existing.opener) || inferredOpener;
    const state = {
      opener,
      restoreFocus: opts.restoreFocus !== false,
      onClose: typeof opts.onClose === "function" ? opts.onClose : null,
      fallbackKeydown: existing ? existing.fallbackKeydown : null,
    };
    dialogState.set(dialog, state);

    if (typeof dialog.showModal === "function") {
      if (!dialog.open) {
        dialog.showModal();
      }
    } else {
      dialog.removeAttribute("hidden");
      dialog.setAttribute("open", "");
      if (!state.fallbackKeydown) {
        state.fallbackKeydown = (e) => {
          if (e.key === "Escape" && isOpen(dialog)) {
            close(dialog);
          }
        };
        document.addEventListener("keydown", state.fallbackKeydown);
      }
    }

    const focusTarget = findInitialFocusTarget(dialog, opts.initialFocus);
    if (focusTarget === dialog && !dialog.hasAttribute("tabindex")) {
      dialog.setAttribute("tabindex", "-1");
    }
    if (focusTarget && typeof focusTarget.focus === "function") {
      try { focusTarget.focus(); } catch (_) {}
    }
  }

  function close(dialog, options) {
    if (!dialog) return;
    const opts = options || {};
    const state = dialogState.get(dialog);
    const suppressRestore = opts.restoreFocus === false;
    const opener = state ? state.opener : null;
    if (state && suppressRestore) {
      state.restoreFocus = false;
    }

    if (typeof dialog.close === "function" && typeof dialog.showModal === "function") {
      if (dialog.open) {
        dialog.close();
      }
      if (suppressRestore && opener && document.activeElement === opener && typeof opener.blur === "function") {
        try { opener.blur(); } catch (_) {}
      }
    } else if (dialog.hasAttribute("open")) {
      dialog.removeAttribute("open");
      finalizeClose(dialog);
    }
  }

  window.NORMVM_DIALOG = {
    open,
    close,
    isOpen,
  };
})();
