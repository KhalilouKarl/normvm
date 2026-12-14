/* NormVM Shared Mobile Navigation Drawer Controller
 * Pure offline vanilla JS, zero external requests.
 * Shared across site/index.html, site/de/index.html, site/about.html, site/de/about.html.
 */
(function () {
  const nav = document.querySelector("nav.topnav");
  const toggleBtn = document.getElementById("navDrawerToggle");
  const drawer = document.getElementById("primaryNavLinks");
  if (!nav || !toggleBtn || !drawer) return;

  const labelEl = toggleBtn.querySelector(".nav-menu-label");
  const mobileMQ = window.matchMedia ? window.matchMedia("(max-width: 960px)") : null;
  const scrim = document.createElement("div");
  scrim.className = "nav-scrim";
  scrim.setAttribute("aria-hidden", "true");
  nav.insertAdjacentElement("afterend", scrim);

  function isDe() {
    return (document.documentElement.lang || "en").toLowerCase().startsWith("de");
  }

  function updateLabels() {
    const open = toggleBtn.getAttribute("aria-expanded") === "true";
    const de = isDe();
    if (labelEl) {
      labelEl.textContent = open ? (de ? "Schließen" : "Close") : (de ? "Menü" : "Menu");
    }
    toggleBtn.setAttribute(
      "aria-label",
      open
        ? (de ? "Navigationsmenü schließen" : "Close navigation menu")
        : (de ? "Navigationsmenü öffnen" : "Open navigation menu")
    );
  }

  function setOpen(open, returnFocus) {
    nav.classList.toggle("drawer-open", open);
    scrim.classList.toggle("is-open", open);
    toggleBtn.setAttribute("aria-expanded", String(open));
    updateLabels();
    if (!open && returnFocus) {
      toggleBtn.focus();
    }
  }

  scrim.addEventListener("click", function () {
    setOpen(false, false);
  });

  toggleBtn.addEventListener("click", function () {
    const isOpen = toggleBtn.getAttribute("aria-expanded") === "true";
    setOpen(!isOpen, false);
  });

  drawer.addEventListener("click", function (e) {
    if (e.target && e.target.closest("a")) {
      setOpen(false, false);
    }
  });

  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && toggleBtn.getAttribute("aria-expanded") === "true") {
      e.preventDefault();
      setOpen(false, true);
    }
  });

  document.addEventListener("click", function (e) {
    if (toggleBtn.getAttribute("aria-expanded") !== "true") return;
    if (e.target && !nav.contains(e.target)) {
      setOpen(false, false);
    }
  });

  if (mobileMQ) {
    const onChange = function (ev) {
      if (!ev.matches && toggleBtn.getAttribute("aria-expanded") === "true") {
        setOpen(false, false);
      }
    };
    if (typeof mobileMQ.addEventListener === "function") {
      mobileMQ.addEventListener("change", onChange);
    } else if (typeof mobileMQ.addListener === "function") {
      mobileMQ.addListener(onChange);
    }
  }

  window.NORMVM_UPDATE_NAV_LABELS = updateLabels;
  updateLabels();
})();
