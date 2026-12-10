// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::cliffmap_2026::{
    eval_cliffmap_2026, try_estg_24b_annual_cents, try_eval_cliffmap_2026, try_solzg_3_4_2026,
    CliffMap2026Input,
};
use normvm_core::cluster2_deal::{
    eval_corporate_deal_2026, scan_cluster2_phase_grid, synthesize_clause_rewrite_c2,
    try_eval_corporate_deal_2026, try_scan_cluster2_phase_grid, try_synthesize_clause_rewrite_c2,
    CorporateDealInput, PhaseGridRequestC2,
};
use normvm_core::deadlines_bgb::{
    add_days, add_months_clamped, bgb_191, checked_add_days, checked_add_months_clamped,
    checked_bgb_191, eval_bgb_deadline, try_eval_bgb_deadline, BgbInput, DateYMD,
};
use normvm_core::tax_transfer::{
    evaluate_household_2026, try_estg_32a_1_2026, try_estg_32a_5_splitting_2026,
    try_evaluate_household_2026, try_wogg_19_21_cents, wogg_19_21_cents, HouseholdInput2026,
};
use normvm_core::waterfall_de::{
    eval_gmbhg_governance_2026, eval_waterfall_nash_2026, scan_waterfall_breakpoints_2026,
    try_eval_gmbhg_governance_2026, try_eval_waterfall_nash_2026,
    try_scan_waterfall_breakpoints_2026, GmbhgGovernanceInput, WaterfallBreakpointScanInput,
    WaterfallInput, WaterfallSeriesInput,
};
use normvm_core::{
    find_min_cost_cure, step, try_find_min_cost_cure, try_run_trace, try_step, Action, DomainError,
    EinheitsKGState,
};

const EXTREME_VALUES: [i64; 3] = [i64::MAX, i64::MIN, 5_000_000_000_000_000_000];

fn valid_bgb_input() -> BgbInput {
    BgbInput {
        start_year: 2026,
        start_month: 1,
        start_day: 31,
        add_months: 1,
        extra_half_month: false,
        ext_months: 0,
        noncontig_months: 0,
        noncontig_years: 0,
        frist_kind: 0,
        act_kind: 0,
        holiday_mask: 0,
    }
}

fn valid_household_input() -> HouseholdInput2026 {
    HouseholdInput2026 {
        monthly_gross_cents: 200_000,
        adults: 1,
        children_0_5: 0,
        children_6_13: 1,
        children_14_17: 0,
        mietenstufe: 3,
        actual_cold_rent_cents: 60_000,
        heating_cents: 10_000,
        social_sec_bps: 2_000,
        kiz_max_per_child_cents: 29_700,
        parent_housing_share_bps: 5_000,
        pays_kv: true,
        pays_rv: true,
        wogg_21_3_abuse_penumbra: 0,
    }
}

fn valid_corporate_deal_input() -> CorporateDealInput {
    CorporateDealInput {
        transaction_value_cents: 50_000_000,
        approval_threshold_cents: 10_000_000,
        has_internal_approval: false,
        is_real_estate_deal: false,
        rep_kind: 0,
        joint_co_signer_present: false,
        self_dealing_181_present: false,
        self_dealing_181_exempted: false,
        einheits_kg_mode: false,
        kommanditist_voted_approval: false,
        counterparty_bad_faith_epistemic: 0,
        share_transfer_deal: false,
        notarial_deed_present: true,
        informal_earnout_side_letter: false,
        charter_waives_notarial_or_mandatory: false,
        umwg_kind: 0,
        vote_yes_bps: 8_000,
        conflicted_shares_bps: 0,
        sonderrechte_impaired: false,
        sonderrechte_consented: true,
        anlagegesellschaft_asset_split: false,
        operates_business_only_transferor: false,
        pension_obligation_claim: false,
        spaltung_operating_unit_cents: 0,
        claim_arose_year: 2023,
        claim_arose_month: 6,
        claim_arose_day: 15,
        knowledge_year: 2023,
        knowledge_month: 6,
        knowledge_day: 15,
        tolling_start_days: 0,
        tolling_days_negotiation_203: 0,
        neg_end_year: 2026,
        neg_end_month: 5,
        neg_end_day: 15,
        litigation_tolling_days_204: 0,
        restarted_neubeginn_212: false,
        restarted_year: 2026,
        restarted_month: 5,
        restarted_day: 15,
        action_year: 2026,
        action_month: 6,
        action_day: 1,
        holiday_mask: 0,
        as_of_ymd: 20_260_601,
        epistemic_mode: 1,
        enable_layer_b: true,
        enable_layer_c: true,
    }
}

