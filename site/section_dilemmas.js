// Lazy-loaded Article IV Renderers (Insolvency & Corporate Deal Simulators)
(function () {
  "use strict";
  window.NORMVM_SECTION_FACTORIES = window.NORMVM_SECTION_FACTORIES || {};
  window.NORMVM_SECTION_FACTORIES.dilemmas = function initDilemmasSection(ctx) {
    const { D, isDe, fmtInt, fmtEurLoc, fmtBpsLoc, fmtYmd, esc } = ctx;

    // =========================================================================
    // ARTICLE IV: DILEMMAS (LAB 1 INSOLVENCY & LAB 2 CORPORATE)
    // =========================================================================
    let dilTab = "insolvency";
    const dilInsoPanel = document.getElementById("dilInsolvencyPanel");
    const dilCorpPanel = document.getElementById("dilCorporatePanel");
    const dilTabsAll = document.querySelectorAll("[data-dil-tab]");
    function switchDilTab(t) {
      dilTab = t === "corporate" ? "corporate" : "insolvency";
      let activeBtn = null;
      dilTabsAll.forEach((x) => {
        const isAct = x.getAttribute("data-dil-tab") === dilTab;
        x.classList.toggle("active", isAct);
        if (isAct) activeBtn = x;
      });
      window.NORMVM_A11Y?.setTabSelected(dilTabsAll, activeBtn);
      if (dilInsoPanel) dilInsoPanel.hidden = dilTab !== "insolvency";
      if (dilCorpPanel) dilCorpPanel.hidden = dilTab !== "corporate";
    }
    const selectDilTab = (b) => switchDilTab(b.getAttribute("data-dil-tab"));
    dilTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectDilTab(b));
    });
    if (dilTabsAll.length) {
      window.NORMVM_A11Y?.initTablist(dilTabsAll[0].closest("[role='tablist']"), dilTabsAll, selectDilTab);
    }

    const holLookup = Object.fromEntries((D.holidays_2026 || []).map((h) => [h.code || h.state_code, h]));
    const l1Days = document.getElementById("l1DaysSlider");
    const l1Liq = document.getElementById("l1LiqSlider");
    const l1State = document.getElementById("l1State");
    const l1Regime = document.getElementById("l1Regime");
    const l1Ep = document.getElementById("l1Epistemic");
    const l1Filed = document.getElementById("l1Filed");
    const l1Disc = document.getElementById("l1Disc");
    const l1Admin = document.getElementById("l1AdminConsent");
    let l1Choice = "pay";
    const l1Metrics = document.getElementById("l1Metrics");
    const l1Corners = document.getElementById("l1Corners");
    const l1Gutachten = document.getElementById("l1Gutachten");
    const l1ForkSvg = document.getElementById("dilemmaForkSvg");
    const l1CornerHint = document.getElementById("l1CornerHint");
    if (window.NormVmA11y) {
      window.NormVmA11y.bindLiveReadout(l1Gutachten);
      window.NormVmA11y.bindLiveReadout(l1CornerHint);
    }

    function gatherL1Input() {
      const st = l1State?.value || "DE-BY";
      const hInfo = holLookup[st] || { mask_fronleichnam: 0 };
      const pre = l1Regime?.value === "pre";
      return {
        due_obligations_cents: 10000000,
        liquid_assets_3w_cents: Number(l1Liq?.value || 9000000),
        liquidity_gap_duration_days: Number(l1Days?.value || 22),
        assets_cents: 50000000, liabilities_cents: 45000000, subordinated_loans_19_2_cents: 0,
        fortfuehrungsprognose_positive: true, share_capital_cents: 2500000, equity_cents: 5000000,
        upstream_payment_cents: 0, upstream_adequate_consideration: true, upstream_consideration_epistemic: 3,
        trigger_year: 2026, trigger_month: 5, trigger_day: 14,
        days_since_insolvency: Number(l1Days?.value || 22),
        holiday_mask: hInfo.mask_fronleichnam ?? hInfo.fronleichnam_mask_8d ?? 0,
        as_of_ymd: pre ? 20190615 : 20260604,
        epistemic_mode: Number(l1Ep?.value || 1),
        petition_filed: Boolean(l1Filed?.checked),
        restructuring_measures_viable: false,
        restructuring_plan_certified: false,
        sorgfalt_epistemic: 1,
        sv_contribution_due_cents: 500000, sv_due_date_contested: false,
        self_disclosure_266a6_filed: Boolean(l1Disc?.checked),
        disclosure_266a6_epistemic: l1Disc?.checked ? 3 : 0,
        provisional_admin_consent: Boolean(l1Admin?.checked),
        provisional_admin_appointed: Boolean(l1Admin?.checked),
        enable_layer_b: true,
        tax_claim_due_cents: 300000,
        insolvency_opened_or_non_fault_rejection: true,
        creditor_deferral_epistemic: 0,
      };
    }

    function cornerLabelText(idx) {
      const b0 = Boolean(idx & 1), b1 = Boolean(idx & 2), b2 = Boolean(idx & 4), b3 = Boolean(idx & 8), b4 = Boolean(idx & 16);
      if (isDe()) {
        return `Welt #${idx + 1}/32 — Sorgfalt § 15b: ${b0 ? "erfüllt" : "offen"} · SV-Fälligkeit: ${b1 ? "bestritten" : "fällig"} · Verwalterzustimmung: ${b2 ? "erteilt" : "fehlt"} · § 266a Abs. 6 rechtzeitig: ${b3 ? "ja" : "nein"} · ZPO-Beweis: ${b4 ? "erbracht" : "non liquet"}`;
      }
      return `World #${idx + 1}/32 — § 15b Sorgfalt: ${b0 ? "met" : "contested"} · SV Due: ${b1 ? "disputed" : "due"} · Admin Consent: ${b2 ? "granted" : "absent"} · § 266a(6) Cure: ${b3 ? "timely" : "absent"} · ZPO Proof: ${b4 ? "proven" : "non liquet"}`;
    }

    function applyL1Choice(choice) {
      l1Choice = choice;
      if (choice === "pay" || choice === "withhold") {
        if (l1Filed) l1Filed.checked = false;
        if (l1Admin) l1Admin.checked = false;
        if (l1Disc) l1Disc.checked = false;
      } else if (choice === "cure") {
        const plan = window.NORMVM_ENGINES.synthesizeSurvivalPlanC1(gatherL1Input());
        const m = Number(plan.action_mask);
        if (l1Filed) l1Filed.checked = Boolean(m & 1);
        if (l1Admin) l1Admin.checked = Boolean(m & 2);
        if (l1Disc) l1Disc.checked = Boolean(m & 4);
      }
      renderLab1(true);
    }

    function renderDilemmaForkSvg(inp, ev, plan) {
      if (!l1ForkSvg) return;
      const effChoice = ev.universally_safe_all_32_corners ? "cure" : (l1Choice === "cure" ? "pay" : l1Choice);
      const past21 = inp.days_since_insolvency > 21;
      const gapStr = fmtBpsLoc(ev.liquidity_gap_bps);
      const payRisk = !ev.universally_safe_all_32_corners && past21 && ev.illiquid_17;
      const holdRisk = !ev.universally_safe_all_32_corners && ev.sv_double_bind_possible;

      const branches = [
        {
          id: "pay", y: 32, by: 8, isActive: effChoice === "pay",
          stroke: payRisk ? "var(--defect)" : (ev.illiquid_17 ? "var(--caution)" : "var(--verified)"),
          title: isDe()
            ? (payRisk ? "1. Sozialabgaben zahlen → § 15b InsO Haftung" : "1. Sozialabgaben zahlen")
            : (payRisk ? "1. Pay Social Security → § 15b InsO Liability" : "1. Pay Social Security"),
          sub: isDe()
            ? (payRisk ? `§ 15b Abs. 8 schützt Steuern, keine SV-Beiträge (${ev.safe_corners_sv_count}/32 sicher)` : `Aktueller Zustand: ${ev.safe_corners_sv_count} / 32 sichere Welten`)
            : (payRisk ? `§ 15b(8) shields § 69 AO taxes, NOT social security (${ev.safe_corners_sv_count}/32 safe)` : `Current state: ${ev.safe_corners_sv_count} / 32 safe worlds`),
        },
        {
          id: "withhold", y: 102, by: 78, isActive: effChoice === "withhold",
          stroke: holdRisk ? "var(--defect)" : "var(--verified)",
          title: isDe()
            ? (holdRisk ? "2. Zahlung einbehalten → § 266a StGB Strafbarkeit" : "2. Zahlung einbehalten")
            : (holdRisk ? "2. Withhold Payment → § 266a StGB Criminal Risk" : "2. Withhold Payment"),
          sub: isDe()
            ? (holdRisk ? `Vorenthaltene AN-Beiträge strafbar (${ev.safe_corners_sv_count}/32 sichere Welten)` : `Aktueller Zustand: ${ev.safe_corners_sv_count} / 32 sichere Welten`)
            : (holdRisk ? `Unpaid employee contributions trigger criminal risk (${ev.safe_corners_sv_count}/32 safe)` : `Current state: ${ev.safe_corners_sv_count} / 32 safe worlds`),
        },
        {
          id: "cure", y: 172, by: 148, isActive: effChoice === "cure",
          stroke: plan.found ? "var(--verified)" : "var(--defect)",
          title: isDe()
            ? (plan.found ? "3. Synthetisierte Abhilfe → 32 / 32 Welten sicher" : "3. Keine sichere Abhilfe gefunden")
            : (plan.found ? "3. Synthesized Safe Plan → 32 / 32 Worlds Safe" : "3. No Safe Action Found"),
          sub: isDe()
            ? (plan.found ? `Antrag § 15a + Verwalter + § 266a Abs. 6 (${fmtEurLoc(plan.total_cost_cents)})` : "Verletzung nicht mehr heilbar")
            : (plan.found ? `§ 15a filing + admin consent + § 266a(6) cure (${fmtEurLoc(plan.total_cost_cents)})` : "UNSAT across remaining deadlines"),
        },
      ];

      let out = `<rect x="12" y="62" width="196" height="80" rx="4" fill="var(--bg-elev)" stroke="var(--rule-strong)" stroke-width="1.3" />`;
      out += `<text x="110" y="86" text-anchor="middle" fill="var(--ink)" font-size="11.5" font-weight="700" font-family="var(--mono)">${isDe() ? `Tag ${inp.days_since_insolvency} · Lücke ${esc(gapStr)}` : `Day ${inp.days_since_insolvency} · Gap ${esc(gapStr)}`}</text>`;
      out += `<text x="110" y="106" text-anchor="middle" fill="${past21 ? "var(--defect)" : "var(--open)"}" font-size="10.8" font-weight="600" font-family="var(--sans)">${isDe() ? (past21 ? "21-Tage-Frist überschritten" : "Innerhalb 21-Tage-Frist") : (past21 ? "Past 21d Filing Limit" : "Inside 21d Window")}</text>`;
      out += `<text x="110" y="126" text-anchor="middle" fill="var(--mute)" font-size="10.2" font-family="var(--sans)">${isDe() ? "Pfad wählen oder klicken →" : "Select or click path →"}</text>`;

      const hadForkFocus = l1ForkSvg.contains(document.activeElement);
      branches.forEach((br) => {
        const dPath = `M208,102 C300,102 312,${br.y} 392,${br.y}`;
        out += `<g class="fork-branch" data-fork-choice="${br.id}" role="button" focusable="true" aria-pressed="${br.isActive ? "true" : "false"}" aria-label="${esc(br.title)}. ${esc(br.sub)}" style="cursor:pointer">`;
        out += `<path d="${dPath}" fill="none" stroke="${br.stroke}" stroke-width="${br.isActive ? 2.6 : 1.5}" opacity="${br.isActive ? 0.95 : 0.42}" class="${br.isActive ? "fork-flow" : ""}" />`;
        out += `<rect x="392" y="${br.by}" width="536" height="48" rx="4" fill="var(--bg-elev)" stroke="${br.stroke}" stroke-width="${br.isActive ? 2.0 : 1.0}" opacity="${br.isActive ? 1.0 : 0.72}" />`;
        out += `<text x="408" y="${br.by + 20}" text-anchor="start" fill="${br.isActive ? br.stroke : "var(--ink)"}" font-size="12" font-weight="700" font-family="var(--sans)">${esc(br.title)}</text>`;
        out += `<text x="408" y="${br.by + 37}" text-anchor="start" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(br.sub)}</text>`;
        out += `</g>`;
      });

      l1ForkSvg.innerHTML = out;
      l1ForkSvg.querySelectorAll("[data-fork-choice]").forEach((g) => {
        g.addEventListener("click", () => applyL1Choice(g.getAttribute("data-fork-choice")));
      });
      if (window.NormVmA11y) {
        window.NormVmA11y.bindRovingGroup(l1ForkSvg, "g.fork-branch", {
          isSelected: (g) => g.getAttribute("aria-pressed") === "true",
          restoreFocus: hadForkFocus,
          onActivate: (g) => applyL1Choice(g.getAttribute("data-fork-choice")),
        });
      }
    }

    function renderLab1(shouldAnnounce = false) {
      const inp = gatherL1Input();
      const ev = window.NORMVM_ENGINES.evalDirectorInsolvency2026(inp);
      const plan = window.NORMVM_ENGINES.synthesizeSurvivalPlanC1(inp);
      const dEl = document.getElementById("l1DaysVal");
      const lEl = document.getElementById("l1LiqVal");
      if (dEl) dEl.textContent = `${inp.days_since_insolvency} ${isDe() ? "T." : "d"}`;
      if (lEl) lEl.textContent = fmtEurLoc(inp.liquid_assets_3w_cents);

      const effChoice = ev.universally_safe_all_32_corners ? "cure" : (l1Choice === "cure" ? "pay" : l1Choice);
      const l1PayBtn = document.getElementById("l1PaySvBtn");
      const l1WithBtn = document.getElementById("l1WithholdBtn");
      const l1SafeBtn = document.getElementById("l1MakeSafeBtn");
      l1PayBtn?.classList.toggle("active", effChoice === "pay");
      l1WithBtn?.classList.toggle("active", effChoice === "withhold");
      l1SafeBtn?.classList.toggle("active", effChoice === "cure");
      window.NORMVM_A11Y?.setPressed(l1PayBtn, effChoice === "pay");
      window.NORMVM_A11Y?.setPressed(l1WithBtn, effChoice === "withhold");
      window.NORMVM_A11Y?.setPressed(l1SafeBtn, effChoice === "cure");

      renderDilemmaForkSvg(inp, ev, plan);

      if (l1Metrics) {
        l1Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Liquiditätslücke (§ 17)" : "Liquidity Gap (§ 17)"}</div><div class="val ${ev.illiquid_17 ? "def" : "ver"}">${esc(fmtEurLoc(ev.liquidity_gap_cents))} (${esc(fmtBpsLoc(ev.liquidity_gap_bps))})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Frist § 193 BGB" : "BGB § 193 Deadline"}</div><div class="val">${fmtYmd(ev.shifted_deadline_ymd)} (+${ev.bgb193_shift_days}${isDe() ? " T." : "d"})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "§ 266a StGB Konflikt" : "StGB § 266a Double Bind"}</div><div class="val ${ev.sv_double_bind_possible ? "def" : "ver"}">${ev.double_bind_corners_count}/32 ${isDe() ? "blockiert" : "trapped"}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Steuerschild (§ 15b Abs. 8)" : "Tax Shield (§ 15b(8))"}</div><div class="val ${ev.tax_shield_corners_count === 32n ? "ver" : "def"}">${ev.tax_shield_corners_count}/32 ${isDe() ? "geschützt" : "shielded"}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Universally Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_sv_count} / 32</div></div>`;
      }
      if (l1Corners) {
        l1Corners.setAttribute("role", "group");
        l1Corners.setAttribute("aria-label", isDe() ? "32 Beweislast- und Auslegungswelten" : "32 doctrinal and evidentiary worlds");
        l1Corners.innerHTML = ev.corners.map((c, idx) => {
          const lbl = cornerLabelText(idx);
          return `<div class="corner-cell ${c.safe ? "" : "fail"}" data-cidx="${idx}" role="button" aria-label="${esc(lbl)}" title="${esc(lbl)}"></div>`;
        }).join("");
        const showCorner = (cell) => {
          if (l1CornerHint) l1CornerHint.textContent = cornerLabelText(Number(cell.getAttribute("data-cidx")));
        };
        l1Corners.querySelectorAll("[data-cidx]").forEach((cell) => {
          cell.addEventListener("mouseenter", () => showCorner(cell));
          cell.addEventListener("click", () => showCorner(cell));
        });
        if (window.NormVmA11y) {
          window.NormVmA11y.bindRovingGroup(l1Corners, ".corner-cell", {
            activateOnFocus: true,
            pageStep: 8,
            onFocus: showCorner,
            onActivate: showCorner,
          });
        }
      }
      if (l1CornerHint) {
        l1CornerHint.textContent = isDe()
          ? `Zeigen Sie auf eines der 32 Felder oder navigieren Sie per Pfeiltasten (${ev.safe_corners_sv_count}/32 grün = sicher, rot = Pflichtverletzung), um die 5 Beweislast-Dimensionen anzuzeigen.`
          : `Hover or focus any of the 32 world cells with Arrow keys (${ev.safe_corners_sv_count}/32 green = compliant, red = breach) to inspect its 5 contested judicial & evidentiary assumptions.`;
      }
      if (l1Gutachten) {
        let choiceExpl = "";
        if (effChoice === "withhold" && !ev.universally_safe_all_32_corners) {
          choiceExpl = isDe()
            ? `<strong>Gewählter Pfad — Zahlung einbehalten:</strong> Schont die Masse im Sinne von § 15b InsO, löst aber wegen fälliger Arbeitnehmeranteile Strafbarkeit nach § 266a StGB aus.`
            : `<strong>Selected Path — Withhold Payment:</strong> Avoids § 15b InsO payout liability, but triggers § 266a StGB criminal exposure on withheld employee social security.`;
        } else if (effChoice === "cure") {
          choiceExpl = isDe()
            ? `<strong>Gewählter Pfad — Sicheres Minimum:</strong> Kombination aus Insolvenzantrag, Verwalterzustimmung und § 266a Abs. 6 StGB trägt in allen 32 Auslegungswelten.`
            : `<strong>Selected Path — Safe Minimum Cure:</strong> Filing § 15a petition, securing provisional admin consent, and triggering § 266a(6) cure clears all 32 worlds.`;
        } else {
          choiceExpl = isDe()
            ? `<strong>Gewählter Pfad (${esc(l1State?.value || "DE-BY")}):</strong> Bei ${esc(fmtEurLoc(inp.liquid_assets_3w_cents))} Liquidität gegen 100.000,00\u00A0€ fällige Verbindlichkeiten (${esc(fmtBpsLoc(ev.liquidity_gap_bps))} Lücke) greift nach Tag 21 die Pflichtenkollision (${ev.safe_corners_sv_count}/32 sicher).`
            : `<strong>Selected Path (${esc(l1State?.value || "DE-BY")}):</strong> With ${esc(fmtEurLoc(inp.liquid_assets_3w_cents))} liquid cash against €100,000.00 due (${esc(fmtBpsLoc(ev.liquidity_gap_bps))} gap), post-Day-21 conflict leaves ${ev.safe_corners_sv_count}/32 corners safe.`;
        }
        const sTxt = plan.found
          ? `<br><span class="ver-ink">${isDe() ? "Minimale sichere Abhilfe" : "Minimum Safe Action"} (${isDe() ? "Maske" : "mask"}=${plan.action_mask}): ${esc(fmtEurLoc(plan.total_cost_cents))} → 32/32</span>`
          : `<br><span class="def-ink">${isDe() ? "KEINE SICHERE ABHILFE" : "UNSAT (no cure)"}</span>`;
        l1Gutachten.innerHTML = choiceExpl + sTxt;
      }
      window.NORMVM_STATE.inso = { gapLabel: fmtBpsLoc(ev.liquidity_gap_bps), safeCount: String(ev.safe_corners_sv_count) };
      if (shouldAnnounce) {
        window.NORMVM_A11Y?.announcePolite(
          isDe()
            ? `Insolvenzrechner: ${ev.safe_corners_sv_count} von 32 Welten sicher, Liquiditätslücke ${fmtBpsLoc(ev.liquidity_gap_bps)}.`
            : `Insolvency calculator: ${ev.safe_corners_sv_count} of 32 worlds safe, liquidity gap ${fmtBpsLoc(ev.liquidity_gap_bps)}.`,
          300
        );
      }
    }
    [l1Days, l1Liq].forEach((x) => x?.addEventListener("input", () => renderLab1(true)));
    [l1State, l1Regime, l1Ep, l1Filed, l1Disc, l1Admin].forEach((x) => x?.addEventListener("change", () => renderLab1(true)));
    document.getElementById("l1PaySvBtn")?.addEventListener("click", () => applyL1Choice("pay"));
    document.getElementById("l1WithholdBtn")?.addEventListener("click", () => applyL1Choice("withhold"));
    document.getElementById("l1MakeSafeBtn")?.addEventListener("click", () => applyL1Choice("cure"));

    // Lab 2 Corporate
    const l2Vote = document.getElementById("l2VoteYes");
    const l2Conf = document.getElementById("l2Conflicted");
    const l2Rep = document.getElementById("l2RepKind");
    const l2Umwg = document.getElementById("l2UmwgKind");
    const l2Reg = document.getElementById("l2Regime");
    const l2App = document.getElementById("l2Approval");
    const l2Deed = document.getElementById("l2Deed");
    const l2Side = document.getElementById("l2SideLetter");
    const l2Re = document.getElementById("l2RealEstate");
    const l2Ekg = document.getElementById("l2Einheits");
    const l2Metrics = document.getElementById("l2Metrics");
    const l2Corners = document.getElementById("l2Corners");
    const l2Gut = document.getElementById("l2Gutachten");

    function gatherL2Input() {
      const pre = l2Reg?.value === "pre";
      return {
        transaction_value_cents: 50000000, approval_threshold_cents: 10000000,
        rep_kind: Number(l2Rep?.value || 0), joint_co_signer_present: true,
        is_real_estate_deal: Boolean(l2Re?.checked),
        self_dealing_181_present: false, self_dealing_181_exempted: true,
        einheits_kg_mode: Boolean(l2Ekg?.checked), kommanditist_voted_approval: Boolean(l2Ekg?.checked),
        has_internal_approval: Boolean(l2App?.checked),
        counterparty_bad_faith_epistemic: 0,
        share_transfer_deal: Number(l2Umwg?.value || 0) === 0,
        notarial_deed_present: Boolean(l2Deed?.checked),
        informal_earnout_side_letter: Boolean(l2Side?.checked),
        umwg_kind: Number(l2Umwg?.value || 0),
        vote_yes_bps: Number(l2Vote?.value || 8500),
        conflicted_shares_bps: Number(l2Conf?.value || 4000),
        sonderrechte_impaired: false, sonderrechte_consented: true,
        anlagegesellschaft_asset_split: false, operates_business_only_transferor: false,
        spaltung_operating_unit_cents: 0, pension_obligation_claim: false,
        claim_arose_year: 2026, claim_arose_month: 5, claim_arose_day: 4,
        knowledge_year: 2026, knowledge_month: 5, knowledge_day: 4,
        tolling_start_days: 0, tolling_days_negotiation_203: 0, neg_end_year: 2026, neg_end_month: 5, neg_end_day: 4,
        litigation_tolling_days_204: 0, restarted_neubeginn_212: false, restarted_year: 2026, restarted_month: 1, restarted_day: 1,
        action_year: 2026, action_month: 5, action_day: 20,
        holiday_mask: 0, as_of_ymd: pre ? 20231215 : 20261209, epistemic_mode: 0, enable_layer_b: true,
      };
    }

    function renderLab2(shouldAnnounce = false) {
      const inp = gatherL2Input();
      const ev = window.NORMVM_ENGINES.evalCorporateDeal2026(inp);
      const rew = window.NORMVM_ENGINES.synthesizeClauseRewriteC2(inp);
      const yEl = document.getElementById("l2VoteYesVal");
      const cEl = document.getElementById("l2ConflictedVal");
      if (yEl) yEl.textContent = `${fmtInt(inp.vote_yes_bps)} bps`;
      if (cEl) cEl.textContent = `${fmtInt(inp.conflicted_shares_bps)} bps`;

      if (l2Metrics) {
        const extLbl = ev.external_power_valid ? (isDe() ? "WIRKSAM" : "VALID") : (isDe() ? "UNWIRKSAM" : "VOID");
        const intLbl = ev.internal_duty_forbidden ? (isDe() ? "VERLETZT" : "BREACH") : (isDe() ? "FREI" : "CLEAN");
        l2Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Außenwirkung (§ 37(2))" : "External Power"}</div><div class="val ${ev.external_power_valid ? "ver" : "def"}">${extLbl}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Innenpflicht" : "Internal Duty"}</div><div class="val ${ev.internal_duty_forbidden ? "def" : "ver"}">${intLbl}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Stimmquote (§ 47(4))" : "§ 47(4) Net Ratio"}</div><div class="val">${esc(fmtBpsLoc(ev.effective_vote_bps))}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_count} / 32</div></div>`;
      }
      if (l2Corners) l2Corners.innerHTML = ev.corners.map((c) => `<div class="corner-cell ${c.safe ? "" : "fail"}"></div>`).join("");
      if (l2Gut) {
        const umwgKind = Number(l2Umwg?.value || 0);
        const confBpsVal = Number(l2Conf?.value || 0);
        const bghzNote = (umwgKind > 0 && confBpsVal > 0)
          ? `<br><span class="mute">${isDe()
              ? "Doktrin-Hinweis (BGHZ 18, 205 · § 47 Abs. 4 GmbHG): Bei strukturellen Umwandlungsbeschlüssen (UmwG) greift § 47 Abs. 4 GmbHG mangels individuellen Insichgeschäfts regelmäßig nicht — im Gegensatz zu klassischen Share-Deal- oder Entlastungsbeschlüssen."
              : "Doctrinal note (BGHZ 18, 205 · § 47 Abs. 4 GmbHG): Structural reorganization resolutions under UmwG are generally exempt from § 47(4) GmbHG voting disqualification absent individual self-dealing, unlike pure Share Deal or discharge votes."}</span>`
          : "";
        l2Gut.innerHTML = (ev.valid_yet_forbidden_trap
          ? `<span class="def-ink">${isDe() ? "Außenwirksam aber innenpflichtwidrig (§ 37 GmbHG)." : "Valid externally (§ 37(2)) yet forbidden internally (§ 43 GmbHG)."}</span> `
          : `<span class="ver-ink">${ev.safe_corners_count}/32 ${isDe() ? "Konstellationen geprüft." : "corners evaluated."}</span> `) +
          (rew.found ? `${isDe() ? "Geringste Abhilfekosten" : "Minimal cure cost"}: ${esc(fmtEurLoc(rew.total_cost_cents))}` : (isDe() ? "Unter aktuellen Annahmen nicht heilbar." : "UNSAT under current authority/form constraints.")) +
          bghzNote;
      }
      if (shouldAnnounce) {
        window.NORMVM_A11Y?.announcePolite(
          isDe()
            ? `Gesellschaftsrecht: ${ev.safe_corners_count} von 32 Welten sicher, Außenwirkung ${ev.external_power_valid ? "wirksam" : "unwirksam"}.`
            : `Corporate deal: ${ev.safe_corners_count} of 32 worlds safe, external power ${ev.external_power_valid ? "valid" : "void"}.`,
          300
        );
      }
    }
    [l2Vote, l2Conf].forEach((x) => x?.addEventListener("input", () => renderLab2(true)));
    [l2Rep, l2Umwg, l2Reg, l2App, l2Deed, l2Side, l2Re, l2Ekg].forEach((x) => x?.addEventListener("change", () => renderLab2(true)));
    document.getElementById("l2TrapAgencyBtn")?.addEventListener("click", () => { if (l2App) l2App.checked = false; if (l2Re) l2Re.checked = false; if (l2Rep) l2Rep.value = "0"; renderLab2(true); });
    document.getElementById("l2TrapVoteBtn")?.addEventListener("click", () => { if (l2Umwg) l2Umwg.value = "0"; if (l2Vote) l2Vote.value = "7500"; if (l2Conf) l2Conf.value = "2000"; if (l2App) l2App.checked = true; renderLab2(true); });
    document.getElementById("l2MakeSafeBtn")?.addEventListener("click", () => {
      const rew = window.NORMVM_ENGINES.synthesizeClauseRewriteC2(gatherL2Input());
      const m = Number(rew.action_mask);
      if (m & 1 && l2Deed) l2Deed.checked = true;
      if (m & 2 && l2App) l2App.checked = true;
      if (m & 4 && l2Side) l2Side.checked = false;
      renderLab2(true);
    });


    return {
      switchDilTab,
      renderLab1,
      renderLab2,
      handleInsoHash: () => {
        switchDilTab("insolvency");
        renderLab1();
        document.getElementById("dilemmas")?.scrollIntoView({ behavior: "smooth" });
      },
    };
  };
})();
