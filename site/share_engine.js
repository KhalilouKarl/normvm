// NormVM Archival Share Card (Canvas PNG) & 2-Page Brief Generator (Zero External Fonts/Network)
(function () {
  "use strict";

  function parseHashParams() {
    const raw = (window.location.hash || "").replace(/^#/, "");
    const out = {};
    if (!raw) return out;
    for (const part of raw.split("&")) {
      const idx = part.indexOf("=");
      if (idx < 0) continue;
      const k = decodeURIComponent(part.slice(0, idx));
      const v = decodeURIComponent(part.slice(idx + 1));
      out[k] = v;
    }
    return out;
  }

  function setHashParam(key, val) {
    try {
      const p = parseHashParams();
      if (val === null || val === undefined || val === "") delete p[key];
      else p[key] = String(val);
      const encoded = Object.entries(p)
        .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(v)}`)
        .join("&");
      if (encoded) window.history.replaceState(null, "", "#" + encoded);
    } catch (_) {}
  }

  function applyCurrentHash() {
    const p = parseHashParams();
    const handlers = window.NORMVM_HASH_HANDLERS || {};
    if (p.repeal && handlers.repeal) handlers.repeal(p.repeal);
    if (p.cliff && handlers.cliff) handlers.cliff(p.cliff);
    if (p.inso && handlers.inso) handlers.inso(p.inso);
    if (p.trap && handlers.trap) handlers.trap(p.trap);
    if (p.defect && handlers.defect) handlers.defect(p.defect);
    if (p.progress && handlers.progress) handlers.progress(p.progress);
    if (p.phrase && handlers.phrase) handlers.phrase(p.phrase);
    if (p.def && handlers.def) handlers.def(p.def);
    if (p.pr && handlers.pr) handlers.pr(p.pr);
  }

  function getLang() {
    return (document.documentElement.lang || "en").toLowerCase().startsWith("de") ? "de" : "en";
  }

  function isDe() {
    return getLang() === "de";
  }

  function fmtNum(n, de) {
    return Number(n).toLocaleString(de ? "de-DE" : "en-US");
  }

  function ensureStateForShareKind(kind) {
    if (typeof window.NORMVM_ENSURE_ACT_HYDRATED !== "function") return;
    if (kind === "cliff") window.NORMVM_ENSURE_ACT_HYDRATED("cliffs");
    else if (kind === "inso") window.NORMVM_ENSURE_ACT_HYDRATED("dilemmas");
  }

  function getShareContext(kind) {
    ensureStateForShareKind(kind);
    const D = window.NORMVM_DATA || {};
    const F = window.NORMVM_FORENSICS || {};
    const S = window.NORMVM_STATE || {};
    const prog = (F.progress_ledger && F.progress_ledger.summary) || D.progress_summary || {};
    const st = F.totals || D.totals_summary || {};
    const de = isDe();

    if (kind === "cliff") {
      const cState = S.cliff || {};
      const mode = cState.mode || "bkgg";
      if (mode === "erbstg") {
        const valStr = cState.valFormatted || (de ? "90.000.000 €" : "€90,000,000");
        const taxStr = cState.taxFormatted || (de ? "26.880.000,00 €" : "€26,880,000.00");
        return {
          kind: "cliff",
          kicker: de ? "NORMVM · ERBSCHAFTSTEUER-SPRUNG (§ 13C ERBSTG)" : "NORMVM · ERBSTG § 13C STEP DISCONTINUITY",
          title: de ? "1 € mehr veranlasst +4.050.030 € Erbschaftsteuer." : "Adding €1 Triggers a +€4,050,030 Tax Jump.",
          subtitle: de
            ? `Beim Überschreiten von 90.000.000 € begünstigtem Vermögen sinkt der Verschonungsabschlag nach § 13c ErbStG von 15 % auf 0 %. Stand: ${valStr}.`
            : `Crossing €90,000,000 in eligible business value drops § 13c ErbStG exemption from 15% to 0% instantaneously. Current value: ${valStr}.`,
          statBig: de ? "+4,05 Mio. €" : "+€4,050,030",
          statLabel: de ? `Steuersprung bei 90.000.000 € (${taxStr})` : `Marginal tax jump at €90,000,000 (${taxStr})`,
          accent: "#9B2C2C",
          clause: "ErbStG § 13c Abs. 1 S. 2 · BVerfG 1 BvR 804/22",
          quote: de
            ? "89.999.999 € → 15 % Abschlag | 90.000.000 € → 0 % Abschlag (+4.050.030 €)."
            : "€89,999,999 -> 15% relief | €90,000,000 -> 0% relief (+€4,050,030 tax).",
          rows: de
            ? [["BEWIESENE BASIS", "ErbStG2026.erbstg_13c_option_90m_cliff_witness"], ["RECHENMODELL", "64-Bit-Ganzzahl · 0 Gleitkomma"], ["VERFAHREN", "Anhängig BVerfG 1 BvR 804/22"]]
            : [["LEAN 4 WITNESS", "ErbStG2026.erbstg_13c_option_90m_cliff_witness"], ["ARITHMETIC", "64-bit integer · 0 floating point"], ["STATUS", "Pending BVerfG 1 BvR 804/22"]],
          hashKey: "cliff",
          hashVal: "erbstg",
        };
      }
      if (mode === "waterfall") {
        return {
          kind: "cliff",
          kicker: de ? "NORMVM · VC-WASSERFALL-ANALYSE" : "NORMVM · VC LIQUIDATION WATERFALL",
          title: de ? "Ein Exit von 45 Mio. € zahlt Gründern 2,20 Mio. € weniger aus." : "When a €45M Exit Pays Founders €2.20M Less.",
          subtitle: de
            ? "Eine diskrete 44-Mio.-€-VSOP-Schwelle (15 %) senkt den Stammanteilserlös von 32,80 Mio. € (bei 41 Mio. €) auf 30,60 Mio. € (bei 45 Mio. €)."
            : "A binary €44M VSOP hurdle (15%) reduces common proceeds from €32.80M at a €41M exit to €30.60M at €45M; continuous GESSI strike restores €35.87M.",
          statBig: de ? "−2,20 Mio. €" : "−€2.20M",
          statLabel: de ? "Stammanteil-Rückgang (41 Mio. € → 45 Mio. € Exit)" : "Common payout drop (€41M → €45M exit)",
          accent: "#9B2C2C",
          clause: "WaterfallDE · 2^4 Nash Equilibrium",
          quote: de
            ? "Exit 41 Mio. € → 32.800.000 € vs. Exit 45 Mio. € → 30.600.000 € (−2.200.000 €)."
            : "Exit €41M -> Common €32,800,000 vs. Exit €45M -> Common €30,600,000 (−€2,200,000).",
          rows: de
            ? [["LEAN 4 BEWEIS", "WaterfallDE.waterfall_nash_exact_conservation"], ["LÖSUNG", "GESSI stetig → 35.866.666,68 €"], ["MODELL", "Exaktes 2^4-Gleichgewicht"]]
            : [["LEAN 4 PROOF", "WaterfallDE.waterfall_nash_exact_conservation"], ["CONTINUOUS CURE", "GESSI strike → €35,866,666.68"], ["EQUILIBRIUM", "Exact 2^4 Nash clearing"]],
          hashKey: "cliff",
          hashVal: "waterfall",
        };
      }
      return {
        kind: "cliff",
        kicker: de ? "NORMVM · TRANSFERENTZUG BKGG § 6A" : "NORMVM · BKGG § 6A BENEFIT CLIFF",
        title: de ? "+1 € mehr Bruttolohn kostet 99,64 € netto." : "Earning +€1 Gross Costs a Family €99.64 Net.",
        subtitle: de
          ? "Bei einem Paar mit einem Kind qualifizieren 2.008 € brutto für KiZ (297,00 €) und WoGG (498,00 €), beenden 895,43 € SGB II und senken das verfügbare Netto von 2.750,00 € auf 2.650,36 €."
          : "For a couple with one child moving from €2,007 to €2,008 monthly gross, qualifying for KiZ (€297.00) and WoGG (€498.00) ends €895.43 SGB II and cuts net income from €2,750.00 to €2,650.36.",
        statBig: de ? "−99,64 €" : "−€99.64",
        statLabel: de ? "Nettoverlust durch 1 € Bruttozuwachs" : "Net household income delta on +€1 gross wage",
        accent: "#9B2C2C",
        clause: "BKGG § 6a · WoGG · SGB II · EStG § 32a",
        quote: de
          ? "2.007 € brutto → 2.750,00 € netto | 2.008 € brutto → 2.650,36 € netto."
          : "€2,007 gross -> €2,750.00 net | €2,008 gross -> €2,650.36 net (10,064% EMTR).",
        rows: de
          ? [["VOR KLIPPE", "2.007 € brutto → 2.750,00 € netto"], ["NACH KLIPPE", "2.008 € brutto → 2.650,36 € netto"], ["GRENZBELASTUNG", "10.064 % impliziter Entzug"]]
          : [["PRE-CLIFF", "€2,007 gross → €2,750.00 net"], ["POST-CLIFF", "€2,008 gross → €2,650.36 net"], ["MARGINAL RATE", "10,064% effective clawback"]],
        hashKey: "cliff",
        hashVal: "bkgg",
      };
    }

    if (kind === "inso") {
      const gap = (S.inso && S.inso.gapLabel) || (de ? "10,00 %" : "10.00%");
      const safeCount = S.inso ? String(S.inso.safeCount) : "0";
      return {
        kind: "inso",
        kicker: de ? "NORMVM · NORMATIVE KOLLISION (INSO × STGB)" : "NORMVM · NORMATIVE COLLISION (INSO × STGB)",
        title: de ? "Tag 22 der Zahlungsunfähigkeit: Zivilrecht vs. Strafrecht." : "Day 22 After Illiquidity: Civil Liability vs. Criminal Exposure.",
        subtitle: de
          ? `Liquiditätslücke ${gap}: § 15b Abs. 8 InsO schützt Steuerzahlungen (§ 69 AO), spart aber § 266a StGB aus. Sichere Auslegungs-Konstellationen: ${safeCount}/32.`
          : `Liquidity gap ${gap}: InsO § 15b(8) shields AO § 69 taxes after illiquidity yet omits StGB § 266a social security. Universally safe doctrinal corners: ${safeCount}/32.`,
        statBig: `${safeCount}/32`,
        statLabel: de ? "Sichere Auslegungs-Konstellationen" : "Safe doctrinal & proof-burden corners",
        accent: Number(safeCount) === 32 ? "#245D44" : "#9B2C2C",
        clause: "InsO §§ 15a, 15b, 17 · StGB § 266a · AO § 69",
        quote: de
          ? "Zahlungsverbot (§ 15b InsO) vs. Abführungspflicht (§ 266a StGB) · Ganzzahlprüfung in Lean 4."
          : "Payment ban (InsO § 15b) vs. withholding crime (StGB § 266a) · Proved in Lean 4.",
        rows: de
          ? [["STEUERSCHILD", "§ 15b Abs. 8 InsO erfasst § 69 AO"], ["SOZIALVERSICHERUNG", "§ 266a StGB ungeschützt nach Tag 21"], ["ABHILFE", "Antrag + Selbstanzeige → 32/32"]]
          : [["TAX SHIELD", "InsO § 15b(8) protects AO § 69"], ["SOCIAL SECURITY", "StGB § 266a exposed past Day 21"], ["UNIVERSAL CURE", "Filing + § 266a(6) → 32/32"]],
        hashKey: "inso",
        hashVal: "day22",
      };
    }

    const totalStat = st.statutes || 6153;
    const totalNorms = st.active_norms || 102333;
    const verifiedStat = prog.verified_statutes || 32;
    const provedSec = prog.proved_sections_total || 182;
    const thmCnt = Number((D.lean && D.lean.public_statements) || prog.lean_public_theorems || 470);
    const thmFmt = fmtNum(thmCnt, de);
    const ledgerCnt = st.total_defect_ledger_count || 0;
    const dangCnt = st.dangling_total || 519;
    const dmCnt = st.dm_residues_total || 365;
    const zombCnt = st.expired_sunsets || 57;
    return {
      kind: "hero",
      kicker: de ? "NORMVM · EMPIRISCHE RECHTSANALYSE (BUNDESRECHT)" : "NORMVM · EMPIRICAL AUDIT & FORMAL VERIFICATION",
      title: de
        ? `${fmtNum(totalStat, true)} Bundesgesetze geprüft — ${verifiedStat} Kerngesetze formal bewiesen.`
        : `${fmtNum(totalStat, false)} Federal Laws Indexed. ${verifiedStat} Core Statutes Verified.`,
      subtitle: de
        ? `${provedSec} Einzelnormen in Lean 4 (${thmFmt} Theoreme, 0 sorry) sowie 16 Landesfeiertagsgesetze verifiziert; ${fmtNum(ledgerCnt, true)} Befunde (${dangCnt} Verweisfehler, ${dmCnt} DM-Beträge) in ${fmtNum(totalNorms, true)} aktiven Normen dokumentiert.`
        : `${provedSec} federal provisions verified in Lean 4 (${thmFmt} theorems, 0 sorry) plus 16 state holiday acts; ${fmtNum(ledgerCnt, false)} findings (${dangCnt} broken refs, ${dmCnt} DM clauses) documented across ${fmtNum(totalNorms, false)} active norms.`,
      statBig: `${verifiedStat} / ${fmtNum(totalStat, de)}`,
      statLabel: de ? `Kerngesetze verifiziert · ${fmtNum(ledgerCnt, true)} dokumentierte Befunde` : `Verified statutes · ${fmtNum(ledgerCnt, false)} cataloged findings`,
      accent: "#245D44",
      clause: "QuantLaw/gesetze-im-internet@72ad895b · EUPL-1.2 / CC-BY-4.0",
      quote: de
        ? `Klare Trennung zwischen formalisierten Kerngesetzen (${verifiedStat} Gesetze), offenen Bundesgesetzen (${fmtNum(totalStat - verifiedStat, true)}) und bewusster Enthaltung bei Ermessensnormen (28,87 %).`
        : `Clear separation between machine-checked core provisions (${verifiedStat} statutes), open backlog (${fmtNum(totalStat - verifiedStat, false)} statutes), and 28.87% abstention on judicial discretion.`,
      rows: de
        ? [["BEWIESENER KERN", `${provedSec} Einzelnormen · ${thmFmt} Theoreme · 0 Float`], ["DEFEKTREGISTER", `${dangCnt} Verweise · ${dmCnt} DM · ${zombCnt} Fristen · 8 Fallen`], ["STRUKTURGRENZE", "71,13 % formalisierbar · 28,87 % Ermessen"]]
        : [["VERIFIED CORE", `${provedSec} clauses · ${thmFmt} theorems · 0 Float`], ["DEFECT LEDGER", `${dangCnt} broken refs · ${dmCnt} DM · ${zombCnt} sunsets · 8 cliffs`], ["STRUCTURAL LIMIT", "71.13% modelable · 28.87% judicial discretion"]],
      hashKey: "",
      hashVal: "",
    };
  }

  function wrapLines(ctx, text, maxW, maxLines) {
    const words = String(text || "").split(/\s+/);
    const lines = [];
    let cur = "";
    for (const w of words) {
      const test = cur ? cur + " " + w : w;
      if (ctx.measureText(test).width > maxW && cur) {
        lines.push(cur);
        cur = w;
        if (maxLines && lines.length >= maxLines) break;
      } else {
        cur = test;
      }
    }
    if (cur && (!maxLines || lines.length < maxLines)) lines.push(cur);
    return lines;
  }

  function renderCardPng(ctxInfo, fmt) {
    const isStory = fmt === "story";
    const W = isStory ? 1080 : 1200;
    const H = isStory ? 1920 : 630;
    const canvas = document.createElement("canvas");
    canvas.width = W;
    canvas.height = H;
    const ctx = canvas.getContext("2d");

    // Calm Archival Paper Palette (never dark gamer neon)
    ctx.fillStyle = "#FAF8F3";
    ctx.fillRect(0, 0, W, H);

    ctx.strokeStyle = "#C2BAAC";
    ctx.lineWidth = 2;
    ctx.strokeRect(32, 32, W - 64, H - 64);

    ctx.fillStyle = ctxInfo.accent || "#245D44";
    ctx.fillRect(32, 32, W - 64, 5);

    if (!isStory) {
      ctx.fillStyle = "#6B655E";
      ctx.font = "600 13px ui-monospace, monospace";
      ctx.fillText(ctxInfo.kicker, 68, 86);

      ctx.fillStyle = "#1C1917";
      ctx.font = "700 38px Georgia, serif";
      const tLines = wrapLines(ctx, ctxInfo.title, 650, 3);
      let ty = 138;
      for (const ln of tLines) {
        ctx.fillText(ln, 68, ty);
        ty += 46;
      }

      ctx.fillStyle = "#44403C";
      ctx.font = "400 19px Georgia, serif";
      const sLines = wrapLines(ctx, ctxInfo.subtitle, 650, 4);
      let sy = Math.max(ty + 12, 248);
      for (const ln of sLines) {
        ctx.fillText(ln, 68, sy);
        sy += 28;
      }

      // Lower-left hairline breakdown anchoring editorial balance
      const rows = ctxInfo.rows || [];
      if (rows.length) {
        ctx.strokeStyle = "#DDD7CB";
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(68, 386);
        ctx.lineTo(718, 386);
        ctx.stroke();

        rows.forEach((rw, idx) => {
          const ry = 414 + idx * 32;
          ctx.fillStyle = "#6B655E";
          ctx.font = "600 11px ui-monospace, monospace";
          ctx.fillText(rw[0], 68, ry);
          ctx.fillStyle = "#1C1917";
          ctx.font = "400 13px ui-monospace, monospace";
          ctx.fillText(rw[1], 246, ry);
          if (idx < rows.length - 1) {
            ctx.strokeStyle = "#EAE5DA";
            ctx.beginPath();
            ctx.moveTo(68, ry + 11);
            ctx.lineTo(718, ry + 11);
            ctx.stroke();
          }
        });
      }

      // Quiet archival stat panel right
      ctx.fillStyle = "#F2EFE7";
      ctx.fillRect(760, 86, 372, 418);
      ctx.strokeStyle = "#DDD7CB";
      ctx.lineWidth = 1.5;
      ctx.strokeRect(760, 86, 372, 418);

      ctx.fillStyle = ctxInfo.accent || "#245D44";
      ctx.font = "700 52px Georgia, serif";
      ctx.fillText(ctxInfo.statBig, 788, 168);

      ctx.fillStyle = "#44403C";
      ctx.font = "400 16px system-ui, sans-serif";
      const lblLines = wrapLines(ctx, ctxInfo.statLabel, 316, 3);
      let ly = 208;
      for (const ln of lblLines) {
        ctx.fillText(ln, 788, ly);
        ly += 24;
      }

      ctx.strokeStyle = "#DDD7CB";
      ctx.beginPath();
      ctx.moveTo(788, 300);
      ctx.lineTo(1104, 300);
      ctx.stroke();

      ctx.fillStyle = "#6B655E";
      ctx.font = "600 12px ui-monospace, monospace";
      const cLines = wrapLines(ctx, ctxInfo.clause, 316, 2);
      let cy = 330;
      for (const ln of cLines) {
        ctx.fillText(ln, 788, cy);
        cy += 20;
      }

      ctx.fillStyle = "#44403C";
      ctx.font = "italic 15px Georgia, serif";
      const qLines = wrapLines(ctx, ctxInfo.quote, 316, 4);
      let qy = cy + 14;
      for (const ln of qLines) {
        ctx.fillText(ln, 788, qy);
        qy += 22;
      }

      ctx.strokeStyle = "#DDD7CB";
      ctx.beginPath();
      ctx.moveTo(68, 538);
      ctx.lineTo(W - 68, 538);
      ctx.stroke();

      ctx.fillStyle = "#1C1917";
      ctx.font = "700 14px ui-monospace, monospace";
      ctx.fillText("NormVM · github.com/KhalilouKarl/normvm", 68, 574);

      ctx.fillStyle = "#6B655E";
      ctx.font = "400 13px ui-monospace, monospace";
      ctx.textAlign = "right";
      const fTxt = isDe()
        ? "6.153 Bundesgesetze · Lean 4 (0 sorry) · § 2 RDG (keine Rechtsberatung)"
        : "6,153 Federal Laws · Lean 4 (0 sorry) · § 2 RDG (not legal advice)";
      ctx.fillText(fTxt, W - 68, 574);
      ctx.textAlign = "left";
    } else {
      ctx.fillStyle = "#6B655E";
      ctx.font = "600 19px ui-monospace, monospace";
      ctx.fillText(ctxInfo.kicker, 74, 128);

      ctx.fillStyle = "#1C1917";
      ctx.font = "700 60px Georgia, serif";
      const tLines = wrapLines(ctx, ctxInfo.title, 932, 4);
      let ty = 216;
      for (const ln of tLines) {
        ctx.fillText(ln, 74, ty);
        ty += 74;
      }

      ctx.fillStyle = "#F2EFE7";
      ctx.fillRect(74, 590, 932, 260);
      ctx.strokeStyle = "#DDD7CB";
      ctx.lineWidth = 2;
      ctx.strokeRect(74, 590, 932, 260);

      ctx.fillStyle = ctxInfo.accent || "#245D44";
      ctx.font = "700 100px Georgia, serif";
      ctx.fillText(ctxInfo.statBig, 114, 725);

      ctx.fillStyle = "#44403C";
      ctx.font = "400 28px system-ui, sans-serif";
      ctx.fillText(ctxInfo.statLabel, 114, 795);

      ctx.fillStyle = "#1C1917";
      ctx.font = "400 32px Georgia, serif";
      const sLines = wrapLines(ctx, ctxInfo.subtitle, 932, 6);
      let sy = 960;
      for (const ln of sLines) {
        ctx.fillText(ln, 74, sy);
        sy += 48;
      }

      ctx.fillStyle = "#F2EFE7";
      ctx.fillRect(74, 1340, 932, 260);
      ctx.strokeStyle = "#DDD7CB";
      ctx.strokeRect(74, 1340, 932, 260);
      ctx.fillStyle = "#6B655E";
      ctx.font = "600 18px ui-monospace, monospace";
      ctx.fillText(ctxInfo.clause, 108, 1396);
      ctx.fillStyle = "#1C1917";
      ctx.font = "italic 25px Georgia, serif";
      const qLines = wrapLines(ctx, ctxInfo.quote, 864, 4);
      let qy = 1456;
      for (const ln of qLines) {
        ctx.fillText(ln, 108, qy);
        qy += 38;
      }

      ctx.strokeStyle = "#DDD7CB";
      ctx.beginPath();
      ctx.moveTo(74, 1745);
      ctx.lineTo(W - 74, 1745);
      ctx.stroke();

      ctx.fillStyle = "#1C1917";
      ctx.font = "700 22px ui-monospace, monospace";
      ctx.fillText("NormVM · github.com/KhalilouKarl/normvm", 74, 1796);
      ctx.fillStyle = "#6B655E";
      ctx.font = "400 18px ui-monospace, monospace";
      ctx.fillText("6,153 Federal Laws · Lean 4 (0 sorry) · § 2 RDG · §§ 2,5 StBerG · § 203 StGB", 74, 1840);
    }
    return canvas.toDataURL("image/png");
  }

  function populateBriefSheet(ctxInfo) {
    const el = document.getElementById("printBriefSheet");
    if (!el) return;
    const D = window.NORMVM_DATA || {};
    const A = window.NORMVM_PROGRESS_ATLAS || {};
    const F = window.NORMVM_FORENSICS || {};
    const st = F.totals || D.totals_summary || {};
    const prog = (F.progress_ledger && F.progress_ledger.summary) || D.progress_summary || {};
    const bPyr = (A.pyramid && A.pyramid.level_1_bund) || {};
    const de = getLang() === "de";
    const stamp = new Date().toISOString().slice(0, 10);
    el.innerHTML = `
      <div class="brief-page">
        <p style="font-family:monospace;font-size:9pt;margin:0 0 6pt 0;color:#444">NORMVM RESEARCH BRIEF · ${stamp} · KHALIL OUNZARNI (FRANKFURT AM MAIN)</p>
        <h1 style="font-family:Georgia,serif;font-size:19pt;margin:0 0 8pt 0">${esc(ctxInfo.title)}</h1>
        <p style="font-size:11pt;color:#222;margin:0 0 12pt 0">${esc(ctxInfo.subtitle)}</p>
        <div class="brief-rule"></div>
        <p style="font-family:monospace;font-size:9pt;margin:10pt 0">
          <strong>${de ? "Hauptkennzahl" : "Key Finding"}:</strong> ${esc(ctxInfo.statBig)} (${esc(ctxInfo.statLabel)})<br>
          <strong>${de ? "Gesetzesfundstelle" : "Statutory Anchor"}:</strong> ${esc(ctxInfo.clause)}
        </p>
        <blockquote style="margin:10pt 0;padding:8pt 12pt;border-left:2pt solid #111;background:#f7f7f7;font-size:10pt">${esc(ctxInfo.quote)}</blockquote>
        <div class="brief-rule"></div>
        <h2 style="font-family:Georgia,serif;font-size:13pt;margin:10pt 0 6pt 0">${de ? "Verifikationsstand & Gesamtregister" : "Verification Progress & Corpus Summary"}</h2>
        <ul style="font-size:10pt;line-height:1.5;margin:0;padding-left:16pt">
          <li><strong>${fmtNum(st.statutes || 6153, de)}</strong> ${de ? "Bundesgesetze" : "federal statutes"} / <strong>${fmtNum(st.active_norms || 102333, de)}</strong> ${de ? "aktive Normen" : "active norms"}</li>
          <li><strong>${bPyr.statutes_verified || prog.verified_statutes || 32} / ${fmtNum(st.statutes || 6153, de)}</strong> ${de ? "Kerngesetze in Lean 4 formalisiert" : "core statutes formalized in Lean 4"} (${bPyr.norms_proved || prog.proved_sections_total || 182} ${de ? "Einzelnormen" : "provisions"}, ${Number((D.lean && D.lean.public_statements) || bPyr.lean_public_theorems || prog.lean_public_theorems || 588)} ${de ? "Theoreme, 0 sorry" : "theorems, 0 sorry"})</li>
          <li><strong>${st.total_defect_ledger_count || 990}</strong> ${de ? "dokumentierte Befunde (519 Verweisfehler, 365 D-Mark-Werte, 57 abgelaufene Fristen, 40 isolierte Gesetze, 8 Kollisionen, 1 Zyklus)" : "cataloged findings (519 broken citations, 365 active DM clauses, 57 expired sunsets, 40 zero-caller statutes, 8 proved collisions, 1 definitional loop)"}</li>
        </ul>
      </div>
      <div class="brief-page">
        <h2 style="font-family:Georgia,serif;font-size:13pt;margin:0 0 8pt 0">${de ? "Reproduzierbarkeit & Rechtlicher Hinweis" : "Verification Stack & Mandatory Statutory Notice"}</h2>
        <div class="brief-rule"></div>
        <p style="font-size:10pt"><strong>GitHub & Pages:</strong> https://github.com/KhalilouKarl/normvm · https://khaliloukarl.github.io/normvm/</p>
        <p style="font-size:10pt"><strong>${de ? "Lokal reproduzieren:" : "Reproduce locally:"}</strong> <code>bash scripts/verify_public.sh</code> (${de ? "Cargo-Tests, 68 Testfälle, Lean-4-Build, RDG-Prüfung" : "cargo test, 68 fixtures, Lean 4 build, RDG linter"})</p>
        <div class="brief-rule"></div>
        <p style="font-size:9.5pt;color:#222"><strong>${de ? "Pflichthinweis (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):" : "Mandatory Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):"}</strong> ${de ? "NormVM ist ein quelloffenes Verifikationswerkzeug und wissenschaftliches Forschungsartefakt von Khalil Ounzarni. Alle Ausgaben stellen <strong>keine Rechtsberatung</strong> und <strong>keine Steuerberatung</strong> (§ 2 RDG, §§ 2, 5 StBerG) dar, begründen kein Geheimnisverhältnis nach § 203 StGB und ersetzen keine zugelassenen Rechtsanwälte, Notare oder Steuerberater." : "NormVM is an open-source formal verification research artifact (Forschungsartefakt) by Khalil Ounzarni. Outputs constitute <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong>, and <strong>no individualized legal or tax advice</strong> under § 2 RDG or §§ 2, 5 StBerG, create no confidential relationship under § 203 StGB, and never replace qualified German legal or tax counsel."}</p>
      </div>
    `;
  }

  function esc(s) {
    return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  }

  let activeCtxKey = "hero";
  let activeFmt = "landscape";

  function ensureShareData() {
    if (window.NORMVM_FORENSICS && window.NORMVM_PROGRESS_ATLAS) return Promise.resolve();
    if (window.NORMVM_LOADERS && typeof window.NORMVM_LOADERS.ensureAllData === "function") {
      return window.NORMVM_LOADERS.ensureAllData().catch(() => {});
    }
    return Promise.resolve();
  }

  function openShareModal(kind, fmt, opener) {
    activeCtxKey = kind || "hero";
    activeFmt = fmt || "landscape";
    const modal = document.getElementById("shareModal");
    if (!modal) return;
    if (window.NORMVM_DIALOG) {
      window.NORMVM_DIALOG.open(modal, { opener });
    } else if (typeof modal.showModal === "function") {
      if (!modal.open) modal.showModal();
    } else {
      modal.removeAttribute("hidden");
      modal.setAttribute("open", "");
    }
    return ensureShareData().then(() => {
      renderModalPreview();
    });
  }

  function renderModalPreview() {
    const info = getShareContext(activeCtxKey);
    const dataUrl = renderCardPng(info, activeFmt);
    const img = document.getElementById("sharePreviewImg");
    const dl = document.getElementById("shareDownloadBtn");
    const titleEl = document.getElementById("shareModalTitle");
    const urlOut = document.getElementById("shareHashUrl");

    if (img) img.src = dataUrl;
    if (dl) {
      dl.href = dataUrl;
      dl.download = `normvm-${info.kind}-${activeFmt === "story" ? "1080x1920" : "1200x630"}.png`;
    }
    if (titleEl) titleEl.textContent = info.title;
    const shareUrl = info.hashKey
      ? `${window.location.href.split("#")[0]}#${encodeURIComponent(info.hashKey)}=${encodeURIComponent(info.hashVal)}`
      : window.location.href.split("#")[0];
    if (urlOut) urlOut.textContent = shareUrl;

    const fmtBtns = document.querySelectorAll("[data-share-fmt]");
    let activeFmtBtn = null;
    fmtBtns.forEach((b) => {
      const isMatch = b.getAttribute("data-share-fmt") === activeFmt;
      b.classList.toggle("active", isMatch);
      if (isMatch) activeFmtBtn = b;
    });
    window.NORMVM_A11Y?.setPressedGroup(fmtBtns, activeFmtBtn);
  }

  let activeBriefCleanup = null;

  function triggerBrief(kind) {
    return ensureShareData().then(() => {
      if (typeof window.NORMVM_HYDRATE_ALL_ACTS === "function") window.NORMVM_HYDRATE_ALL_ACTS();
      const info = getShareContext(kind || activeCtxKey);
      populateBriefSheet(info);

      if (activeBriefCleanup) {
        activeBriefCleanup();
        activeBriefCleanup = null;
      }

      const hasBriefSheet = !!document.getElementById("printBriefSheet");
      let fallbackTimer = null;
      let cleaned = false;
      const cleanup = () => {
        if (cleaned) return;
        cleaned = true;
        if (fallbackTimer !== null) {
          clearTimeout(fallbackTimer);
          fallbackTimer = null;
        }
        window.removeEventListener("afterprint", cleanup);
        document.body.classList.remove("printing-brief");
        if (activeBriefCleanup === cleanup) activeBriefCleanup = null;
      };

      if (hasBriefSheet) {
        activeBriefCleanup = cleanup;
        document.body.classList.add("printing-brief");
        window.addEventListener("afterprint", cleanup, { once: true });
      }

      try {
        window.print();
      } catch (_) {
        cleanup();
        return;
      }

      if (hasBriefSheet && !cleaned) {
        fallbackTimer = setTimeout(cleanup, 1000);
      }
    });
  }

  function initShareDom() {
    document.addEventListener("click", (e) => {
      const btn = e.target.closest("[data-share-action]");
      if (!btn) return;
      const action = btn.getAttribute("data-share-action");
      const ctx = btn.getAttribute("data-share-ctx") || "hero";
      const run = () => {
        if (action === "card") openShareModal(ctx, "landscape", btn);
        else if (action === "story") openShareModal(ctx, "story", btn);
        else if (action === "brief") triggerBrief(ctx);
      };
      if (typeof window.NORMVM_ENSURE_LOCALE_CHUNK === "function") {
        const tasks = [window.NORMVM_ENSURE_LOCALE_CHUNK("progress")];
        if (ctx === "cliff" && typeof window.NORMVM_ENSURE_CHUNK === "function") {
          tasks.push(window.NORMVM_ENSURE_CHUNK("cliffs"));
        } else if (ctx === "defect" && typeof window.NORMVM_ENSURE_CHUNK === "function") {
          tasks.push(window.NORMVM_ENSURE_CHUNK("defects"));
        }
        Promise.all(tasks).then(run, run);
      } else {
        run();
      }
    });

    document.querySelectorAll("[data-share-fmt]").forEach((b) => {
      b.addEventListener("click", () => {
        activeFmt = b.getAttribute("data-share-fmt") || "landscape";
        renderModalPreview();
      });
    });

    document.getElementById("shareCopyUrlBtn")?.addEventListener("click", () => {
      const urlText = document.getElementById("shareHashUrl")?.textContent || window.location.href;
      const btn = document.getElementById("shareCopyUrlBtn");
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(urlText).then(() => {
          if (btn) {
            const orig = btn.textContent;
            btn.textContent = getLang() === "de" ? "Kopiert ✓" : "Copied ✓";
            setTimeout(() => { btn.textContent = orig; }, 1600);
          }
        }).catch(() => {});
      }
    });

    document.getElementById("shareOpenBriefBtn")?.addEventListener("click", () => triggerBrief(activeCtxKey));
    document.getElementById("shareCloseBtn")?.addEventListener("click", () => {
      const modal = document.getElementById("shareModal");
      if (!modal) return;
      if (window.NORMVM_DIALOG) window.NORMVM_DIALOG.close(modal);
      else if (typeof modal.close === "function" && modal.open) modal.close();
      else modal.removeAttribute("open");
    });
    window.addEventListener("hashchange", () => {
      if (typeof window.NORMVM_APPLY_HASH === "function") window.NORMVM_APPLY_HASH();
      else applyCurrentHash();
    });
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initShareDom);
  } else {
    initShareDom();
  }

  window.NORMVM_SHARE = {
    setHashParam,
    applyCurrentHash,
    openShareModal,
    triggerBrief,
    getShareContext,
    renderCardPng,
  };
})();