fn empty_series() -> WaterfallSeriesInput {
    WaterfallSeriesInput {
        shares: 0,
        invested_cents: 0,
        pref_multiple_bps: 10_000,
        seniority_rank: 0,
        pref_kind: 0,
        cap_multiple_bps: 0,
        anti_dilution_kind: 0,
        issue_price_cents: 0,
    }
}

fn valid_waterfall_input() -> WaterfallInput {
    WaterfallInput {
        exit_proceeds_cents: 4_100_000_000,
        common_shares: 800_000,
        vsop_units: 200_000,
        vsop_strike_cents_per_unit: 4_400,
        vsop_hurdle_exit_cents: 4_400_000_000,
        vsop_cliff_hurdle: true,
        vsop_cliff_bps: 1_000,
        down_round_active: false,
        down_round_price_cents: 0,
        down_round_new_money_cents: 0,
        s0: WaterfallSeriesInput {
            shares: 200_000,
            invested_cents: 500_000_000,
            pref_multiple_bps: 10_000,
            seniority_rank: 0,
            pref_kind: 0,
            cap_multiple_bps: 0,
            anti_dilution_kind: 0,
            issue_price_cents: 2_500,
        },
        s1: empty_series(),
        s2: empty_series(),
        s3: empty_series(),
    }
}

fn valid_governance_input() -> GmbhgGovernanceInput {
    GmbhgGovernanceInput {
        resolution_kind: 0,
        eligible_shares_total: 10_000,
        votes_yes: 6_000,
        votes_no: 4_000,
        votes_abstain: 0,
        conflicted_yes_47_4: 0,
        conflicted_no_47_4: 0,
        conflicted_abstain_47_4: 0,
        charter_supermajority_bps: 5_000,
        affected_minority_no_53_4: 0,
        sha_veto_triggered: false,
        notarized_53_3: true,
        treuepflicht_abuse_kleene: 0,
    }
}

#[test]
fn test_deadlines_bgb_boundary_inputs() {
    let base = valid_bgb_input();
    assert_eq!(try_eval_bgb_deadline(base).unwrap(), eval_bgb_deadline(base));

    for &extreme in &EXTREME_VALUES {
        let mut inp = base;
        inp.start_year = extreme;
        assert!(matches!(
            try_eval_bgb_deadline(inp),
            Err(DomainError::OutOfRange {
                field: "start_year",
                ..
            })
        ));
        let _ = eval_bgb_deadline(inp);

        let mut inp2 = base;
        inp2.add_months = extreme;
        assert!(try_eval_bgb_deadline(inp2).is_err());
        let _ = eval_bgb_deadline(inp2);

        let mut inp3 = base;
        inp3.noncontig_years = extreme;
        assert!(try_eval_bgb_deadline(inp3).is_err());
        let out3 = eval_bgb_deadline(inp3);
        assert!(out3.noncontig_days >= 0);

        let _ = add_days(
            DateYMD {
                year: extreme,
                month: 1,
                day: 1,
            },
            extreme,
        );
        let _ = add_months_clamped(
            DateYMD {
                year: extreme,
                month: 1,
                day: 1,
            },
            extreme,
        );
        let _ = bgb_191(extreme, extreme);
    }

    assert!(checked_bgb_191(i64::MAX, 1).is_err());
    assert!(checked_add_days(
        DateYMD {
            year: 2026,
            month: 1,
            day: 1
        },
        i64::MAX
    )
    .is_err());
    assert!(checked_add_months_clamped(
        DateYMD {
            year: i64::MAX,
            month: 1,
            day: 1
        },
        24
    )
    .is_err());
}

