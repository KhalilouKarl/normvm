// Lazy-loaded Article V Renderers (Eras, GG Ring, Dependency Jenga, Readability, DNA, Vocab)
(function () {
  "use strict";
  window.NORMVM_SECTION_FACTORIES = window.NORMVM_SECTION_FACTORIES || {};
  window.NORMVM_SECTION_FACTORIES.corpus = function initCorpusSection(appCtx) {
    const {
      D, F, isDe, fmtInt, fmtPct, fmtEurWhole, esc, getCssVar, debounce,
      prefersReduced, ensureCorpusIndexes, hydrated, hydratedActs,
      loadChunk, loadChunks,
    } = appCtx;
    const syncCoreIndices = ensureCorpusIndexes;
    const syncGraphIndices = ensureCorpusIndexes;

    // =========================================================================
    // ARTICLE V: ERAS, GRUNDGESETZ RING, DEPENDENCY JENGA, LOLLIPOP READABILITY
    // =========================================================================
    let eraMetric = "statutes";
    let selEraId = "merkel";
    const eraSvg = document.getElementById("eraChartSvg");
    const eraDetail = document.getElementById("eraDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(eraDetail);

    function renderEraChart() {
      if (!eraSvg || !F?.era_scorecard) return;
      const hadEraFocus = eraSvg.contains(document.activeElement);
      const rows = F.era_scorecard;
      const key = eraMetric === "norms" ? "active_norms" : (eraMetric === "words" ? "words" : "statutes");
      const maxVal = Math.max(1, ...rows.map((r) => r[key]));
      const W = 960, padL = 215, padR = 175, rowH = 32, topY = 24;
      const plotW = W - padL - padR;
      let svg = `<text x="${W - 16}" y="15" text-anchor="end" fill="var(--caution)" font-size="11" font-weight="600" font-family="var(--mono)">${isDe() ? "Verordnungsanteil: 21,2\u00A0% (Vor 1949) → 59,7\u00A0% (Merkel)" : "Decree share: 21.2% (Pre-1949) → 59.7% (Merkel)"}</text>`;
      rows.forEach((r, idx) => {
        const y = topY + idx * rowH;
        const totW = Math.max(4, (r[key] / maxVal) * plotW);
        const gFrac = (r.gesetze || 0) / Math.max(1, r.statutes);
        const wG = totW * gFrac;
        const wV = totW - wG;
        const isSel = r.id === selEraId;
        const lblVal = eraMetric === "words"
          ? (isDe() ? `${(r.words / 1e6).toFixed(1).replace(".", ",")} Mio.` : `${(r.words / 1e6).toFixed(1)}M`)
          : fmtInt(r[key]);
        const eraAria = `${r.label}: ${lblVal}, ${fmtPct(r.verordnung_pct, 1)} ${isDe() ? "Verordnungen" : "executive decrees"}`;
        svg += `<g class="era-row" data-era-id="${esc(r.id)}" role="button" focusable="true" aria-pressed="${isSel ? "true" : "false"}" aria-label="${esc(eraAria)}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 16}" text-anchor="end" fill="${isSel ? "var(--ink)" : "var(--mute)"}" font-weight="${isSel ? "700" : "500"}" font-size="12" font-family="var(--sans)">${esc(r.label)}</text>`;
        svg += `<rect x="${padL}" y="${y + 4}" width="${wG.toFixed(1)}" height="16" fill="var(--open)" opacity="0.88" />`;
        svg += `<rect x="${(padL + wG).toFixed(1)}" y="${y + 4}" width="${wV.toFixed(1)}" height="16" fill="var(--caution)" opacity="0.82" />`;
        svg += `<text x="${(padL + totW + 8).toFixed(1)}" y="${y + 16}" fill="var(--ink-2)" font-size="11.5" font-family="var(--mono)">${lblVal} (${fmtPct(r.verordnung_pct, 1)} VO)</text>`;
        svg += `</g>`;
      });
      // Legend bottom cleanly placed inside viewBox
      svg += `<rect x="${padL}" y="290" width="11" height="10" fill="var(--open)" opacity="0.88" />`;
      svg += `<text x="${padL + 16}" y="299" fill="var(--mute)" font-size="11" font-family="var(--sans)">Gesetze</text>`;
      svg += `<rect x="${padL + 110}" y="290" width="11" height="10" fill="var(--caution)" opacity="0.82" />`;
      svg += `<text x="${padL + 126}" y="299" fill="var(--mute)" font-size="11" font-family="var(--sans)">${isDe() ? "Rechtsverordnungen" : "Rechtsverordnungen (Executive Decrees)"}</text>`;
      eraSvg.innerHTML = svg;
      eraSvg.querySelectorAll("[data-era-id]").forEach((g) => {
        g.addEventListener("click", () => { selEraId = g.getAttribute("data-era-id"); renderEraChart(); });
      });
      if (window.NormVmA11y) {
        window.NormVmA11y.bindRovingGroup(eraSvg, "g.era-row", {
          isSelected: (g) => g.getAttribute("data-era-id") === selEraId,
          restoreFocus: hadEraFocus,
          onActivate: (g) => { selEraId = g.getAttribute("data-era-id"); renderEraChart(); },
        });
      }
      const sel = rows.find((r) => r.id === selEraId) || rows[0];
      if (eraDetail && sel) {
        const normLbl = isDe() ? "Normen" : "norms";
        const wordLbl = isDe() ? "Wörter" : "words";
        const t5 = (sel.top5 || []).map((t) => `<li class="mono" style="font-size:0.79rem"><strong>${esc(t.jurabk)}</strong> (${t.year}) — ${fmtInt(t.norms)} ${normLbl} · ${fmtInt(t.words)} ${wordLbl}</li>`).join("");
        eraDetail.innerHTML = `<strong>${esc(sel.label)}</strong><br><span class="mute">${fmtInt(sel.gesetze)} Gesetze · ${fmtInt(sel.verordnungen)} Verordnungen (${fmtPct(sel.verordnung_pct, 1)} VO)</span><ul style="margin:8px 0 0 0;padding-left:18px">${t5}</ul>`;
      }
    }
    const eraMetricBtns = document.querySelectorAll("[data-era-metric]");
    eraMetricBtns.forEach((b) => {
      b.addEventListener("click", () => {
        eraMetric = b.getAttribute("data-era-metric");
        eraMetricBtns.forEach((x) => x.classList.toggle("active", x === b));
        window.NORMVM_A11Y?.setPressedGroup(eraMetricBtns, b);
        renderEraChart();
      });
    });

    // Fig 9: Living Grundgesetz Constitutional Clock
    let ggYear = 2026;
    let ggSel = "1";
    let ggPlayTimer = null;
    const ggSvg = document.getElementById("ggRingSvg");
    const ggSlider = document.getElementById("ggYearSlider");
    const ggYearLbl = document.getElementById("ggYearLabel");
    const ggPlayBtn = document.getElementById("ggPlayBtn");
    const ggMiles = document.getElementById("ggMilestones");
    const ggMBox = document.getElementById("ggMilestoneBox");
    const ggDetail = document.getElementById("ggDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(ggDetail);

    const _updateGgPlayBtn = () => {
      if (!ggPlayBtn) return;
      if (ggPlayTimer) {
        ggPlayBtn.textContent = isDe() ? "⏸ Pause" : "⏸ Pause";
        ggPlayBtn.classList.add("active");
        window.NORMVM_A11Y?.setPressed(ggPlayBtn, true);
      } else {
        ggPlayBtn.textContent = isDe() ? "▶ 1949–2026 abspielen" : "▶ Play 1949–2026";
        ggPlayBtn.classList.remove("active");
        window.NORMVM_A11Y?.setPressed(ggPlayBtn, false);
      }
    };

    function stopGgPlay() {
      if (ggPlayTimer) { clearInterval(ggPlayTimer); ggPlayTimer = null; }
      _updateGgPlayBtn();
    }

    const GG_MILESTONE_DE = {
      1949: ["Parlamentarischer Rat (146 Stammartikel)", "Ausgangsfassung vom 23.05.1949: Art. 1 (Menschenwürde) und Art. 20 (Staatsstrukturprinzipien) unter Schutz von Art. 79 Abs. 3 GG."],
      1956: ["Wehrverfassung (Art. 12a, 45a, 87a)", "Einführung von Wehrpflicht, Verteidigungsausschuss und verfassungsrechtlichem Rahmen der Bundeswehr."],
      1968: ["Notstandsverfassung (Art. 10, 11, 115a–l)", "17. Änderungsgesetz ergänzt Notstandsartikel sowie das Widerstandsrecht in Art. 20 Abs. 4 GG."],
      1990: ["Wiedervereinigung (Präambel, Art. 23, 146)", "Einigungsvertrag ändert Präambel, Art. 146 und Übergangsregelungen."],
      1993: ["Maastricht & Asylkompromiss (Art. 23, 16a)", "Neufassung des Europaartikels (Art. 23) sowie Grundrechtsänderung beim Asylrecht (Art. 16a)."],
      2006: ["Föderalismusreform I (Art. 70–74, 84)", "Bislang größte Neuordnung der Gesetzgebungszuständigkeiten zwischen Bund und Ländern (BGBl. I S. 2034)."],
      2009: ["Schuldenbremse (Art. 109, 115)", "Verfassungsrechtliche Verankerung der strukturellen Verschuldungsgrenze von 0,35 % des BIP."],
      2025: ["Sondervermögen & Verteidigungsausgaben (Art. 109, 115, 143h)", "Grundgesetzänderung vom 22.03.2025 (BGBl. I Nr. 94) mit Ausnahmen für Verteidigung und 500-Mrd.-€-Sondervermögen."],
    };

    let ggRingDom = null;
    const ggArticleByCode = new Map();
    let ggLastLang = "";
    let ggLastMilestoneKey = "";
    let ggLastDetailKey = "";

    function initGgRingDom(ring) {
      if (ggRingDom || !ggSvg || !ring) return;
      const arts = ring.articles || [];
      const N = arts.length || 201;
      const cx = 240, cy = 236, rIn = 78, rOutMax = 148, rArc = 158;

      let arcs = "";
      [
        [0.01, 0.14],
        [0.16, 0.42],
        [0.44, 0.72],
        [0.74, 0.98],
      ].forEach(([f0, f1]) => {
        const a0 = -Math.PI / 2 + f0 * 2 * Math.PI;
        const a1 = -Math.PI / 2 + f1 * 2 * Math.PI;
        const sx = cx + Math.cos(a0) * rArc, sy = cy + Math.sin(a0) * rArc;
        const ex = cx + Math.cos(a1) * rArc, ey = cy + Math.sin(a1) * rArc;
        arcs += `<path d="M${sx.toFixed(1)},${sy.toFixed(1)} A${rArc},${rArc} 0 0,1 ${ex.toFixed(1)},${ey.toFixed(1)}" fill="none" stroke="var(--rule-strong)" stroke-width="1.2" opacity="0.55" />`;
      });

      let spokes = "";
      let hits = "";
      let leaders = "";
      const meta = [];

      arts.forEach((a, i) => {
        ggArticleByCode.set(a.code, a);
        const ang = -Math.PI / 2 + (i / N) * 2 * Math.PI;
        const cosA = Math.cos(ang), sinA = Math.sin(ang);
        const lenDef = rIn + 28 + Math.min(40, (a.rev_count || 0) * 6);
        const lenRep = rIn + 20;
        const x1 = (cx + cosA * rIn).toFixed(1), y1 = (cy + sinA * rIn).toFixed(1);
        const x2Def = (cx + cosA * lenDef).toFixed(1), y2Def = (cy + sinA * lenDef).toFixed(1);
        const x2Rep = (cx + cosA * lenRep).toFixed(1), y2Rep = (cy + sinA * lenRep).toFixed(1);
        spokes += `<line data-gg-spoke="${i}" x1="${x1}" y1="${y1}" x2="${x2Def}" y2="${y2Def}" stroke="var(--abstain)" stroke-width="1.35" opacity="0.82" />`;
        const hx2 = (cx + cosA * (rOutMax + 6)).toFixed(1), hy2 = (cy + sinA * (rOutMax + 6)).toFixed(1);
        hits += `<g class="gg-spoke-hit" data-gg="${esc(a.code)}" role="button" focusable="true" aria-pressed="${a.code === ggSel ? "true" : "false"}" aria-label="${esc(a.art + " GG")}" style="cursor:pointer"><line x1="${x1}" y1="${y1}" x2="${hx2}" y2="${hy2}" stroke="transparent" stroke-width="6" /></g>`;

        if (a.code === "1" || a.code === "20" || a.code === "79" || a.code === "146") {
          let lx = cx + cosA * (rArc + 18);
          let ly = cy + sinA * (rArc + 18);
          let anc = "middle";
          if (a.code === "1") { lx = 278; ly = 34; anc = "start"; }
          else if (a.code === "146") { lx = 202; ly = 34; anc = "end"; }
          else if (a.code === "20") { lx += 10; anc = "start"; }
          else if (a.code === "79") {
            lx = cx + cosA * (rArc + 18) - 8;
            ly = Math.min(432, cy + sinA * (rArc + 18) + 6);
            anc = "end";
          }
          const txEdge = anc === "start" ? lx - 4 : (anc === "end" ? lx + 4 : lx);
          const tyEdge = ly - 3;
          leaders += `<line x1="${x2Def}" y1="${y2Def}" x2="${txEdge.toFixed(1)}" y2="${tyEdge.toFixed(1)}" stroke="${a.eternity ? "var(--verified)" : "var(--rule-strong)"}" stroke-width="1" />`;
          leaders += `<text x="${lx.toFixed(1)}" y="${ly.toFixed(1)}" text-anchor="${anc}" fill="${a.eternity ? "var(--verified)" : "var(--ink-2)"}" font-size="10.5" font-weight="700" font-family="var(--mono)">${esc(a.art)}</text>`;
        }
        meta.push({ a, x2Def, y2Def, x2Rep, y2Rep, el: null, lastStroke: "var(--abstain)", lastSw: "1.35", lastOp: "0.82", lastRep: false });
      });

      const center = `<circle cx="${cx}" cy="${cy}" r="${rIn - 8}" fill="none" stroke="var(--verified)" stroke-width="1.6" stroke-dasharray="4,3" />` +
        `<circle cx="${cx}" cy="${cy}" r="${rIn}" fill="var(--bg-elev)" stroke="var(--rule)" />` +
        `<text x="${cx}" y="${cy - 22}" text-anchor="middle" fill="var(--verified)" font-size="9.8" font-weight="700" font-family="var(--mono)">ART. 79 ABS. 3 GG</text>` +
        `<text id="ggCenterCount" x="${cx}" y="${cy + 5}" text-anchor="middle" fill="var(--ink)" font-size="21" font-weight="700" font-family="var(--serif)"></text>` +
        `<text id="ggCenterNote" x="${cx}" y="${cy + 23}" text-anchor="middle" fill="var(--mute)" font-size="9.8" font-family="var(--sans)"></text>` +
        `<text id="ggCenterSel" x="${cx}" y="${cy + 39}" text-anchor="middle" fill="var(--open)" font-size="9.4" font-weight="600" font-family="var(--mono)"></text>`;

      let legend = `<line x1="20" y1="444" x2="460" y2="444" stroke="var(--rule)" stroke-width="1" />`;
      const lgCols = ["var(--verified)", "var(--open)", "var(--defect)", "var(--abstain)"];
      lgCols.forEach((col, idx) => {
        legend += `<rect data-gg-lgr="${idx}" x="20" y="456" width="9" height="9" fill="${col}" />`;
        legend += `<text data-gg-lgt="${idx}" x="33" y="464" fill="var(--mute)" font-size="10" font-family="var(--sans)"></text>`;
      });
      legend += `<text id="ggLegendCap" x="${cx}" y="486" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)"></text>`;

      ggSvg.innerHTML = center + arcs + spokes + leaders + hits + legend;

      const spokeNodes = ggSvg.querySelectorAll("[data-gg-spoke]");
      const hitNodes = ggSvg.querySelectorAll("[data-gg]");
      for (let i = 0; i < meta.length; i++) {
        meta[i].el = spokeNodes[i];
        meta[i].hitEl = hitNodes[i] || null;
      }

      ggSvg.addEventListener("click", (e) => {
        const hit = e.target.closest("[data-gg]");
        if (!hit) return;
        ggSel = hit.getAttribute("data-gg");
        renderGgRing();
      });
      if (window.NormVmA11y) {
        window.NormVmA11y.bindRovingGroup(ggSvg, "[data-gg]", {
          pageStep: 10,
          isSelected: (el) => el.getAttribute("data-gg") === ggSel,
          onActivate: (el) => { ggSel = el.getAttribute("data-gg"); renderGgRing(); },
        });
      }

      ggRingDom = {
        N,
        spokes: meta,
        countEl: ggSvg.querySelector("#ggCenterCount"),
        noteEl: ggSvg.querySelector("#ggCenterNote"),
        selEl: ggSvg.querySelector("#ggCenterSel"),
        lgRects: Array.from(ggSvg.querySelectorAll("[data-gg-lgr]")),
        lgTexts: Array.from(ggSvg.querySelectorAll("[data-gg-lgt]")),
        lgCap: ggSvg.querySelector("#ggLegendCap"),
      };
    }

    function renderGgRing() {
      const ring = F?.grundgesetz_ring;
      if (!ggSvg || !ring) return;
      initGgRingDom(ring);
      if (!ggRingDom) return;

      const { N, spokes, countEl, noteEl, selEl, lgRects, lgTexts, lgCap } = ggRingDom;
      let untouched = 0, amended = 0, repealedShown = 0;

      for (let i = 0; i < spokes.length; i++) {
        const s = spokes[i];
        const a = s.a;
        const modBy = a.mod_years && a.mod_years.some((y) => y <= ggYear);
        const modExact = Boolean(ggPlayTimer) && ((a.mod_years && a.mod_years.includes(ggYear)) || a.first_mod_year === ggYear);
        const isRepealed = a.origin === "repealed" && (!a.first_mod_year || a.first_mod_year <= ggYear);
        const touched = !a.untouched && (a.first_mod_year ? a.first_mod_year <= ggYear : (ggYear >= 1990 && a.rev_count > 0));
        if (isRepealed) repealedShown++;
        else if (touched || modBy) amended++;
        else untouched++;

        const stroke = modExact ? "var(--caution)" : (a.eternity ? "var(--verified)" : (isRepealed ? "var(--defect)" : (touched || modBy ? "var(--open)" : "var(--abstain)")));
        const sw = String(a.code === ggSel ? 3.4 : (modExact ? 2.8 : (a.eternity ? 2.4 : 1.35)));
        const op = (a.eternity || a.code === ggSel || modExact || isRepealed) ? "1" : "0.82";

        if (isRepealed !== s.lastRep) {
          s.el.setAttribute("x2", isRepealed ? s.x2Rep : s.x2Def);
          s.el.setAttribute("y2", isRepealed ? s.y2Rep : s.y2Def);
          s.lastRep = isRepealed;
        }
        if (stroke !== s.lastStroke) {
          s.el.setAttribute("stroke", stroke);
          s.lastStroke = stroke;
        }
        if (sw !== s.lastSw) {
          s.el.setAttribute("stroke-width", sw);
          s.lastSw = sw;
        }
        if (op !== s.lastOp) {
          s.el.setAttribute("opacity", op);
          s.lastOp = op;
        }
        const isSel = a.code === ggSel;
        if (isSel !== s.lastPressed) {
          if (s.hitEl) s.hitEl.setAttribute("aria-pressed", isSel ? "true" : "false");
          s.lastPressed = isSel;
        }
      }

      const selArt = ggArticleByCode.get(ggSel) || (ring.articles && ring.articles[0]);
      const secShort = selArt ? String(selArt.section || "").slice(0, 26) : "";
      const baseNote = ggYear >= 1976
        ? (isDe() ? `XML ≥ 1976 · ${repealedShown} aufgehoben` : `XML ≥ 1976 · ${repealedShown} repealed`)
        : (isDe() ? `Stand ${ggYear}` : `As of ${ggYear}`);

      if (countEl) countEl.textContent = `${untouched} / ${N}`;
      if (noteEl) noteEl.textContent = baseNote;
      if (selEl) selEl.textContent = `${selArt ? selArt.art : "Art 1"}: ${secShort}`;

      if (ggLastLang !== (isDe() ? "de" : "en")) {
        ggLastLang = isDe() ? "de" : "en";
        const lgItems = isDe()
          ? [[20, "Art. 79 III"], [118, "Geändert/Neu"], [236, "Aufgehoben"], [342, "Unverändert (XML ≥ 76)"]]
          : [[20, "Art. 79 III"], [118, "Amended/New"], [236, "Repealed"], [332, "Unchanged (XML ≥ 76)"]];
        lgItems.forEach(([lx, lbl], idx) => {
          if (lgRects[idx]) lgRects[idx].setAttribute("x", String(lx));
          if (lgTexts[idx]) {
            lgTexts[idx].setAttribute("x", String(lx + 13));
            lgTexts[idx].textContent = lbl;
          }
        });
        if (lgCap) lgCap.textContent = isDe() ? "Strichlänge = Änderungshäufigkeit je Vorschrift" : "Spoke height = revision count per constitutional provision";
      }

      if (ggYearLbl) ggYearLbl.textContent = String(ggYear);
      if (ggSlider && ggSlider.value !== String(ggYear)) ggSlider.value = String(ggYear);
      if (ggMiles) {
        const ggBtns = ggMiles.querySelectorAll("[data-ggy]");
        let activeGgBtn = null;
        ggBtns.forEach((b) => {
          const isAct = Number(b.getAttribute("data-ggy")) === ggYear;
          b.classList.toggle("active", isAct);
          if (isAct) activeGgBtn = b;
        });
        window.NORMVM_A11Y?.setPressedGroup(ggBtns, activeGgBtn);
      }
      if (ggMBox && ring.milestones) {
        const ms = [...ring.milestones].reverse().find((m) => m.year <= ggYear) || ring.milestones[0];
        const mKey = `${ms.year}:${isDe() ? "de" : "en"}`;
        if (mKey !== ggLastMilestoneKey) {
          ggLastMilestoneKey = mKey;
          const dePair = isDe() ? GG_MILESTONE_DE[ms.year] : null;
          const mLbl = dePair ? dePair[0] : ms.label;
          const mNote = dePair ? dePair[1] : ms.note;
          ggMBox.innerHTML = `<strong>${ms.year} · ${esc(mLbl)}</strong><br><span class="mute">${esc(mNote)}</span>`;
        }
      }
      if (selArt && ggDetail) {
        const dKey = `${selArt.code}:${isDe() ? "de" : "en"}`;
        if (dKey !== ggLastDetailKey) {
          ggLastDetailKey = dKey;
          const cleanBody = String(selArt.excerpt || "").replace(/([.!?:;])\((\d+)\)/g, "$1 ($2)");
          const trail = cleanBody.length >= 990 ? "…" : "";
          ggDetail.innerHTML = `<strong>${esc(selArt.art)} GG</strong> (${esc(selArt.section)}) · <span class="mono">${selArt.words} ${isDe() ? "Wörter" : "words"}</span><blockquote class="statute-quote">${esc(cleanBody)}${trail}</blockquote>`;
        }
      }
      _updateGgPlayBtn();
    }
    let ggMilesReady = false;
    function ensureGgMilestones() {
      if (ggMilesReady || !ggMiles || !F?.grundgesetz_ring?.milestones) return;
      ggMilesReady = true;
      ggMiles.innerHTML = F.grundgesetz_ring.milestones.map((m) => `<button type="button" class="ed-btn ${m.year === 2025 ? "active" : ""}" aria-pressed="${m.year === 2025 ? "true" : "false"}" data-ggy="${m.year}">${m.year}</button>`).join("");
      ggMiles.querySelectorAll("[data-ggy]").forEach((b) => {
        b.addEventListener("click", () => { stopGgPlay(); ggYear = Number(b.getAttribute("data-ggy")); renderGgRing(); });
      });
    }
    const ensureGgMiles = ensureGgMilestones;
    ggSlider?.addEventListener("input", (e) => { stopGgPlay(); ggYear = Number(e.target.value); renderGgRing(); });
    ggPlayBtn?.addEventListener("click", () => {
      if (ggPlayTimer) { stopGgPlay(); renderGgRing(); return; }
      if (prefersReduced()) {
        const ys = (F?.grundgesetz_ring?.milestones || []).map((m) => m.year).concat([2026]);
        const nxt = ys.find((y) => y > ggYear) ?? 1949;
        ggYear = nxt;
        renderGgRing();
        return;
      }
      if (ggYear >= 2026) ggYear = 1949;
      ggPlayTimer = setInterval(() => {
        ggYear++;
        if (ggYear >= 2026) {
          ggYear = 2026;
          stopGgPlay();
        }
        renderGgRing();
      }, 85);
      renderGgRing();
    });

    // Fig 10: Dual-Mode 2.5D Isometric Architectural Legal Jenga Tower
    // Mode A (default): Paragraph-by-Paragraph (§) within 10 Flagship Federal Laws
    // Mode B: Macro Dependency Tower across all 6,153 Federal Statutes
    const jengaCanvas = document.getElementById("jengaCanvas");
    const jengaModeParaBtn = document.getElementById("jengaModePara");
    const jengaModeLawsBtn = document.getElementById("jengaModeLaws");
    const jengaLawPills = document.getElementById("jengaLawPills");
    const jengaLawPresetsWrap = document.getElementById("jengaLawPresetsWrap");
    const jengaPresets = document.getElementById("jengaPresets");
    const jengaSearch = document.getElementById("jengaSearch");
    const jengaResetBtn = document.getElementById("jengaResetBtn");
    const jengaLegendLine = document.getElementById("jengaLegendLine");
    const jengaMetrics = document.getElementById("jengaMetrics");
    const jengaParaExcerpt = document.getElementById("jengaParaExcerpt");
    const jengaCallersLbl = document.getElementById("jengaCallersLbl");
    const jengaTopCallers = document.getElementById("jengaTopCallers");
    if (window.NormVmA11y) {
      window.NormVmA11y.bindLiveReadout(jengaLegendLine);
      window.NormVmA11y.bindLiveReadout(jengaParaExcerpt);
    }

    let paraLaws = [];
    const paraLawBySlug = new Map();
    const paraLawByJurabkLower = new Map();
    let jengaGraphReady = false;
    let revAdj = {};
    let inDegRanked = [];

    let jengaMode = "para";
    let jengaLawSlug = "bgb";
    let jengaParaPos = 0;
    let jengaSelIdx = 0;

    function ensureJengaGraph() {
      if (jengaGraphReady) return;
      ensureCorpusIndexes();
      if (!appCtx.indices.fullStatRows.length && !D.paragraph_jenga?.laws?.length) return;
      jengaGraphReady = true;
      paraLaws = Array.isArray(D.paragraph_jenga?.laws) ? D.paragraph_jenga.laws : [];
      paraLawBySlug.clear();
      paraLawByJurabkLower.clear();
      paraLaws.forEach((l) => {
        paraLawBySlug.set(l.slug, l);
        paraLawByJurabkLower.set(String(l.jurabk || "").toLowerCase(), l);
        (l.stones || []).forEach((s) => {
          const el = String(s.enbez || "").toLowerCase();
          s._enbezLower = el;
          s._enbezNorm = el.replace(/^[§\s]+/, "");
          s._searchText = `${el}\0${String(s.titel || "").toLowerCase()}\0${String(s.excerpt || "").toLowerCase()}`;
        });
      });
      jengaMode = paraLaws.length ? "para" : "laws";
      jengaLawSlug = paraLawBySlug.get("bgb")?.slug || paraLaws[0]?.slug || "bgb";
      jengaParaPos = getDefaultParaPos(getActiveParaLaw());
      revAdj = {};
      (F?.compact_6153?.edges || []).forEach(([src, tgt]) => {
        if (!revAdj[tgt]) revAdj[tgt] = [];
        revAdj[tgt].push(src);
      });
      jengaSelIdx = appCtx.indices.statIdxBySlug.has("bgb") ? appCtx.indices.statIdxBySlug.get("bgb") : 0;
      // Precompute descending in-degree index list for 54-stone macro statutory tower
      inDegRanked = appCtx.indices.fullStatRows
        .map((r, i) => ({ i, in_deg: r.in_deg || 0, active_norms: r.active_norms || 0 }))
        .sort((a, b) => b.in_deg - a.in_deg || b.active_norms - a.active_norms)
        .map((x) => x.i);
    }
    const syncJengaIndices = ensureJengaGraph;

    let jengaAnimT = 1.0;
    let jengaIsIntact = false;
    let jengaAnimRaf = 0;
    let jengaHoverSlot = -1;
    let jengaKeyFocused = false;
    let jengaCursor = null;
    let jengaHitPolys = [];
    let jengaLastBlast = { mode: jengaMode, h1: new Set(), h2: new Set() };

    function getActiveParaLaw() {
      return paraLawBySlug.get(jengaLawSlug) || paraLaws[0] || null;
    }

    function computeLawBlast(rootIdx) {
      const h1 = new Set(revAdj[rootIdx] || []);
      h1.delete(rootIdx);
      const h2 = new Set();
      h1.forEach((n1) => {
        (revAdj[n1] || []).forEach((n2) => {
          if (n2 !== rootIdx && !h1.has(n2)) h2.add(n2);
        });
      });
      return { h1, h2 };
    }

    function computeParaBlast(law, pos) {
      const stones = law?.stones || [];
      const st = stones[pos];
      const idxToPos = new Map();
      stones.forEach((s, i) => idxToPos.set(s.idx != null ? s.idx : i, i));
      const h1 = new Set();
      const h2 = new Set();
      if (!st) return { h1, h2 };
      (st.intra_1st || []).forEach((id) => {
        const p = idxToPos.get(id);
        if (p != null && p !== pos) h1.add(p);
      });
      (st.intra_2nd || []).forEach((id) => {
        const p = idxToPos.get(id);
        if (p != null && p !== pos && !h1.has(p)) h2.add(p);
      });
      h1.forEach((p1) => {
        const s1 = stones[p1];
        (s1?.intra_1st || []).forEach((id2) => {
          const p2 = idxToPos.get(id2);
          if (p2 != null && p2 !== pos && !h1.has(p2)) h2.add(p2);
        });
      });
      return { h1, h2 };
    }

    function getDefaultParaPos(law) {
      const stones = law?.stones || [];
      const limit = Math.min(36, stones.length);
      let bestPos = 0;
      let bestTower = 0;
      let bestH1 = 0;
      let bestTotal = -1;
      for (let i = 0; i < limit; i++) {
        const { h1, h2 } = computeParaBlast(law, i);
        const tower = h1.size + h2.size;
        if (tower <= 0) continue;
        const total = (stones[i]?.intra_1st_total || 0) + (stones[i]?.intra_2nd_total || 0);
        if (
          tower > bestTower ||
          (tower === bestTower && h1.size > bestH1) ||
          (tower === bestTower && h1.size === bestH1 && total > bestTotal)
        ) {
          bestPos = i;
          bestTower = tower;
          bestH1 = h1.size;
          bestTotal = total;
        }
      }
      return bestPos;
    }

    function buildTowerSlotsLaws(targetIdx) {
      const top54 = inDegRanked.slice(0, 54);
      if (!top54.includes(targetIdx)) {
        const targetDeg = appCtx.indices.fullStatRows[targetIdx]?.in_deg || 0;
        let insertPos = top54.findIndex((idx) => (appCtx.indices.fullStatRows[idx]?.in_deg || 0) <= targetDeg);
        if (insertPos < 0) insertPos = 53;
        top54[insertPos] = targetIdx;
      }
      if (top54.length >= 3) {
        const b0 = top54[0], b2 = top54[2];
        top54[0] = b2;
        top54[2] = b0;
      }
      return top54;
    }

    function buildTowerSlotsPara(law) {
      const n = Math.min(36, (law?.stones || []).length);
      const slots = [];
      for (let i = 0; i < n; i++) slots.push(i);
      if (slots.length >= 3) {
        const b0 = slots[0], b2 = slots[2];
        slots[0] = b2;
        slots[2] = b0;
      }
      return slots;
    }

    function easeOutCubic(x) { const t = Math.max(0, Math.min(1, x)); return 1 - Math.pow(1 - t, 3); }
    function easeOutBack(x) {
      const t = Math.max(0, Math.min(1, x));
      const c1 = 1.70158, c3 = c1 + 1;
      return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2);
    }
    function pointInPoly(px, py, pts) {
      let inside = false;
      for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
        const xi = pts[i].x, yi = pts[i].y, xj = pts[j].x, yj = pts[j].y;
        const intersect = ((yi > py) !== (yj > py)) && (px < ((xj - xi) * (py - yi)) / ((yj - yi) || 1e-6) + xi);
        if (intersect) inside = !inside;
      }
      return inside;
    }

    function drawJengaCanvas(h1, h2, measuredWidth) {
      if (!jengaCanvas) return;
      ensureJengaGraph();
      const isPara = jengaMode === "para" && paraLaws.length > 0;
      const curLaw = isPara ? getActiveParaLaw() : null;
      jengaLastBlast = { mode: jengaMode, h1, h2 };

      const isLightbox = Boolean(jengaCanvas.closest("#chartLightboxBody"));
      const rawW = (typeof measuredWidth === "number" && measuredWidth > 0)
        ? measuredWidth
        : jengaCanvas.getBoundingClientRect().width;
      const cssW = Math.max(320, Math.round(rawW || (isLightbox ? 1160 : 1080)));
      const isNarrow = cssW < 720;
      const cssH = isLightbox ? 640 : (isNarrow ? 590 : 540);
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      jengaCanvas.width = cssW * dpr;
      jengaCanvas.height = cssH * dpr;
      jengaCanvas.style.height = cssH + "px";
      const ctx = jengaCanvas.getContext("2d");
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const isDark = document.documentElement.getAttribute("data-theme") === "dark";
      const bg = getCssVar("--bg-elev");
      const cRule = getCssVar("--rule");
      const cMute = getCssVar("--mute");
      const cInk = getCssVar("--ink");
      const cDef = getCssVar("--defect");
      const cCau = getCssVar("--caution");
      const cOk = getCssVar("--ok") || (isDark ? "#4EA87E" : "#1F6E4A");
      const cOpen = getCssVar("--open") || (isDark ? "#66A3C2" : "#245B7A");
      const cBase = getCssVar("--bg-inset");

      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const towerW = isNarrow ? cssW : Math.round(cssW * 0.55);
      const panelX = isNarrow ? 16 : towerW + 18;
      const panelY = isNarrow ? (isLightbox ? 380 : 356) : 22;
      const panelW = isNarrow ? cssW - 32 : cssW - panelX - 18;
      const panelH = isNarrow ? (cssH - panelY - 12) : (cssH - 44);

      if (!isNarrow) {
        ctx.strokeStyle = cRule;
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(towerW + 4, 18);
        ctx.lineTo(towerW + 4, cssH - 18);
        ctx.stroke();
      } else {
        ctx.strokeStyle = cRule;
        ctx.beginPath();
        ctx.moveTo(16, panelY - 10);
        ctx.lineTo(cssW - 16, panelY - 10);
        ctx.stroke();
      }

      const towerSlots = isPara ? buildTowerSlotsPara(curLaw) : buildTowerSlotsLaws(jengaSelIdx);
      const numTiers = Math.max(1, Math.ceil(towerSlots.length / 3));

      // Tower isometric projection constants bounded cleanly inside canvas margins
      const cx = isNarrow ? cssW * 0.47 : towerW * 0.45;
      const U = isNarrow
        ? Math.min(isPara ? 34 : 31, (cssW - 56) / 8.8)
        : Math.min(isLightbox ? (isPara ? 50 : 45) : (isPara ? 43 : 39), (towerW - 92) / 8.6);
      const tierH = isNarrow
        ? (isPara ? 15.5 : 10.6)
        : (isLightbox ? (isPara ? 26.5 : 19.5) : (isPara ? 22.5 : 16.5));
      const baseY = isNarrow ? (isLightbox ? 292 : 254) : (isLightbox ? 520 : 436);

      const proj = (u, v, z) => ({
        x: cx + ((u - 1.5) - (v - 1.5)) * U * 0.90,
        y: baseY + ((u - 1.5) + (v - 1.5)) * U * 0.42 - z * tierH,
      });

      // Architectural tower plinth shadow
      ctx.save();
      const s0 = proj(-0.2, -0.2, 0), s1 = proj(3.2, -0.2, 0), s2 = proj(3.2, 3.2, 0), s3 = proj(-0.2, 3.2, 0);
      ctx.beginPath();
      ctx.moveTo(s0.x, s0.y); ctx.lineTo(s1.x, s1.y); ctx.lineTo(s2.x, s2.y); ctx.lineTo(s3.x, s3.y);
      ctx.closePath();
      ctx.fillStyle = isDark ? "rgba(0,0,0,0.34)" : "rgba(26,25,22,0.06)";
      ctx.fill();
      ctx.restore();

      const tGlobal = jengaIsIntact ? 0 : jengaAnimT;
      const pPull = easeOutCubic(Math.min(1, tGlobal / 0.42));

      const pal = isDark
        ? {
            stone: ["#2E2B27", "#24211E", "#1C1A17"],
            pulled: ["#EDE7DC", "#DAD2C4", "#C2B9A9"],
            h1: ["#DF7570", "#BD5450", "#913B38"],
            h2: ["#E2B565", "#C08E3B", "#936A24"],
            stroke: "rgba(255,255,255,0.14)",
            pulledText: "#161513",
            faceText: "#EDE7DC",
            stoneText: "#A69E92",
          }
        : {
            stone: ["#EFEAE0", "#DFD8CA", "#CFC7B6"],
            pulled: ["#2C2A25", "#1C1B18", "#10100E"],
            h1: ["#BD4243", "#9E2A2B", "#7A1D1E"],
            h2: ["#D4A148", "#B3761F", "#8A5812"],
            stroke: "rgba(26,25,22,0.22)",
            pulledText: "#FAF8F3",
            faceText: "#FAF8F3",
            stoneText: "#5C564D",
          };

      const selTarget = isPara ? jengaParaPos : jengaSelIdx;
      const blocks = [];
      for (let slot = 0; slot < towerSlots.length; slot++) {
        const itemIdx = towerSlots[slot];
        const tier = Math.floor(slot / 3);
        const lane = slot % 3;
        const alongU = tier % 2 === 0;
        const g = 0.045;
        const zh = 0.88;
        const u0 = alongU ? g : lane + g;
        const u1 = alongU ? 3.0 - g : lane + 1.0 - g;
        const v0 = alongU ? lane + g : g;
        const v1 = alongU ? lane + 1.0 - g : 3.0 - g;
        const z0 = tier;
        const z1 = tier + zh;

        const isPulled = !jengaIsIntact && itemIdx === selTarget;
        const isH1 = !jengaIsIntact && h1.has(itemIdx);
        const isH2 = !jengaIsIntact && h2.has(itemIdx);
        const isHov = jengaHoverSlot === slot;

        let du = 0, dv = 0, dz = 0, tiltRad = 0;
        if (isPulled) {
          const slide = 2.22 * pPull;
          if (alongU) du += slide; else dv += slide;
          dz += 0.14 * Math.sin(Math.min(1, tGlobal * 2.2) * Math.PI);
        } else if (isH1) {
          const delay = 0.12 + (tier / numTiers) * 0.28;
          const q = easeOutBack(Math.max(0, Math.min(1, (tGlobal - delay) / 0.56)));
          const dir = lane === 0 ? -1 : 1;
          tiltRad = dir * (0.09 + (tier % 3) * 0.045) * q;
          if (alongU) dv += dir * 0.22 * q; else du += dir * 0.22 * q;
          dz -= 0.06 * q;
        } else if (isH2) {
          const delay = 0.24 + (tier / numTiers) * 0.32;
          const q = easeOutCubic(Math.max(0, Math.min(1, (tGlobal - delay) / 0.55)));
          const dir = (tier + lane) % 2 === 0 ? 1 : -1;
          tiltRad = dir * 0.055 * q;
          if (alongU) dv += dir * 0.09 * q; else du += dir * 0.09 * q;
        }
        if (isHov && !isPulled) {
          if (alongU) du += 0.26; else dv += 0.26;
          dz += 0.06;
        }

        const uc = (u0 + u1) * 0.5, vc = (v0 + v1) * 0.5, zc = (z0 + z1) * 0.5;
        const rotV = (u, v, z) => {
          let lu = u - uc, lv = v - vc, lz = (z - zc) * (tierH / U);
          if (tiltRad !== 0) {
            const ct = Math.cos(tiltRad), st = Math.sin(tiltRad);
            if (alongU) {
              const nv = lv * ct - lz * st;
              const nz = lv * st + lz * ct;
              lv = nv; lz = nz;
            } else {
              const nu = lu * ct - lz * st;
              const nz = lu * st + lz * ct;
              lu = nu; lz = nz;
            }
          }
          return proj(uc + lu + du, vc + lv + dv, zc + lz * (U / tierH) + dz);
        };

        const p001 = rotV(u0, v0, z1), p101 = rotV(u1, v0, z1), p111 = rotV(u1, v1, z1), p011 = rotV(u0, v1, z1);
        const p100 = rotV(u1, v0, z0), p110 = rotV(u1, v1, z0), p010 = rotV(u0, v1, z0);

        const paraStone = isPara ? curLaw?.stones[itemIdx] : null;
        const lawRow = !isPara ? appCtx.indices.fullStatRows[itemIdx] : null;
        const labelText = isPara ? (paraStone?.enbez || `§ ${itemIdx + 1}`) : (lawRow?.jurabk || "");

        blocks.push({
          slot, itemIdx, tier, lane, alongU, isPulled, isH1, isH2, isHov,
          depthKey: tier * 100 + uc + vc + (isPulled ? 12 : 0),
          topPoly: [p001, p101, p111, p011],
          rightPoly: [p101, p111, p110, p100],
          leftPoly: [p011, p111, p110, p010],
          u0, u1, v0, v1, z0, z1,
          center2d: proj(uc + du, vc + dv, zc + dz),
          labelText,
          verified: Boolean(isPara ? paraStone?.verified : false),
        });
      }
      blocks.sort((a, b) => a.depthKey - b.depthKey);

      jengaHitPolys = [];
      blocks.forEach((b) => {
        if (b.isPulled && pPull > 0.05) {
          const sv0 = proj(b.u0, b.v0, b.z1), sv1 = proj(b.u1, b.v0, b.z1), sv2 = proj(b.u1, b.v1, b.z1), sv3 = proj(b.u0, b.v1, b.z1);
          const sv1b = proj(b.u1, b.v0, b.z0), sv2b = proj(b.u1, b.v1, b.z0), sv3b = proj(b.u0, b.v1, b.z0);
          ctx.save();
          ctx.fillStyle = isDark ? "rgba(0,0,0,0.72)" : "rgba(26,25,22,0.34)";
          const rimPolys = [
            [sv0, sv1, sv2, sv3],
            [sv1, sv2, sv2b, sv1b],
            [sv3, sv2, sv2b, sv3b],
          ];
          rimPolys.forEach((poly, idx) => {
            ctx.beginPath();
            ctx.moveTo(poly[0].x, poly[0].y);
            for (let k = 1; k < poly.length; k++) ctx.lineTo(poly[k].x, poly[k].y);
            ctx.closePath();
            ctx.fill();
            if (idx === 0 || idx === 2) {
              ctx.save();
              ctx.setLineDash([3, 2]);
              ctx.strokeStyle = isDark ? "rgba(244,240,234,0.42)" : "rgba(26,25,22,0.42)";
              ctx.lineWidth = 1;
              ctx.stroke();
              ctx.restore();
            }
          });
          ctx.restore();
        }

        const cSet = b.isPulled ? pal.pulled : (b.isH1 ? pal.h1 : (b.isH2 ? pal.h2 : pal.stone));
        const faces = [
          { poly: b.leftPoly, fill: cSet[1] },
          { poly: b.rightPoly, fill: cSet[2] },
          { poly: b.topPoly, fill: cSet[0] },
        ];
        faces.forEach((f) => {
          ctx.beginPath();
          ctx.moveTo(f.poly[0].x, f.poly[0].y);
          for (let k = 1; k < f.poly.length; k++) ctx.lineTo(f.poly[k].x, f.poly[k].y);
          ctx.closePath();
          ctx.fillStyle = f.fill;
          ctx.fill();
          ctx.strokeStyle = b.isHov ? cInk : pal.stroke;
          ctx.lineWidth = b.isHov ? 1.6 : 0.85;
          ctx.stroke();
        });

        const showFaceLabel = b.isPulled || b.isHov || (b.lane === 2 && (isPara || b.tier % 2 === 0)) || b.tier === numTiers - 1;
        if (showFaceLabel) {
          const longFace = b.alongU ? b.leftPoly : b.rightPoly;
          const mx = (longFace[0].x + longFace[2].x) * 0.5;
          const my = (longFace[0].y + longFace[2].y) * 0.5;
          const dx = longFace[1].x - longFace[0].x, dy = longFace[1].y - longFace[0].y;
          const segLen = Math.hypot(dx, dy);
          let ang = Math.atan2(dy, dx);
          if (ang > Math.PI / 2) ang -= Math.PI;
          else if (ang < -Math.PI / 2) ang += Math.PI;
          ctx.save();
          const fontPx = isPara ? (b.isPulled ? 11 : 10) : (b.isPulled ? 10 : 8.5);
          ctx.font = `${b.isPulled ? "700" : "600"} ${fontPx}px ui-monospace, monospace`;
          const lbl = b.labelText.slice(0, isPara ? 11 : 7);
          const lblW = ctx.measureText(lbl).width;
          const dotPad = b.verified ? 11 : 0;
          if (segLen > 24 && lblW + dotPad <= segLen - 10) {
            ctx.translate(mx, my);
            ctx.rotate(ang);
            if (b.verified) {
              ctx.beginPath();
              ctx.arc(-lblW * 0.5 - 5.5, 0.2, 2.8, 0, Math.PI * 2);
              ctx.fillStyle = cOk;
              ctx.fill();
              ctx.strokeStyle = isDark ? "rgba(0,0,0,0.45)" : "rgba(255,255,255,0.72)";
              ctx.lineWidth = 0.8;
              ctx.stroke();
            }
            ctx.fillStyle = b.isPulled ? pal.pulledText : ((b.isH1 || b.isH2) ? pal.faceText : pal.stoneText);
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            ctx.fillText(lbl, b.verified ? 4 : 0, 0.5);
          }
          ctx.restore();
        }

        jengaHitPolys.unshift({
          slot: b.slot,
          itemIdx: b.itemIdx,
          polys: [b.topPoly, b.rightPoly, b.leftPoly],
        });
      });

      // Upward curved dependency arcs from hovered stone to visible 1st-order dependent blocks above
      if (jengaHoverSlot >= 0) {
        const hb = blocks.find((b) => b.slot === jengaHoverSlot);
        if (hb) {
          if (jengaKeyFocused) {
            const focusRing = getCssVar("--focus-ring") || cInk;
            const focusHalo = getCssVar("--focus-ring-halo") || (isDark ? "#151412" : "#FAF8F3");
            const strokePoly = (pts, strokeStyle, lineWidth) => {
              if (!pts || !pts.length) return;
              ctx.beginPath();
              ctx.moveTo(pts[0].x, pts[0].y);
              for (let pi = 1; pi < pts.length; pi++) ctx.lineTo(pts[pi].x, pts[pi].y);
              ctx.closePath();
              ctx.strokeStyle = strokeStyle;
              ctx.lineWidth = lineWidth;
              ctx.stroke();
            };
            ctx.save();
            [hb.topPoly, hb.rightPoly, hb.leftPoly].forEach((pl) => {
              strokePoly(pl, focusHalo, 5.0);
              strokePoly(pl, focusRing, 2.6);
            });
            ctx.restore();
          }
          const hovBlast = isPara ? computeParaBlast(curLaw, hb.itemIdx).h1 : new Set(revAdj[hb.itemIdx] || []);
          const deps = blocks.filter((b) => hovBlast.has(b.itemIdx) && b.tier > hb.tier).slice(0, 7);
          ctx.save();
          ctx.strokeStyle = cDef;
          ctx.lineWidth = 1.45;
          ctx.globalAlpha = 0.78;
          deps.forEach((db) => {
            const midX = (hb.center2d.x + db.center2d.x) * 0.5 - 24;
            const midY = Math.min(hb.center2d.y, db.center2d.y) - 14;
            ctx.beginPath();
            ctx.moveTo(hb.center2d.x, hb.center2d.y);
            ctx.quadraticCurveTo(midX, midY, db.center2d.x, db.center2d.y);
            ctx.stroke();
          });
          ctx.restore();
        }
      }

      // Architectural callout pill next to pulled stone
      const pulledB = blocks.find((b) => b.isPulled);
      if (pulledB && pPull > 0.15) {
        const prefix = isPara && curLaw ? `${curLaw.jurabk} ` : "";
        const tag = `${isDe() ? "GEZOGEN" : "PULLED"}: ${prefix}${pulledB.labelText}`;
        ctx.font = "700 10.5px ui-monospace, monospace";
        const tw = ctx.measureText(tag).width + 14;
        const px = Math.min(towerW - tw - 8, Math.max(12, pulledB.center2d.x + 28));
        const py = Math.min(isNarrow ? panelY - 26 : cssH - 22, pulledB.center2d.y + 18);
        ctx.fillStyle = isDark ? "#EAE5DB" : "#1C1B18";
        ctx.fillRect(px, py - 11, tw, 20);
        ctx.fillStyle = isDark ? "#161513" : "#FAF8F3";
        ctx.fillText(tag, px + 7, py + 2.5);
      }

      // Hover tooltip near upper-left corner of tower stage
      if (jengaHoverSlot >= 0) {
        const hb = blocks.find((b) => b.slot === jengaHoverSlot);
        if (hb) {
          let tip = "";
          if (isPara && curLaw) {
            const hs = curLaw.stones[hb.itemIdx];
            if (hs) {
              const vTag = hs.verified ? " · Lean 4 ✓" : "";
              tip = isDe()
                ? `${curLaw.jurabk} ${hs.enbez} · ${fmtInt(hs.intra_1st_total)} dir. Aufrufer · ${fmtInt(hs.ext_laws_count)} Fremdgesetze${vTag}`
                : `${curLaw.jurabk} ${hs.enbez} · ${fmtInt(hs.intra_1st_total)} direct callers · ${fmtInt(hs.ext_laws_count)} ext. laws${vTag}`;
            }
          } else {
            const hr = appCtx.indices.fullStatRows[hb.itemIdx];
            if (hr) {
              tip = isDe()
                ? `${hr.jurabk} · ${fmtInt(hr.in_deg)} direkte Aufrufer · Klicken zum Ziehen`
                : `${hr.jurabk} · ${fmtInt(hr.in_deg)} direct callers · Click to pull`;
            }
          }
          if (tip) {
            ctx.font = "600 11px ui-sans-serif, system-ui, sans-serif";
            const tw = Math.min(towerW - 24, ctx.measureText(tip).width + 18);
            ctx.fillStyle = isDark ? "rgba(28,26,23,0.94)" : "rgba(250,248,243,0.95)";
            ctx.strokeStyle = cInk;
            ctx.lineWidth = 1;
            ctx.fillRect(12, 12, tw, 24);
            ctx.strokeRect(12, 12, tw, 24);
            ctx.fillStyle = cInk;
            ctx.fillText(tip, 21, 27.5, tw - 16);
          }
        }
      }

      // Right Panel: Impact Summary + Proportion Bars + Matrix Grid
      const fracAnim = jengaIsIntact ? 0 : easeOutCubic(jengaAnimT);

      if (isPara && curLaw) {
        const stones = curLaw.stones || [];
        const st = stones[jengaParaPos] || stones[0];
        const totalTower = Math.max(1, stones.length);
        const normDenom = Math.max(totalTower, curLaw.active_norms || totalTower);

        ctx.font = "700 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(
          jengaIsIntact
            ? (isDe() ? `${curLaw.jurabk} INTAKT · §-STEIN ANKLICKEN` : `${curLaw.jurabk} INTACT · CLICK ANY § STONE`)
            : (isDe() ? `${curLaw.jurabk} · INNERGESETZLICHE ABHÄNGIGKEITS-KASKADE` : `${curLaw.jurabk} · INTRA-STATUTE CASCADE RADIUS`),
          panelX, panelY + 8, panelW
        );
        ctx.font = "700 19px Georgia, serif";
        ctx.fillStyle = cInk;
        const vMark = st?.verified ? " · Lean 4 ✓" : "";
        const headStr = jengaIsIntact
          ? `${curLaw.jurabk}: ${fmtInt(curLaw.active_norms)} ${isDe() ? "Normen" : "Norms"}`
          : `${st?.enbez || "§"} ${isDe() ? "gezogen" : "Pulled"}${vMark}`;
        ctx.fillText(headStr, panelX, panelY + 32, panelW);

        if (st?.titel) {
          ctx.font = "400 12px ui-sans-serif, system-ui, sans-serif";
          ctx.fillStyle = cMute;
          ctx.fillText(st.titel, panelX, panelY + 50, panelW);
        }

        const pBars = [
          {
            lbl: isDe()
              ? `Direkte §-Aufrufer: ${fmtInt(st?.intra_1st_total || 0)} (${h1.size} im 36-Stein-Turm)`
              : `Direct § Callers: ${fmtInt(st?.intra_1st_total || 0)} (${h1.size} in 36-stone tower)`,
            frac: Math.min(1, (st?.intra_1st_total || 0) / Math.max(12, normDenom * 0.12)),
            col: cDef,
          },
          {
            lbl: isDe()
              ? `Transitive §-Kaskade: ${fmtInt(st?.intra_2nd_total || 0)} (${h2.size} im Turm)`
              : `2nd-Order § Cascade: ${fmtInt(st?.intra_2nd_total || 0)} (${h2.size} in tower)`,
            frac: Math.min(1, (st?.intra_2nd_total || 0) / Math.max(24, normDenom * 0.25)),
            col: cCau,
          },
          {
            lbl: isDe()
              ? `Externe Bundesgesetze (Aufrufer): ${fmtInt(st?.ext_laws_count || 0)}`
              : `External Citing Federal Laws: ${fmtInt(st?.ext_laws_count || 0)}`,
            frac: Math.min(1, (st?.ext_laws_count || 0) / 180),
            col: cOpen,
          },
        ];

        let by = panelY + 66;
        pBars.forEach((br) => {
          ctx.font = "600 11px ui-monospace, monospace";
          ctx.fillStyle = cInk;
          ctx.fillText(br.lbl, panelX, by + 10, panelW);
          ctx.fillStyle = cBase;
          ctx.fillRect(panelX, by + 16, panelW, 8);
          const rawW = br.frac * panelW * (jengaIsIntact ? 0 : fracAnim);
          const bw = rawW > 0 ? Math.max(2, rawW) : 0;
          if (bw > 0) {
            ctx.fillStyle = br.col;
            ctx.fillRect(panelX, by + 16, bw, 8);
          }
          by += 35;
        });

        // 6x6 Named Paragraph Grid for the Top-36 Core Norms of the Active Law
        const gTop = by + 12;
        const gH = Math.max(88, panelY + panelH - gTop - 10);
        const cols = 6;
        const rowsG = Math.max(1, Math.ceil(stones.length / cols));
        const gap = 4;
        const cw = (panelW - gap * (cols - 1)) / cols;
        const ch = (gH - gap * (rowsG - 1)) / rowsG;
        const cutoff = jengaIsIntact ? -1 : Math.floor(stones.length * easeOutCubic(Math.min(1, tGlobal / 0.85)));

        ctx.font = "600 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(
          isDe() ? `${curLaw.jurabk}: Top-${stones.length}-Kernnormen (Kaskadenmatrix)` : `${curLaw.jurabk}: Top-${stones.length} Core Paragraphs (Cascade Matrix)`,
          panelX, gTop - 4, panelW
        );

        for (let i = 0; i < stones.length; i++) {
          const c = i % cols, r = Math.floor(i / cols);
          const gx = panelX + c * (cw + gap);
          const gy = gTop + 6 + r * (ch + gap);
          const sObj = stones[i];
          const active = !jengaIsIntact && i <= cutoff;
          const isMe = active && i === jengaParaPos;
          const isD1 = active && h1.has(i);
          const isD2 = active && h2.has(i);

          ctx.fillStyle = isMe ? cInk : (isD1 ? cDef : (isD2 ? cCau : cBase));
          ctx.fillRect(gx, gy, cw, ch);
          ctx.strokeStyle = isMe ? cInk : cRule;
          ctx.lineWidth = isMe ? 1.4 : 0.7;
          ctx.strokeRect(gx, gy, cw, ch);

          if (sObj.verified) {
            ctx.beginPath();
            ctx.arc(gx + cw - 5.5, gy + 5.5, 2.5, 0, Math.PI * 2);
            ctx.fillStyle = cOk;
            ctx.fill();
          }

          ctx.font = `${isMe ? "700" : "600"} ${cw > 66 ? 10 : 8.5}px ui-monospace, monospace`;
          ctx.fillStyle = (isMe || isD1 || isD2) ? (isDark && isMe ? "#161513" : "#FAF8F3") : cInk;
          ctx.textBaseline = "middle";
          ctx.fillText(String(sObj.enbez || "").slice(0, 9), gx + 5, gy + ch * 0.53, cw - 13);
        }
        ctx.textBaseline = "alphabetic";
      } else {
        const row = appCtx.indices.fullStatRows[jengaSelIdx] || appCtx.indices.fullStatRows[0];
        const totalLaws = appCtx.indices.fullStatRows.length || 6153;
        const totAffected = h1.size + h2.size;
        const intactCnt = Math.max(0, totalLaws - 1 - totAffected);

        ctx.font = "700 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(
          jengaIsIntact
            ? (isDe() ? "TURM INTAKT · STEIN ANKLICKEN" : "TOWER INTACT · CLICK ANY BLOCK TO PULL")
            : (isDe() ? "EINSTURZ-WIRKUNG (ALLE 6.153 GESETZE)" : "COLLAPSE RIPPLE ACROSS 6,153 LAWS"),
          panelX, panelY + 8, panelW
        );
        ctx.font = "700 19px Georgia, serif";
        ctx.fillStyle = cInk;
        const headStr = jengaIsIntact
          ? (isDe() ? "Alle 54 Kernkodizes im Gleichgewicht" : "All 54 Core Statutes Balanced")
          : `${row.jurabk} ${isDe() ? "gezogen" : "Pulled"} · ${fmtPct((100 * totAffected) / totalLaws, 1)} ${isDe() ? "betroffen" : "Affected"}`;
        ctx.fillText(headStr, panelX, panelY + 32, panelW);

        const bars = [
          { lbl: isDe() ? `Direkte Aufrufer (${fmtInt(h1.size)})` : `1st-Order Callers (${fmtInt(h1.size)})`, cnt: h1.size, col: cDef },
          { lbl: isDe() ? `Transitive Kaskade (${fmtInt(h2.size)})` : `2nd-Order Cascade (${fmtInt(h2.size)})`, cnt: h2.size, col: cCau },
          { lbl: isDe() ? `Unberührt (${fmtInt(intactCnt)})` : `Unaffected (${fmtInt(intactCnt)})`, cnt: intactCnt, col: cMute },
        ];
        let by = panelY + 52;
        bars.forEach((br) => {
          ctx.font = "600 11px ui-monospace, monospace";
          ctx.fillStyle = cInk;
          ctx.fillText(br.lbl, panelX, by + 10, panelW);
          ctx.fillStyle = cBase;
          ctx.fillRect(panelX, by + 16, panelW, 8);
          const rawW = (br.cnt / totalLaws) * panelW * (jengaIsIntact && br.col !== cMute ? 0 : (br.col === cMute && jengaIsIntact ? 1 : fracAnim));
          const bw = (br.cnt > 0 && rawW > 0) ? Math.max(2, rawW) : 0;
          if (bw > 0) {
            ctx.fillStyle = br.col;
            ctx.fillRect(panelX, by + 16, bw, 8);
          }
          by += 35;
        });

        const gTop = by + 12;
        const gH = Math.max(64, panelY + panelH - gTop - 14);
        const cols = 104, rowsG = Math.ceil(totalLaws / cols);
        const cw = panelW / cols, ch = gH / rowsG;
        const cutoff = jengaIsIntact ? 0 : Math.floor(totalLaws * easeOutCubic(Math.min(1, tGlobal / 0.85)));
        ctx.font = "600 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(isDe() ? "Gesamtbestand: 6.153 Bundesgesetze (Kaskadenwelle)" : "National Corpus: 6,153 Laws Ripple Matrix", panelX, gTop - 2);
        for (let i = 0; i < totalLaws; i++) {
          const c = i % cols, r = Math.floor(i / cols);
          const gx = panelX + c * cw, gy = gTop + 6 + r * ch;
          const active = !jengaIsIntact && i <= cutoff;
          ctx.fillStyle = (active && i === jengaSelIdx) ? cInk : ((active && h1.has(i)) ? cDef : ((active && h2.has(i)) ? cCau : cBase));
          ctx.fillRect(gx, gy, Math.max(1.2, cw - 0.6), Math.max(1.2, ch - 0.6));
        }
      }
    }

    function animateJenga(toIntact) {
      if (jengaAnimRaf) { cancelAnimationFrame(jengaAnimRaf); jengaAnimRaf = 0; }
      jengaIsIntact = toIntact;
      if (prefersReduced()) {
        jengaAnimT = toIntact ? 0.0 : 1.0;
        drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        return;
      }
      const startT = performance.now();
      const dur = 820;
      const stepFrame = (now) => {
        const p = Math.min(1, (now - startT) / dur);
        jengaAnimT = toIntact ? (1.0 - p) : p;
        drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        if (p < 1) jengaAnimRaf = requestAnimationFrame(stepFrame);
        else { jengaAnimRaf = 0; jengaAnimT = toIntact ? 0.0 : 1.0; }
      };
      jengaAnimRaf = requestAnimationFrame(stepFrame);
    }

    function syncJengaModeChrome() {
      const isPara = jengaMode === "para" && paraLaws.length > 0;
      if (jengaModeParaBtn) {
        jengaModeParaBtn.classList.toggle("active", isPara);
        window.NORMVM_A11Y?.setPressed(jengaModeParaBtn, isPara);
        jengaModeParaBtn.textContent = isDe()
          ? `§-für-§ im Gesetz (${paraLaws.length} Kerncodes)`
          : `Paragraph-by-Paragraph (${paraLaws.length} Core Laws)`;
      }
      if (jengaModeLawsBtn) {
        jengaModeLawsBtn.classList.toggle("active", !isPara);
        window.NORMVM_A11Y?.setPressed(jengaModeLawsBtn, !isPara);
        jengaModeLawsBtn.textContent = isDe() ? "Alle 6.153 Bundesgesetze" : "All 6,153 Federal Laws";
      }
      if (jengaLawPills) jengaLawPills.hidden = !isPara;
      if (jengaLawPresetsWrap) jengaLawPresetsWrap.hidden = isPara;
      if (jengaParaExcerpt) jengaParaExcerpt.hidden = !isPara;
      if (jengaSearch) {
        jengaSearch.placeholder = isPara
          ? (isDe() ? "§ oder Gesetz (z. B. § 281, BGB)…" : "Find § or law (e.g. § 281, BGB)…")
          : (isDe() ? "Gesetz suchen (z. B. StGB, InsO)…" : "Find statute (e.g. StGB, InsO)…");
      }
    }

    function selectParaStone(lawSlug, stonePos = null, shouldAnimate = false, measuredWidth = null) {
      ensureJengaGraph();
      const law = paraLawBySlug.get(lawSlug) || paraLaws[0];
      if (!law || !law.stones?.length) {
        jengaMode = "laws";
        selectJengaStatute(lawSlug || "bgb", shouldAnimate, measuredWidth);
        return;
      }
      jengaMode = "para";
      jengaLawSlug = law.slug;
      const resolvedPos = stonePos == null ? getDefaultParaPos(law) : stonePos;
      jengaParaPos = Math.max(0, Math.min(law.stones.length - 1, resolvedPos));
      jengaIsIntact = false;
      syncJengaModeChrome();

      const st = law.stones[jengaParaPos];
      const { h1, h2 } = computeParaBlast(law, jengaParaPos);
      jengaLastBlast = { mode: "para", h1, h2 };
      appCtx.setDrawJenga((w) => drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2, w));

      if (shouldAnimate && !prefersReduced()) {
        jengaAnimT = 0.05;
        animateJenga(false);
      } else {
        jengaAnimT = 1.0;
        drawJengaCanvas(h1, h2, measuredWidth);
      }

      if (jengaLawPills) {
        jengaLawPills.innerHTML = paraLaws.map((l) =>
          `<button type="button" class="ed-btn ${l.slug === law.slug ? "active" : ""}" aria-pressed="${l.slug === law.slug ? "true" : "false"}" data-jenga-law="${esc(l.slug)}">${esc(l.jurabk)} (${fmtInt(l.active_norms)})</button>`
        ).join("");
        jengaLawPills.querySelectorAll("[data-jenga-law]").forEach((b) => {
          b.addEventListener("click", () => selectParaStone(b.getAttribute("data-jenga-law"), null, true));
        });
      }

      if (jengaLegendLine) {
        jengaLegendLine.textContent = isDe()
          ? `${law.jurabk} ${st.enbez}: ${fmtInt(st.intra_1st_total)} direkte §-Aufrufer (rot) · ${fmtInt(st.intra_2nd_total)} transitive Kaskade (ocker) · ${fmtInt(st.ext_laws_count)} fremde Gesetze · Klicken Sie einen §-Stein an oder nutzen Sie Pfeiltasten + Enter.`
          : `${law.jurabk} ${st.enbez}: ${fmtInt(st.intra_1st_total)} direct § callers (oxblood) · ${fmtInt(st.intra_2nd_total)} transitive cascade (ochre) · ${fmtInt(st.ext_laws_count)} external laws · Click any § stone or use Arrow keys + Enter.`;
      }

      if (jengaMetrics) {
        const verTag = st.verified
          ? (isDe() ? `<span style="color:var(--ok)">Lean 4 ✓ verifiziert</span>` : `<span style="color:var(--ok)">Lean 4 ✓ Verified</span>`)
          : (isDe() ? `Offen (Bounty-Queue)` : `Open (Bounty Queue)`);
        jengaMetrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Ausgewählte Norm" : "Selected Paragraph"}</div><div class="val">${esc(law.jurabk)} ${esc(st.enbez)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Direkte §-Aufrufer" : "Direct § Callers"}</div><div class="val def">${fmtInt(st.intra_1st_total)} <span class="mute" style="font-size:0.78rem">(${h1.size} ${isDe() ? "im Turm" : "in tower"})</span></div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Indirekte Kaskade" : "2nd-Order Cascade"}</div><div class="val">${fmtInt(st.intra_2nd_total)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Fremdgesetze" : "External Laws"}</div><div class="val">${fmtInt(st.ext_laws_count)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Norm-Status" : "Verification"}</div><div class="val">${verTag}</div></div>`;
      }

      if (jengaParaExcerpt) {
        const verPill = st.verified
          ? `<span class="badge-chip ok" style="font-size:0.75rem">${isDe() ? "✓ Lean 4 verifiziert" : "✓ Lean 4 Verified"}</span>`
          : `<span class="badge-chip" style="font-size:0.75rem">${isDe() ? "Offener Kern" : "Open Corpus"}</span>`;
        const extLinks = (st.ext_sample || []).slice(0, 8).map((sl) => {
          const lrIdx = appCtx.indices.statIdxBySlug.get(String(sl || "").toLowerCase());
          const lr = lrIdx != null ? appCtx.indices.fullStatRows[lrIdx] : null;
          return `<button type="button" class="ed-btn" style="padding:2px 7px;font-size:0.74rem" data-jext="${esc(sl)}">${esc(lr ? lr.jurabk : sl.toUpperCase())}</button>`;
        }).join(" ");
        const cleanEx = String(st.excerpt || "").replace(/([.!?:;])\((\d+)\)/g, "$1 ($2)");
        const trail = cleanEx.length >= 255 ? "…" : "";
        jengaParaExcerpt.innerHTML = `
          <div style="display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap;gap:8px;margin-bottom:6px">
            <div><strong>${esc(law.jurabk)} ${esc(st.enbez)}</strong> · ${esc(st.titel || (isDe() ? law.name_de : law.name_en))}${st.book ? ` <span class="mute mono" style="font-size:0.78rem">· ${esc(st.book)}</span>` : ""}</div>
            ${verPill}
          </div>
          <blockquote class="statute-quote">${esc(cleanEx)}${trail}</blockquote>
          ${extLinks ? `<div class="mute" style="font-size:0.8rem;margin-top:8px;display:flex;flex-wrap:wrap;gap:6px;align-items:center"><span>${isDe() ? "Externe Zitate aus:" : "Externally cited by:"}</span>${extLinks}</div>` : ""}`;
        jengaParaExcerpt.querySelectorAll("[data-jext]").forEach((b) => {
          b.addEventListener("click", () => {
            const targetSlug = b.getAttribute("data-jext");
            if (paraLawBySlug.has(targetSlug)) selectParaStone(targetSlug, null, true);
            else selectJengaStatute(targetSlug, true);
          });
        });
      }

      if (jengaCallersLbl) {
        jengaCallersLbl.textContent = isDe()
          ? `Direkte innergesetzliche Aufrufer von ${law.jurabk} ${st.enbez} im 36-Stein-Turm (klicken zum Ziehen):`
          : `Direct intra-statute callers of ${law.jurabk} ${st.enbez} inside the 36-stone tower (click to pull):`;
      }
      if (jengaTopCallers) {
        const callers = Array.from(h1)
          .sort((a, b) => (law.stones[b]?.intra_1st_total || 0) - (law.stones[a]?.intra_1st_total || 0))
          .slice(0, 12);
        jengaTopCallers.innerHTML = callers.length
          ? callers.map((pos) => `<button type="button" class="ed-btn" data-jpstone="${pos}">${esc(law.stones[pos].enbez)} (${fmtInt(law.stones[pos].intra_1st_total)})</button>`).join("")
          : `<span class="mute" style="font-size:0.84rem">${isDe() ? "Keine innergesetzlichen Aufrufer innerhalb der Top-36-Kernnormen." : "No direct intra-statute callers inside the top-36 core stones."}</span>`;
        jengaTopCallers.querySelectorAll("[data-jpstone]").forEach((b) => {
          b.addEventListener("click", () => selectParaStone(law.slug, Number(b.getAttribute("data-jpstone")), true));
        });
      }
      jengaCursor?.updateFallback();
    }

    function selectJengaStatute(slugOrQuery, shouldAnimate = false, measuredWidth = null) {
      ensureJengaGraph();
      jengaMode = "laws";
      syncJengaModeChrome();
      const q = String(slugOrQuery || "").trim().toLowerCase();
      let idx = appCtx.indices.statIdxBySlug.has(q) ? appCtx.indices.statIdxBySlug.get(q) : (appCtx.indices.statIdxByJurabkLower.has(q) ? appCtx.indices.statIdxByJurabkLower.get(q) : -1);
      if (idx < 0 && q) idx = appCtx.indices.fullStatRows.findIndex((r) => r.jurabkLower.includes(q) || r.slugLower.includes(q));
      if (idx < 0) idx = jengaSelIdx;
      jengaSelIdx = idx;
      jengaIsIntact = false;
      const row = appCtx.indices.fullStatRows[idx];
      const { h1, h2 } = computeLawBlast(idx);
      const totalBroken = h1.size + h2.size;
      const pctNum = (100 * totalBroken) / Math.max(1, appCtx.indices.fullStatRows.length);
      const pct = fmtPct(pctNum, 1);
      let normsImpacted = row.active_norms;
      h1.forEach((i) => { normsImpacted += appCtx.indices.fullStatRows[i].active_norms; });
      h2.forEach((i) => { normsImpacted += appCtx.indices.fullStatRows[i].active_norms; });

      jengaLastBlast = { mode: "laws", h1, h2 };
      appCtx.setDrawJenga((w) => drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2, w));
      if (shouldAnimate && !prefersReduced()) {
        jengaAnimT = 0.05;
        animateJenga(false);
      } else {
        jengaAnimT = 1.0;
        drawJengaCanvas(h1, h2, measuredWidth);
      }

      if (jengaLegendLine) {
        jengaLegendLine.textContent = isDe()
          ? `${row.jurabk}: ${fmtInt(h1.size)} direkte Aufrufer (rot) · ${fmtInt(h2.size)} transitive Kaskade (ocker) · ${fmtInt(totalBroken)} gesamt (${pct}) · Klicken Sie einen Stein an oder nutzen Sie Pfeiltasten + Enter.`
          : `${row.jurabk}: ${fmtInt(h1.size)} direct callers (oxblood) · ${fmtInt(h2.size)} transitive cascade (ochre) · ${fmtInt(totalBroken)} total (${pct}) · Click any stone or use Arrow keys + Enter to pull it.`;
      }
      if (jengaPresets) {
        const picks = ["bgb", "gg", "ao_1977", "zpo", "stgb", "hgb", "inso"];
        jengaPresets.innerHTML = picks.map((sl) => {
          const r2Idx = appCtx.indices.statIdxBySlug.get(sl);
          const r2 = r2Idx != null ? appCtx.indices.fullStatRows[r2Idx] : null;
          return r2 ? `<button type="button" class="ed-btn ${r2.slug === row.slug ? "active" : ""}" data-jp="${esc(r2.slug)}">${esc(r2.jurabk)} (${fmtInt(r2.in_deg)})</button>` : "";
        }).join("");
        jengaPresets.querySelectorAll("[data-jp]").forEach((b) => {
          b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jp"), true));
        });
      }
      if (jengaMetrics) {
        jengaMetrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Ausgewähltes Gesetz" : "Selected Statute"}</div><div class="val">${esc(row.jurabk)} (${esc(row.slug)})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Direkte Aufrufer" : "1st-Order Callers"}</div><div class="val def">${fmtInt(h1.size)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Indirekte Kaskade" : "2nd-Order Cascade"}</div><div class="val">${fmtInt(h2.size)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Betroffener Korpus" : "Corpus Impact"}</div><div class="val">${fmtInt(totalBroken)} / ${fmtInt(appCtx.indices.fullStatRows.length)} (${pct})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Normen im Radius" : "Impacted Norms"}</div><div class="val">${fmtInt(normsImpacted)}</div></div>`;
      }
      if (jengaCallersLbl) {
        jengaCallersLbl.textContent = isDe()
          ? `Größte direkt zitierende Gesetze für ${row.jurabk} (Klammern = aktive Normen je Gesetz; Auswahl oben = direkte Aufrufer):`
          : `Largest direct citing statutes of ${row.jurabk} (parentheses = active norms per statute; top buttons = direct callers):`;
      }
      if (jengaTopCallers) {
        const top1 = Array.from(h1).sort((a, b) => appCtx.indices.fullStatRows[b].active_norms - appCtx.indices.fullStatRows[a].active_norms).slice(0, 10);
        jengaTopCallers.innerHTML = top1.map((i) => `<button type="button" class="ed-btn" data-jj="${esc(appCtx.indices.fullStatRows[i].slug)}">${esc(appCtx.indices.fullStatRows[i].jurabk)} (${fmtInt(appCtx.indices.fullStatRows[i].active_norms)})</button>`).join("");
        jengaTopCallers.querySelectorAll("[data-jj]").forEach((b) => b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jj"), true)));
      }
      jengaCursor?.updateFallback();
    }

    function searchJenga(query) {
      const qRaw = String(query || "").trim();
      if (!qRaw) return;
      const qLower = qRaw.toLowerCase();
      const qNorm = qLower.replace(/^[§\s]+/, "").replace(/\s+/g, " ");
      if (jengaMode === "para" && paraLaws.length) {
        const curLaw = getActiveParaLaw();
        const matchInLaw = (law) => {
          const stones = law?.stones || [];
          let p = stones.findIndex((s) => s._enbezLower === qLower || s._enbezNorm === qNorm);
          if (p >= 0) return p;
          p = stones.findIndex((s) => s._enbezLower.includes(qNorm) || s._searchText.includes(qLower));
          return p;
        };
        const pCur = matchInLaw(curLaw);
        if (pCur >= 0) { selectParaStone(curLaw.slug, pCur, true); return; }
        const lawHit = paraLawBySlug.get(qLower) || paraLawByJurabkLower.get(qLower);
        if (lawHit) { selectParaStone(lawHit.slug, null, true); return; }
        for (const l of paraLaws) {
          const pOther = matchInLaw(l);
          if (pOther >= 0) { selectParaStone(l.slug, pOther, true); return; }
        }
      }
      selectJengaStatute(qRaw, true);
    }

    function renderJengaActive(shouldAnimate = false, measuredWidth = null) {
      ensureJengaGraph();
      if (!appCtx.indices.fullStatRows.length) return;
      if (jengaMode === "para" && paraLaws.length) selectParaStone(jengaLawSlug, jengaParaPos, shouldAnimate, measuredWidth);
      else selectJengaStatute(appCtx.indices.fullStatRows[jengaSelIdx]?.slug || "bgb", shouldAnimate, measuredWidth);
    }

    jengaModeParaBtn?.addEventListener("click", () => {
      if (!paraLaws.length) return;
      jengaMode = "para";
      renderJengaActive(true);
    });
    jengaModeLawsBtn?.addEventListener("click", () => {
      jengaMode = "laws";
      renderJengaActive(true);
    });

    if (jengaCanvas) {
      function getOrderedJengaHits() {
        return jengaHitPolys.slice().sort((a, b) => a.slot - b.slot);
      }
      jengaCanvas.addEventListener("mousemove", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left, my = e.clientY - rect.top;
        const hit = jengaHitPolys.find((hp) => hp.polys.some((pl) => pointInPoly(mx, my, pl)));
        const nextSlot = hit ? hit.slot : -1;
        jengaCanvas.style.cursor = nextSlot >= 0 ? "pointer" : "default";
        if (nextSlot !== jengaHoverSlot) {
          jengaKeyFocused = false;
          jengaHoverSlot = nextSlot;
          drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        }
      });
      jengaCanvas.addEventListener("mouseleave", () => {
        jengaCanvas.style.cursor = "default";
        if (!jengaKeyFocused && jengaHoverSlot !== -1) { jengaHoverSlot = -1; drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2); }
      });
      jengaCanvas.addEventListener("click", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left, my = e.clientY - rect.top;
        const hit = jengaHitPolys.find((hp) => hp.polys.some((pl) => pointInPoly(mx, my, pl)));
        if (!hit) return;
        if (jengaMode === "para" && paraLaws.length) {
          selectParaStone(jengaLawSlug, hit.itemIdx, true);
        } else if (appCtx.indices.fullStatRows[hit.itemIdx]) {
          selectJengaStatute(appCtx.indices.fullStatRows[hit.itemIdx].slug, true);
        }
      });
      if (window.NormVmA11y) {
        jengaCursor = window.NormVmA11y.bindCanvasKeyboardCursor(jengaCanvas, {
          rowStep: 3,
          pageStep: 9,
          roleDescription: isDe() ? "Interaktiver Jenga-Abhängigkeitsturm (Pfeiltasten, Bild↑/↓, Pos1/Ende, Enter zum Ziehen)" : "Interactive dependency Jenga tower (Arrow keys, PageUp/PageDown, Home/End, Enter to pull stone)",
          getCount: () => jengaHitPolys.length,
          onFocusChange: (idx) => {
            const ordered = getOrderedJengaHits();
            const hit = ordered[idx];
            if (!hit) return;
            jengaKeyFocused = true;
            jengaHoverSlot = hit.slot;
            drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
          },
          onActivate: (idx) => {
            const ordered = getOrderedJengaHits();
            const hit = ordered[idx];
            if (!hit) return;
            if (jengaMode === "para" && paraLaws.length) {
              selectParaStone(jengaLawSlug, hit.itemIdx, true);
            } else if (appCtx.indices.fullStatRows[hit.itemIdx]) {
              selectJengaStatute(appCtx.indices.fullStatRows[hit.itemIdx].slug, true);
            }
          },
          onBlur: () => {
            jengaKeyFocused = false;
            if (jengaHoverSlot !== -1) {
              jengaHoverSlot = -1;
              drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
            }
          },
          getFallbackText: (idx) => {
            const ordered = getOrderedJengaHits();
            const focusedHit = ordered[idx];
            if (jengaMode === "para" && paraLaws.length) {
              const law = getActiveParaLaw();
              const st = law?.stones?.[jengaParaPos];
              const fSt = focusedHit ? law?.stones?.[focusedHit.itemIdx] : null;
              const pulledSummary = law && st
                ? `${law.jurabk} ${st.enbez} (${fmtInt(st.intra_1st_total)} direct callers, ${fmtInt(st.intra_2nd_total)} 2nd-order cascade, ${fmtInt(st.ext_laws_count)} external laws)`
                : "Paragraph tower";
              const focusPart = fSt ? ` Focused stone (${idx + 1}/${ordered.length}): ${law.jurabk} ${fSt.enbez}.` : "";
              return `Pulled: ${pulledSummary}.${focusPart} Use Arrow keys to move between stones and Enter to pull.`;
            }
            const row = appCtx.indices.fullStatRows[jengaSelIdx];
            const fRow = focusedHit ? appCtx.indices.fullStatRows[focusedHit.itemIdx] : null;
            const blast1 = jengaLastBlast?.h1?.size || 0;
            const blast2 = jengaLastBlast?.h2?.size || 0;
            const pulledSummary = row
              ? `${row.jurabk} (${fmtInt(blast1)} direct callers, ${fmtInt(blast2)} 2nd-order cascade)`
              : "Statute tower";
            const focusPart = fRow ? ` Focused stone (${idx + 1}/${ordered.length}): ${fRow.jurabk}.` : "";
            return `Pulled: ${pulledSummary}.${focusPart} Use Arrow keys to move between stones and Enter to pull.`;
          },
        });
      }
    }
    jengaResetBtn?.addEventListener("click", () => animateJenga(true));
    jengaSearch?.addEventListener("keydown", (e) => {
      if (e.key === "Enter") {
        searchJenga(jengaSearch.value);
        if (jengaLegendLine?.textContent) window.NORMVM_A11Y?.announcePolite(jengaLegendLine.textContent, 300);
      }
    });

    // Fig 11: Ranked Horizontal Lollipop Readability + DNA + Defs + 16 States + Vocabulary
    let corpTab = "read";
    let selReadSlug = "hgb";
    const corpTabsAll = document.querySelectorAll("[data-corp-tab]");
    function switchCorpTab(t) {
      corpTab = t;
      let activeCorpBtn = null;
      corpTabsAll.forEach((b) => {
        const isAct = b.getAttribute("data-corp-tab") === t;
        b.classList.toggle("active", isAct);
        if (isAct) activeCorpBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(corpTabsAll, activeCorpBtn);
      ["read", "dna", "defs", "states", "vocab"].forEach((k) => {
        const panel = document.getElementById("corpPanel" + k.charAt(0).toUpperCase() + k.slice(1));
        if (panel) panel.hidden = k !== t;
      });
      if (t === "read" || t === "dna") {
        loadChunks(["core", "dna"]).then(() => {
          syncCoreIndices();
          renderReadabilityLollipop();
          renderDnaStrips();
        });
      } else {
        loadChunk("core").then(() => {
          syncCoreIndices();
          if (t === "defs") renderDefsPanel();
          else if (t === "states") renderStatesPanel();
          else if (t === "vocab") renderVocabPanel();
        });
      }
    }
    corpTabsAll.forEach((b) => b.addEventListener("click", () => switchCorpTab(b.getAttribute("data-corp-tab"))));
    if (corpTabsAll.length) {
      window.NORMVM_A11Y?.initTablist(corpTabsAll[0].closest("[role='tablist']"), corpTabsAll, (b) => switchCorpTab(b.getAttribute("data-corp-tab")));
    }

    const readSvg = document.getElementById("readabilitySvg");
    const readDetail = document.getElementById("readabilityDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(readDetail);
    function renderReadabilityLollipop() {
      if (!readSvg || !F?.dna_barcodes) return;
      const hadReadFocus = readSvg.contains(document.activeElement);
      const codes = ["gg", "bgb", "stgb", "hgb", "inso", "ao_1977", "estg", "sgb_2"];
      const items = codes.map((c) => ({ slug: c, ...F.dna_barcodes[c] })).filter((x) => x.jurabk).sort((a, b) => a.wstf - b.wstf);
      const W = 920, padL = 140, padR = 175, rowH = 27.5, topY = 38;
      const plotW = W - padL - padR;
      const xMin = 8, xMax = 15;
      const xOf = (w) => padL + ((w - xMin) / (xMax - xMin)) * plotW;

      let svg = "";
      // Subtle readability complexity zones cleanly separated from ticks & median
      const zBot = topY + items.length * rowH - 2;
      svg += `<rect x="${xOf(8).toFixed(1)}" y="${topY - 6}" width="${(xOf(10) - xOf(8)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--verified)" opacity="0.045" />`;
      svg += `<rect x="${xOf(10).toFixed(1)}" y="${topY - 6}" width="${(xOf(12) - xOf(10)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--open)" opacity="0.035" />`;
      svg += `<rect x="${xOf(12).toFixed(1)}" y="${topY - 6}" width="${(xOf(15) - xOf(12)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--defect)" opacity="0.045" />`;
      svg += `<text x="${xOf(9).toFixed(1)}" y="26" text-anchor="middle" fill="var(--verified)" font-size="10" font-weight="600" font-family="var(--mono)">${isDe() ? "Verständlich (8–10)" : "Plain Prose (8–10)"}</text>`;
      svg += `<text x="${xOf(13.6).toFixed(1)}" y="26" text-anchor="middle" fill="var(--defect)" font-size="10" font-weight="600" font-family="var(--mono)">${isDe() ? "Hochkomplex (12–15)" : "Complex Tax/Comm (12–15)"}</text>`;

      [8, 10, 12, 14].forEach((tick) => {
        const tx = xOf(tick).toFixed(1);
        svg += `<line x1="${tx}" y1="${topY - 6}" x2="${tx}" y2="${zBot}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
        svg += `<text x="${tx}" y="276" text-anchor="middle" fill="var(--mute)" font-size="11" font-family="var(--mono)">WSTF ${tick}</text>`;
      });
      const mx = xOf(11.4).toFixed(1);
      svg += `<line x1="${mx}" y1="${topY - 10}" x2="${mx}" y2="${zBot}" stroke="var(--caution)" stroke-dasharray="4,2" />`;
      svg += `<text x="${mx}" y="13" text-anchor="middle" fill="var(--caution)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Korpus-Median (11,4)" : "Corpus Median (11.4)"}</text>`;

      items.forEach((it, idx) => {
        const y = topY + idx * rowH + 10;
        const cx = xOf(it.wstf).toFixed(1);
        const col = it.wstf >= 13 ? "var(--defect)" : (it.wstf >= 12 ? "var(--caution)" : "var(--verified)");
        const isSel = it.slug === selReadSlug;
        const readAria = `${it.jurabk} (${it.year}): WSTF ${it.wstf}, ${fmtInt(it.norm_count)} ${isDe() ? "Normen" : "norms"}`;
        svg += `<g class="lol-row" data-lol-slug="${esc(it.slug)}" role="button" focusable="true" aria-pressed="${isSel ? "true" : "false"}" aria-label="${esc(readAria)}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 4}" text-anchor="end" fill="${isSel ? "var(--ink)" : "var(--ink-2)"}" font-size="12.5" font-weight="${isSel ? "700" : "600"}" font-family="var(--sans)">${esc(it.jurabk)} (${it.year})</text>`;
        svg += `<line x1="${padL}" y1="${y}" x2="${cx}" y2="${y}" stroke="${col}" stroke-width="${isSel ? 2.8 : 2}" />`;
        if (isSel) svg += `<circle cx="${cx}" cy="${y}" r="9.5" fill="none" stroke="${col}" stroke-width="1.3" opacity="0.55" />`;
        svg += `<circle cx="${cx}" cy="${y}" r="${isSel ? 6.5 : 5}" fill="${col}" />`;
        svg += `<text x="${Number(cx) + 12}" y="${y + 4}" text-anchor="start" fill="var(--ink-2)" font-size="11.5" font-weight="${isSel ? "700" : "400"}" font-family="var(--mono)">${it.wstf} · ${fmtInt(it.norm_count)} ${isDe() ? "Normen" : "norms"}</text>`;
        svg += `</g>`;
      });
      readSvg.innerHTML = svg;
      readSvg.querySelectorAll("[data-lol-slug]").forEach((g) => {
        g.addEventListener("click", () => { selReadSlug = g.getAttribute("data-lol-slug"); renderReadabilityLollipop(); });
      });
      if (window.NormVmA11y) {
        window.NormVmA11y.bindRovingGroup(readSvg, "g.lol-row", {
          isSelected: (g) => g.getAttribute("data-lol-slug") === selReadSlug,
          restoreFocus: hadReadFocus,
          onActivate: (g) => { selReadSlug = g.getAttribute("data-lol-slug"); renderReadabilityLollipop(); },
        });
      }
      if (readDetail) {
        const hs = F.hardest_sentence || {};
        const selIt = items.find((x) => x.slug === selReadSlug) || items[items.length - 1];
        readDetail.innerHTML = isDe()
          ? `<strong>Ausgewählt — ${esc(selIt.jurabk)} (${selIt.year}):</strong> WSTF <code>${selIt.wstf}</code> über <strong>${fmtInt(selIt.norm_count)}</strong> Normen (Klammerwerte: StGB 9,93 · BGB 10,15 vs. HGB 13,56). Längster Satz im Korpus: <strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${fmtInt(hs.words)} Wörter)</strong>.`
          : `<strong>Selected — ${esc(selIt.jurabk)} (${selIt.year}):</strong> WSTF Grade <code>${selIt.wstf}</code> across <strong>${fmtInt(selIt.norm_count)}</strong> norms (vs. StGB 9.93, BGB 10.15, HGB 13.56). Longest sentence in corpus: <strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${fmtInt(hs.words)} words)</strong>.`;
      }
    }

    function renderDnaStrips() {
      const el = document.getElementById("dnaList");
      const insp = document.getElementById("dnaInspector");
      const hardBox = document.getElementById("hardestSentenceBox");
      if (!el || !F?.dna_barcodes) return;
      if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(insp);
      el.innerHTML = Object.entries(F.dna_barcodes).map(([slug, d]) => {
        const segs = (d.bars || []).map((b, bi) => {
          const sc = b[1];
          const col = sc >= 55 ? "var(--defect)" : (sc >= 38 ? "var(--caution)" : (sc >= 24 ? "var(--open)" : "var(--verified)"));
          const segAria = `${d.jurabk} ${b[0]}: Score ${b[1]}, ${b[2]} ${isDe() ? "Wörter" : "words"}, ${b[4]} ${isDe() ? "Verweise" : "citations"}`;
          return `<div class="dna-seg" data-dslug="${esc(slug)}" data-didx="${bi}" role="button" aria-label="${esc(segAria)}" style="background:${col};opacity:${sc >= 38 ? 0.92 : 0.72}"></div>`;
        }).join("");
        const stripAria = `${d.jurabk} (${d.year}) ${isDe() ? "Normkomplexitäts-Barcode" : "norm complexity barcode"}`;
        return `<div class="dna-row"><div><strong>${esc(d.jurabk)}</strong> <span class="mono mute">${d.year}</span></div><div class="dna-strip" role="group" aria-label="${esc(stripAria)}">${segs}</div><div class="mono mute" style="text-align:right;font-size:0.78rem">avg ${d.avg_score}</div></div>`;
      }).join("");
      if (insp) {
        insp.textContent = isDe()
          ? "Bewegen Sie den Mauszeiger über ein Segment oder nutzen Sie Tab + Pfeiltasten / Bild↑ / Bild↓ für den genauen Paragraphen."
          : "Hover, click, or focus any segment (Arrow / PageUp / PageDown / Home / End keys) to inspect the specific statutory clause.";
      }
      const showDnaSeg = (s) => {
        const b = F.dna_barcodes[s.getAttribute("data-dslug")]?.bars?.[Number(s.getAttribute("data-didx"))];
        if (b && insp) insp.innerHTML = `<strong>${esc(b[0])}</strong> — Score ${b[1]} · ${b[2]} words · ${b[3]} Absätze · ${b[4]} citations<br><span class="mute">${esc(b[5])}</span>`;
      };
      el.querySelectorAll(".dna-seg").forEach((s) => {
        s.addEventListener("mouseenter", () => showDnaSeg(s));
        s.addEventListener("click", () => showDnaSeg(s));
      });
      if (window.NormVmA11y) {
        el.querySelectorAll(".dna-strip").forEach((strip) => {
          window.NormVmA11y.bindRovingGroup(strip, ".dna-seg", {
            activateOnFocus: true,
            pageStep: 10,
            onFocus: showDnaSeg,
            onActivate: showDnaSeg,
          });
        });
      }
      if (hardBox && F.hardest_sentence) {
        const hs = F.hardest_sentence;
        hardBox.innerHTML = `<strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${hs.words} words):</strong><blockquote class="statute-quote">${esc(hs.text)}</blockquote>`;
      }
    }

    let selDef = "Unternehmer";
    function renderDefsPanel() {
      const tabsEl = document.getElementById("defTabs");
      const gridEl = document.getElementById("defCardsGrid");
      if (!tabsEl || !gridEl || !F?.legal_definitions) return;
      const hadFocusInTabs = tabsEl.contains(document.activeElement);
      const keys = Object.keys(F.legal_definitions);
      tabsEl.innerHTML = keys.map((k) => `<button type="button" class="tab-btn ${k === selDef ? "active" : ""}" role="tab" aria-selected="${k === selDef ? "true" : "false"}" tabindex="${k === selDef ? "0" : "-1"}" data-def="${esc(k)}">${esc(k)} (${F.legal_definitions[k].length})</button>`).join("");
      const defBtns = tabsEl.querySelectorAll("[data-def]");
      const selectDef = (b) => { selDef = b.getAttribute("data-def"); renderDefsPanel(); };
      defBtns.forEach((b) => b.addEventListener("click", () => selectDef(b)));
      window.NORMVM_A11Y?.initTablist(tabsEl, defBtns, selectDef);
      if (hadFocusInTabs) {
        const activeBtn = Array.from(defBtns).find((b) => b.getAttribute("data-def") === selDef);
        activeBtn?.focus();
      }
      gridEl.innerHTML = (F.legal_definitions[selDef] || []).slice(0, 6).map((x) => `
        <div class="def-card">
          <strong>${esc(x.jurabk)} ${esc(x.enbez)}</strong> <span class="mono mute">(${x.year})</span>
          <p class="mute" style="margin:6px 0 0 0;line-height:1.45">${esc(x.quote)}</p>
        </div>`).join("");
    }

    let laenderMode = "hol";
    function renderStatesPanel() {
      const grid = document.getElementById("laenderGrid");
      const det = document.getElementById("laenderDetail");
      if (!grid || !F?.laender_matrix) return;
      if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(det);
      const laenderBtns = document.querySelectorAll("[data-laender-mode]");
      let activeLaenderBtn = null;
      laenderBtns.forEach((b) => {
        const isAct = b.getAttribute("data-laender-mode") === laenderMode;
        b.classList.toggle("active", isAct);
        if (isAct) activeLaenderBtn = b;
      });
      window.NORMVM_A11Y?.setPressedGroup(laenderBtns, activeLaenderBtn);
      grid.innerHTML = F.laender_matrix.map((l) => {
        const val = laenderMode === "hol"
          ? `${l.holiday_count} ${isDe() ? "Feiertage" : "holidays"}`
          : `${fmtPct(l.grest_bps / 100, 1)} · ${fmtEurWhole(l.grest_500k_eur)}`;
        const cls = l.fronleichnam || l.buss_bettag ? "land-tile shift" : "land-tile";
        return `<div class="${cls}" data-st="${esc(l.code)}"><strong>${esc(l.name)}</strong><div class="mono mute" style="font-size:0.78rem">${esc(l.code)} · ${esc(val)}</div></div>`;
      }).join("");
      if (det) {
        det.textContent = isDe()
          ? "Abweichungen 2026: Fronleichnam (04.06.2026) verschiebt Fristen nach § 193 BGB in 6 Bundesländern um +1 Tag; die Grunderwerbsteuer spannt sich von 3,5 % (Bayern/Sachsen) bis 6,5 %."
          : "Regional variation 2026: Fronleichnam (2026-06-04) shifts BGB § 193 deadlines +1 day in 6 states while Berlin expires; Real Estate Transfer Tax spans 3.5% (BY/SN) to 6.5%.";
      }
    }
    document.querySelectorAll("[data-laender-mode]").forEach((b) => b.addEventListener("click", () => { laenderMode = b.getAttribute("data-laender-mode"); renderStatesPanel(); }));

    let selPhrase = "Telefax";
    function renderVocabPanel() {
      const grid = document.getElementById("phraseGrid");
      const svg = document.getElementById("phraseTimelineSvg");
      const exOut = document.getElementById("phraseExamples");
      const inp = document.getElementById("phraseSearchInput");
      if (!grid || !F?.phrase_index) return;
      const q = (inp?.value || "").trim().toLowerCase();
      const keys = Object.keys(F.phrase_index).filter((k) => !q || k.toLowerCase().includes(q));
      if (!keys.includes(selPhrase) && keys.length) selPhrase = keys[0];
      grid.innerHTML = keys.map((k) => `<button type="button" class="phrase-tile ${k === selPhrase ? "active" : ""}" aria-pressed="${k === selPhrase ? "true" : "false"}" data-ph="${esc(k)}"><strong>${esc(k)}</strong><div class="mono mute" style="font-size:0.78rem">${fmtInt(F.phrase_index[k].statute_count)} ${isDe() ? "Gesetze" : "statutes"}</div></button>`).join("");
      grid.querySelectorAll("[data-ph]").forEach((b) => b.addEventListener("click", () => { debouncedPhraseSearch.cancel(); selPhrase = b.getAttribute("data-ph"); renderVocabPanel(); }));
      const p = F.phrase_index[selPhrase];
      if (svg && p) {
        const decs = Object.keys(p.decade_hits || {}).sort();
        const maxH = Math.max(1, ...decs.map((d) => p.decade_hits[d]));
        const W = 920, padL = 46, padR = 24, barW = (W - padL - padR) / Math.max(1, decs.length);
        let out = "";
        decs.forEach((d, i) => {
          const v = p.decade_hits[d];
          const bh = Math.max(2, (v / maxH) * 140);
          const x = padL + i * barW + barW * 0.15;
          const bw = barW * 0.7;
          const y = 165 - bh;
          out += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${bw.toFixed(1)}" height="${bh.toFixed(1)}" fill="var(--open)" opacity="0.82" />`;
          out += `<text x="${(x + bw / 2).toFixed(1)}" y="${Math.max(14, y - 5).toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-size="10.5" font-family="var(--mono)">${v}</text>`;
          out += `<text x="${(x + bw / 2).toFixed(1)}" y="185" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">${esc(d)}</text>`;
        });
        svg.innerHTML = out;
      }
      if (exOut && p) {
        exOut.innerHTML = (p.examples || []).slice(0, 4).map((e) => `<div class="inset-note" style="margin-bottom:8px"><strong>${esc(e.jurabk)} ${esc(e.enbez)} (${e.year})</strong> — ${esc(e.snippet)}</div>`).join("");
      }
    }
    const debouncedPhraseSearch = debounce(() => {
      renderVocabPanel();
      const count = document.querySelectorAll("#phraseGrid [data-ph]").length;
      window.NORMVM_A11Y?.announcePolite(
        isDe() ? `${count} Rechtsbegriffe gefunden.` : `${count} statutory phrases shown.`,
        300
      );
    }, 120);
    document.getElementById("phraseSearchInput")?.addEventListener("input", debouncedPhraseSearch);


    appCtx.setUpdateGgPlayBtn(_updateGgPlayBtn);
    appCtx.hooks.onGraphUpdated.push(() => {
      jengaGraphReady = false;
      syncJengaIndices();
    });

    return {
      ensureGgMilestones,
      ensureJengaGraph,
      renderEraChart,
      renderGgRing,
      renderJengaActive,
      renderReadabilityLollipop,
      renderDnaStrips,
      renderDefsPanel,
      renderStatesPanel,
      renderVocabPanel,
      cancelPending: () => debouncedPhraseSearch.cancel(),
      getJengaCanvasWidth: () => (jengaCanvas ? jengaCanvas.getBoundingClientRect().width : 0),
      handleRepealHash: (slug) => {
        syncCoreIndices();
        syncGraphIndices();
        jengaMode = "laws";
        selectJengaStatute(slug, true);
        hydrated.jenga = true;
        hydratedActs.add("corpus");
        (jengaCanvas?.closest(".figure-stage") || document.getElementById("corpus"))?.scrollIntoView({ behavior: "smooth" });
      },
      handlePhraseHash: (term) => {
        syncCoreIndices();
        switchCorpTab("vocab");
        const keys = Object.keys(F.phrase_index || {});
        const match = keys.find((k) => k.toLowerCase() === String(term).toLowerCase()) || keys.find((k) => k.toLowerCase().includes(String(term).toLowerCase()));
        if (match) selPhrase = match;
        const inp = document.getElementById("phraseSearchInput");
        if (inp) inp.value = match ? "" : String(term);
        renderVocabPanel();
        hydratedActs.add("corpus");
        (document.getElementById("corpPanelVocab")?.closest(".figure-stage") || document.getElementById("corpus"))?.scrollIntoView({ behavior: "smooth" });
      },
      handleDefHash: (term) => {
        syncCoreIndices();
        switchCorpTab("defs");
        const keys = Object.keys(F.legal_definitions || {});
        const match = keys.find((k) => k.toLowerCase() === String(term).toLowerCase()) || keys.find((k) => k.toLowerCase().includes(String(term).toLowerCase()));
        if (match) selDef = match;
        renderDefsPanel();
        hydratedActs.add("corpus");
        (document.getElementById("corpPanelDefs")?.closest(".figure-stage") || document.getElementById("corpus"))?.scrollIntoView({ behavior: "smooth" });
      },
    };
  };
})();
