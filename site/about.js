(function () {
  const btn = document.getElementById("themeToggleBtn");
  const root = document.documentElement;
  const isDe = root.lang === "de";
  function apply(t) {
    if (t === "dark") root.setAttribute("data-theme", "dark");
    else root.removeAttribute("data-theme");
    if (btn) {
      const full = t === "dark" ? (isDe ? "Warmes Papier" : "Warm Paper") : (isDe ? "Anthrazit" : "Charcoal Dark");
      const short = t === "dark" ? (isDe ? "Papier" : "Paper") : (isDe ? "Dunkel" : "Dark");
      const dEl = btn.querySelector(".theme-label-desktop");
      const mEl = btn.querySelector(".theme-label-mobile");
      if (dEl && mEl) { dEl.textContent = full; mEl.textContent = short; }
      else btn.textContent = full;
    }
    try { localStorage.setItem("normvm_theme", t); } catch (_) {}
  }
  let saved = "light";
  try { saved = localStorage.getItem("normvm_theme") || "light"; } catch (_) {}
  apply(saved);
  btn?.addEventListener("click", function () {
    apply(root.getAttribute("data-theme") === "dark" ? "light" : "dark");
  });
})();
