// Lazy-loaded Article VI Renderer (Architectural Contrast)
(function () {
  "use strict";
  window.NORMVM_SECTION_FACTORIES = window.NORMVM_SECTION_FACTORIES || {};
  window.NORMVM_SECTION_FACTORIES.architecture = function initArchitectureSection(ctx) {
    const { D, isDe, esc } = ctx;

    function summarizeContrastLead(text) {
      const raw = String(text || "").trim();
      if (!raw) return "";
      const colonIdx = raw.indexOf(": ");
      const hadColon = colonIdx > 24;
      let lead = hadColon ? raw.slice(0, colonIdx) : raw;
      if (lead.length > 165) {
        lead = lead.replace(/\s*\([^()]*\)/g, "").replace(/\s+,/g, ",").replace(/\s{2,}/g, " ").trim();
      }
      if (lead.length > 225) {
        const cut = lead.lastIndexOf(" ", 220);
        lead = lead.slice(0, cut > 80 ? cut : 220).replace(/[,;:\-–—]+$/, "").trim() + "…";
      } else if (hadColon && lead.length < 95) {
        lead += ":";
      } else if (!/[.!?…:]$/.test(lead)) {
        lead += ".";
      }
      return lead;
    }

    function renderArchitecturalContrast() {
      const cAll = D?.contrast;
      const c = cAll ? (cAll[isDe() ? "de" : "en"] || cAll.en) : null;
      const titleEl = document.getElementById("contrastTitle");
      const leadEl = document.getElementById("contrastLead");
      const headEl = document.getElementById("contrastHead");
      const bodyEl = document.getElementById("contrastBody");
      const credEl = document.getElementById("contrastCredit");
      if (!c || !headEl || !bodyEl) return;
      if (titleEl && c.title) titleEl.textContent = c.title;
      if (leadEl && c.lead) leadEl.textContent = c.lead;
      headEl.innerHTML = isDe()
        ? `<tr><th>Entwurfsachse</th><th>Satzweise Übersetzung &amp; reine Arithmetik</th><th>NormVM (Kontrolliertes bitemporales Modell)</th></tr>`
        : `<tr><th>Design Axis</th><th>Clause-by-Clause Translation &amp; Arithmetic-Only Pipelines</th><th>NormVM (Controlled Bitemporal Model)</th></tr>`;
      bodyEl.innerHTML = (c.axes || []).map((ax) => {
        const leadSummary = summarizeContrastLead(ax.normvm_approach);
        const receipts = String(ax.verifiable_receipt || "")
          .split(/\s*·\s*/)
          .map((p) => p.trim())
          .filter(Boolean);
        const toggleLabel = isDe()
          ? (receipts.length ? `Vollständige Details & ${receipts.length} Nachweise` : "Vollständige Details")
          : (receipts.length ? `Full breakdown & ${receipts.length} receipts` : "Full breakdown");
        return `
        <tr>
          <td class="contrast-axis-cell">${esc(ax.axis)}</td>
          <td class="contrast-paradigm-cell">${esc(ax.paradigm_text_calc)}</td>
          <td class="contrast-normvm-cell">
            <div class="contrast-lead-text">${esc(leadSummary)}</div>
            <details class="contrast-details">
              <summary class="contrast-summary">${esc(toggleLabel)}</summary>
              <div class="contrast-details-body">
                <p class="contrast-full-prose">${esc(ax.normvm_approach)}</p>
                ${receipts.length ? `<div class="receipt-pill-list">${receipts.map((r) => `<span class="receipt-pill">${esc(r)}</span>`).join("")}</div>` : ""}
              </div>
            </details>
          </td>
        </tr>`;
      }).join("");
      if (credEl && c.credit_note) credEl.textContent = c.credit_note;
    }


    return { renderArchitecturalContrast };
  };
})();
