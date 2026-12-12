// Lazy-loaded Article II Renderers (990-Finding Defect Summary & Explorer)
(function () {
  "use strict";
  window.NORMVM_SECTION_FACTORIES = window.NORMVM_SECTION_FACTORIES || {};
  window.NORMVM_SECTION_FACTORIES.defects = function initDefectsSection(ctx) {
    const {
      D, F, isDe, fmtInt, esc, debounce, renderSimplePager,
      ensureCorpusIndexes, hydrated, hydratedActs,
    } = ctx;
    const syncCoreIndices = ensureCorpusIndexes;

    // =========================================================================
    // ARTICLE II: COMPLETE 990-FINDING DEFECT SUMMARY & EXPLORER
    // =========================================================================
    const defSummarySvg = document.getElementById("defectSummarySvg");
    function renderDefectSummarySvg() {
      if (!defSummarySvg || !F) return;
      const ghostW = Number(F?.totals?.pure_ghost_min_words ?? 0);
      const items = [
        { key: "dangling", cnt: (F.dangling_findings || []).length, color: "var(--defect)", en: "Broken Internal References (Dangling / Repealed)", de: "Ins Leere führende Binnenverweise" },
        { key: "dm", cnt: (F.dm_residues || []).length, color: "var(--caution)", en: "Active D-Mark Clauses (2026 Federal XML)", de: "Aktive D-Mark-Beträge im Bundesrecht 2026" },
        { key: "zombies", cnt: (F.zombie_sunsets || []).length, color: "var(--open)", en: "Past-Date Sunset & Reunification Clauses", de: "Abgelaufene Frist- & Stichtagsklauseln" },
        { key: "ghosts", cnt: (F.ghost_cemetery || []).length, color: "var(--abstain)", en: `Unreferenced Acts (${ghostW.toLocaleString("en-US")} words)`, de: `Unreferenzierte Rechtsakte (${ghostW.toLocaleString("de-DE")} Wörter)` },
        { key: "traps", cnt: (D.traps || []).length, color: "var(--verified)", en: "Machine-Proved Cross-Code Collisions & Cliffs", de: "In Lean 4 bewiesene Normkollisionen & Sprünge" },
        { key: "cycles", cnt: (F.definitional_cycles || []).length, color: "var(--ink)", en: "Circular Definitional Loop (InvZulG 1991)", de: "Zirkuläre Legaldefinition (InvZulG 1991)" },
      ];
      const W = 940, padL = 395, padR = 65, rowH = 34, topY = 20;
      const plotW = W - padL - padR;
      const maxC = 550;
      let svg = "";
      items.forEach((it, idx) => {
        const y = topY + idx * rowH;
        const bw = Math.max(4, (it.cnt / maxC) * plotW);
        const lbl = isDe() ? it.de : it.en;
        const ariaLbl = isDe()
          ? `${lbl}: ${fmtInt(it.cnt)} Einträge. Enter öffnet das Register.`
          : `${lbl}: ${fmtInt(it.cnt)} findings. Press Enter to open ledger.`;
        svg += `<g class="def-sum-row" data-jump-def="${it.key}" role="button" focusable="true" aria-label="${esc(ariaLbl)}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 18}" text-anchor="end" fill="var(--ink-2)" font-size="12.5" font-family="var(--sans)">${esc(lbl)}</text>`;
        svg += `<rect x="${padL}" y="${y + 5}" width="${bw.toFixed(1)}" height="18" fill="${it.color}" opacity="0.88" rx="1" />`;
        svg += `<text x="${(padL + bw + 8).toFixed(1)}" y="${y + 18}" fill="var(--ink)" font-size="12.5" font-weight="600" font-family="var(--mono)">${fmtInt(it.cnt)}</text>`;
        svg += `</g>`;
      });
      defSummarySvg.innerHTML = svg;
      const activateDefRow = (g) => {
        defTab = g.getAttribute("data-jump-def");
        defPage = 0;
        renderDefectExplorer();
        document.getElementById("defectLedgerStage")?.scrollIntoView({ behavior: "smooth", block: "start" });
      };
      defSummarySvg.querySelectorAll("[data-jump-def]").forEach((g) => {
        g.addEventListener("click", () => activateDefRow(g));
      });
      if (window.NormVmA11y) {
        window.NormVmA11y.bindRovingGroup(defSummarySvg, "g.def-sum-row", {
          onActivate: activateDefRow,
        });
      }
    }

    let defTab = "traps";
    let defPage = 0;
    const DEF_PAGE_SIZE = 20;
    const defHead = document.getElementById("defectHead");
    const defBody = document.getElementById("defectBody");
    const defPager = document.getElementById("defectPager");
    const defNote = document.getElementById("defectCountNote");
    const defSearch = document.getElementById("defectSearch");
    const defDistinct = document.getElementById("defectDistinctChk");
    const defDetail = document.getElementById("defectDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(defDetail);

    const TRAP_LOCALE = {
      day22_double_bind: {
        en: {
          headline: "Day-22 Insolvency vs. Social Security Double Bind",
          trace: "Day 22 past § 17 InsO onset: § 15b(8) shields § 69 AO taxes, leaving § 266a StGB unshielded (0/32 safe corners).",
        },
        de: {
          tag: "InsO § 15b Abs. 8 vs. StGB § 266a",
          headline: "Tag-22-Pflichtenkollision zwischen § 15b InsO und § 266a StGB",
          trace: "Ab Tag 22 nach Zahlungsunfähigkeit schützt § 15b Abs. 8 InsO zwar Steuern (§ 69 AO), spart aber Sozialabgaben (§ 266a StGB) aus (0/32 sichere Eckfälle).",
          summary: "Nach Ablauf der 21-Tages-Frist schützt § 15b Abs. 8 InsO fristgerechte Steuerabführungen (§ 69 AO), nicht jedoch Arbeitnehmeranteile zur Sozialversicherung (§ 266a StGB). Erst Insolvenzantrag (§ 15a InsO) mit Verwalterzustimmung oder Selbstanzeige (§ 266a Abs. 6 StGB) stellt alle 32 Auslegungswelten sicher.",
          cure: "Ganzzahlig geprüfte Sanierungsfolge: Insolvenzantrag + Verwalterzustimmung bzw. § 266a Abs. 6 StGB → 32/32 sichere Welten.",
        },
      },
      one_cent_illiquidity: {
        en: {
          headline: "+1 Cent Crosses the 10.00% Illiquidity Cliff",
          trace: "At €100,000 due: €90,000.00 liquid = 10.00% gap (illiquid, 24/32 trap) vs. €90,000.01 = 9.9999% (32/32 safe).",
        },
        de: {
          tag: "InsO § 17 Abs. 2 · BGH IX ZR 123/04",
          headline: "+1\u00A0Cent überschreitet die 10,00\u00A0%-Zahlungsunfähigkeitsschwelle",
          trace: "Bei 100.000\u00A0€ Fälligkeiten: 90.000,00\u00A0€ liquide = 10,00\u00A0% Lücke (illiquide, 24/32 blockierte Eckfälle) vs. 90.000,01\u00A0€ = 9,9999\u00A0% (32/32 sichere Eckfälle).",
          summary: "Gegenüber 100.000,00\u00A0€ fälligen Verbindlichkeiten begründen 90.000,00\u00A0€ Liquidität exakt 10,0000\u00A0% Deckungslücke (BGH IX ZR 123/04). Ein zusätzlicher Cent (90.000,01\u00A0€) senkt die Lücke auf 9,9999\u00A0% und beseitigt die Zahlungseinstellung.",
          cure: "Exakte ganzzahlige Kreuzmultiplikation (Lücke × 10 ≥ Fälligkeit) verhindert Rundungsdrift zwischen Lean 4 und Rust.",
        },
      },
      bavaria_berlin_holiday: {
        en: {
          headline: "Fronleichnam Saves Bavaria While Berlin Defaults",
          trace: "2026-05-14 + 21d hits 2026-06-04: Bavaria (Fronleichnam) shifts to June 5 (+1d via BGB § 193); Berlin does not.",
        },
        de: {
          tag: "BGB § 193 · FTG BY vs. FTG BE",
          headline: "Fronleichnam rettet die bayerische Frist, während sie in Berlin verstreicht",
          trace: "14.05.2026 + 21 Tage = 04.06.2026: Bayern verschiebt per Feiertagsgesetz nach § 193 BGB auf den 05.06.; Berlin hat Werktag.",
          summary: "Eine ab 14.05.2026 laufende 21-Tages-Frist endet am Donnerstag, 04.06.2026 (Fronleichnam). In München verlängert § 193 BGB i. V. m. BayFTG die Frist auf Freitag, 05.06.2026; in Berlin verstreicht die Frist bereits am 04.06.2026.",
          cure: "Auswertung aller 16 Landesfeiertagsgesetze per Bitmaske vor jeder Fristberechnung nach § 193 BGB.",
        },
      },
      valid_yet_forbidden: {
        en: {
          headline: "The Valid-Yet-Forbidden M&A Agency Trap",
          trace: "External power valid (§ 37(2) GmbHG, 32/32) collides with missing internal consent (§§ 37(1), 43(2)) → 0/32 safe.",
        },
        de: {
          tag: "GmbHG § 37 Abs. 2 vs. §§ 37 Abs. 1, 43 Abs. 2",
          headline: "Wirksam im Außenverhältnis, pflichtwidrig im Innenverhältnis (§ 37 GmbHG)",
          trace: "Vertretungsmacht unbeschränkt wirksam (§ 37 Abs. 2 GmbHG, 32/32 Eckfälle), aber Innenverbot verletzt (§ 43 Abs. 2) → 0/32 sichere Eckfälle.",
          summary: "Schließt ein alleinvertretungsberechtigter Geschäftsführer einen notariellen Anteilsverkauf über 500.000\u00A0€ ohne internen Gesellschafterbeschluss (>100.000\u00A0€), bindet der Vertrag die GmbH außenwirksam (§ 37 Abs. 2 GmbHG), löst jedoch im Innenverhältnis Schadensersatz nach § 43 Abs. 2 GmbHG aus.",
          cure: "Trennung von rechtlichem Können und Dürfen plus vorheriger Gesellschafterbeschluss → 32/32 Welten sicher.",
        },
      },
      stimmverbot_47_4: {
        en: {
          headline: "Dual Stimmverbot Exclusion Flips Majorities",
          trace: "8,500 bps cast yes, 4,000 bps conflicted: subtracting from both gives 4,500/6,000 = 75.00% (passes UmwG § 50).",
        },
        de: {
          tag: "GmbHG § 47 Abs. 4 · UmwG § 50",
          headline: "Doppelabzug beim Stimmverbot (§ 47 Abs. 4 GmbHG) kippt Mehrheitsquoten",
          trace: "85,00 % Ja-Stimmen, 40,00 % ausgeschlossen: Kürzung in Zähler und Nenner ergibt 45 / 60 = 75,00 % (§ 50 UmwG erreicht).",
          summary: "Sind 4.000 Basispunkte (40 %) wegen Insichgeschäft oder Entlastung nach § 47 Abs. 4 GmbHG vom Stimmrecht ausgeschlossen, müssen diese Anteile sowohl im Zähler als auch im Nenner abgezogen werden.",
          cure: "Exakte ganzzahlige Verhältnisprüfung auf dem stimmberechtigten Restkapital.",
        },
      },
      erbstg_90m_cliff: {
        en: {
          headline: "+€1 Triggers a +€4,050,030 Inheritance Tax Cliff",
          trace: "€89,999,999 → 15% relief (€22,829,970 tax) vs. €90,000,000 → 0% relief (€26,880,000 tax).",
        },
        de: {
          tag: "ErbStG § 13c Abs. 1 S. 2 · Art. 3 GG",
          headline: "+1 € Erwerbswert löst +4.050.030 € Erbschaftsteuer-Sprung aus (§ 13c ErbStG)",
          trace: "89.999.999 € → 15 % Abschlag (22.829.970 € Steuer) vs. 90.000.000 € → 0 % Abschlag (26.880.000 € Steuer).",
          summary: "Unter der Optionsverschonung (§ 13a Abs. 10 ErbStG) sinkt der Abschlag je volle 750.000 € über 26 Mio. € um einen Prozentpunkt auf 15 % bei 89.999.999 € — und fällt bei 90.000.000 € schlagartig auf 0 %.",
          cure: "Geprüft über vier Reformmodelle zu BVerfG 1 BvR 804/22 ohne Gleitkommaarithmetik.",
        },
      },
      vc_waterfall_cliff: {
        en: {
          headline: "€41M vs. €45M Exit: Founders Lose €2.20M When Exit Grows",
          trace: "€41M exit → €32.80M common vs. €45M exit (15% binary VSOP triggered) → €30.60M common (−€2.20M).",
        },
        de: {
          tag: "Beteiligungswasserfall · VSOP vs. GESSI",
          headline: "Exit steigt von 41 auf 45 Mio. €, Gründererlös fällt um 2,20 Mio. €",
          trace: "41 Mio. € Exit → 32,80 Mio. € Stammanteil vs. 45 Mio. € Exit (15-%-VSOP-Sprung) → 30,60 Mio. € (−2,20 Mio. €).",
          summary: "Eine diskrete 44-Mio.-€-VSOP-Zielschwelle (15 % des Gesamterlöses) kehrt den Auszahlungs-Wasserfall um: Bei 41 Mio. € Exit erhalten Stammaktionäre 32,80 Mio. €, bei 45 Mio. € hingegen nur 30,60 Mio. €.",
          cure: "Ein stetiger GESSI-Ausübungspreis stellt die Monotonie wieder her (35,87 Mio. € Stammanteil bei 45 Mio. € Exit).",
        },
      },
      xml_dm_dangling: {
        en: {
          headline: "1 USD = 1.70 DM & Unexecutable 2024 AML Cross-Refs",
          trace: "GwG § 55(3b) → missing § 50c; BörsG § 50(2) → repealed § 26e; SachenR-DV § 12 pegs 1 USD = 1.70 DM.",
        },
        de: {
          tag: "SachenR-DV § 12 · GwG § 55 Abs. 3b",
          headline: "1 US-Dollar = 1,70 DM & Verweis auf fehlenden § 50c GwG (Bundesrecht 2026)",
          trace: "GwG § 55 Abs. 3b → fehlender § 50c; BörsG § 50 → aufgehobener § 26e; SachenR-DV § 12 normiert noch 1,70 DM.",
          summary: "Die Volltextprüfung aller 6.153 XML-Dateien dokumentiert 365 aktive D-Mark-Werte (u. a. SachenR-DV § 12) sowie 519 geprüfte defekte interne Querverweise wie § 55 Abs. 3b GwG auf den nicht existierenden § 50c.",
          cure: "Bereinigung historischer Verweisungen senkte Scheintreffer um 15,10 Prozentpunkte vor der Katalogisierung.",
        },
      },
    };

    let trapsList = Array.isArray(D.traps) ? D.traps : [];
    const trapById = new Map(trapsList.map((t) => [t.id, t]));
    let defSearchIndexesReady = false;
    let dangSearchIdx = [];
    let dmSearchIdx = [];
    let zombSearchIdx = [];
    let ghostSearchIdx = [];
    function ensureDefSearchIndexes() {
      if (defSearchIndexesReady || (!F?.dangling_findings && !D.traps?.length)) return;
      defSearchIndexesReady = true;
      trapsList = Array.isArray(D.traps) ? D.traps : [];
      trapById.clear();
      trapsList.forEach((t) => trapById.set(t.id, t));
      if (typeof trapSearchCache === "object" && trapSearchCache) {
        trapSearchCache.en = null;
        trapSearchCache.de = null;
      }
      dangSearchIdx = (F?.dangling_findings || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.slug}\0${x.src}\0${x.tgt}\0${x.snippet}`.toLowerCase(),
      }));
      dmSearchIdx = (F?.dm_residues || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.slug}\0${x.raw}\0${x.snippet}`.toLowerCase(),
      }));
      zombSearchIdx = (F?.zombie_sunsets || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.enbez}\0${x.category || ""}\0${x.snippet}`.toLowerCase(),
      }));
      ghostSearchIdx = (F?.ghost_cemetery || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.title}\0${x.role || ""}`.toLowerCase(),
      }));
    }
    const locTrap = (x) => {
      const ov = (TRAP_LOCALE[x.id] && TRAP_LOCALE[x.id][isDe() ? "de" : "en"]) || {};
      return {
        ...x,
        tag: ov.tag || x.tag,
        headline: ov.headline || x.headline,
        trace: ov.trace || x.trace,
        summary: ov.summary || x.summary,
        cure: ov.cure || x.cure,
      };
    };
    const trapSearchCache = { en: null, de: null };
    const getTrapSearchIdx = () => {
      const lang = isDe() ? "de" : "en";
      if (!trapSearchCache[lang]) {
        trapSearchCache[lang] = trapsList.map((raw) => {
          const item = locTrap(raw);
          return { item, key: `${item.tag}\0${item.headline}\0${item.summary}`.toLowerCase() };
        });
      }
      return trapSearchCache[lang];
    };
    let defLastRows = [];

    function renderDefectExplorer() {
      if (!defBody || !defHead || !F) return;
      ensureDefSearchIndexes();
      const defTabBtns = document.querySelectorAll("[data-def-tab]");
      let activeDefBtn = null;
      defTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-def-tab") === defTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeDefBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(defTabBtns, activeDefBtn);
      const q = (defSearch?.value || "").trim().toLowerCase();
      const useDistinct = Boolean(defDistinct?.checked) && !q;

      const traps = trapsList;
      const dang = (F.dangling_findings || []);
      const dms = (F.dm_residues || []);
      const zombs = (F.zombie_sunsets || []);
      const ghosts = (F.ghost_cemetery || []);
      const cycs = (F.definitional_cycles || []);

      if (defTab === "traps") {
        defHead.innerHTML = isDe()
          ? `<tr><th>#</th><th>Vorschriften</th><th>Befund</th><th>Lean-4-Beweis / Ergebnis</th></tr>`
          : `<tr><th>#</th><th>Statutes</th><th>Finding</th><th>Proof / Measured Effect</th></tr>`;
        const idxList = getTrapSearchIdx();
        const rows = q ? idxList.filter((e) => e.key.includes(q)).map((e) => e.item) : idxList.map((e) => e.item);
        defLastRows = rows;
        if (defNote) defNote.textContent = `${rows.length} / ${traps.length}`;
        defBody.innerHTML = rows.map((x) => `
          <tr class="clickable" data-def-kind="trap" data-def-id="${esc(x.id)}">
            <td class="mono"><button type="button" class="table-row-btn">${esc(x.num)}</button></td>
            <td class="mono" style="font-size:0.79rem">${esc(x.tag)}</td>
            <td><strong>${esc(x.headline)}</strong></td>
            <td style="font-size:0.81rem">${esc(x.trace)}</td>
          </tr>`).join("");
        if (defPager) defPager.innerHTML = "";
      } else if (defTab === "dangling") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Fundstelle</th><th>Zielverweis</th><th>Typ</th><th>Wortlaut</th></tr>`
          : `<tr><th>Source</th><th>Broken Target</th><th>Kind</th><th>Statutory Snippet</th></tr>`;
        let rows = q ? dangSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : dang;
        if (useDistinct) {
          const seen = {};
          rows = rows.filter((x) => { seen[x.jurabk] = (seen[x.jurabk] || 0) + 1; return seen[x.jurabk] <= 2; });
        }
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = isDe() ? `${fmtInt(rows.length)} Treffer (Gesamt: ${fmtInt(dang.length)})` : `${fmtInt(rows.length)} shown (Total audited: ${fmtInt(dang.length)})`;
        defBody.innerHTML = slice.map((x, idx) => {
          const kindLbl = x.type === "MISSING_TARGET_NORM"
            ? (isDe() ? "Ziel fehlt" : "Missing target")
            : (isDe() ? "Aufgehoben" : "Repealed");
          return `
            <tr class="clickable" data-def-kind="dang" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
              <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.src)}</span></button></td>
              <td class="mono def-ink">→ ${esc(x.tgt)}</td>
              <td><span class="tag def">${kindLbl}</span></td>
              <td style="font-size:0.81rem">${esc(x.snippet.slice(0, 110))}…</td>
            </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else if (defTab === "dm") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Norm</th><th>DM-Betrag</th><th>Kategorie</th><th>Jahr</th></tr>`
          : `<tr><th>Statute</th><th>Provision</th><th>D-Mark Amount</th><th>Category</th><th>Year</th></tr>`;
        let rows = q ? dmSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : dms;
        if (useDistinct) {
          const seen = {};
          rows = rows.filter((x) => { seen[x.jurabk] = (seen[x.jurabk] || 0) + 1; return seen[x.jurabk] <= 2; });
        }
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = isDe() ? `${fmtInt(rows.length)} Treffer (Gesamt: ${fmtInt(dms.length)})` : `${fmtInt(rows.length)} shown (Total active DM: ${fmtInt(dms.length)})`;
        defBody.innerHTML = slice.map((x, idx) => {
          const catLbl = x.cat === "ACTIVE_POST_2001_DM_RESIDUE"
            ? (isDe() ? "Nach 2001" : "Post-2001")
            : (isDe() ? "Vor Euro" : "Pre-Euro");
          return `
            <tr class="clickable" data-def-kind="dm" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
              <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span></td>
              <td class="mono">${esc(x.enbez)}</td>
              <td class="mono cau-ink"><strong>${esc(x.raw)}</strong></td>
              <td><span class="tag cau">${catLbl}</span></td>
              <td class="mono">${x.year || "—"}</td>
            </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else if (defTab === "zombies") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Kategorie</th><th>Fristdatum</th><th class="num">Überfällig</th><th>Wortlaut</th></tr>`
          : `<tr><th>Statute</th><th>Category</th><th>Sunset Date</th><th class="num">Overdue</th><th>Context Excerpt</th></tr>`;
        const rows = q ? zombSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : zombs;
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = `${rows.length} / ${zombs.length}`;
        defBody.innerHTML = slice.map((x, idx) => {
          const isReunif = x.category === "reunification_cutoff";
          const catLbl = isDe()
            ? (isReunif ? "Wiedervereinigungs-Stichtag" : "Abgelaufene Frist")
            : (isReunif ? "Reunification Cutoff" : "Obsolete Sunset");
          const catCls = isReunif ? "open" : "defect";
          return `<tr class="clickable" data-def-kind="zomb" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.enbez)}</span></button></td>
            <td><span class="verdict-pill ${catCls}">${esc(catLbl)}</span></td>
            <td class="mono">${esc(x.date)}</td>
            <td class="num def-ink">${x.years_overdue} ${isDe() ? "J." : "yrs"}</td>
            <td style="font-size:0.81rem">${esc(x.snippet.slice(0, 120))}…</td>
          </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else if (defTab === "ghosts") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Einordnung</th><th>Titel</th><th class="num">Jahr</th><th class="num">Normen</th><th class="num">Wörter</th></tr>`
          : `<tr><th>Statute</th><th>Classification</th><th>Title</th><th class="num">Year</th><th class="num">Norms</th><th class="num">Words</th></tr>`;
        const rows = q ? ghostSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : ghosts;
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = `${rows.length} / ${ghosts.length}`;
        defBody.innerHTML = slice.map((x) => {
          const isPre = x.role === "pre_2000_unreferenced";
          const roleLbl = isDe()
            ? (isPre ? "Vor 2000 unreferenziert" : "Durchführungs-/Einzel-VO")
            : (isPre ? "Pre-2000 Unreferenced" : "Leaf Ordinance");
          const aufTag = x.has_enabling_clause ? ` <span class="mono mute" style="font-size:0.72rem">(Art. 80 GG)</span>` : "";
          return `<tr>
            <td><strong>${esc(x.jurabk)}</strong><br><span class="mono mute" style="font-size:0.74rem">${esc(x.slug)} · ${esc(x.sha)}</span></td>
            <td><span class="verdict-pill ${isPre ? "defect" : "open"}">${esc(roleLbl)}</span>${aufTag}</td>
            <td>${esc(x.title)}</td>
            <td class="num">${x.year}</td>
            <td class="num">${x.active_norms}</td>
            <td class="num">${fmtInt(x.words)}</td>
          </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Beteiligte Normen</th><th>Typ</th><th>Auszug</th></tr>`
          : `<tr><th>Statute</th><th>Cycle Nodes</th><th>Type</th><th>Excerpt</th></tr>`;
        defLastRows = cycs;
        if (defNote) defNote.textContent = `${cycs.length} / ${cycs.length}`;
        defBody.innerHTML = cycs.map((x) => `
          <tr>
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono mute">${esc(x.sha)}</span></td>
            <td class="mono">${esc((x.nodes || []).join(" ↔ "))}</td>
            <td><span class="tag">${isDe() && x.cycle_type === "DEFINITIONAL_CYCLE" ? "ZIRKELSCHLUSS" : esc(x.cycle_type)}</span></td>
            <td style="font-size:0.82rem">${esc(x.snippet)}</td>
          </tr>`).join("");
        if (defPager) defPager.innerHTML = "";
      }
    }
    if (defBody) {
      defBody.addEventListener("click", (e) => {
        const tr = e.target.closest("tr[data-def-kind]");
        if (!tr || !defDetail) return;
        const kind = tr.getAttribute("data-def-kind");
        if (kind === "trap") {
          const raw = trapById.get(tr.getAttribute("data-def-id"));
          if (!raw) return;
          const x = locTrap(raw);
          defDetail.innerHTML = `<strong>${esc(x.headline)}</strong> (${esc(x.tag)})<br>${esc(x.summary)}<blockquote class="statute-quote">${esc(x.statute_quote)}</blockquote><span class="mono mute">${esc(x.lean_theorem)} · ${esc(x.cure)}</span>`;
        } else if (kind === "dang") {
          const x = defLastRows[Number(tr.getAttribute("data-def-idx"))];
          if (!x) return;
          defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.src)} → ${esc(x.tgt)}</strong> (<span class="mono">${esc(x.type)}</span>)<blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">${esc(x.reason)} · XML SHA-256: ${esc(x.sha)}</span>`;
        } else if (kind === "dm") {
          const x = defLastRows[Number(tr.getAttribute("data-def-idx"))];
          if (!x) return;
          defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.enbez)} — ${esc(x.raw)}</strong><blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">${esc(x.cat)} · XML SHA-256: ${esc(x.sha)}</span>`;
        } else if (kind === "zomb") {
          const x = defLastRows[Number(tr.getAttribute("data-def-idx"))];
          if (!x) return;
          const isReunif = x.category === "reunification_cutoff";
          const catLbl = isDe()
            ? (isReunif ? "Wiedervereinigungs-Stichtag (Einigungsvertrag/Übergang)" : "Abgelaufene Fristklausel")
            : (isReunif ? "Reunification Cutoff" : "Obsolete Sunset");
          defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.enbez)}</strong> · <span class="mono">${esc(catLbl)}</span> (${isDe() ? "Stichtag" : "date"} ${esc(x.date)})<blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">XML SHA-256: ${esc(x.sha)}</span>`;
        }
      });
    }
    const debouncedDefSearch = debounce(() => {
      defPage = 0;
      renderDefectExplorer();
      if (defNote?.textContent) window.NORMVM_A11Y?.announcePolite(defNote.textContent, 300);
    }, 120);
    const defTabsAll = document.querySelectorAll("[data-def-tab]");
    const selectDefTab = (b) => { debouncedDefSearch.cancel(); defTab = b.getAttribute("data-def-tab"); defPage = 0; renderDefectExplorer(); };
    defTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectDefTab(b));
    });
    if (defTabsAll.length) {
      window.NORMVM_A11Y?.initTablist(defTabsAll[0].closest("[role='tablist']"), defTabsAll, selectDefTab);
    }
    defSearch?.addEventListener("input", debouncedDefSearch);
    defDistinct?.addEventListener("change", () => {
      debouncedDefSearch.cancel();
      defPage = 0;
      renderDefectExplorer();
      if (defNote?.textContent) window.NORMVM_A11Y?.announcePolite(defNote.textContent, 300);
    });

    ctx.hooks.onMetaUpdated.push(() => ensureDefSearchIndexes());

    return {
      renderDefectSummarySvg,
      renderDefectExplorer,
      ensureDefSearchIndexes,
      cancelPending: () => debouncedDefSearch.cancel(),
      handleDefectHash: (tab) => {
        if (["all", "traps", "dangling", "dm", "sunsets", "ghosts", "cycles"].includes(tab)) {
          defTab = tab;
          defPage = 0;
        }
        renderDefectSummarySvg();
        renderDefectExplorer();
        hydrated.defects = true;
        hydratedActs.add("defects");
        document.getElementById("defects")?.scrollIntoView({ behavior: "smooth" });
      },
    };
  };
})();
