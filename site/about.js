(function () {
  const btn = document.getElementById("themeToggleBtn");
  const root = document.documentElement;
  const isDe = root.lang === "de";
  function apply(t, shouldAnnounce) {
    const isDark = t === "dark";
    if (isDark) root.setAttribute("data-theme", "dark");
    else root.removeAttribute("data-theme");
    if (btn) {
      const full = isDark ? (isDe ? "Warmes Papier" : "Warm Paper") : (isDe ? "Anthrazit" : "Charcoal Dark");
      const short = isDark ? (isDe ? "Papier" : "Paper") : (isDe ? "Dunkel" : "Dark");
      const aria = isDark
        ? (isDe ? "Zu Warmes Papier wechseln" : "Switch to Warm Paper theme")
        : (isDe ? "Dunkelmodus umschalten (Anthrazit)" : "Switch to Charcoal Dark theme");
      const dEl = btn.querySelector(".theme-label-desktop");
      const mEl = btn.querySelector(".theme-label-mobile");
      if (dEl && mEl) { dEl.textContent = full; mEl.textContent = short; }
      else btn.textContent = full;
      btn.setAttribute("aria-label", aria);
      window.NORMVM_A11Y?.setPressed(btn, isDark);
    }
    try { localStorage.setItem("normvm_theme", t); } catch (_) {}
    if (shouldAnnounce) {
      window.NORMVM_A11Y?.announcePolite(
        isDark ? (isDe ? "Dunkles Design aktiviert." : "Dark theme enabled.") : (isDe ? "Helles Design aktiviert." : "Light theme enabled."),
        100
      );
    }
  }
  let saved = "light";
  try { saved = localStorage.getItem("normvm_theme") || "light"; } catch (_) {}
  apply(saved, false);
  btn?.addEventListener("click", function () {
    apply(root.getAttribute("data-theme") === "dark" ? "light" : "dark", true);
  });
})();
