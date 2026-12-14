(function () {
  const btn = document.getElementById("themeToggleBtn");
  const root = document.documentElement;
  const isDe = root.lang === "de";
  function apply(t, shouldAnnounce) {
    const isDark = t === "dark";
    if (isDark) root.setAttribute("data-theme", "dark");
    else root.removeAttribute("data-theme");
    if (btn) {
      window.NORMVM_A11Y?.syncThemeToggle?.(btn, isDark, isDe);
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