#[test]
fn test_tax_transfer_boundary_inputs() {
    let base = valid_household_input();
    assert_eq!(
        try_evaluate_household_2026(base).unwrap(),
        evaluate_household_2026(base)
    );

    for &extreme in &EXTREME_VALUES {
        assert!(try_estg_32a_1_2026(extreme).is_err());
        assert!(try_estg_32a_5_splitting_2026(extreme).is_err());

        let mut inp_ch = base;
        inp_ch.children_0_5 = extreme;
        assert!(matches!(
            try_evaluate_household_2026(inp_ch),
            Err(DomainError::OutOfRange {
                field: "children_0_5",
                ..
            })
        ));
        let out_ch = evaluate_household_2026(inp_ch);
        assert!(out_ch.kindergeld_cents >= 0);

        let mut inp_gross = base;
        inp_gross.monthly_gross_cents = extreme;
        assert!(matches!(
            try_evaluate_household_2026(inp_gross),
            Err(DomainError::OutOfRange {
                field: "monthly_gross_cents",
                ..
            })
        ));
        let out_gross = evaluate_household_2026(inp_gross);
        assert!(out_gross.wogg_cents >= 0);
        assert!(out_gross.kiz_cents >= 0);
        assert!(out_gross.sgb2_cents >= 0);

        let mut inp_rent = base;
        inp_rent.actual_cold_rent_cents = extreme;
        inp_rent.heating_cents = extreme;
        assert!(try_evaluate_household_2026(inp_rent).is_err());
        let _ = evaluate_household_2026(inp_rent);

        // Specifically exercise quadratic z1 * y_c in wogg_19_21_cents with 5e18 / i64::MAX
        let w = wogg_19_21_cents(1, 100_000, extreme);
        assert!(w >= 0);
    }

    assert!(try_wogg_19_21_cents(1, 100_000, 5_000_000_000_000_000_000).is_err());
}

#[test]
fn test_cliffmap_2026_boundary_inputs() {
    let base = CliffMap2026Input {
        household: valid_household_input(),
        single_parent_24b: true,
    };
    assert_eq!(
        try_eval_cliffmap_2026(base).unwrap(),
        eval_cliffmap_2026(base)
    );

    for &extreme in &EXTREME_VALUES {
        let mut inp = base;
        inp.household.children_0_5 = extreme;
        assert!(try_eval_cliffmap_2026(inp).is_err());
        let out = eval_cliffmap_2026(inp);
        assert!(out.entlastung_24b_annual_cents >= 0);
        assert!(out.kindergeld_cents >= 0);

        let mut inp2 = base;
        inp2.household.monthly_gross_cents = extreme;
        assert!(try_eval_cliffmap_2026(inp2).is_err());
        let out2 = eval_cliffmap_2026(inp2);
        assert!(out2.annual_solz_cents >= 0);
    }

    assert!(try_estg_24b_annual_cents(1, i64::MAX, true).is_err());
    assert!(try_solzg_3_4_2026(i64::MAX, false).is_err());
}

#[test]
fn test_cluster2_deal_boundary_inputs() {
    let base = valid_corporate_deal_input();
    assert_eq!(
        try_eval_corporate_deal_2026(base).unwrap(),
        eval_corporate_deal_2026(base)
    );
    assert_eq!(
        try_synthesize_clause_rewrite_c2(base).unwrap(),
        synthesize_clause_rewrite_c2(base)
    );

    for &extreme in &EXTREME_VALUES {
        let mut inp = base;
        inp.tolling_start_days = extreme;
        inp.tolling_days_negotiation_203 = extreme;
        inp.litigation_tolling_days_204 = extreme;
        assert!(try_eval_corporate_deal_2026(inp).is_err());
        assert!(try_synthesize_clause_rewrite_c2(inp).is_err());
        let _ = eval_corporate_deal_2026(inp);
        let _ = synthesize_clause_rewrite_c2(inp);

        let req = PhaseGridRequestC2 {
            base_input: inp,
            max_day_offset: 10,
            day_step: 5,
            min_vote_bps: 7_000,
            max_vote_bps: 8_000,
            bps_step: 500,
        };
        assert!(try_scan_cluster2_phase_grid(req).is_err());
        let _ = scan_cluster2_phase_grid(req);
    }
}

