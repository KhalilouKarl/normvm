// NormVM 10-Second Viral Share Engine + Stateful #hash Deep-Linker
// Pure client-side Canvas PNG renderer (1200x630 Card, 1080x1920 Story, 2-Page Brief).
// Zero external calls (connect-src 'none' compatible).
(function () {
  "use strict";

  window.NORMVM_STATE = window.NORMVM_STATE || {};
  window.NORMVM_HASH_HANDLERS = window.NORMVM_HASH_HANDLERS || {};

  function setHashParam(key, val) {
    if (!key) return;
    const h = val ? `#${encodeURIComponent(key)}=${encodeURIComponent(String(val))}` : "#top";
    try {
      if (window.location.hash !== h) {
        window.history.replaceState(null, "", h);
      }
    } catch (_) {
      // Fallback if file:// restricts history.replaceState
    }
  }

  function parseHash() {
    const raw = (window.location.hash || "").replace(/^#/, "");
    if (!raw || !raw.includes("=")) return null;
    const idx = raw.indexOf("=");
    const key = decodeURIComponent(raw.slice(0, idx));
    const val = decodeURIComponent(raw.slice(idx + 1));
    return { key, val };
  }

  function applyCurrentHash() {
    const parsed = parseHash();
    if (!parsed) return;
    const fn = window.NORMVM_HASH_HANDLERS[parsed.key];
    if (typeof fn === "function") {
      fn(parsed.val, true);
    }
  }

  function getShareContext(kind) {
    const S = window.NORMVM_STATE || {};
    const D = window.NORMVM_DATA || {};
    const F = window.NORMVM_FORENSICS || {};

    if (kind === "jenga" && S.jenga) {
      const j = S.jenga;
      return {
        kind: "jenga",
        kicker: "NORMVM · ACT II · 6,153-LAW JENGA SIMULATOR",
        title: `Pull ${j.jurabk} and ${j.callers.toLocaleString()} Federal Laws Break Immediately`,
        subtitle: `${j.hop2.toLocaleString()} 2-hop transitive ripples across ${j.brokenTotal.toLocaleString()} of 6,153 statutes (${j.brokenPct}% of the federal corpus · ${j.inCites.toLocaleString()} incoming citations).`,
        statBig: `${j.callers.toLocaleString()} Callers`,
        statLabel: `${j.brokenPct}% corpus blast radius`,
        accent: "#EF4444",
        hashKey: "repeal",
        hashVal: j.slug,
        glyph: "jenga",
        glyphData: { pct: Number(j.brokenPct) || 5, callers: j.callers, hop2: j.hop2 },
      };
    }

    if (kind === "minimax" && S.lab1) {
      const l1 = S.lab1;
      const safe = l1.safeCorners === 32;
      return {
        kind: "minimax",
        kicker: "NORMVM · ACT III · INSOLVENCY DOUBLE-BIND & MINIMAX",
        title: safe
          ? `Lawful Cure Synthesized: 32/32 Doctrinal Worlds Safe`
          : `Day-${l1.days} InsO § 15b × StGB § 266a Criminal Double Bind`,
        subtitle: `${l1.liqFormatted} liquid vs €100,000.00 due · ${l1.dbCorners}/32 double-bind corners · ${l1.minimaxNote}`,
        statBig: `${l1.safeCorners}/32 Safe`,
        statLabel: safe ? "Minimax Safe Action a* Verified" : "UNSAT without Petition + § 266a(6)",
        accent: safe ? "#10B981" : "#EF4444",
        hashKey: "trap",
        hashVal: "day22_double_bind",
        glyph: "corners",
        glyphData: { corners: l1.corners || [] },
      };
    }

    if ((kind === "cliff" && S.cliff) || (kind === "erbstg" && S.erbstg)) {
      const cl = kind === "erbstg" ? S.erbstg : S.cliff;
      if (cl.mode === "bkgg") {
        return {
          kind: "cliff",
          kicker: "NORMVM · ACT III · +€1 TRAP CLIFF EXPLORER",
          title: `Earn €1 More (€2,007 → €2,008), Lose €99.64 Net Cash`,
          subtitle: `CLI-verified BKGG § 6a + WoGG + SGB II withdrawal cliff creates a 10,064% effective marginal tax rate for a couple with 1 child.`,
          statBig: "-€99.64",
          statLabel: "Net cash drop for +€1 gross wage",
          accent: "#EF4444",
          hashKey: "cliff",
          hashVal: "bkgg",
          glyph: "cliff",
          glyphData: { mode: "bkgg" },
        };
      }
      return {
        kind: "cliff",
        kicker: "NORMVM · ACT III · ERBSTG § 13c KARLSRUHE-2027 CLIFF",
        title: `Inherit €1 More (€89.999M → €90M), Pay +€4,050,030 Extra Tax`,
        subtitle: `Current Value: ${cl.valFormatted || "€89,999,999"} · Final Tax: ${cl.taxFormatted || "€22,829,970.00"} · Verschonung: ${cl.verschonung || "15.00%"}. Crossing €90M collapses Optionsverschonung to 0%.`,
        statBig: "+€4,050,030",
        statLabel: "Marginal tax jump at +€1",
        accent: "#EF4444",
        hashKey: "cliff",
        hashVal: "erbstg",
        glyph: "cliff",
        glyphData: { mode: "erbstg" },
      };
    }

    if (kind === "phrase" && S.phrase) {
      const ph = S.phrase;
      return {
        kind: "phrase",
        kicker: "NORMVM · ACT V · ZEITGEIST & FOSSIL PHRASE RADAR",
        title: `"${ph.term}" Appears in ${ph.statuteCount.toLocaleString()} Active Federal Laws`,
        subtitle: ph.exampleCite
          ? `${ph.exampleCite}: "${ph.exampleSnippet}"`
          : `Tracked across all 6,153 pinned German federal statutes (20.5M words).`,
        statBig: `${ph.statuteCount.toLocaleString()} Laws`,
        statLabel: `Term frequency across 1860s–2020s`,
        accent: "#F59E0B",
        hashKey: "phrase",
        hashVal: ph.term,
        glyph: "bars",
        glyphData: { decadeHits: ph.decadeHits || {} },
      };
    }

    if (kind === "pr" && S.pr) {
      const pr = S.pr;
      const ok = pr.passed;
      return {
        kind: "pr",
        kicker: "NORMVM · ACT V · BUNDESTAG CI/CD PULL REQUEST SIMULATOR",
        title: `Bundestag CI: ${pr.law} — ${ok ? "ALL CHECKS PASS" : "CI GATE BLOCKED"}`,
        subtitle: `${pr.bill}: ${pr.title} (${pr.upstream} downstream laws audited · ${pr.paramLabel}: ${pr.paramVal}).`,
        statBig: ok ? "PASS" : "FAIL",
        statLabel: ok ? "Art. 79(3) & Cross-Refs Clean" : "Formal Regression Detected",
        accent: ok ? "#10B981" : "#EF4444",
        hashKey: "pr",
        hashVal: pr.id,
        glyph: "pr",
        glyphData: { passed: ok, before: pr.beforeLine, after: pr.afterLine },
      };
    }

    if (kind === "trap" && S.trap) {
      const t = S.trap;
      return {
        kind: "trap",
        kicker: `NORMVM · ACT III · STATUTORY TRAP #${t.num}`,
        title: t.headline,
        subtitle: `${t.tag} · ${t.trace}`,
        statBig: `Trap #${t.num}`,
        statLabel: `Lean 4 Kernel Proof (0 Float)`,
        accent: "#EF4444",
        hashKey: "trap",
        hashVal: t.id,
        glyph: "hero",
        glyphData: {},
      };
    }

    const totalStat = (F.totals && F.totals.statutes) || (D.corpus && D.corpus.statutes_total) || 6153;
    const totalNorms = (F.totals && F.totals.active_norms) || (D.corpus && D.corpus.active_norms) || 102333;
    return {
      kind: "hero",
      kicker: "NORMVM · DAS BETRIEBSSYSTEM DER REPUBLIK",
      title: `${totalStat.toLocaleString()} Federal Laws Audited. 71.13% Deontic Frontier.`,
      subtitle: `49 active 2026 laws still cite Telefax. +€1 triggers a +€4,050,030 ErbStG cliff. Day-22 InsO × StGB § 266a proved UNSAT. Zero-float Lean 4 + Rust/WASM.`,
      statBig: "71.13%",
      statLabel: `72,792 of ${totalNorms.toLocaleString()} active norms (28.87% abstention)`,
      accent: "#10B981",
      hashKey: "",
      hashVal: "",
      glyph: "hero",
      glyphData: {},
    };
  }

  function wrapLines(ctx, text, maxW, maxLines) {
    const words = String(text || "").split(/\s+/);
    const lines = [];
    let line = "";
    for (const w of words) {
      const cand = line ? line + " " + w : w;
      if (ctx.measureText(cand).width <= maxW) {
        line = cand;
      } else {
        if (line) lines.push(line);
        line = w;
        if (lines.length >= maxLines) break;
      }
    }
    if (line && lines.length < maxLines) lines.push(line);
    if (lines.length === maxLines && words.join(" ").length > lines.join(" ").length) {
      lines[maxLines - 1] = lines[maxLines - 1].replace(/\S+$/, "…");
    }
    return lines;
  }

  function drawMiniGlyph(ctx, ctxInfo, x, y, w, h) {
    ctx.save();
    ctx.fillStyle = "#0B0D10";
    ctx.strokeStyle = "#232933";
    ctx.lineWidth = 1.5;
    ctx.fillRect(x, y, w, h);
    ctx.strokeRect(x, y, w, h);

    if (ctxInfo.glyph === "corners") {
      const corners = (ctxInfo.glyphData && ctxInfo.glyphData.corners) || [];
      const cols = 8, rows = 4, pad = 14;
      const cw = (w - pad * 2 - (cols - 1) * 6) / cols;
      const ch = (h - pad * 2 - (rows - 1) * 6) / rows;
      for (let i = 0; i < 32; i++) {
        const c = i % cols, r = Math.floor(i / cols);
        const item = corners[i] || { safe: false, doubleBind: true };
        ctx.fillStyle = item.safe ? "#10B981" : item.doubleBind ? "#EF4444" : "#F59E0B";
        ctx.fillRect(x + pad + c * (cw + 6), y + pad + r * (ch + 6), cw, ch);
      }
    } else if (ctxInfo.glyph === "cliff") {
      ctx.strokeStyle = "#3B82F6";
      ctx.lineWidth = 3;
      ctx.beginPath();
      if (ctxInfo.glyphData && ctxInfo.glyphData.mode === "bkgg") {
        ctx.moveTo(x + 18, y + h * 0.45);
        ctx.lineTo(x + w * 0.52, y + h * 0.30);
        ctx.lineTo(x + w * 0.52, y + h * 0.72);
        ctx.lineTo(x + w - 18, y + h * 0.55);
      } else {
        ctx.moveTo(x + 18, y + h * 0.78);
        ctx.lineTo(x + w * 0.58, y + h * 0.50);
        ctx.lineTo(x + w * 0.58, y + h * 0.20);
        ctx.lineTo(x + w - 18, y + h * 0.14);
      }
      ctx.stroke();
      ctx.fillStyle = "#EF4444";
      ctx.beginPath();
      ctx.arc(x + w * (ctxInfo.glyphData?.mode === "bkgg" ? 0.52 : 0.58), y + h * (ctxInfo.glyphData?.mode === "bkgg" ? 0.72 : 0.20), 6, 0, Math.PI * 2);
      ctx.fill();
    } else if (ctxInfo.glyph === "bars") {
      const hits = (ctxInfo.glyphData && ctxInfo.glyphData.decadeHits) || {};
      const keys = Object.keys(hits).sort();
      const maxV = Math.max(1, ...keys.map((k) => hits[k]));
      const bw = Math.max(8, (w - 32) / Math.max(1, keys.length) - 4);
      keys.forEach((k, idx) => {
        const bh = Math.max(4, (hits[k] / maxV) * (h - 36));
        ctx.fillStyle = "#F59E0B";
        ctx.fillRect(x + 16 + idx * (bw + 4), y + h - 18 - bh, bw, bh);
      });
    } else if (ctxInfo.glyph === "jenga") {
      const pct = Math.min(100, Math.max(4, (ctxInfo.glyphData && ctxInfo.glyphData.pct) || 12));
      ctx.fillStyle = "#232933";
      ctx.fillRect(x + 18, y + h * 0.42, w - 36, 22);
      ctx.fillStyle = "#EF4444";
      ctx.fillRect(x + 18, y + h * 0.42, ((w - 36) * pct) / 100, 22);
      ctx.fillStyle = "#ECE9E2";
      ctx.font = "600 16px ui-monospace, monospace";
      ctx.fillText(`Corpus Cascade: ${pct}% affected`, x + 18, y + h * 0.76);
    } else {
      // Hero / PR stratified bars
      const bars = [
        { label: "Tier 1A", pct: 10.19, col: "#3B82F6" },
        { label: "Tier 1B", pct: 58.54, col: "#10B981" },
        { label: "Tier 2", pct: 2.40, col: "#F59E0B" },
        { label: "Tier 3", pct: 28.87, col: "#6B7280" },
      ];
      let bx = x + 18;
      const bwTotal = w - 36;
      bars.forEach((b) => {
        const seg = (b.pct / 100) * bwTotal;
        ctx.fillStyle = b.col;
        ctx.fillRect(bx, y + h * 0.36, Math.max(2, seg - 2), 26);
        bx += seg;
      });
      ctx.fillStyle = "#ECE9E2";
      ctx.font = "600 15px ui-monospace, monospace";
      ctx.fillText("10.19% -> 71.13% Frontier", x + 18, y + h * 0.74);
    }
    ctx.restore();
  }

  function renderCardPng(ctxInfo, format) {
    const isStory = format === "story";
    const W = isStory ? 1080 : 1200;
    const H = isStory ? 1920 : 630;
    const canvas = document.createElement("canvas");
    canvas.width = W;
    canvas.height = H;
    const ctx = canvas.getContext("2d");

    // Background
    ctx.fillStyle = "#0B0D10";
    ctx.fillRect(0, 0, W, H);

    // Top gold/crimson editorial rule
    ctx.fillStyle = ctxInfo.accent || "#D4AF37";
    ctx.fillRect(0, 0, W, 8);

    // Subtle hairline grid frame
    ctx.strokeStyle = "#232933";
    ctx.lineWidth = 2;
    ctx.strokeRect(36, 36, W - 72, H - 72);

    if (!isStory) {
      // 1200x630 Landscape Broadsheet Card
      ctx.fillStyle = ctxInfo.accent;
      ctx.font = "700 17px ui-monospace, Consolas, monospace";
      ctx.fillText(ctxInfo.kicker, 68, 92);

      ctx.fillStyle = "#ECE9E2";
      ctx.font = "700 42px Georgia, 'Palatino Linotype', serif";
      const hLines = wrapLines(ctx, ctxInfo.title, 660, 4);
      hLines.forEach((ln, i) => ctx.fillText(ln, 68, 152 + i * 52));

      ctx.fillStyle = "#9BA3B0";
      ctx.font = "400 21px system-ui, -apple-system, sans-serif";
      const sLines = wrapLines(ctx, ctxInfo.subtitle, 660, 4);
      const subY = 152 + hLines.length * 52 + 24;
      sLines.forEach((ln, i) => ctx.fillText(ln, 68, subY + i * 31));

      // Right elevated data panel
      const px = 770, py = 72, pw = 362, ph = 446;
      ctx.fillStyle = "#13171D";
      ctx.strokeStyle = "#232933";
      ctx.lineWidth = 1.5;
      ctx.fillRect(px, py, pw, ph);
      ctx.strokeRect(px, py, pw, ph);

      ctx.fillStyle = ctxInfo.accent;
      ctx.font = "700 50px Georgia, serif";
      ctx.fillText(ctxInfo.statBig, px + 24, py + 76);

      ctx.fillStyle = "#ECE9E2";
      ctx.font = "500 18px system-ui, sans-serif";
      const stLines = wrapLines(ctx, ctxInfo.statLabel, pw - 48, 2);
      stLines.forEach((ln, i) => ctx.fillText(ln, px + 24, py + 112 + i * 24));

      drawMiniGlyph(ctx, ctxInfo, px + 24, py + 178, pw - 48, 224);

      // Footer rule + provenance
      ctx.strokeStyle = "#232933";
      ctx.beginPath();
      ctx.moveTo(68, 542);
      ctx.lineTo(W - 68, 542);
      ctx.stroke();

      ctx.fillStyle = "#D4AF37";
      ctx.font = "700 14px ui-monospace, monospace";
      ctx.fillText("NormVM · github.com/KhalilouKarl/normvm", 68, 574);

      ctx.fillStyle = "#9BA3B0";
      ctx.font = "400 13px ui-monospace, monospace";
      ctx.textAlign = "right";
      ctx.fillText("6,153 Federal Laws · Zero-Float Lean 4 · § 2 RDG (keine Rechtsberatung)", W - 68, 574);
      ctx.textAlign = "left";
    } else {
      // 1080x1920 Portrait Story Card
      ctx.fillStyle = ctxInfo.accent;
      ctx.font = "700 22px ui-monospace, Consolas, monospace";
      ctx.fillText(ctxInfo.kicker, 76, 128);

      ctx.fillStyle = "#ECE9E2";
      ctx.font = "700 60px Georgia, serif";
      const hLines = wrapLines(ctx, ctxInfo.title, W - 152, 5);
      hLines.forEach((ln, i) => ctx.fillText(ln, 76, 220 + i * 74));

      // Big metric box
      const boxY = 640;
      ctx.fillStyle = "#13171D";
      ctx.strokeStyle = "#232933";
      ctx.fillRect(76, boxY, W - 152, 260);
      ctx.strokeRect(76, boxY, W - 152, 260);

      ctx.fillStyle = ctxInfo.accent;
      ctx.font = "700 96px Georgia, serif";
      ctx.fillText(ctxInfo.statBig, 114, boxY + 126);

      ctx.fillStyle = "#ECE9E2";
      ctx.font = "500 28px system-ui, sans-serif";
      const stLines = wrapLines(ctx, ctxInfo.statLabel, W - 228, 2);
      stLines.forEach((ln, i) => ctx.fillText(ln, 114, boxY + 184 + i * 36));

      // Mini visualization
      drawMiniGlyph(ctx, ctxInfo, 76, 950, W - 152, 420);

      ctx.fillStyle = "#9BA3B0";
      ctx.font = "400 30px system-ui, sans-serif";
      const sLines = wrapLines(ctx, ctxInfo.subtitle, W - 152, 5);
      sLines.forEach((ln, i) => ctx.fillText(ln, 76, 1450 + i * 44));

      ctx.strokeStyle = "#232933";
      ctx.beginPath();
      ctx.moveTo(76, 1740);
      ctx.lineTo(W - 76, 1740);
      ctx.stroke();

      ctx.fillStyle = "#D4AF37";
      ctx.font = "700 22px ui-monospace, monospace";
      ctx.fillText("NormVM · github.com/KhalilouKarl/normvm", 76, 1796);
      ctx.fillStyle = "#9BA3B0";
      ctx.font = "400 18px ui-monospace, monospace";
      ctx.fillText("6,153 Federal Laws · Zero-Float Lean 4 · § 2 RDG / §§ 2,5 StBerG / § 203 StGB", 76, 1838);
    }

    return canvas.toDataURL("image/png");
  }

  function populateBriefSheet(ctxInfo) {
    const el = document.getElementById("printBriefSheet");
    if (!el) return;
    const F = window.NORMVM_FORENSICS || {};
    const totals = F.totals || {};
    const nowStr = new Date().toISOString().slice(0, 10);
    el.innerHTML = `
      <div class="brief-page">
        <p style="font-family:monospace;font-size:9pt;text-transform:uppercase;letter-spacing:1px;margin:0 0 6px 0">${esc(ctxInfo.kicker)}</p>
        <h1 style="font-family:Georgia,serif;font-size:20pt;margin:0 0 8px 0">NormVM Executive Statutory Audit Brief</h1>
        <p style="font-size:10pt;color:#444;margin:0 0 12px 0">Generated ${nowStr} · Pinned Corpus: QuantLaw/gesetze-im-internet@72ad895b8df3 · Client-Side Zero-Float Verification</p>
        <div class="brief-rule"></div>
        <h2 style="font-family:Georgia,serif;font-size:14pt;margin:10px 0 6px 0">${esc(ctxInfo.title)}</h2>
        <p style="font-size:11pt;margin:0 0 8px 0"><strong>Primary Measurement:</strong> ${esc(ctxInfo.statBig)} — ${esc(ctxInfo.statLabel)}</p>
        <p style="font-size:10.5pt;margin:0 0 14px 0">${esc(ctxInfo.subtitle)}</p>
        <div class="brief-rule"></div>
        <h3 style="font-family:Georgia,serif;font-size:12pt;margin:10px 0 6px 0">Whole-Corpus Baseline (${(totals.statutes || 6153).toLocaleString()} Federal Laws)</h3>
        <table style="width:100%;border-collapse:collapse;font-size:9.5pt">
          <tr><td style="padding:4px;border-bottom:1px solid #ccc"><strong>Active Federal Norms</strong></td><td style="padding:4px;border-bottom:1px solid #ccc;text-align:right">${(totals.active_norms || 102333).toLocaleString()}</td></tr>
          <tr><td style="padding:4px;border-bottom:1px solid #ccc"><strong>Deontic + Precedent Frontier</strong></td><td style="padding:4px;border-bottom:1px solid #ccc;text-align:right">10.19% -> 71.13% (28.87% principled abstention)</td></tr>
          <tr><td style="padding:4px;border-bottom:1px solid #ccc"><strong>Executive Ordinances vs. Parliamentary Laws</strong></td><td style="padding:4px;border-bottom:1px solid #ccc;text-align:right">${(totals.verordnungen || 2992).toLocaleString()} Verordnungen vs. ${(totals.gesetze || 2342).toLocaleString()} Gesetze</td></tr>
          <tr><td style="padding:4px;border-bottom:1px solid #ccc"><strong>Audited Dangling Cross-References</strong></td><td style="padding:4px;border-bottom:1px solid #ccc;text-align:right">${totals.dangling_total || 519} (e.g., GwG § 55(3b) -> § 50c)</td></tr>
          <tr><td style="padding:4px;border-bottom:1px solid #ccc"><strong>Expired Sunset Provisions Still Active</strong></td><td style="padding:4px;border-bottom:1px solid #ccc;text-align:right">${totals.expired_sunsets || 57} (oldest: InVorG § 27, 1998)</td></tr>
          <tr><td style="padding:4px;border-bottom:1px solid #ccc"><strong>Unreferenced Standalone Ghost Laws</strong></td><td style="padding:4px;border-bottom:1px solid #ccc;text-align:right">${totals.verified_pure_ghost_count || 40} (${(totals.pure_ghost_min_words || 778767).toLocaleString()} words)</td></tr>
        </table>
      </div>
      <div class="brief-page">
        <h2 style="font-family:Georgia,serif;font-size:14pt;margin:0 0 8px 0">Verification Stack, Open-Core Governance & Statutory Notice</h2>
        <div class="brief-rule"></div>
        <p style="font-size:10pt"><strong>Zero-Float Symbolic Kernel:</strong> All monetary, basis-point, and calendar arithmetic executes in exact integers (Euro-cents, 1/10,000 bps, YYYYMMDD dates) across Lean 4 (352 public theorems, 0 sorry, 0 Float, 0 native_decide), #![no_std] Rust/WASM, Z3 MaxSMT, and browser BigInt parity-verified against normvm-cli.</p>
        <p style="font-size:10pt"><strong>Project & Licensing:</strong> Founded by Khalil Ounzarni (Frankfurt am Main · https://www.linkedin.com/in/khalil-ounzarni/ · https://github.com/KhalilouKarl/normvm). Core engines and browser explorers ship under AGPL-3.0-or-later alongside a Commercial Dual-License for enterprise integrators and an Apache-2.0 open Proof-Carrying Code (PCC) verifier specification.</p>
        <div class="brief-rule"></div>
        <p style="font-size:9.5pt;color:#222"><strong>Mandatory Statutory Compliance Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):</strong> NormVM is an open-source formal verification research artifact (Forschungsartefakt). It provides <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong>, and <strong>no individualized legal or tax advice</strong> within the meaning of § 2 RDG or §§ 2, 5 StBerG, establishes no privileged client-counsel relationship under § 203 StGB, and never replaces a licensed Rechtsanwalt, Notar, or Steuerberater.</p>
      </div>
    `;
  }

  function esc(s) {
    return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  }

  let activeCtxKey = "hero";
  let activeFmt = "landscape";

  function openShareModal(kind, fmt) {
    activeCtxKey = kind || "hero";
    activeFmt = fmt || "landscape";
    const modal = document.getElementById("shareModal");
    if (!modal) return;
    renderModalPreview();
    modal.removeAttribute("hidden");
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

    document.querySelectorAll("[data-share-fmt]").forEach((b) => {
      b.classList.toggle("active", b.getAttribute("data-share-fmt") === activeFmt);
    });
  }

  function triggerBrief(kind) {
    const info = getShareContext(kind || activeCtxKey);
    populateBriefSheet(info);
    try {
      window.print();
    } catch (_) {}
  }

  document.addEventListener("DOMContentLoaded", () => {
    // Delegate clicks for all .share-btn elements
    document.addEventListener("click", (e) => {
      const btn = e.target.closest("[data-share-action]");
      if (!btn) return;
      const action = btn.getAttribute("data-share-action");
      const ctx = btn.getAttribute("data-share-ctx") || "hero";
      if (action === "card") openShareModal(ctx, "landscape");
      else if (action === "story") openShareModal(ctx, "story");
      else if (action === "brief") triggerBrief(ctx);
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
          if (btn) { btn.textContent = "Copied Link ✓"; setTimeout(() => { btn.textContent = "Copy Share Link"; }, 1800); }
        }).catch(() => {});
      }
    });

    document.getElementById("shareOpenBriefBtn")?.addEventListener("click", () => triggerBrief(activeCtxKey));
    document.getElementById("shareCloseBtn")?.addEventListener("click", () => {
      document.getElementById("shareModal")?.setAttribute("hidden", "");
    });
    document.getElementById("shareModal")?.addEventListener("click", (e) => {
      if (e.target.id === "shareModal") e.target.setAttribute("hidden", "");
    });
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") document.getElementById("shareModal")?.setAttribute("hidden", "");
    });
    window.addEventListener("hashchange", applyCurrentHash);
  });

  window.NORMVM_SHARE = {
    setHashParam,
    applyCurrentHash,
    openShareModal,
    triggerBrief,
    getShareContext,
    renderCardPng,
  };
})();
