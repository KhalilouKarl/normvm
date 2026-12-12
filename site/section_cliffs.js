// Lazy-loaded Article III Renderers (Interactive +1 EUR Cliff Explorer)
(function () {
  "use strict";
  window.NORMVM_SECTION_FACTORIES = window.NORMVM_SECTION_FACTORIES || {};
  window.NORMVM_SECTION_FACTORIES.cliffs = function initCliffsSection(ctx) {
    const {
      F, isDe, fmtEurLoc, fmtEurWhole, fmtMio, fmtBpsLoc, esc,
      prefersReduced, ensureCorpusIndexes, hydrated, hydratedActs,
    } = ctx;
    const syncCoreIndices = ensureCorpusIndexes;

    // =========================================================================
    // ARTICLE III: INTERACTIVE +€1 CLIFF EXPLORER
    // =========================================================================
    let cliffTab = "bkgg";
    let bkggGross = 2007;
    let erbstgVal = 89999999;
    let erbOpt = true;
    let erbScen = 0;
    let wfExitM = 45;
    let cliffPulseAnim = false;
    const cliffSvg = document.getElementById("cliffChartSvg");
    const cliffControls = document.getElementById("cliffControlsGroup");
    const cliffSliderRow = document.getElementById("cliffSliderRow");
    const cliffMetrics = document.getElementById("cliffMetrics");
    const cliffDetail = document.getElementById("cliffDetail");

    const SVG_NS = "http://www.w3.org/2000/svg";
    const erbCurveCache = new Map();
    let bkggCurveCache = null;
    let wfCurveCache = null;
    let cliffMountKey = "";
    let cliffDom = null;

    function getBkggCurveData() {
      if (bkggCurveCache) return bkggCurveCache;
      const W = 940, H = 300, padL = 94, padR = 48, padT = 36, padB = 46;
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const pts = (F.transfer_mountains?.[0]?.points || []).filter((p) => p.gross_eur >= 1500 && p.gross_eur <= 2600);
      const byGross = new Map(pts.map((p) => [p.gross_eur, p]));
      const xOf = (g) => padL + ((g - 1500) / 1100) * plotW;
      const ys = pts.map((p) => p.net_cents / 100);
      const yMin = Math.floor(Math.min(...ys) / 100) * 100 - 100;
      const yMax = Math.ceil(Math.max(...ys) / 100) * 100 + 80;
      const yOf = (y) => padT + plotH - ((y - yMin) / Math.max(1, yMax - yMin)) * plotH;
      let polyD = "", pathD = "";
      if (pts.length > 1) {
        const firstX = xOf(pts[0].gross_eur).toFixed(1), lastX = xOf(pts[pts.length - 1].gross_eur).toFixed(1);
        const baseY = (padT + plotH).toFixed(1);
        polyD = `M${firstX},${baseY} ` + pts.map((p) => `L${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ") + ` L${lastX},${baseY} Z`;
        pathD = pts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ");
      }
      bkggCurveCache = { pts, byGross, xOf, yMin, yMax, yOf, polyD, pathD };
      return bkggCurveCache;
    }

    function getErbCurveData(opt, scen) {
      const key = `${opt ? 1 : 0}:${scen}`;
      const hit = erbCurveCache.get(key);
      if (hit) return hit;
      const W = 940, H = 300, padL = 94, padR = 48, padT = 36, padB = 46;
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const xOf = (m) => padL + ((m - 26) / 70) * plotW;
      const yMax = 30;
      const yOf = (ym) => padT + plotH - (Math.min(yMax, ym) / yMax) * plotH;
      const grid = [];
      for (let m = 26; m <= 95; m += 2) {
        const r = window.NORMVM_ENGINES.evalErbStG2026({ gemeiner_wert_cents: BigInt(m) * 1000000n * 100n, optionsverschonung: opt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: scen });
        grid.push({ m, taxM: Number(r.final_tax_cents) / 1e8 });
        if (m === 88) {
          const rPre = window.NORMVM_ENGINES.evalErbStG2026({ gemeiner_wert_cents: 8999999900n, optionsverschonung: opt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: scen });
          grid.push({ m: 89.9999, taxM: Number(rPre.final_tax_cents) / 1e8 });
        }
      }
      const pathD = grid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ");
      let areaD = "", diffPoly = "", ghostD = "";
      if (scen > 0) {
        const base = getErbCurveData(opt, 0);
        const baseGrid = base.grid;
        if (baseGrid.length === grid.length) {
          diffPoly = baseGrid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") +
            " " + [...grid].reverse().map((g) => `L${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") + " Z";
          ghostD = base.pathD;
        }
      } else if (grid.length > 1) {
        const baseY = yOf(0).toFixed(1);
        areaD = `M${xOf(grid[0].m).toFixed(1)},${baseY} ` + grid.map((g) => `L${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") + ` L${xOf(grid[grid.length - 1].m).toFixed(1)},${baseY} Z`;
      }
      const entry = { grid, xOf, yOf, pathD, areaD, diffPoly, ghostD };
      erbCurveCache.set(key, entry);
      return entry;
    }

    function getWfCurveData() {
      if (wfCurveCache) return wfCurveCache;
      const W = 940, H = 300, padL = 94, padR = 48, padT = 36, padB = 46;
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const cPts = F.waterfall_curves?.cliff || [];
      const gPts = F.waterfall_curves?.gessi || [];
      const xOf = (e) => padL + ((e - 36) / 14) * plotW;
      const yOf = (m) => padT + plotH - ((m - 27) / 14) * plotH;
      const gGap = gPts.filter((p) => p.exit_m >= 44);
      const cGap = cPts.filter((p) => p.exit_m >= 44);
      let polyGap = "";
      if (gGap.length && cGap.length) {
        polyGap = gGap.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ") +
          " " + [...cGap].reverse().map((p) => `L${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ") + " Z";
      }
      const dG = gPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
      const dC = cPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 100000000).toFixed(1)}`).join(" ");
      wfCurveCache = { cPts, gPts, xOf, yOf, polyGap, dG, dC };
      return wfCurveCache;
    }

    function syncCliffPulse(dotX, dotY, doPulse, beforeEl) {
      if (!cliffSvg || !cliffDom) return;
      if (cliffDom.pulseEl && cliffDom.pulseEl.parentNode) {
        cliffDom.pulseEl.parentNode.removeChild(cliffDom.pulseEl);
      }
      if (!doPulse) {
        cliffDom.pulseEl = null;
        return;
      }
      const c = document.createElementNS(SVG_NS, "circle");
      c.setAttribute("cx", dotX);
      c.setAttribute("cy", dotY);
      c.setAttribute("r", "6");
      c.setAttribute("fill", "none");
      c.setAttribute("stroke", "var(--defect)");
      c.setAttribute("stroke-width", "2");
      c.setAttribute("class", "cliff-pulse");
      if (beforeEl && beforeEl.parentNode === cliffSvg) cliffSvg.insertBefore(c, beforeEl);
      else cliffSvg.appendChild(c);
      cliffDom.pulseEl = c;
    }

    function renderCliffSection(shouldAnnounce = false) {
      const cliffTabBtns = document.querySelectorAll("[data-cliff-tab]");
      let activeCliffBtn = null;
      cliffTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-cliff-tab") === cliffTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeCliffBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(cliffTabBtns, activeCliffBtn);
      if (!cliffSvg || (cliffTab !== "erbstg" && !F)) return;
      const W = 940, H = 300, padL = 94, padR = 48, padT = 36, padB = 46;
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const doPulse = cliffPulseAnim && !prefersReduced();
      cliffPulseAnim = false;

      const areaDefs = `<defs>
        <linearGradient id="cliffAreaGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="var(--open)" stop-opacity="0.18"/>
          <stop offset="100%" stop-color="var(--open)" stop-opacity="0.01"/>
        </linearGradient>
        <linearGradient id="wfGapGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="var(--defect)" stop-opacity="0.18"/>
          <stop offset="100%" stop-color="var(--defect)" stop-opacity="0.04"/>
        </linearGradient>
      </defs>`;

      const mountKey = `${cliffTab}:${isDe() ? "de" : "en"}:${cliffTab === "erbstg" ? `${erbOpt ? 1 : 0}:${erbScen}` : ""}`;
      const needsMount = mountKey !== cliffMountKey || !cliffDom;

      if (cliffTab === "bkgg") {
        const { pts, byGross, xOf, yMin, yMax, yOf, polyD, pathD } = getBkggCurveData();
        if (needsMount) {
          if (cliffControls) cliffControls.innerHTML = "";
          if (cliffSliderRow) {
            cliffSliderRow.innerHTML = `<div class="ctrl-group" style="grid-column:1 / -1"><label for="bkggSlider"><span>${isDe() ? "Monatliches Bruttoeinkommen (Paar + 1 Kind)" : "Monthly Gross Wage (Couple + 1 Child)"}</span><strong id="bkggWageVal">${fmtEurWhole(bkggGross)}</strong></label><input type="range" id="bkggSlider" min="1500" max="2500" step="1" value="${bkggGross}"></div>`;
            document.getElementById("bkggSlider")?.addEventListener("input", (e) => { bkggGross = Number(e.target.value); renderCliffSection(true); });
          }

          let svg = areaDefs;
          for (let t = 0; t <= 4; t++) {
            const val = Math.round(yMin + (t / 4) * (yMax - yMin));
            const y = yOf(val).toFixed(1);
            svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
            svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtEurWhole(val))}</text>`;
          }
          [1500, 1800, 2008, 2200, 2500].forEach((gx) => {
            const x = xOf(gx).toFixed(1);
            svg += `<text x="${x}" y="${H - 12}" text-anchor="middle" fill="${gx === 2008 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtEurWhole(gx))}</text>`;
          });

          const cx = xOf(2008);
          svg += `<rect x="${(cx - 3).toFixed(1)}" y="${padT}" width="6" height="${plotH}" fill="var(--defect)" opacity="0.11" />`;

          if (pts.length > 1) {
            svg += `<path d="${polyD}" fill="url(#cliffAreaGrad)" />`;
            svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.5" />`;
          }

          // Discontinuity bracket at €2,007 -> €2,008
          const p2007 = byGross.get(2007);
          const p2008 = byGross.get(2008);
          if (p2007 && p2008) {
            const yA = yOf(p2007.net_cents / 100), yB = yOf(p2008.net_cents / 100);
            const bx = cx - 9;
            svg += `<path d="M${(bx + 5).toFixed(1)},${yA.toFixed(1)} H${bx.toFixed(1)} V${yB.toFixed(1)} H${(bx + 5).toFixed(1)}" fill="none" stroke="var(--defect)" stroke-width="1.5" />`;
          }
          svg += `<line x1="${cx.toFixed(1)}" y1="${padT}" x2="${cx.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
          svg += `<text x="${(cx + 12).toFixed(1)}" y="${padT + 14}" text-anchor="start" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Δ −99,64\u00A0€ (−9.964\u00A0% auf +1\u00A0€)" : "Δ −€99.64 (−9,964% on +€1)"}</text>`;
          svg += `<circle id="cliffPrimaryDot" cx="0" cy="0" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          cliffSvg.innerHTML = svg;

          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Bruttolohn" : "Gross Wage"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Verfügbares Netto" : "Net Disposable"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Bürgergeld (SGB II)</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Kinderzuschlag (KiZ)</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Wohngeld (WoGG)</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Schwellenwert" : "+€1 Edge Delta"}</div><div class="val def"></div></div>`;
          }
          if (cliffDetail) {
            cliffDetail.textContent = isDe()
              ? "BKGG § 6a + SGB II + WoGG: Steigt das Monatsbrutto von 2.007\u00A0€ auf 2.008\u00A0€, qualifiziert sich der Haushalt für KiZ (297,00\u00A0€) und WoGG (498,00\u00A0€), wodurch 895,43\u00A0€ SGB II entfallen und das Netto um 99,64\u00A0€ für +1\u00A0€ brutto sinkt. Ziehen Sie direkt im Diagramm."
              : "BKGG § 6a + SGB II + WoGG: Moving from €2,007 to €2,008 monthly gross qualifies the household for KiZ (€297.00) and WoGG (€498.00), ending €895.43 SGB II and cutting net income by €99.64 on +€1 gross. Drag directly along the chart to scrub.";
          }
          cliffDom = {
            slider: document.getElementById("bkggSlider"),
            valLbl: document.getElementById("bkggWageVal"),
            dot: cliffSvg.querySelector("#cliffPrimaryDot"),
            pulseEl: null,
            metricVals: cliffMetrics ? Array.from(cliffMetrics.querySelectorAll(".val")) : [],
          };
          cliffMountKey = mountKey;
        } else {
          if (cliffDom.slider && cliffDom.slider.value !== String(bkggGross)) cliffDom.slider.value = String(bkggGross);
          if (cliffDom.valLbl) cliffDom.valLbl.textContent = fmtEurWhole(bkggGross);
        }

        const pCur = byGross.get(bkggGross) || pts.reduce((a, b) => Math.abs(b.gross_eur - bkggGross) < Math.abs(a.gross_eur - bkggGross) ? b : a, pts[0]);
        if (pCur) {
          const dotX = xOf(bkggGross).toFixed(1), dotY = yOf(pCur.net_cents / 100).toFixed(1);
          if (cliffDom.dot) {
            cliffDom.dot.setAttribute("cx", dotX);
            cliffDom.dot.setAttribute("cy", dotY);
          }
          syncCliffPulse(dotX, dotY, doPulse, cliffDom.dot);
          const mv = cliffDom.metricVals;
          if (mv.length >= 6) {
            mv[0].textContent = fmtEurWhole(bkggGross);
            mv[1].textContent = fmtEurLoc(pCur.net_cents);
            mv[1].className = `val ${bkggGross >= 2008 ? "def" : "ver"}`;
            mv[2].textContent = fmtEurLoc(pCur.sgb2_cents ?? 0);
            mv[3].textContent = fmtEurLoc(pCur.kiz_cents);
            mv[4].textContent = fmtEurLoc(pCur.wogg_cents);
            mv[5].textContent = bkggGross >= 2008 ? (isDe() ? "−99,64\u00A0€" : "−€99.64") : (isDe() ? "Vor Klippe (2.007\u00A0€)" : "Pre-cliff (€2,007)");
          }
        }
        window.NORMVM_STATE.cliff = { mode: "bkgg" };
        if (shouldAnnounce && pCur) {
          window.NORMVM_A11Y?.announcePolite(
            isDe()
              ? `Brutto ${fmtEurWhole(bkggGross)}, Netto ${fmtEurLoc(pCur.net_cents)}${bkggGross >= 2008 ? ", Klippe −99,64 €" : ""}`
              : `Gross ${fmtEurWhole(bkggGross)}, net ${fmtEurLoc(pCur.net_cents)}${bkggGross >= 2008 ? ", cliff −€99.64" : ""}`,
            300
          );
        }
      } else if (cliffTab === "erbstg") {
        const { xOf, yOf, pathD, areaD, diffPoly, ghostD } = getErbCurveData(erbOpt, erbScen);
        if (needsMount) {
          if (cliffControls) {
            const scens = isDe()
              ? ["Geltendes Recht (§ 13c)", "5-Mio.-Deckel + 30\u00A0%", "10\u00A0% Einheitssteuer", "26-Mio.-Kappung"]
              : ["Current Law (§ 13c)", "€5M Cap + 30%", "10% Flat", "€26M Hard Cap"];
            cliffControls.innerHTML = scens.map((lbl, idx) => `<button type="button" class="ed-btn ${erbScen === idx ? "active" : ""}" aria-pressed="${erbScen === idx ? "true" : "false"}" data-erb-s="${idx}">${esc(lbl)}</button>`).join("");
            cliffControls.querySelectorAll("[data-erb-s]").forEach((b) => {
              b.addEventListener("click", () => { erbScen = Number(b.getAttribute("data-erb-s")); renderCliffSection(true); });
            });
          }
          if (cliffSliderRow) {
            cliffSliderRow.innerHTML = `
              <div class="ctrl-group"><label for="erbSlider"><span>${isDe() ? "Begünstigtes Betriebsvermögen" : "Eligible Business Value"}</span><strong id="erbAssetVal">${esc(fmtEurWhole(erbstgVal))}</strong></label><input type="range" id="erbSlider" min="26000000" max="95000000" step="500000" value="${erbstgVal}"></div>
              <div class="ctrl-group" style="display:flex;align-items:flex-end"><label><input type="checkbox" id="erbOptChk" ${erbOpt ? "checked" : ""}> Optionsverschonung (§ 13a Abs. 10)</label></div>`;
            document.getElementById("erbSlider")?.addEventListener("input", (e) => { erbstgVal = Number(e.target.value); renderCliffSection(true); });
            document.getElementById("erbOptChk")?.addEventListener("change", (e) => { erbOpt = Boolean(e.target.checked); renderCliffSection(true); });
          }

          let svg = areaDefs;
          [0, 10, 20, 30].forEach((ym) => {
            const y = yOf(ym).toFixed(1);
            svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
            svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtMio(ym))}</text>`;
          });
          [26, 45, 60, 75, 90].forEach((mx) => {
            svg += `<text x="${xOf(mx).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="${mx === 90 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtMio(mx))}</text>`;
          });
          const c90 = xOf(90);
          svg += `<rect x="${(c90 - 3).toFixed(1)}" y="${padT}" width="6" height="${plotH}" fill="var(--defect)" opacity="0.11" />`;

          if (erbScen > 0 && diffPoly) {
            svg += `<path d="${diffPoly}" fill="var(--open)" opacity="0.11" />`;
            svg += `<path d="${ghostD}" fill="none" stroke="var(--mute)" stroke-width="1.6" stroke-dasharray="4,3" />`;
            svg += `<line x1="${padL + 12}" y1="${padT + 11}" x2="${padL + 38}" y2="${padT + 11}" stroke="var(--mute)" stroke-width="1.8" stroke-dasharray="4,3" />`;
            svg += `<text x="${padL + 44}" y="${padT + 15}" text-anchor="start" fill="var(--mute)" font-size="11" font-family="var(--sans)">${isDe() ? "Geltendes Recht (§ 13c)" : "Current Law (§ 13c)"}</text>`;
          } else if (areaD) {
            svg += `<path d="${areaD}" fill="url(#cliffAreaGrad)" />`;
          }
          svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.5" />`;
          svg += `<line x1="${c90.toFixed(1)}" y1="${padT}" x2="${c90.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
          svg += `<text x="${(c90 - 10).toFixed(1)}" y="${padT + 15}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "90-Mio.-€-Klippe (+4,05 Mio.\u00A0€)" : "€90M Cutoff (+€4.05M)"}</text>`;
          svg += `<circle id="cliffPrimaryDot" cx="0" cy="0" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          cliffSvg.innerHTML = svg;

          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Erwerbswert" : "Asset Value"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Verschonung</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Erbschaftsteuer" : "Final Tax"}</div><div class="val def"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Effektivsatz" : "Effective Rate"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Grenzdifferenz" : "+€1 Marginal Delta"}</div><div class="val"></div></div>`;
          }
          if (cliffDetail) {
            cliffDetail.textContent = isDe()
              ? "ErbStG § 13c Abs. 1 S. 2 (BVerfG 1 BvR 804/22): Bei 90.000.000\u00A0€ fällt der Restabschlag von 15\u00A0% schlagartig auf 0\u00A0% (+4.050.030\u00A0€). Reformmodelle zeigen die Differenz zum geltenden Recht als Schattenfläche."
              : "ErbStG § 13c(1) S. 2 (pending BVerfG 1 BvR 804/22): Crossing €90,000,000 cuts Optionsverschonung relief from 15% to 0%, jumping tax by +€4,050,030. Reform tabs overlay Current Law as a dashed comparison curve.";
          }
          cliffDom = {
            slider: document.getElementById("erbSlider"),
            valLbl: document.getElementById("erbAssetVal"),
            dot: cliffSvg.querySelector("#cliffPrimaryDot"),
            pulseEl: null,
            metricVals: cliffMetrics ? Array.from(cliffMetrics.querySelectorAll(".val")) : [],
          };
          cliffMountKey = mountKey;
        } else {
          if (cliffDom.slider && cliffDom.slider.value !== String(erbstgVal)) cliffDom.slider.value = String(erbstgVal);
          if (cliffDom.valLbl) cliffDom.valLbl.textContent = fmtEurWhole(erbstgVal);
        }

        const cur = window.NORMVM_ENGINES.evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const prev = window.NORMVM_ENGINES.evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal - 1) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const d1 = cur.final_tax_cents - prev.final_tax_cents;
        const dotX = xOf(erbstgVal / 1e6).toFixed(1), dotY = yOf(Number(cur.final_tax_cents) / 1e8).toFixed(1);
        if (cliffDom.dot) {
          cliffDom.dot.setAttribute("cx", dotX);
          cliffDom.dot.setAttribute("cy", dotY);
        }
        syncCliffPulse(dotX, dotY, doPulse, cliffDom.dot);
        const mv = cliffDom.metricVals;
        if (mv.length >= 5) {
          mv[0].textContent = fmtEurWhole(erbstgVal);
          mv[1].textContent = fmtBpsLoc(cur.verschonung_bps);
          mv[1].className = `val ${cur.verschonung_bps === 0n ? "def" : "ver"}`;
          mv[2].textContent = fmtEurLoc(cur.final_tax_cents);
          mv[3].textContent = fmtBpsLoc(cur.effective_tax_rate_bps);
          mv[4].textContent = `+${fmtEurLoc(d1)}`;
          mv[4].className = `val ${d1 > 1000000n ? "def" : "ver"}`;
        }
        window.NORMVM_STATE.cliff = { mode: "erbstg", valFormatted: fmtEurWhole(erbstgVal), taxFormatted: fmtEurLoc(cur.final_tax_cents) };
        if (shouldAnnounce) {
          window.NORMVM_A11Y?.announcePolite(
            isDe()
              ? `Betriebsvermögen ${fmtEurWhole(erbstgVal)}, Erbschaftsteuer ${fmtEurLoc(cur.final_tax_cents)}`
              : `Business value ${fmtEurWhole(erbstgVal)}, inheritance tax ${fmtEurLoc(cur.final_tax_cents)}`,
            300
          );
        }
      } else {
        const { cPts, gPts, xOf, yOf, polyGap, dG, dC } = getWfCurveData();
        if (needsMount) {
          if (cliffControls) cliffControls.innerHTML = "";
          if (cliffSliderRow) {
            cliffSliderRow.innerHTML = `<div class="ctrl-group" style="grid-column:1 / -1"><label for="wfExitSlider"><span>${isDe() ? "Exit-Bewertung (Liquidationswasserfall)" : "Exit Valuation (Liquidation Waterfall)"}</span><strong id="wfExitVal">${esc(fmtMio(wfExitM))}</strong></label><input type="range" id="wfExitSlider" min="36" max="50" step="1" value="${wfExitM}"></div>`;
            document.getElementById("wfExitSlider")?.addEventListener("input", (e) => { wfExitM = Number(e.target.value); renderCliffSection(true); });
          }

          let svg = areaDefs;
          [28, 32, 36, 40].forEach((ym) => {
            const y = yOf(ym).toFixed(1);
            svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
            svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtMio(ym))}</text>`;
          });
          [36, 38, 40, 42, 44, 46, 48, 50].forEach((em) => {
            svg += `<text x="${xOf(em).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="${em === 44 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtMio(em))}</text>`;
          });

          if (polyGap) svg += `<path d="${polyGap}" fill="url(#wfGapGrad)" />`;
          const c44 = xOf(44);
          svg += `<line x1="${c44.toFixed(1)}" y1="${padT}" x2="${c44.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
          svg += `<path d="${dG}" fill="none" stroke="var(--verified)" stroke-width="2.3" stroke-dasharray="5,3" />`;
          svg += `<path d="${dC}" fill="none" stroke="var(--defect)" stroke-width="2.5" />`;
          svg += `<line id="cliffWfHairline" x1="0" y1="${padT}" x2="0" y2="${padT + plotH}" stroke="var(--ink)" stroke-width="1" opacity="0.32" />`;
          svg += `<circle id="cliffWfGessiDot" cx="0" cy="0" r="5" fill="var(--verified)" stroke="var(--bg)" stroke-width="1.5" />`;
          svg += `<circle id="cliffPrimaryDot" cx="0" cy="0" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          svg += `<text x="${xOf(49.6).toFixed(1)}" y="${padT + 14}" text-anchor="end" fill="var(--verified)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "GESSI stetig (schattierte Lücke)" : "GESSI Continuous"}</text>`;
          svg += `<text x="${xOf(49.6).toFixed(1)}" y="${yOf(28.9).toFixed(1)}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Binäres VSOP (−2,20 Mio.\u00A0€ bei 45 Mio.)" : "Binary VSOP (−€2.20M at €45M)"}</text>`;
          cliffSvg.innerHTML = svg;

          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Exit-Bewertung" : "Selected Exit"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Stammanteil (Binär)" : "Common Equity (Binary)"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Stammanteil (GESSI)" : "Common Equity (GESSI)"}</div><div class="val ver"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "VSOP-Klippenverlust" : "Gap vs. GESSI"}</div><div class="val"></div></div>`;
          }
          if (cliffDetail) {
            cliffDetail.textContent = isDe()
              ? "Eine diskrete 15-%-VSOP-Schwelle bei 44 Mio.\u00A0€ mindert den Gründeranteil bei 45 Mio.\u00A0€ Exit um 2,20 Mio.\u00A0€ gegenüber einem 41-Mio.-\u00A0€-Exit."
              : "A binary 15% VSOP bonus hurdle at €44M causes founder common equity to fall by −€2,200,000 when exit valuation grows from €41M to €45M; GESSI monotonic tapering eliminates the dip.";
          }
          cliffDom = {
            slider: document.getElementById("wfExitSlider"),
            valLbl: document.getElementById("wfExitVal"),
            hairline: cliffSvg.querySelector("#cliffWfHairline"),
            gessiDot: cliffSvg.querySelector("#cliffWfGessiDot"),
            dot: cliffSvg.querySelector("#cliffPrimaryDot"),
            pulseEl: null,
            metricVals: cliffMetrics ? Array.from(cliffMetrics.querySelectorAll(".val")) : [],
          };
          cliffMountKey = mountKey;
        } else {
          if (cliffDom.slider && cliffDom.slider.value !== String(wfExitM)) cliffDom.slider.value = String(wfExitM);
          if (cliffDom.valLbl) cliffDom.valLbl.textContent = fmtMio(wfExitM);
        }

        const nearPoint = (arr, targetM) => arr.reduce((a, b) => Math.abs(b.exit_m - targetM) < Math.abs(a.exit_m - targetM) ? b : a, arr[0] || { exit_m: targetM, common_cents: 0 });
        const curG = nearPoint(gPts, wfExitM);
        const curC = nearPoint(cPts, wfExitM);
        const mx = xOf(wfExitM).toFixed(1);
        const gy = yOf(curG.common_cents / 1e8).toFixed(1);
        const cy = yOf(curC.common_cents / 1e8).toFixed(1);
        if (cliffDom.hairline) {
          cliffDom.hairline.setAttribute("x1", mx);
          cliffDom.hairline.setAttribute("x2", mx);
        }
        if (cliffDom.gessiDot) {
          cliffDom.gessiDot.setAttribute("cx", mx);
          cliffDom.gessiDot.setAttribute("cy", gy);
        }
        if (cliffDom.dot) {
          cliffDom.dot.setAttribute("cx", mx);
          cliffDom.dot.setAttribute("cy", cy);
        }
        syncCliffPulse(mx, cy, doPulse, cliffDom.gessiDot);

        const gapCents = BigInt(Math.round(curC.common_cents)) - BigInt(Math.round(curG.common_cents));
        const mv = cliffDom.metricVals;
        if (mv.length >= 4) {
          mv[0].textContent = fmtMio(wfExitM);
          mv[1].textContent = fmtEurLoc(BigInt(Math.round(curC.common_cents)));
          mv[1].className = `val ${wfExitM >= 44 ? "def" : "ver"}`;
          mv[2].textContent = fmtEurLoc(BigInt(Math.round(curG.common_cents)));
          mv[3].textContent = fmtEurLoc(gapCents);
          mv[3].className = `val ${gapCents < 0n ? "def" : "ver"}`;
        }
        window.NORMVM_STATE.cliff = { mode: "waterfall", exitM: wfExitM };
        if (shouldAnnounce) {
          window.NORMVM_A11Y?.announcePolite(
            isDe()
              ? `Exit ${fmtMio(wfExitM)}, Stammanteil Binär ${fmtEurLoc(BigInt(Math.round(curC.common_cents)))}, Differenz ${fmtEurLoc(gapCents)}`
              : `Exit ${fmtMio(wfExitM)}, binary common equity ${fmtEurLoc(BigInt(Math.round(curC.common_cents)))}, gap ${fmtEurLoc(gapCents)}`,
            300
          );
        }
      }
    }

    // Direct pointer scrubbing on #cliffChartSvg plot coordinates
    if (cliffSvg) {
      let cliffDragging = false;
      const scrubCliffAt = (clientX) => {
        const rect = cliffSvg.getBoundingClientRect();
        if (!rect.width) return;
        const svgX = ((clientX - rect.left) / rect.width) * 940;
        const t = Math.max(0, Math.min(1, (svgX - 94) / (940 - 94 - 48)));
        if (cliffTab === "bkgg") {
          bkggGross = Math.max(1500, Math.min(2500, Math.round(1500 + t * 1100)));
        } else if (cliffTab === "erbstg") {
          const rawM = 26 + t * 70;
          erbstgVal = Math.max(26000000, Math.min(95000000, Math.round((rawM * 1e6) / 500000) * 500000));
        } else {
          wfExitM = Math.max(36, Math.min(50, Math.round(36 + t * 14)));
        }
        renderCliffSection();
      };
      cliffSvg.addEventListener("pointerdown", (e) => {
        cliffDragging = true;
        if (cliffSvg.setPointerCapture) { try { cliffSvg.setPointerCapture(e.pointerId); } catch (_) {} }
        scrubCliffAt(e.clientX);
      });
      cliffSvg.addEventListener("pointermove", (e) => { if (cliffDragging) scrubCliffAt(e.clientX); });
      window.addEventListener("pointerup", () => { cliffDragging = false; });
    }

    const cliffTabsAll = document.querySelectorAll("[data-cliff-tab]");
    const selectCliffTab = (b) => { cliffTab = b.getAttribute("data-cliff-tab"); renderCliffSection(false); };
    cliffTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectCliffTab(b));
    });
    if (cliffTabsAll.length) {
      window.NORMVM_A11Y?.initTablist(cliffTabsAll[0].closest("[role='tablist']"), cliffTabsAll, selectCliffTab);
    }
    document.getElementById("cliffPreBtn")?.addEventListener("click", () => {
      if (cliffTab === "bkgg") bkggGross = 2007;
      else if (cliffTab === "erbstg") erbstgVal = 89999999;
      else wfExitM = 41;
      renderCliffSection(true);
    });
    document.getElementById("cliffPlus1Btn")?.addEventListener("click", () => {
      cliffPulseAnim = true;
      if (cliffTab === "bkgg") bkggGross = 2008;
      else if (cliffTab === "erbstg") erbstgVal = 90000000;
      else wfExitM = 45;
      renderCliffSection(true);
    });

    return {
      renderCliffSection,
      handleCliffHash: (mode) => {
        if (["bkgg", "erbstg", "waterfall"].includes(mode)) cliffTab = mode;
        renderCliffSection();
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
      },
      openErbstgPr: () => {
        cliffTab = "erbstg";
        erbstgVal = 90000000;
        renderCliffSection();
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
      },
    };
  };
})();