#[test]
fn test_waterfall_de_boundary_inputs() {
    let base = valid_waterfall_input();
    assert_eq!(
        try_eval_waterfall_nash_2026(base).unwrap(),
        eval_waterfall_nash_2026(base)
    );

    let gov = valid_governance_input();
    assert_eq!(
        try_eval_gmbhg_governance_2026(gov).unwrap(),
        eval_gmbhg_governance_2026(gov)
    );

    for &extreme in &EXTREME_VALUES {
        let mut wf = base;
        wf.exit_proceeds_cents = extreme;
        wf.common_shares = extreme;
        wf.vsop_units = extreme;
        wf.vsop_strike_cents_per_unit = extreme;
        wf.vsop_cliff_hurdle = false;
        wf.down_round_active = true;
        wf.down_round_price_cents = 1;
        wf.down_round_new_money_cents = extreme;
        wf.s0.shares = extreme;
        wf.s0.invested_cents = extreme;
        wf.s0.pref_multiple_bps = extreme;
        wf.s0.cap_multiple_bps = extreme;
        wf.s0.pref_kind = 2;
        wf.s0.anti_dilution_kind = 1;
        wf.s0.issue_price_cents = extreme;

        assert!(try_eval_waterfall_nash_2026(wf).is_err());
        let out = eval_waterfall_nash_2026(wf);
        assert!(out.common_payout_cents >= 0);
        assert!(out.vsop_payout_cents >= 0);
        assert!(out.s0_payout_cents >= 0);

        let mut g = gov;
        g.votes_yes = extreme;
        g.votes_no = extreme;
        assert!(try_eval_gmbhg_governance_2026(g).is_err());
        let g_out = eval_gmbhg_governance_2026(g);
        assert!(g_out.eligible_votes_yes >= 0);
        assert!(g_out.eligible_votes_cast >= 0);

        let scan = WaterfallBreakpointScanInput {
            base_input: wf,
            start_exit_cents: 0,
            end_exit_cents: extreme,
            steps: 2,
            extra_critical_exits: vec![extreme],
        };
        assert!(try_scan_waterfall_breakpoints_2026(scan.clone()).is_err());
        let _ = scan_waterfall_breakpoints_2026(scan);
    }
}

#[test]
fn test_einheits_kg_boundary_inputs() {
    let healthy = EinheitsKGState::healthy_default();
    assert_eq!(
        try_step(healthy, Action::InstallEntkopplungsklausel).unwrap(),
        step(healthy, Action::InstallEntkopplungsklausel)
    );

    for &extreme in &EXTREME_VALUES {
        let s_gf = EinheitsKGState {
            gf_count: extreme,
            kg_kommanditist_vollmacht: true,
            ..healthy
        };
        assert!(matches!(
            try_step(s_gf, Action::AppointGFViaVollmacht),
            Err(DomainError::OutOfRange {
                field: "gf_count",
                ..
            })
        ));
        assert!(try_run_trace(s_gf, &[Action::AppointGFViaVollmacht]).is_err());
        assert!(try_find_min_cost_cure(s_gf, 6).is_err());

        // Non-fallible step/find_min_cost_cure must not panic
        let _ = step(s_gf, Action::AppointGFViaVollmacht);
        let _ = find_min_cost_cure(s_gf, 2);

        let s_cost = EinheitsKGState {
            total_cost_cents: extreme,
            ..healthy
        };
        assert!(matches!(
            try_step(s_cost, Action::InstallEntkopplungsklausel),
            Err(DomainError::OutOfRange {
                field: "total_cost_cents",
                ..
            })
        ));
        let _ = step(s_cost, Action::InstallEntkopplungsklausel);
    }
}
