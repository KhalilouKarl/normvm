(function () {
  const btn = document.getElementById("themeToggleBtn");
  const root = document.documentElement;
  const isDe = root.lang === "de";
  function apply(t) {
    if (t === "dark") root.setAttribute("data-theme", "dark");
    else root.removeAttribute("data-theme");
    if (btn) btn.textContent = t === "dark" ? (isDe ? "Warmes Papier" : "Warm Paper") : (isDe ? "Anthrazit" : "Charcoal Dark");
    try { localStorage.setItem("normvm_theme", t); } catch (_) {}
  }
  let saved = "light";
  try { saved = localStorage.getItem("normvm_theme") || "light"; } catch (_) {}
  apply(saved);
  btn?.addEventListener("click", function () {
    apply(root.getAttribute("data-theme") === "dark" ? "light" : "dark");
  });
})();
