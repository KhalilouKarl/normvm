// Lazy-loaded Article I Renderers (Progress Pyramid, Atlas, Ledger, Tapestry, Leaderboard)
(function () {
  "use strict";
  window.NORMVM_SECTION_FACTORIES = window.NORMVM_SECTION_FACTORIES || {};
  window.NORMVM_SECTION_FACTORIES.progress = function initProgressSection(appCtx) {
    const {
      D, F, isDe, fmtInt, fmtPct, esc, getCssVar, debounce, prefersReduced,
      ensureCorpusIndexes, renderSimplePager, hydrated, hydratedActs,
    } = appCtx;
    const syncCoreIndices = ensureCorpusIndexes;
    const syncGraphIndices = ensureCorpusIndexes;

    // =========================================================================
    // ARTICLE I: 3-LEVEL PYRAMID CHART, LIVING PROGRESS ATLAS & LEDGER
    // =========================================================================
    const progSvg = document.getElementById("progressStackedSvg");

    function renderProgressStackedSvg() {
      if (!progSvg) return;

      const curEuVer = appCtx.metrics.euVer;
      const curBundStat = appCtx.metrics.vStat;
      const curProvedNorms = appCtx.metrics.provTot;
      const curLaenderVer = Number(appCtx.metrics.lPyr.laws_verified ?? 16);
      const curThms = appCtx.metrics.thmTot;

      const W = 960, padL = 176, padR = 24;
      const barW = W - padL - padR; // 760
      const capGap = 2.0;

      // Level 0: EU Supremacy (appCtx.metrics.euTot tracked instruments)
      const wEuVerPx = curEuVer > 0 ? Math.max(10, (curEuVer / Math.max(1, appCtx.metrics.euTot)) * barW - capGap) : 0;
      const wEuOpnPx = Math.max(0, barW - (wEuVerPx > 0 ? wEuVerPx + capGap : 0));

      // Level 1: Federal Bund active norms (totNorms = 102,333)
      const totNorms = Number(appCtx.metrics.bPyr.norms_total ?? appCtx.metrics.progSum.total_active_norms ?? 102333);
      const abstNorms = Number(appCtx.metrics.bPyr.norms_abstained ?? appCtx.metrics.progSum.abstained_norms ?? 29541);
      const openFormNorms = Math.max(0, appCtx.metrics.formTot - curProvedNorms);
      const wVerNPx = curProvedNorms > 0 ? Math.max(6, (curProvedNorms / totNorms) * barW) : 0;
      const remBarN = barW - (wVerNPx > 0 ? wVerNPx + capGap : 0);
      const wOpnNPx = (openFormNorms / Math.max(1, openFormNorms + abstNorms)) * remBarN;
      const wAbsNPx = Math.max(0, remBarN - wOpnNPx);

      // Level 2: 16 Bundesländer (laws_total = 64 tracked across 4 core families x 16)
      const totLaenderLaws = Number(appCtx.metrics.lPyr.laws_total ?? 64);
      const wLaVerPx = curLaenderVer > 0 ? Math.max(8, (curLaenderVer / Math.max(1, totLaenderLaws)) * barW - capGap) : 0;
      const wLaOpnPx = Math.max(0, barW - (wLaVerPx > 0 ? wLaVerPx + capGap : 0));

      const lbl0 = isDe() ? "Ebene 0 · EU-Recht" : "Level 0 · EU Law";
      const lbl1 = isDe() ? "Ebene 1 · Bundesrecht" : "Level 1 · Federal Law";
      const lbl2 = isDe() ? "Ebene 2 · 16 Länder" : "Level 2 · 16 Länder";

      const euInst = appCtx.getAtlas()?.pyramid?.level_0_eu?.instruments || [];
      const euVerNames = euInst.filter((x) => x.status === "verified").map((x) => {
        if (x.id === "eu_gdpr") return isDe() ? "DSGVO" : "GDPR";
        if (x.id === "eu_ai_act") return isDe() ? "KI-VO" : "AI Act";
        if (x.id === "eu_directives_transposition_overlay") return isDe() ? "RL-Overlay" : "Directives";
        return x.short_title;
      });
      const euOpenNames = euInst.filter((x) => x.status !== "verified").map((x) => x.short_title);
      const euListStr = euVerNames.length
        ? `${euVerNames.join(" · ")}${euOpenNames.length ? `; ${euOpenNames.join(", ")} ${isDe() ? "offen" : "open"}` : ""}`
        : (isDe() ? "EuGH · DSGVO · KI-VO · DORA · RL-Overlay; CRR III offen" : "EuGH · GDPR · AI Act · DORA · Directives; CRR III open");
      const top0 = isDe()
        ? `${curEuVer} / ${appCtx.metrics.euTot} EU-Rechtsakte in Lean 4 geprüft (${euListStr})`
        : `${curEuVer} / ${appCtx.metrics.euTot} EU acts proved in Lean 4 (${euListStr})`;
      const in0 = isDe()
        ? `${Math.max(0, appCtx.metrics.euTot - curEuVer)} EU-Akt offen`
        : `${Math.max(0, appCtx.metrics.euTot - curEuVer)} EU act open`;

      const top1 = isDe()
        ? `${curBundStat} / ${fmtInt(appCtx.metrics.totStat)} Bundesgesetze · ${fmtInt(curProvedNorms)} Normen bewiesen (${fmtInt(curThms)} Theoreme)`
        : `${curBundStat} / ${fmtInt(appCtx.metrics.totStat)} federal statutes · ${fmtInt(curProvedNorms)} norms proved (${fmtInt(curThms)} theorems)`;
      const in1Opn = isDe()
        ? `${fmtPct((100 * openFormNorms) / totNorms, 2)} offen (${fmtInt(openFormNorms)})`
        : `${fmtPct((100 * openFormNorms) / totNorms, 2)} open (${fmtInt(openFormNorms)})`;
      const in1Abs = isDe()
        ? `28,87\u00A0% Abwägung (${fmtInt(abstNorms)})`
        : `28.87% discretion (${fmtInt(abstNorms)})`;

      const top2 = isDe()
        ? `${curLaenderVer} / ${totLaenderLaws} Landesgesetze geprüft (16/16 Feiertagsgesetze · § 193 BGB)`
        : `${curLaenderVer} / ${totLaenderLaws} state acts proved (16/16 holiday laws · § 193 BGB)`;
      const in2Opn = isDe()
        ? `${Math.max(0, totLaenderLaws - curLaenderVer)} Landesgesetze offen (BauO · LDSG · PolG)`
        : `${Math.max(0, totLaenderLaws - curLaenderVer)} state codes open (BauO · LDSG · PolG)`;

      let svg = "";
      // Level 0
      svg += `<text x="${padL - 12}" y="58" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl0)}</text>`;
      svg += `<text x="${padL}" y="35" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top0)}</text>`;
      if (wEuVerPx > 0) svg += `<rect x="${padL}" y="42" width="${wEuVerPx.toFixed(1)}" height="24" fill="var(--verified)" />`;
      svg += `<rect x="${(padL + (wEuVerPx > 0 ? wEuVerPx + capGap : 0)).toFixed(1)}" y="42" width="${wEuOpnPx.toFixed(1)}" height="24" fill="var(--open)" opacity="0.55" />`;
      if (wEuVerPx > 140) {
        svg += `<text x="${(padL + wEuVerPx * 0.5).toFixed(1)}" y="58" text-anchor="middle" fill="#FAF8F3" font-size="11" font-weight="600" font-family="var(--mono)">${curEuVer}/${appCtx.metrics.euTot}</text>`;
      }
      if (wEuOpnPx > 96) {
        svg += `<text x="${(padL + barW - 8).toFixed(1)}" y="58" text-anchor="end" fill="var(--ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in0)}</text>`;
      }

      // Level 1
      svg += `<text x="${padL - 12}" y="120" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl1)}</text>`;
      svg += `<text x="${padL}" y="96" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top1)}</text>`;
      if (wVerNPx > 0) svg += `<rect x="${padL}" y="103" width="${wVerNPx.toFixed(1)}" height="26" fill="var(--verified)" />`;
      const x1Opn = padL + (wVerNPx > 0 ? wVerNPx + capGap : 0);
      svg += `<rect x="${x1Opn.toFixed(1)}" y="103" width="${wOpnNPx.toFixed(1)}" height="26" fill="var(--open)" opacity="0.72" />`;
      svg += `<rect x="${(x1Opn + wOpnNPx).toFixed(1)}" y="103" width="${wAbsNPx.toFixed(1)}" height="26" fill="var(--abstain)" opacity="0.48" />`;
      svg += `<text x="${(x1Opn + wOpnNPx * 0.5).toFixed(1)}" y="120" text-anchor="middle" fill="#FAF8F3" font-size="11" font-weight="600" font-family="var(--mono)">${esc(in1Opn)}</text>`;
      svg += `<text x="${(x1Opn + wOpnNPx + wAbsNPx * 0.5).toFixed(1)}" y="120" text-anchor="middle" fill="var(--ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in1Abs)}</text>`;

      // Level 2
      svg += `<text x="${padL - 12}" y="182" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl2)}</text>`;
      svg += `<text x="${padL}" y="158" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top2)}</text>`;
      if (wLaVerPx > 0) svg += `<rect x="${padL}" y="165" width="${wLaVerPx.toFixed(1)}" height="24" fill="var(--verified)" />`;
      const x2Opn = padL + (wLaVerPx > 0 ? wLaVerPx + capGap : 0);
      svg += `<rect x="${x2Opn.toFixed(1)}" y="165" width="${wLaOpnPx.toFixed(1)}" height="24" fill="var(--open)" opacity="0.58" />`;
      if (wLaVerPx > 72) {
        svg += `<text x="${(padL + wLaVerPx * 0.5).toFixed(1)}" y="181" text-anchor="middle" fill="#FAF8F3" font-size="10.8" font-weight="600" font-family="var(--mono)">${curLaenderVer}/${totLaenderLaws}</text>`;
      }
      if (wLaOpnPx > 240) {
        svg += `<text x="${(x2Opn + wLaOpnPx * 0.5).toFixed(1)}" y="181" text-anchor="middle" fill="#FAF8F3" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in2Opn)}</text>`;
      }

      // Legend Row (y=220, cleanly inside 250 height)
      const legItems = isDe()
        ? [["var(--verified)", "In Lean 4 bewiesen"], ["var(--open)", "Formalisierbar (offen)"], ["var(--abstain)", "Richterliche Abwägung / Verzicht"]]
        : [["var(--verified)", "Proved in Lean 4"], ["var(--open)", "Formalizable (open)"], ["var(--abstain)", "Judicial balancing (abstained)"]];
      const lxStarts = [padL, padL + 195, padL + 435];
      legItems.forEach((it, idx) => {
        const lx = lxStarts[idx];
        svg += `<rect x="${lx}" y="216" width="11" height="11" fill="${it[0]}" opacity="${idx === 0 ? 1 : idx === 1 ? 0.72 : 0.48}" />`;
        svg += `<text x="${lx + 16}" y="225.5" fill="var(--mute)" font-size="11" font-family="var(--sans)">${esc(it[1])}</text>`;
      });

      progSvg.innerHTML = svg;
    }

    // Living 3-Level Progress & Bounty Atlas (#progressAtlasStage)
    let atlasTab = "domains";
    let atlasDomainIdx = 0;
    let atlasSelectedBook = null;
    let atlasBountyFilter = "all";
    let atlasSelectedPrompt = null;
    let atlasDrilldownOpen = false;
    let startHereOpen = false;

    function formatBountyLabel(jurabk, sinneinheit) {
      const j = String(jurabk || "").trim();
      let s = String(sinneinheit || "").trim();
      const m = j.match(/(§+\s*\d+[a-z]?|Art\.?\s*\d+[a-z]?)\s*$/i);
      if (m) {
        const tok = m[1].replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
        s = s.replace(new RegExp("^" + tok + "\\s*", "i"), "").trim();
      }
      if (s.startsWith("(") && s.endsWith(")")) s = s.slice(1, -1).trim();
      return s ? `${j} — ${s}` : j;
    }

    function pickLocaleField(obj, key) {
      if (!obj) return "";
      if (isDe()) {
        const deVal = obj[`${key}_de`];
        if (deVal !== undefined && deVal !== null && String(deVal).trim() !== "") return deVal;
      }
      return obj[key] ?? "";
    }

    function fallbackAgentPrompt(jurabk, targetDir, packPath) {
      if (isDe()) {
        return `Lies AGENTS.md und ./normvm vor jeder Änderung.\nZiel: ${targetDir} (${jurabk})\nSpezifikation: ${packPath}\nLokal prüfen: ./normvm check ${targetDir}`;
      }
      return `Read AGENTS.md and ./normvm before editing any files.\nTarget: ${targetDir} (${jurabk})\nSpec: ${packPath}\nVerify locally: ./normvm check ${targetDir}`;
    }

    function copyPromptText(btn, text) {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).catch(() => {});
      }
      const old = btn.textContent;
      btn.textContent = isDe() ? "Kopiert ✓" : "Copied ✓";
      setTimeout(() => { btn.textContent = old; }, 1400);
    }

    function renderPromptBox(title, promptStr) {
      const cleanPrompt = String(promptStr || "").replace(/`/g, "");
      return `<div class="agent-prompt-box">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">
          <strong style="font-size:0.82rem">${esc(title)}</strong>
          <button type="button" class="ed-btn" data-copy-prompt="1">${isDe() ? "Agenten-Auftrag kopieren" : "Send Your Agent Here (Copy)"}</button>
        </div>
        <pre class="agent-prompt-pre">${esc(cleanPrompt)}</pre>
      </div>`;
    }

    function wirePromptCopyButtons(root) {
      root?.querySelectorAll("[data-copy-prompt]").forEach((btn) => {
        btn.addEventListener("click", () => {
          const pre = btn.closest(".agent-prompt-box")?.querySelector(".agent-prompt-pre");
          if (pre) copyPromptText(btn, pre.textContent || "");
        });
      });
    }

    function renderProgressAtlas() {
      const subCtrl = document.getElementById("atlasSubControls");
      const gridEl = document.getElementById("atlasGrid");
      const drillEl = document.getElementById("atlasDrilldown");
      if (!subCtrl || !gridEl || !drillEl || !appCtx.getAtlas()) return;

      const atlasTabBtns = document.querySelectorAll("[data-atlas-tab]");
      let activeAtlasBtn = null;
      atlasTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-atlas-tab") === atlasTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeAtlasBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(atlasTabBtns, activeAtlasBtn);

      if (atlasTab === "domains") {
        const doms = appCtx.getAtlas().domains || [];
        if (atlasDomainIdx >= doms.length) atlasDomainIdx = 0;
        subCtrl.innerHTML = `<div class="waffle-legend">
            <span class="waffle-leg-item"><span class="waffle-swatch c"></span>${isDe() ? "Bewiesene Kollision/Klippe" : "Proved cliff/collision"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch v"></span>${isDe() ? "Lean 4 bewiesen" : "Lean 4 verified"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch a"></span>${isDe() ? "Vorkompiliert" : "Pre-compiled"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch o"></span>${isDe() ? "Formalisierbar offen" : "Open formalizable"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch s"></span>${isDe() ? "Ermessen" : "Discretion"}</span>
          </div>
          <span class="mono mute" style="font-size:0.78rem">${doms.length} ${isDe() ? "Rechtsgebiete · 1 Kachel ≈ 2 %" : "domains · 1 tile ≈ 2%"}</span>`;

        gridEl.className = "atlas-domain-grid";
        gridEl.innerHTML = doms.map((d, idx) => {
          const vCount = (d.verified_statutes || []).length;
          const cells = (d.waffle_50 || []).slice(0, 50).map((k) => `<span class="waffle-cell ${esc(k)}"></span>`).join("");
          const badgeCls = vCount > 0 ? "emerald" : "open";
          const badgeTxt = vCount > 0
            ? (isDe() ? `${vCount} geprüft` : `${vCount} verified`)
            : (isDe() ? "0 geprüft" : "0 verified");
          const selDom = atlasDrilldownOpen && idx === atlasDomainIdx;
          return `<button type="button" class="domain-card ${vCount > 0 ? "has-verified" : ""} ${selDom ? "selected" : ""}" aria-pressed="${selDom ? "true" : "false"}" data-domain-idx="${idx}">
            <div class="domain-card-top">
              <span class="domain-card-title">${esc(isDe() ? d.de : d.en)}</span>
              <span class="verdict-pill ${badgeCls}">${esc(badgeTxt)}</span>
            </div>
            <div class="waffle-50" aria-hidden="true">${cells}</div>
            <div class="domain-card-meta">
              <span>${fmtInt(d.statutes_total)} ${isDe() ? "Gesetze" : "statutes"} · ${fmtInt(d.active_norms)} ${isDe() ? "Normen" : "norms"}</span>
              <span>${d.open_bounties_count} ${isDe() ? (d.open_bounties_count === 1 ? "Aufgabe" : "Aufgaben") : (d.open_bounties_count === 1 ? "bounty" : "bounties")}</span>
            </div>
          </button>`;
        }).join("");

        gridEl.querySelectorAll("[data-domain-idx]").forEach((btn) => {
          btn.addEventListener("click", () => {
            atlasDomainIdx = Number(btn.getAttribute("data-domain-idx"));
            atlasSelectedBook = null;
            atlasSelectedPrompt = null;
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        });

        const d = doms[atlasDomainIdx];
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "Rechtsgebiet oben anklicken, um XML-Bücher, geprüfte Module und Agenten-Aufträge anzuzeigen." : "Select any domain card above to inspect statutory books, verified modules, and copyable agent prompts."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? `Details öffnen (${esc(d ? d.de : "")}) ▾` : `Inspect domain details (${esc(d ? d.en : "")}) ▾`}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else if (d) {
          drillEl.className = "atlas-drilldown";
          const flags = d.flagship_statutes || [];
          const verList = d.verified_statutes || [];
          const dBounties = d.bounties || [];
          const allBooks = [];
          flags.slice(0, 5).forEach((fs) => {
            (fs.books || []).slice(0, 3).forEach((bk) => {
              allBooks.push({ jurabk: fs.jurabk, slug: fs.slug, name: bk.name, active_norms: bk.active_norms, proved: fs.proved_norms, total_norms: fs.active_norms });
            });
          });
          if (!atlasSelectedBook && allBooks.length) atlasSelectedBook = `${allBooks[0].slug}::${allBooks[0].name}`;

          const bookBarsHtml = allBooks.slice(0, 8).map((bk) => {
            const bkKey = `${bk.slug}::${bk.name}`;
            const isSel = atlasSelectedBook === bkKey;
            const sharePct = Math.max(8, Math.min(100, Math.round((bk.active_norms / Math.max(1, allBooks[0].active_norms)) * 100)));
            const verPct = bk.proved > 0 ? Math.max(4, Math.min(sharePct, Math.round((bk.proved / Math.max(1, bk.total_norms)) * sharePct))) : 0;
            return `<button type="button" class="book-bar-row ${isSel ? "selected" : ""}" data-book-key="${esc(bkKey)}" data-book-stat="${esc(bk.jurabk)}" data-book-slug="${esc(bk.slug)}" aria-pressed="${isSel ? "true" : "false"}">
              <span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap"><strong>${esc(bk.jurabk)}</strong> · ${esc(bk.name)}</span>
              <span class="book-bar-track"><span class="book-bar-fill-ver" style="width:${verPct}%"></span><span class="book-bar-fill-form" style="width:${Math.max(0, sharePct - verPct)}%"></span></span>
              <span class="mono mute" style="font-size:0.74rem">${fmtInt(bk.active_norms)} §§</span>
            </button>`;
          }).join("") || `<p class="mute" style="font-size:0.84rem">${isDe() ? "Keine Einzelbücher ausgewiesen." : "Single-part statutes in this domain."}</p>`;

          const verHtml = verList.length
            ? verList.map((v) => `<span class="statute-chip verified" title="${esc(v.lean_module)}">${esc(v.jurabk)} (${v.proved_sections_count} §§)</span>`).join("")
            : `<span class="mute" style="font-size:0.84rem">${isDe() ? "Noch kein Kerngesetz in Lean 4 bewiesen — idealer Einstieg für Agenten-Aufgaben." : "No core federal statute proved here yet — open for contributor agents."}</span>`;

          const bItem = dBounties[0] || (appCtx.getAtlas().bounties?.items || []).find((b) => b.good_first_agent_task) || null;
          const promptTitle = atlasSelectedPrompt?.title || (bItem ? formatBountyLabel(bItem.jurabk, pickLocaleField(bItem, "sinneinheit")) : (isDe() ? `${d.de} · Beitragsziel` : `${d.en} Contribution Target`));
          const promptStr = atlasSelectedPrompt?.prompt || (bItem ? pickLocaleField(bItem, "agent_prompt_3line") : fallbackAgentPrompt(flags[0]?.jurabk || (isDe() ? d.short_de : d.short_en), `clusters/${flags[0]?.slug || "bounty"}/`, "bounties/BOUNTY_PACKS.json"));

          const clustersHtml = (d.seeded_clusters || []).length
            ? `<div style="margin-top:8px;font-size:0.8rem"><strong>${isDe() ? "Geprüfte Referenz-Cluster (SSH-signiert):" : "Reviewed Seed Clusters (SSH-signed):"}</strong> ${(d.seeded_clusters || []).map((c) => `<code>${esc(c.target_dir)}</code>`).join(" · ")}</div>`
            : "";

          drillEl.innerHTML = `
            <div class="drill-head">
              <h4>${esc(isDe() ? d.de : d.en)} — ${fmtInt(d.statutes_total)} ${isDe() ? "Gesetze" : "statutes"} · ${fmtInt(d.proved_norms)} / ${fmtInt(d.formalizable_norms)} ${isDe() ? "formalisierbare Normen bewiesen" : "formalizable norms proved"}</h4>
              <div style="display:inline-flex;align-items:center;gap:10px;flex-wrap:wrap">
                <span class="mono mute" style="font-size:0.78rem">${fmtInt(d.active_norms)} ${isDe() ? "Normen gesamt" : "total norms"} · ${fmtInt(d.abstained_norms)} ${isDe() ? "Ermessen" : "discretion"}</span>
                <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Details ausblenden ▴" : "Hide details ▴"}</button>
              </div>
            </div>
            <div class="drill-cols">
              <div>
                <p class="fig-label" style="margin-bottom:6px">${isDe() ? "GLIEDERUNG & BÜCHER (XML-HAUPTKAPITEL)" : "STATUTORY BOOKS & SECTIONS (FROM XML GLIEDERUNG)"}</p>
                ${bookBarsHtml}
              </div>
              <div>
                <p class="fig-label" style="margin-bottom:6px">${isDe() ? "VERIFIZIERTE MODULE & OFFENE AUFGABEN" : "VERIFIED STATUTES & AGENT BOUNTIES"}</p>
                <div class="statute-pill-list">${verHtml}</div>
                ${dBounties.length ? `<div class="statute-pill-list">${dBounties.slice(0, 6).map((b) => { const lbl = formatBountyLabel(b.jurabk, pickLocaleField(b, "sinneinheit")); return `<button type="button" class="statute-chip" data-bounty-pick="${esc(b.bounty_id)}" title="${esc(lbl)}">${esc(lbl)}</button>`; }).join("")}</div>` : ""}
                ${clustersHtml}
              </div>
            </div>
            <div class="drill-prompt-band">
              ${renderPromptBox(promptTitle, promptStr)}
            </div>`;

          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          drillEl.querySelectorAll("[data-book-key]").forEach((row) => {
            row.addEventListener("click", () => {
              atlasSelectedBook = row.getAttribute("data-book-key");
              const st = row.getAttribute("data-book-stat") || (isDe() ? "Gesetz" : "Statute");
              const sl = row.getAttribute("data-book-slug") || "leaf";
              const matchB = dBounties.find((b) => b.jurabk === st || b.slug === sl);
              atlasSelectedPrompt = {
                title: `${st} · ${atlasSelectedBook.split("::")[1] || (isDe() ? "Buch" : "Book")}`,
                prompt: matchB ? pickLocaleField(matchB, "agent_prompt_3line") : fallbackAgentPrompt(st, `clusters/${sl}/leaf_01/`, `bounties/BOUNTY_PACKS.json`),
              };
              renderProgressAtlas();
            });
          });
          drillEl.querySelectorAll("[data-bounty-pick]").forEach((chip) => {
            chip.addEventListener("click", () => {
              const bid = chip.getAttribute("data-bounty-pick");
              const found = (appCtx.getAtlas().bounties?.items || []).find((b) => b.bounty_id === bid);
              if (found) {
                atlasSelectedPrompt = { title: formatBountyLabel(found.jurabk, pickLocaleField(found, "sinneinheit")), prompt: pickLocaleField(found, "agent_prompt_3line") };
                renderProgressAtlas();
              }
            });
          });
          wirePromptCopyButtons(drillEl);
        }
      } else if (atlasTab === "laender") {
        const states = appCtx.getAtlas().pyramid?.level_2_laender?.states || [];
        subCtrl.innerHTML = `<span class="mute" style="font-size:0.86rem">${isDe() ? "Alle 16 Landesfeiertagsgesetze sind für § 193 BGB in Lean 4 & Rust bewiesen; 48 Fachkodizes der Länder (BauO, LDSG, PolG) sind offen." : "All 16 state holiday acts are proved for BGB § 193 in Lean 4 & Rust; 48 state codes (building, data protection, police) remain open."}</span>
          <span class="verdict-pill emerald">16 / 16 ${isDe() ? "Feiertage" : "Holiday Acts"}</span>`;
        gridEl.className = "state-grid-4x4";
        gridEl.innerHTML = states.map((s) => `
          <button type="button" class="state-card" style="text-align:left;cursor:pointer;font:inherit" data-state-code="${esc(s.state_code)}">
            <div class="state-card-head">
              <strong>${esc(s.state_name)} <span class="mono mute nowrap">${esc(s.state_code)}</span></strong>
              <span class="verdict-pill emerald">${s.verified_laws}/${s.total_laws}</span>
            </div>
            <div class="mono" style="font-size:0.75rem;color:var(--verified)">✓ ${esc(s.statute_short)} (${s.holiday_2026_count} ${isDe() ? "Feiertage 2026" : "2026 holidays"})</div>
            <div class="mute" style="font-size:0.74rem">${isDe() ? "Offen:" : "Open:"} ${esc((s.open_families || []).join(" · "))}</div>
          </button>`).join("");
        const fmtStateOpenTitle = (stObj) => isDe()
          ? `${stObj?.state_name || "Bayern"} · Landesbauordnung (lbo_core · offen)`
          : `${stObj?.state_name || "Bayern"} · State Building Code (lbo_core · open)`;
        gridEl.querySelectorAll("[data-state-code]").forEach((c) => {
          c.addEventListener("click", () => {
            const sc = c.getAttribute("data-state-code");
            const stObj = states.find((x) => x.state_code === sc);
            if (stObj) {
              atlasSelectedPrompt = {
                stateCode: sc,
                title: fmtStateOpenTitle(stObj),
                prompt: pickLocaleField(stObj, "agent_prompt_3line") || fallbackAgentPrompt("Landesbauordnung", `clusters/${sc.toLowerCase().replace("-", "_")}/lbo_core/`, `bounties/BOUNTY_PACKS.json`),
              };
              atlasDrilldownOpen = true;
              renderProgressAtlas();
            }
          });
        });
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "Bundesland oben anklicken, um den offenen Agenten-Auftrag anzuzeigen." : "Select any state card above to inspect its open coding-agent prompt."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? "Agenten-Auftrag einblenden ▾" : "Show agent prompt ▾"}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else {
          drillEl.className = "atlas-drilldown";
          const selState = states.find((x) => atlasSelectedPrompt?.stateCode === x.state_code || atlasSelectedPrompt?.title?.includes(x.state_name)) || states[0];
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar" style="margin-bottom:8px">
            <span class="fig-label" style="margin:0">${isDe() ? "AUSGEWÄHLTES BUNDESLAND" : "SELECTED STATE TARGET"}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Ausblenden ▴" : "Hide ▴"}</button>
          </div>` + renderPromptBox(
            atlasSelectedPrompt?.title || fmtStateOpenTitle(selState),
            atlasSelectedPrompt?.prompt || pickLocaleField(selState, "agent_prompt_3line") || fallbackAgentPrompt("Landesbauordnung", "clusters/laender/lbo_core/", "bounties/BOUNTY_PACKS.json")
          );
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          wirePromptCopyButtons(drillEl);
        }
      } else if (atlasTab === "eu") {
        const inst = appCtx.getAtlas().pyramid?.level_0_eu?.instruments || [];
        subCtrl.innerHTML = `<span class="mute" style="font-size:0.86rem">${isDe() ? "Ebene 0 · Unmittelbar geltendes Unionsrecht genießt Anwendungsvorrang vor dem Bundes- und Landesrecht (Priorität 3000..3999)." : "Level 0 · Directly applicable EU regulations take priority over Bund & Länder rules in DeonticCore (Priority 3000..3999)."}</span>
          <span class="verdict-pill emerald">${appCtx.metrics.euVer} / ${appCtx.metrics.euTot} ${isDe() ? "geprüft" : "Verified"}</span>`;
        gridEl.className = "eu-grid";
        gridEl.innerHTML = inst.map((x) => {
          const isV = x.status === "verified";
          const shortTitle = pickLocaleField(x, "short_title");
          const title = pickLocaleField(x, "title");
          const citation = pickLocaleField(x, "citation");
          return `<button type="button" class="eu-card" style="text-align:left;cursor:pointer;font:inherit" data-eu-id="${esc(x.id)}">
            <div class="eu-card-head">
              <strong>${esc(shortTitle)}</strong>
              <span class="verdict-pill ${isV ? "emerald" : "amber"}">${isV ? (isDe() ? "Geprüft (Kern)" : "Verified Core") : (isDe() ? "Offen" : "Open")}</span>
            </div>
            <div style="font-size:0.82rem;color:var(--ink-2)">${esc(title)}</div>
            <div class="mono mute" style="font-size:0.74rem">${esc(citation)}${x.celex ? ` · CELEX ${esc(x.celex)}` : ""} · ${isDe() ? "Rang" : "Rank"} ${x.priority_rank}</div>
          </button>`;
        }).join("");
        gridEl.querySelectorAll("[data-eu-id]").forEach((card) => {
          card.addEventListener("click", () => {
            const obj = inst.find((z) => z.id === card.getAttribute("data-eu-id"));
            if (obj) {
              const shortTitle = pickLocaleField(obj, "short_title");
              const citation = pickLocaleField(obj, "citation");
              atlasSelectedPrompt = { title: `${shortTitle} (${citation})`, prompt: pickLocaleField(obj, "agent_prompt_3line") || fallbackAgentPrompt(shortTitle, `clusters/eu/${obj.id}/`, "bounties/BOUNTY_PACKS.json") };
              atlasDrilldownOpen = true;
              renderProgressAtlas();
            }
          });
        });
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "EU-Rechtsakt oben anklicken, um den zugehörigen Agenten-Auftrag anzuzeigen." : "Select any EU act card above to inspect its coding-agent prompt."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? "Agenten-Auftrag einblenden ▾" : "Show agent prompt ▾"}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else {
          drillEl.className = "atlas-drilldown";
          const firstOpenEu = inst.find((x) => x.status !== "verified") || inst[0];
          const firstEuShort = pickLocaleField(firstOpenEu, "short_title");
          const firstEuCit = pickLocaleField(firstOpenEu, "citation");
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar" style="margin-bottom:8px">
            <span class="fig-label" style="margin:0">${isDe() ? "AUSGEWÄHLTER EU-RECHTSAKT" : "SELECTED EU INSTRUMENT"}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Ausblenden ▴" : "Hide ▴"}</button>
          </div>` + renderPromptBox(
            atlasSelectedPrompt?.title || `${firstEuShort} (${firstEuCit})`,
            atlasSelectedPrompt?.prompt || pickLocaleField(firstOpenEu, "agent_prompt_3line") || fallbackAgentPrompt(firstEuShort, `clusters/eu/${firstOpenEu.id}/`, "bounties/BOUNTY_PACKS.json")
          );
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          wirePromptCopyButtons(drillEl);
        }
      } else {
        const allB = appCtx.getAtlas().bounties?.items || [];
        const gfCount = allB.filter((b) => b.good_first_agent_task).length;
        const filtered = allB.filter((b) => {
          const isBund = (b.jurisdiction || "").toLowerCase() === "bund";
          if (atlasBountyFilter === "good_first") return Boolean(b.good_first_agent_task);
          if (atlasBountyFilter === "bund") return isBund;
          if (atlasBountyFilter === "other") return !isBund;
          return true;
        });
        subCtrl.innerHTML = `<div class="btn-group">
            <button type="button" class="ed-btn ${atlasBountyFilter === "all" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "all" ? "true" : "false"}" data-bf="all">${isDe() ? `Alle (${allB.length})` : `All (${allB.length})`}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "good_first" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "good_first" ? "true" : "false"}" data-bf="good_first">${isDe() ? `Einstieg (${gfCount})` : `Good First Tasks (${gfCount})`}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "bund" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "bund" ? "true" : "false"}" data-bf="bund">${isDe() ? "Bund-Blätter" : "Federal Leaves"}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "other" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "other" ? "true" : "false"}" data-bf="other">${isDe() ? "Länder & Kollisionen" : "State & Bridges"}</button>
          </div>
          <span class="mono mute" style="font-size:0.78rem">${filtered.length} ${isDe() ? "gezeigt · 1 Sinneinheit = 1 Verzeichnis" : "shown · 1 unit = 1 isolated folder"}</span>`;
        subCtrl.querySelectorAll("[data-bf]").forEach((fb) => {
          fb.addEventListener("click", () => { atlasBountyFilter = fb.getAttribute("data-bf"); renderProgressAtlas(); });
        });
        gridEl.className = "bounty-grid";
        gridEl.innerHTML = filtered.slice(0, 12).map((b) => `
          <div class="bounty-card">
            <div class="bounty-card-head">
              <strong>${esc(formatBountyLabel(b.jurabk, pickLocaleField(b, "sinneinheit")))}</strong>
              <span class="verdict-pill ${b.good_first_agent_task ? "emerald" : "open"}">${b.good_first_agent_task ? (isDe() ? "Einstiegsaufgabe" : "good-first-agent-task") : esc(b.jurisdiction)}</span>
            </div>
            <div class="mono mute" style="font-size:0.75rem">${esc(b.target_dir)} · SHA256 ${esc((b.xml_sha256 || "").slice(0, 12))}…</div>
            <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-top:4px">
              <span class="mono mute" style="font-size:0.72rem">${esc(b.bounty_id)}</span>
              <button type="button" class="ed-btn" data-select-bounty="${esc(b.bounty_id)}">${isDe() ? "Agenten-Auftrag öffnen" : "Send Your Agent Here"}</button>
            </div>
          </div>`).join("");
        gridEl.querySelectorAll("[data-select-bounty]").forEach((bb) => {
          bb.addEventListener("click", () => {
            const item = allB.find((x) => x.bounty_id === bb.getAttribute("data-select-bounty"));
            if (item) {
              atlasSelectedPrompt = { title: formatBountyLabel(item.jurabk, pickLocaleField(item, "sinneinheit")), prompt: pickLocaleField(item, "agent_prompt_3line") };
              atlasDrilldownOpen = true;
              renderProgressAtlas();
            }
          });
        });
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "Aufgabe oben wählen, um den kopierbaren Agenten-Auftrag einzublenden." : "Select any bounty card above to inspect its copyable agent prompt."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? "Agenten-Auftrag einblenden ▾" : "Show agent prompt ▾"}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else {
          drillEl.className = "atlas-drilldown";
          const activeB = (atlasSelectedPrompt ? null : (filtered[0] || allB[0]));
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar" style="margin-bottom:8px">
            <span class="fig-label" style="margin:0">${isDe() ? "AUSGEWÄHLTE PRÜFAUFGABE" : "SELECTED BOUNTY PROMPT"}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Ausblenden ▴" : "Hide ▴"}</button>
          </div>` + renderPromptBox(
            atlasSelectedPrompt?.title || (activeB ? formatBountyLabel(activeB.jurabk, pickLocaleField(activeB, "sinneinheit")) : (isDe() ? "Aufgabenliste" : "Bounty Queue")),
            atlasSelectedPrompt?.prompt || pickLocaleField(activeB, "agent_prompt_3line") || fallbackAgentPrompt("BGB", "clusters/bgb/", "bounties/BOUNTY_PACKS.json")
          );
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          wirePromptCopyButtons(drillEl);
        }
      }
    }

    const atlasTabsAll = document.querySelectorAll("[data-atlas-tab]");
    const selectAtlasTab = (b) => {
      atlasTab = b.getAttribute("data-atlas-tab");
      atlasSelectedPrompt = null;
      atlasDrilldownOpen = false;
      renderProgressAtlas();
    };
    atlasTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectAtlasTab(b));
    });
    if (atlasTabsAll.length) {
      window.NORMVM_A11Y?.initTablist(atlasTabsAll[0].closest("[role='tablist']"), atlasTabsAll, selectAtlasTab);
    }

    // Figure 2: Progress Ledger Table (Verified / Top 40 Open / All 6153 / EU Tracked)
    let progTab = "verified";
    let progPage = 0;
    const PROG_PAGE_SIZE = 20;
    const progHead = document.getElementById("progressHead");
    const progBody = document.getElementById("progressBody");
    const progPager = document.getElementById("progressPager");
    const progNote = document.getElementById("progressCountNote");
    const progSearch = document.getElementById("progressSearch");
    const progDetail = document.getElementById("progressDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(progDetail);


    function renderProgressLedger() {
      ensureCorpusIndexes();
      if (!progBody || !progHead || !F) return;
      const progTabBtns = document.querySelectorAll("[data-prog-tab]");
      let activeProgBtn = null;
      progTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-prog-tab") === progTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeProgBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(progTabBtns, activeProgBtn);
      const q = (progSearch?.value || "").trim().toLowerCase();

      if (progTab === "verified") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Bewiesene Vorschriften</th><th>Tiefe</th><th class="num">Bewiesen / Formalisierbar</th><th>Abdeckung</th></tr>`
          : `<tr><th>Statute</th><th>Verified Provisions</th><th>Depth</th><th class="num">Proved / Formalizable</th><th>Share</th></tr>`;
        const VERIFIED_PAGE_SIZE = 10;
        const allVerRows = appCtx.indices.allVerifiedStatutes;
        const rows = q ? appCtx.indices.verifiedSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : allVerRows;
        const pages = Math.max(1, Math.ceil(rows.length / VERIFIED_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const startIdx = progPage * VERIFIED_PAGE_SIZE;
        const slice = rows.slice(startIdx, startIdx + VERIFIED_PAGE_SIZE);
        if (progNote) {
          if (rows.length > VERIFIED_PAGE_SIZE) {
            progNote.textContent = isDe()
              ? `${startIdx + 1}–${startIdx + slice.length} von ${rows.length} Kerngesetzen`
              : `${startIdx + 1}–${startIdx + slice.length} of ${rows.length} verified statutes`;
          } else {
            progNote.textContent = isDe()
              ? `${rows.length} von ${allVerRows.length} Kerngesetzen`
              : `${rows.length} of ${allVerRows.length} verified statutes`;
          }
        }
        progBody.innerHTML = slice.map((x) => {
          const pct = x.formalizable_norms > 0 ? Math.min(100, Math.max(1, (100 * x.proved_sections_count / x.formalizable_norms))).toFixed(1) : "0.0";
          const lvlLbl = x.verification_level === "court_checked"
            ? (isDe() ? "Gerichtsfest (Rechtsprechung)" : "Precedent-checked")
            : (isDe() ? "Gesetzestext (Lean 4)" : "Statutory Lean 4");
          return `<tr class="clickable" data-prog-ver="${esc(x.slug)}">
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span></td>
            <td class="mono" style="font-size:0.79rem">${esc(x.proved_sections_list)}</td>
            <td><span class="tag ver">${esc(lvlLbl)}</span></td>
            <td class="num"><span class="ver-ink">${x.proved_sections_count}</span> / ${fmtInt(x.formalizable_norms)}</td>
            <td><span class="prog-track"><span class="prog-fill-ver" style="width:${pct}%"></span></span> <span class="mono mute" style="font-size:0.74rem">${fmtPct(pct, 1)}</span></td>
          </tr>`;
        }).join("") || `<tr><td colspan="5" class="mute">${isDe() ? "Keine Treffer." : "No matching verified statutes."}</td></tr>`;
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
      } else if (progTab === "open") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Rang</th><th>Gesetz</th><th>Status</th><th class="num">Aktive Normen</th><th class="num">Formalisierbar</th><th class="num">Rückverweise</th></tr>`
          : `<tr><th>Rank</th><th>Statute</th><th>Status</th><th class="num">Active Norms</th><th class="num">Formalizable</th><th class="num">Incoming Citations</th></tr>`;
        const allOpenRows = F.progress_ledger?.open_priority_statutes || [];
        const rows = q ? appCtx.indices.openPrioritySearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : allOpenRows;
        const pages = Math.max(1, Math.ceil(rows.length / PROG_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const slice = rows.slice(progPage * PROG_PAGE_SIZE, (progPage + 1) * PROG_PAGE_SIZE);
        if (progNote) progNote.textContent = isDe() ? `${rows.length} priorisierte offene Gesetze` : `${rows.length} high-priority open statutes`;
        progBody.innerHTML = slice.map((x) => `
          <tr class="clickable" data-prog-open="${esc(x.slug)}">
            <td class="num">#${x.rank}</td>
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span><br><span class="mute" style="font-size:0.78rem">${esc((x.title || "").slice(0, 72))}</span></td>
            <td><span class="tag opn">${isDe() ? "Offen (0 %)" : "Open (0%)"}</span></td>
            <td class="num">${fmtInt(x.active_norms)}</td>
            <td class="num">${fmtInt(x.formalizable_norms)}</td>
            <td class="num">${fmtInt(x.cites_in)}</td>
          </tr>`).join("");
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
      } else if (progTab === "all") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Jahr</th><th>Verifikationsstatus</th><th class="num">Normen</th><th class="num">Wörter</th><th class="num">Verweise</th></tr>`
          : `<tr><th>Statute</th><th>Year</th><th>Verification Status</th><th class="num">Norms</th><th class="num">Words</th><th class="num">In-Links</th></tr>`;
        const matched = q
          ? appCtx.indices.fullStatRows.filter((x) => x.jurabkLower.includes(q) || x.slugLower.includes(q) || x.titleLower.includes(q))
          : appCtx.indices.fullStatRows;
        const pages = Math.max(1, Math.ceil(matched.length / PROG_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const slice = matched.slice(progPage * PROG_PAGE_SIZE, (progPage + 1) * PROG_PAGE_SIZE);
        if (progNote) progNote.textContent = isDe() ? `${fmtInt(matched.length)} von 6.153 Gesetzen` : `${fmtInt(matched.length)} of 6,153 statutes`;
        progBody.innerHTML = slice.map((x) => {
          const isVer = appCtx.indices.verifiedSlugSet.has(x.slug);
          const badge = isVer
            ? `<span class="tag ver">${isDe() ? "Verifiziert (" + appCtx.indices.verifiedBySlug[x.slug].proved_sections_count + " §§)" : "Verified (" + appCtx.indices.verifiedBySlug[x.slug].proved_sections_count + " §§)"}</span>`
            : (x.depth === "D2"
              ? `<span class="tag opn">${isDe() ? "Vor-analysiert · Offen" : "Pre-Compiled · Open"}</span>`
              : `<span class="tag">${isDe() ? "Registriert · Offen" : "Registered · Open"}</span>`);
          return `<tr class="clickable" data-prog-any="${esc(x.slug)}">
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span></td>
            <td class="mono">${x.year}</td>
            <td>${badge}</td>
            <td class="num">${fmtInt(x.active_norms)}</td>
            <td class="num">${fmtInt(x.words)}</td>
            <td class="num">${fmtInt(x.in_deg)}</td>
          </tr>`;
        }).join("");
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
      } else {
        progHead.innerHTML = isDe()
          ? `<tr><th>EU-Rechtsakt</th><th>Titel</th><th>Fundstelle</th><th>Status</th></tr>`
          : `<tr><th>EU Instrument</th><th>Title</th><th>Citation</th><th>Status</th></tr>`;
        const rows = q ? appCtx.indices.euTrackedSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : appCtx.indices.allEuRows;
        if (progNote) progNote.textContent = isDe() ? `${appCtx.metrics.euVer} / ${rows.length} EU-Rechtsakte verifiziert` : `${appCtx.metrics.euVer} / ${rows.length} tracked EU instruments verified`;
        progBody.innerHTML = rows.map((x) => {
          const isVer = x.status === "verified";
          const stBadge = isVer
            ? `<span class="tag ver">${isDe() ? "Verifiziert (" + esc(x.proved_sections_count || "Kern") + ")" : "Verified (" + esc(x.proved_sections_count || "Core") + ")"}</span>`
            : `<span class="tag cau">${isDe() ? "Offen (EUR-Lex ausstehend)" : "Open (Awaiting EUR-Lex sync)"}</span>`;
          return `<tr>
            <td><strong>${esc(x.short_title)}</strong></td>
            <td>${esc(x.title)}</td>
            <td class="mono" style="font-size:0.78rem">${esc(x.citation)}</td>
            <td>${stBadge}</td>
          </tr>`;
        }).join("");
        if (progPager) progPager.innerHTML = "";
      }
    }

    if (progBody) {
      progBody.addEventListener("click", (e) => {
        const tr = e.target.closest("tr[data-prog-ver], tr[data-prog-open], tr[data-prog-any]");
        if (!tr || !progDetail) return;
        const verSlug = tr.getAttribute("data-prog-ver");
        if (verSlug) {
          const x = appCtx.indices.verifiedBySlug[verSlug];
          if (!x) return;
          const remain = Math.max(0, x.formalizable_norms - x.proved_sections_count);
          progDetail.innerHTML = isDe()
            ? `<strong>${esc(x.jurabk)} — ${esc(x.title)}</strong><br>` +
              `<span><strong>Bewiesener Umfang (${x.proved_sections_count} Normen):</strong> ${esc(x.proved_sections_list)}</span><br>` +
              `<span><strong>Abgedeckte Logik:</strong> ${esc(x.scope_de)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Lean-Modul: ${esc(x.lean_module)} · Formalisierbar offen: ${fmtInt(remain)} Normen · Bewusster Verzicht (Ermessen): ${fmtInt(x.abstained_norms)} Normen</span>`
            : `<strong>${esc(x.jurabk)} — ${esc(x.title)}</strong><br>` +
              `<span><strong>Proved Clauses (${x.proved_sections_count}):</strong> ${esc(x.proved_sections_list)}</span><br>` +
              `<span><strong>Scope:</strong> ${esc(x.scope_en)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Lean module: ${esc(x.lean_module)} · Remaining open formalizable norms: ${fmtInt(remain)} · Abstained discretionary norms: ${fmtInt(x.abstained_norms)}</span>`;
          return;
        }
        const openSlug = tr.getAttribute("data-prog-open");
        if (openSlug) {
          const x = appCtx.indices.openPriorityBySlug.get(openSlug);
          if (!x) return;
          progDetail.innerHTML = isDe()
            ? `<strong>${esc(x.jurabk)} (${esc(x.slug)}) — Noch nicht formalisiert</strong><br>` +
              `<span>${esc(x.title)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Prioritätsrang #${x.rank} · ${fmtInt(x.cites_in)} eingehende Gesetzesverweise · ${fmtInt(x.formalizable_norms)} strukturell formalisierbare Normen warten auf Lean-4-Umsetzung.</span>`
            : `<strong>${esc(x.jurabk)} (${esc(x.slug)}) — Not Yet Formalized</strong><br>` +
              `<span>${esc(x.title)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Priority rank #${x.rank} · ${fmtInt(x.cites_in)} incoming statutory callers · ${fmtInt(x.formalizable_norms)} formalizable norms awaiting Lean 4 mechanization.</span>`;
          return;
        }
        const anySlug = tr.getAttribute("data-prog-any");
        if (anySlug) {
          const idx = appCtx.indices.statIdxBySlug.get(anySlug.toLowerCase());
          const r = idx != null ? appCtx.indices.fullStatRows[idx] : null;
          const v = appCtx.indices.verifiedBySlug[anySlug];
          if (!r) return;
          progDetail.innerHTML = v
            ? `<strong>${esc(r.jurabk)} (${r.year})</strong> — <span class="ver-ink">${esc(v.proved_sections_list)}</span><br><span class="mute">${esc(isDe() ? v.scope_de : v.scope_en)}</span>`
            : `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${esc(appCtx.indices.titleLookup[anySlug] || r.jurabk)}<br><span class="mono mute">${r.active_norms} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · WSTF ${r.wstf} · ${isDe() ? "Noch offen für formale Beweise." : "Open for Lean 4 mechanization."}</span>`;
        }
      });
    }

    const debouncedProgSearch = debounce(() => {
      progPage = 0;
      renderProgressLedger();
      if (progNote?.textContent) window.NORMVM_A11Y?.announcePolite(progNote.textContent, 300);
    }, 120);
    const progTabsAll = document.querySelectorAll("[data-prog-tab]");
    const selectProgTab = (b) => { debouncedProgSearch.cancel(); progTab = b.getAttribute("data-prog-tab"); progPage = 0; renderProgressLedger(); };
    progTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectProgTab(b));
    });
    if (progTabsAll.length) {
      window.NORMVM_A11Y?.initTablist(progTabsAll[0].closest("[role='tablist']"), progTabsAll, selectProgTab);
    }
    progSearch?.addEventListener("input", debouncedProgSearch);

    // Figure 3: Compact 6,153-Statute Logarithmic Architectural Skyline
    const tapCanvas = document.getElementById("tapestryCanvas");
    const tapHover = document.getElementById("tapestryHover");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(tapHover);
    let tapMode = "progress";
    let tapBoxes = [];
    let tapHoverSlug = null;
    let tapKeyFocused = false;
    let tapCursor = null;
    const decKeys = ["1871-1948", "1949-1969", "1970-1989", "1990-1999", "2000-2009", "2010-2019", "2020-2026"];
    function decOf(y) {
      if (y < 1949) return 0; if (y < 1970) return 1; if (y < 1990) return 2;
      if (y < 2000) return 3; if (y < 2010) return 4; if (y < 2020) return 5;
      return 6;
    }
    let tapBucketsReady = false;
    let tapBuckets = decKeys.map(() => []);
    let maxLogNorms = 4;
    function ensureTapestryData() {
      if (tapBucketsReady || !F) return;
      ensureCorpusIndexes();
      if (!appCtx.indices.fullStatRows.length) return;
      tapBucketsReady = true;
      tapBuckets = decKeys.map(() => []);
      maxLogNorms = Math.max(4, Math.log2(1 + Math.max(100, ...appCtx.indices.fullStatRows.map((r) => r.active_norms || 1))));
      appCtx.indices.fullStatRows.forEach((r) => {
        const pc = appCtx.indices.verifiedSlugSet.has(r.slug) ? 2 : (r.depth === "D2" ? 1 : 0);
        tapBuckets[decOf(r.year)].push({ ...r, tier: pc });
      });
      tapBuckets.forEach((b) => b.sort((a, b2) => b2.active_norms - a.active_norms || b2.tier - a.tier));
    }
    const syncTapestryBuckets = ensureTapestryData;

    function drawTapestry(measuredWidth) {
      if (!tapCanvas || !F) return;
      ensureTapestryData();
      if (!appCtx.indices.fullStatRows.length) return;
      const rawW = (typeof measuredWidth === "number" && measuredWidth > 0)
        ? measuredWidth
        : tapCanvas.getBoundingClientRect().width;
      const cssW = Math.max(320, Math.round(rawW || 1000));
      const cssH = 230;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      tapCanvas.width = cssW * dpr;
      tapCanvas.height = cssH * dpr;
      tapCanvas.style.height = cssH + "px";
      const ctx = tapCanvas.getContext("2d");
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const bg = getCssVar("--bg-elev");
      const cVer = getCssVar("--verified");
      const cOpn = getCssVar("--open");
      const cAbs = getCssVar("--abstain");
      const cMute = getCssVar("--mute");
      const cRule = getCssVar("--rule");
      const cInk = getCssVar("--ink");
      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const padX = 16, topY = 34, botY = 202, maxH = botY - topY, plotW = cssW - 2 * padX;
      const total = appCtx.indices.fullStatRows.length || 6153;

      // Subtle architectural datum guidelines
      ctx.strokeStyle = cRule;
      ctx.lineWidth = 1;
      [botY, botY - maxH * 0.5, topY].forEach((gy, gi) => {
        ctx.beginPath();
        ctx.setLineDash(gi === 0 ? [] : [2, 4]);
        ctx.moveTo(padX, gy);
        ctx.lineTo(cssW - padX, gy);
        ctx.stroke();
      });
      ctx.setLineDash([]);

      const gapTot = (decKeys.length - 1) * 10;
      const minW = Math.min(72, Math.floor((plotW - gapTot) / decKeys.length));
      const flexW = Math.max(0, (plotW - gapTot) - minW * decKeys.length);
      let curX = padX;
      tapBoxes = [];
      let hoverRect = null;
      ctx.font = "600 10px ui-monospace, monospace";
      ctx.textAlign = "left";
      tapBuckets.forEach((b, di) => {
        const w = minW + (b.length / total) * flexW;
        ctx.fillStyle = cMute;
        ctx.fillText(decKeys[di], curX + 2, 16);
        const colStep = w / Math.max(1, b.length);
        const peaks = [];
        for (let i = 0; i < b.length; i++) {
          const item = b[i];
          const x = curX + i * colStep;
          const tw = Math.max(1.2, colStep * 0.86);
          const h = Math.max(5, (Math.log2(1 + (item.active_norms || 1)) / maxLogNorms) * maxH);
          const yTop = botY - h;
          const isVer = appCtx.indices.verifiedSlugSet.has(item.slug);
          const isHov = tapHoverSlug === item.slug;

          if (isHov) {
            ctx.fillStyle = cInk;
            ctx.globalAlpha = 0.95;
            hoverRect = { x: x + tw * 0.5, yTop, item };
          } else if (tapMode === "progress") {
            ctx.fillStyle = isVer ? cVer : (item.depth === "D2" ? cOpn : cAbs);
            ctx.globalAlpha = isVer ? 0.98 : (item.depth === "D2" ? 0.54 : 0.25);
          } else if (tapMode === "v2") {
            ctx.fillStyle = item.depth === "D4" || item.depth === "D3" || item.depth === "D2" ? cOpn : cAbs;
            ctx.globalAlpha = item.depth === "D4" || item.depth === "D3" ? 0.95 : (item.depth === "D2" ? 0.72 : 0.28);
          } else {
            ctx.fillStyle = item.depth === "D3" ? cOpn : cAbs;
            ctx.globalAlpha = item.depth === "D3" ? 0.9 : 0.28;
          }
          ctx.fillRect(x, yTop, tw, h);
          if (isVer && tapMode === "progress") {
            peaks.push({ px: x + Math.max(1.5, tw * 0.5), py: yTop - 3 });
          }
          tapBoxes.push({ x0: x, x1: x + Math.max(tw, 2.2), item });
        }
        ctx.globalAlpha = 1.0;
        peaks.forEach((pk) => {
          ctx.beginPath();
          ctx.arc(pk.px, pk.py, 2.5, 0, Math.PI * 2);
          ctx.fillStyle = cVer;
          ctx.fill();
        });
        curX += w + 10;
      });

      if (hoverRect) {
        const focusRing = getCssVar("--focus-ring") || cInk;
        const focusHalo = getCssVar("--focus-ring-halo") || bg;
        ctx.save();
        ctx.strokeStyle = tapKeyFocused ? focusRing : cInk;
        ctx.lineWidth = tapKeyFocused ? 1.8 : 1;
        ctx.setLineDash(tapKeyFocused ? [] : [3, 3]);
        ctx.beginPath();
        ctx.moveTo(hoverRect.x, topY - 8);
        ctx.lineTo(hoverRect.x, botY);
        ctx.stroke();
        ctx.restore();
        if (tapKeyFocused) {
          ctx.beginPath();
          ctx.arc(hoverRect.x, hoverRect.yTop, 6.5, 0, Math.PI * 2);
          ctx.fillStyle = focusHalo;
          ctx.fill();
          ctx.lineWidth = 2.4;
          ctx.strokeStyle = focusRing;
          ctx.stroke();
        }
        ctx.beginPath();
        ctx.arc(hoverRect.x, hoverRect.yTop, 3.5, 0, Math.PI * 2);
        ctx.fillStyle = tapKeyFocused ? focusRing : cInk;
        ctx.fill();
      }

      // Bottom scale & crisp right-aligned 3-swatch legend
      ctx.font = "500 10px ui-monospace, monospace";
      ctx.textAlign = "left";
      ctx.fillStyle = cMute;
      ctx.fillText(isDe() ? "Höhe = log₂(1 + aktive Normen)" : "Spire height = log₂(1 + active norms)", padX, 220);
      const tapLeg = isDe()
        ? [[cVer, "Lean 4"], [cOpn, "Formalisierbar"], [cAbs, "Ermessen"]]
        : [[cVer, "Lean 4"], [cOpn, "Formalizable"], [cAbs, "Abstained"]];
      let rx = cssW - padX;
      ctx.textAlign = "right";
      for (let li = tapLeg.length - 1; li >= 0; li--) {
        const [col, txt] = tapLeg[li];
        const tw = ctx.measureText(txt).width;
        ctx.fillStyle = cMute;
        ctx.fillText(txt, rx, 220);
        ctx.fillStyle = col;
        ctx.fillRect(rx - tw - 14, 212, 9, 9);
        rx -= (tw + 28);
      }
      ctx.textAlign = "left";
    }
    appCtx.setDrawTapestry(drawTapestry);
    const tapModeBtns = document.querySelectorAll("[data-tap-mode]");
    tapModeBtns.forEach((b) => {
      b.addEventListener("click", () => {
        tapMode = b.getAttribute("data-tap-mode");
        tapModeBtns.forEach((x) => x.classList.toggle("active", x === b));
        window.NORMVM_A11Y?.setPressedGroup(tapModeBtns, b);
        drawTapestry();
      });
    });
    if (tapCanvas && tapHover) {
      function renderTapReadout(r) {
        if (!r || !tapHover) return;
        const stLbl = appCtx.indices.verifiedSlugSet.has(r.slug) ? (isDe() ? "In Lean 4 verifiziert" : "Verified in Lean 4") : (isDe() ? "Offen (" + r.depth + ")" : "Open (" + r.depth + ")");
        tapHover.innerHTML = `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${fmtInt(r.active_norms)} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · <span class="mono">${esc(stLbl)}</span>`;
      }
      tapHover.textContent = isDe()
        ? "Bewegen Sie den Mauszeiger über eine Spitze — oder fokussieren Sie die Grafik (Pfeiltasten / Bild↑ / Bild↓ / Enter) — um das Gesetz im Jenga-Turm zu ziehen."
        : "Move across any vertical spire—or focus the canvas and use Arrow / PageUp / PageDown / Enter keys—to inspect one of the 6,153 laws and pull it in the Jenga Tower.";
      tapCanvas.addEventListener("mousemove", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hitIdx = tapBoxes.findIndex((b) => mx >= b.x0 && mx <= b.x1);
        if (hitIdx < 0) return;
        const r = tapBoxes[hitIdx].item;
        tapKeyFocused = false;
        if (tapHoverSlug !== r.slug) {
          tapHoverSlug = r.slug;
          drawTapestry();
        }
        renderTapReadout(r);
      });
      tapCanvas.addEventListener("mouseleave", () => {
        if (!tapKeyFocused && tapHoverSlug !== null) { tapHoverSlug = null; drawTapestry(); }
      });
      tapCanvas.addEventListener("click", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hit = tapBoxes.find((b) => mx >= b.x0 && mx <= b.x1);
        if (!hit) return;
        if (typeof selectJengaStatute === "function") {
          ensureActHydrated("corpus");
          selectJengaStatute(hit.item.slug, true);
          document.getElementById("jengaCanvas")?.closest(".figure-stage")?.scrollIntoView({ behavior: prefersReduced() ? "auto" : "smooth", block: "start" });
        }
      });
      if (window.NormVmA11y) {
        tapCursor = window.NormVmA11y.bindCanvasKeyboardCursor(tapCanvas, {
          pageStep: 50,
          rowStep: 1,
          roleDescription: isDe() ? "Interaktive Korpus-Grafik (Pfeiltasten, Bild↑/↓, Pos1/Ende, Enter)" : "Interactive statute skyline (Arrow keys, PageUp/PageDown, Home/End, Enter)",
          getCount: () => tapBoxes.length,
          onFocusChange: (idx) => {
            const box = tapBoxes[idx];
            if (!box) return;
            tapKeyFocused = true;
            tapHoverSlug = box.item.slug;
            drawTapestry();
            renderTapReadout(box.item);
          },
          onActivate: (idx) => {
            const box = tapBoxes[idx];
            if (!box) return;
            if (typeof selectJengaStatute === "function") {
              selectJengaStatute(box.item.slug, true);
              document.getElementById("jengaCanvas")?.closest(".figure-stage")?.scrollIntoView({ behavior: prefersReduced() ? "auto" : "smooth", block: "start" });
            }
          },
          onBlur: () => {
            tapKeyFocused = false;
            if (tapHoverSlug !== null) { tapHoverSlug = null; drawTapestry(); }
          },
          getFallbackText: (idx) => {
            const box = tapBoxes[idx];
            if (!box) {
              return isDe()
                ? "Nationaler Normbestand (6.153 Bundesgesetze nach Jahrzehnt). Pfeiltasten und Bild↑/↓ zur Navigation, Enter zum Ziehen im Jenga-Turm."
                : "National corpus tapestry of 6,153 federal statutes by enactment decade. Use Arrow keys, PageUp, PageDown, Home, End to inspect and Enter to pull in the Jenga Tower.";
            }
            const r = box.item;
            return isDe()
              ? `Fokussiert (${idx + 1}/${tapBoxes.length}): ${r.jurabk} (${r.year}), ${fmtInt(r.active_norms)} aktive Normen, ${fmtInt(r.words)} Wörter, Status ${appCtx.indices.verifiedSlugSet.has(r.slug) ? "Lean 4 verifiziert" : r.depth}.`
              : `Focused (${idx + 1}/${tapBoxes.length}): ${r.jurabk} (${r.year}), ${fmtInt(r.active_norms)} active norms, ${fmtInt(r.words)} words, status ${appCtx.indices.verifiedSlugSet.has(r.slug) ? "Verified in Lean 4" : r.depth}.`;
          },
        });
      }
    }


    function renderDualProgressCard() {
      const el = document.getElementById("dualProgressCard");
      if (!el) return;
      const totStat = Number(F?.totals?.statutes || 6153);
      const totNorms = Number(F?.totals?.active_norms || 102333);
      const bPyr = appCtx.getAtlas()?.pyramid?.level_1_bund || {};
      const euPyr = appCtx.getAtlas()?.pyramid?.level_0_eu || {};
      const laPyr = appCtx.getAtlas()?.pyramid?.level_2_laender || {};
      const vStat = Number(bPyr.statutes_verified ?? F?.progress_ledger?.summary?.verified_statutes ?? D?.verified_core_count ?? 33);
      const provTot = Number(bPyr.norms_proved ?? F?.progress_ledger?.summary?.proved_sections_total ?? 187);
      const formTot = Number(bPyr.norms_formalizable_total ?? F?.progress_ledger?.summary?.formalizable_norms ?? 72792);
      const abstTot = Math.max(0, totNorms - formTot);
      const openStat = Math.max(0, totStat - vStat);
      const formOpen = Math.max(0, formTot - provTot);
      const thmTot = Number(D?.lean?.public_statements || bPyr.lean_public_theorems || F?.progress_ledger?.summary?.lean_public_theorems || 597);
      const euVer = Number(euPyr.verified ?? (F?.progress_ledger?.eu_tracked || []).filter((x) => x.status === "verified").length ?? 6);
      const euTot = Number(euPyr.total ?? (F?.progress_ledger?.eu_tracked || []).length ?? 6);
      const laVer = Number(laPyr.laws_verified ?? 16);
      const laTot = Number(laPyr.states_total ?? 16);

      const verPct = (100 * vStat) / Math.max(1, totStat);
      const verNormPct = (100 * provTot) / Math.max(1, totNorms);
      const formPct = (100 * formTot) / Math.max(1, totNorms);

      el.innerHTML = `
        <div class="layer-card proved">
          <div class="layer-card-head">
            <span class="kicker" style="margin:0">${isDe() ? "Schicht 1 · Maschinell bewiesener Kern" : "Layer 1 · Machine-Checked Core"}</span>
            <span class="layer-pct ver-ink">${esc(fmtPct(verPct, 2))}</span>
          </div>
          <div class="layer-bar-track"><div class="layer-bar-fill proved" style="width:${Math.max(2, Math.min(100, verPct)).toFixed(2)}%"></div></div>
          <div class="layer-sub">
            ${isDe()
              ? `<strong>${vStat} / ${fmtInt(totStat)} Bundesgesetze</strong> · ${provTot} Normen (${esc(fmtPct(verNormPct, 2))} aller Normen) · ${thmTot} Lean-4-Theoreme · ${euVer}/${euTot} EU · ${laVer}/${laTot} Länder`
              : `<strong>${vStat} / ${fmtInt(totStat)} Bund laws</strong> · ${provTot} provisions (${esc(fmtPct(verNormPct, 2))} of active norms) · ${thmTot} Lean 4 theorems · ${euVer}/${euTot} EU · ${laVer}/${laTot} states`}
          </div>
        </div>
        <div class="layer-card frontier">
          <div class="layer-card-head">
            <span class="kicker" style="margin:0">${isDe() ? "Schicht 2 · Formalisierbarer Horizont" : "Layer 2 · Formalizable Frontier"}</span>
            <span class="layer-pct opn-ink">${esc(fmtPct(formPct, 2))}</span>
          </div>
          <div class="layer-bar-track"><div class="layer-bar-fill frontier" style="width:${formPct.toFixed(2)}%"></div></div>
          <div class="layer-sub">
            ${isDe()
              ? `<strong>${fmtInt(formTot)} / ${fmtInt(totNorms)} aktive Normen</strong> prinzipiell formalisierbar (${fmtInt(formOpen)} noch offen in ${fmtInt(openStat)} Gesetzen); ${fmtInt(abstTot)} Wertungsnormen bewusst ausgeklammert.`
              : `<strong>${fmtInt(formTot)} / ${fmtInt(totNorms)} active norms</strong> modelable in principle (${fmtInt(formOpen)} open across ${fmtInt(openStat)} laws); ${fmtInt(abstTot)} judgment clauses explicitly abstained.`}
          </div>
        </div>`;
    }

    function renderStartHereQueue() {
      const wrap = document.getElementById("startHereWrap");
      if (!wrap) return;
      const rawItems = (appCtx.getAtlas()?.bounties?.items || []).filter((x) => (x.claim_status || "open") === "open");
      if (!rawItems.length) { wrap.innerHTML = ""; return; }
      const ranked = rawItems.slice().sort((a, b) => {
        const ga = a.good_first_agent_task ? 1 : 0;
        const gb = b.good_first_agent_task ? 1 : 0;
        if (ga !== gb) return gb - ga;
        return Number(b.citation_in_degree || 0) - Number(a.citation_in_degree || 0);
      });
      const top4 = ranked.slice(0, 4);
      wrap.innerHTML = `
        <details class="start-here-details" id="startHereDetails"${startHereOpen ? " open" : ""}>
          <summary class="start-here-summary">
            <span class="start-here-summary-left">
              <span class="start-here-chevron" aria-hidden="true">▸</span>
              <strong class="serif" style="font-size:1.0rem">${isDe() ? "Direkt starten · Top-4 offene Aufgaben" : "Start Here · Top 4 Open Agent Tasks"}</strong>
            </span>
            <span class="mono mute" style="font-size:0.76rem">${isDe() ? `4 von ${rawItems.length} offen · aufklappen` : `4 of ${rawItems.length} open · expand`}</span>
          </summary>
          <div class="start-here-body">
            <div class="start-here-head">
              <span class="mute" style="font-size:0.82rem">${isDe() ? "Isolierte Einstiegs-Bounties mit festem XML-Hash und eigenem Cluster-Ordner." : "Isolated starter bounties pinned to XML hashes with dedicated cluster folders."}</span>
              <a class="mono mute" style="font-size:0.78rem" href="${isDe() ? "../queue.json" : "queue.json"}" target="_blank" rel="noopener noreferrer">${isDe() ? `Alle ${rawItems.length} Aufgaben (queue.json) →` : `All ${rawItems.length} Tasks (queue.json) →`}</a>
            </div>
            <div class="start-here-grid">
              ${top4.map((b) => {
                const bid = b.bounty_id;
                const agentUrl = `https://khaliloukarl.github.io/normvm/b/${bid}/agent.txt`;
                const promptLine = isDe() ? `Lies ${agentUrl} und führe die Schritte aus.` : `Read ${agentUrl} and follow it.`;
                const relBrief = isDe() ? `../b/${bid}/agent.txt` : `b/${bid}/agent.txt`;
                return `<div class="start-card">
                  <div>
                    <div class="start-card-meta">
                      <span class="verdict-pill ${b.good_first_agent_task ? "emerald" : "open"}">${b.good_first_agent_task ? (isDe() ? "Einstieg" : "Good First") : (isDe() ? "Offen" : "Open")}</span>
                      <span class="mute">${fmtInt(b.active_norms_count || 0)} ${isDe() ? "Normen" : "norms"}</span>
                    </div>
                    <div class="start-card-title" style="margin-top:6px">${esc(formatBountyLabel(b.jurabk, pickLocaleField(b, "sinneinheit")))}</div>
                    <div class="start-card-sub mono" style="margin-top:4px">${esc(b.target_dir)}</div>
                  </div>
                  <div class="start-card-meta" style="margin-top:6px">
                    <button type="button" class="ed-btn" data-start-copy="${esc(promptLine)}" style="padding:4px 9px;font-size:0.75rem">${isDe() ? "Auftrag kopieren" : "Copy Prompt"}</button>
                    <a href="${esc(relBrief)}" target="_blank" rel="noopener noreferrer" style="color:var(--ink)">agent.txt ↗</a>
                  </div>
                </div>`;
              }).join("")}
            </div>
          </div>
        </details>`;
      wrap.querySelector("#startHereDetails")?.addEventListener("toggle", (ev) => {
        startHereOpen = Boolean(ev.currentTarget.open);
      });
      wrap.querySelectorAll("[data-start-copy]").forEach((btn) => {
        btn.addEventListener("click", () => {
          const txt = btn.getAttribute("data-start-copy") || "";
          if (navigator.clipboard && navigator.clipboard.writeText && txt) navigator.clipboard.writeText(txt).catch(() => {});
          const prev = btn.textContent;
          btn.textContent = isDe() ? "Kopiert ✓" : "Copied ✓";
          setTimeout(() => { btn.textContent = prev; }, 1400);
        });
      });
    }

    function renderLeaderboard() {
      const lb = window.NORMVM_LEADERBOARD;
      const rub = document.getElementById("leaderboardRubric");
      const head = document.getElementById("leaderboardHead");
      const body = document.getElementById("leaderboardBody");
      const foot = document.getElementById("leaderboardFootNote");
      if (!lb || !rub || !head || !body) return;
      const r = lb.rubric || {};
      rub.innerHTML = isDe()
        ? `<span class="lb-rubric-pill">+${r.verified_block_pts ?? 100} Pkt. Verifizierter Normblock</span>
           <span class="lb-rubric-pill">+${r.bridge_pts ?? 50} Pkt. Verweisbrücke</span>
           <span class="lb-rubric-pill">+${r.seat_check_pts ?? 25} Pkt. Parteispiegelung</span>
           <span class="lb-rubric-pill">+${r.lean_theorem_pts ?? 1} Pkt. Lean-4-Theorem</span>
           <span class="lb-rubric-pill zero">PR-Anzahl = ${r.pr_count_pts ?? 0} Pkt.</span>`
        : `<span class="lb-rubric-pill">+${r.verified_block_pts ?? 100} pts Verified Block</span>
           <span class="lb-rubric-pill">+${r.bridge_pts ?? 50} pts Bridge</span>
           <span class="lb-rubric-pill">+${r.seat_check_pts ?? 25} pts Seat Mirror Check</span>
           <span class="lb-rubric-pill">+${r.lean_theorem_pts ?? 1} pt Lean 4 Theorem</span>
           <span class="lb-rubric-pill zero">PR Count = ${r.pr_count_pts ?? 0} pts</span>`;
      head.innerHTML = isDe()
        ? `<tr><th>#</th><th>Mitwirkende</th><th>Schwerpunkt</th><th class="num">Blöcke</th><th class="num">Brücken</th><th class="num">Sitze</th><th class="num">Theoreme</th><th class="num">Punkte</th></tr>`
        : `<tr><th>#</th><th>Contributor</th><th>Scope</th><th class="num">Blocks</th><th class="num">Bridges</th><th class="num">Seats</th><th class="num">Theorems</th><th class="num">Score</th></tr>`;
      body.innerHTML = (lb.entries || []).map((e) => `
        <tr>
          <td class="mono">${e.rank}</td>
          <td class="mono"><strong>${esc(e.handle)}</strong></td>
          <td>${esc(isDe() ? e.role_de : e.role_en)}</td>
          <td class="num mono">${fmtInt(e.verified_blocks)}</td>
          <td class="num mono">${fmtInt(e.bridges)}</td>
          <td class="num mono">${fmtInt(e.seat_checks)}</td>
          <td class="num mono">${fmtInt(e.lean_theorems)}</td>
          <td class="num mono ver-ink"><strong>${fmtInt(e.score)}</strong></td>
        </tr>`).join("");
      if (foot) {
        foot.textContent = isDe()
          ? `Offene Aufgaben aktuell: ${lb.open_bounties_count ?? 25} · Externe Mitwirkende: ${lb.external_contributors_count ?? 0} · Jede Punktzahl entstammt unmittelbar geprüften Dateien im Repository.`
          : `Open queue tasks: ${lb.open_bounties_count ?? 25} · External contributors merged so far: ${lb.external_contributors_count ?? 0} · Scores recompute strictly from repository verification manifests.`;
      }
    }


    appCtx.hooks.onGraphUpdated.push(() => {
      tapBucketsReady = false;
      syncTapestryBuckets();
    });

    return {
      renderProgressStackedSvg,
      renderProgressAtlas,
      renderProgressLedger,
      drawTapestry,
      renderDualProgressCard,
      renderStartHereQueue,
      renderLeaderboard,
      cancelPending: () => debouncedProgSearch.cancel(),
      getTapCanvasWidth: () => (tapCanvas ? tapCanvas.getBoundingClientRect().width : 0),
      openAllSearch: () => {
        syncCoreIndices();
        syncGraphIndices();
        hydrated.ledgerTapestry = true;
        hydratedActs.add("progress");
        progTab = "all";
        progPage = 0;
        renderProgressLedger();
        drawTapestry();
        document.getElementById("progressLedgerStage")?.scrollIntoView({ behavior: "smooth" });
        progSearch?.focus();
      },
      handleProgressHash: (tab) => {
        if (["domains", "laender", "bounties"].includes(tab)) {
          atlasTab = tab;
        } else if (["verified", "open", "all"].includes(tab)) {
          progTab = tab;
          progPage = 0;
        } else if (tab === "eu") {
          atlasTab = "eu";
          progTab = "eu";
          progPage = 0;
        }
      },
    };
  };
})();
