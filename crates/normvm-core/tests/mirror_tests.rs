use std::collections::{BTreeMap, BTreeSet};
use std::fs;
use std::path::PathBuf;

use normvm_core::cluster1_inso::{eval_director_insolvency_2026, DirectorInsolvencyInput};
use normvm_core::deontic::{
    eval_action_verdict, kleene_and, kleene_not, kleene_or, DeonticActionStatus, StatutoryVerdict,
};
use normvm_core::erbstg_2026::{eval_erbstg_2026, ErbStGInput};
use normvm_core::tax_transfer::{evaluate_household_2026, HouseholdInput2026};

#[derive(Debug, Clone)]
enum JVal {
    Null,
    Bool(bool),
    Int(i64),
    Str(String),
    Arr(Vec<JVal>),
    Obj(BTreeMap<String, JVal>),
}

impl JVal {
    fn as_obj(&self) -> &BTreeMap<String, JVal> {
        match self {
            JVal::Obj(m) => m,
            other => panic!("expected JSON object, got {other:?}"),
        }
    }
    fn as_arr(&self) -> &[JVal] {
        match self {
            JVal::Arr(v) => v,
            other => panic!("expected JSON array, got {other:?}"),
        }
    }
    fn as_str(&self) -> &str {
        match self {
            JVal::Str(s) => s,
            other => panic!("expected JSON string, got {other:?}"),
        }
    }
    fn get(&self, k: &str) -> &JVal {
        self.as_obj()
            .get(k)
            .unwrap_or_else(|| panic!("missing JSON key '{k}'"))
    }
    fn get_i64(&self, k: &str) -> i64 {
        match self.get(k) {
            JVal::Int(v) => *v,
            other => panic!("expected i64 for '{k}', got {other:?}"),
        }
    }
    fn get_bool(&self, k: &str) -> bool {
        match self.get(k) {
            JVal::Bool(b) => *b,
            other => panic!("expected bool for '{k}', got {other:?}"),
        }
    }
}

struct JsonParser<'a> {
    b: &'a [u8],
    i: usize,
}

impl<'a> JsonParser<'a> {
    fn skip_ws(&mut self) {
        while self.i < self.b.len() && matches!(self.b[self.i], b' ' | b'\n' | b'\r' | b'\t') {
            self.i += 1;
        }
    }
    fn expect(&mut self, ch: u8) {
        self.skip_ws();
        assert_eq!(self.b[self.i], ch, "expected '{}' at {}", ch as char, self.i);
        self.i += 1;
    }
    fn parse_str(&mut self) -> String {
        self.expect(b'"');
        let mut out = String::new();
        while self.i < self.b.len() {
            let c = self.b[self.i];
            self.i += 1;
            if c == b'"' {
                return out;
            } else if c == b'\\' {
                let esc = self.b[self.i];
                self.i += 1;
                match esc {
                    b'"' => out.push('"'),
                    b'\\' => out.push('\\'),
                    b'/' => out.push('/'),
                    b'n' => out.push('\n'),
                    b'r' => out.push('\r'),
                    b't' => out.push('\t'),
                    b'u' => {
                        let hex = std::str::from_utf8(&self.b[self.i..self.i + 4]).unwrap();
                        let code = u32::from_str_radix(hex, 16).unwrap();
                        out.push(char::from_u32(code).unwrap());
                        self.i += 4;
                    }
                    other => panic!("unsupported JSON escape \\{}", other as char),
                }
            } else {
                let rest = std::str::from_utf8(&self.b[self.i - 1..]).unwrap();
                let ch = rest.chars().next().unwrap();
                out.push(ch);
                self.i += ch.len_utf8() - 1;
            }
        }
        panic!("unterminated JSON string");
    }
    fn parse_val(&mut self) -> JVal {
        self.skip_ws();
        match self.b[self.i] {
            b'"' => JVal::Str(self.parse_str()),
            b'{' => {
                self.i += 1;
                let mut m = BTreeMap::new();
                self.skip_ws();
                if self.b[self.i] == b'}' {
                    self.i += 1;
                    return JVal::Obj(m);
                }
                loop {
                    let k = self.parse_str();
                    self.expect(b':');
                    let v = self.parse_val();
                    m.insert(k, v);
                    self.skip_ws();
                    if self.b[self.i] == b',' {
                        self.i += 1;
                    } else {
                        self.expect(b'}');
                        return JVal::Obj(m);
                    }
                }
            }
            b'[' => {
                self.i += 1;
                let mut arr = Vec::new();
                self.skip_ws();
                if self.b[self.i] == b']' {
                    self.i += 1;
                    return JVal::Arr(arr);
                }
                loop {
                    arr.push(self.parse_val());
                    self.skip_ws();
                    if self.b[self.i] == b',' {
                        self.i += 1;
                    } else {
                        self.expect(b']');
                        return JVal::Arr(arr);
                    }
                }
            }
            b't' => {
                assert_eq!(&self.b[self.i..self.i + 4], b"true");
                self.i += 4;
                JVal::Bool(true)
            }
            b'f' => {
                assert_eq!(&self.b[self.i..self.i + 5], b"false");
                self.i += 5;
                JVal::Bool(false)
            }
            b'n' => {
                assert_eq!(&self.b[self.i..self.i + 4], b"null");
                self.i += 4;
                JVal::Null
            }
            b'-' | b'0'..=b'9' => {
                let start = self.i;
                if self.b[self.i] == b'-' {
                    self.i += 1;
                }
                while self.i < self.b.len() && self.b[self.i].is_ascii_digit() {
                    self.i += 1;
                }
                assert!(
                    self.i >= self.b.len() || !matches!(self.b[self.i], b'.' | b'e' | b'E'),
                    "floating-point JSON literal forbidden"
                );
                let s = std::str::from_utf8(&self.b[start..self.i]).unwrap();
                JVal::Int(s.parse::<i64>().unwrap())
            }
            other => panic!("unexpected JSON byte {}", other as char),
        }
    }
}

fn parse_json(rel: &str) -> JVal {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let text = fs::read_to_string(root.join(rel))
        .unwrap_or_else(|e| panic!("failed reading {}: {e}", root.join(rel).display()));
    let mut p = JsonParser {
        b: text.as_bytes(),
        i: 0,
    };
    p.parse_val()
}

fn project_seat<'a>(raw: &'a JVal, seat: &JVal) -> JVal {
    let mappings = seat.get("field_mappings").as_arr();
    let mut seat_payload: BTreeMap<String, &JVal> = BTreeMap::new();
    let mut reverse_map: BTreeMap<String, String> = BTreeMap::new();
    for m in mappings {
        let sf = m.get("seat_field").as_str().to_string();
        let cf = m.get("core_field").as_str().to_string();
        let val = raw.get(&cf);
        assert!(seat_payload.insert(sf.clone(), val).is_none(), "duplicate seat field {sf}");
        reverse_map.insert(sf, cf);
    }
    assert_eq!(seat_payload.len(), raw.as_obj().len(), "seat mapping incomplete vs fixture");
    let mut out = BTreeMap::new();
    for (sf, val) in seat_payload {
        out.insert(reverse_map[&sf].clone(), val.clone());
    }
    JVal::Obj(out)
}

fn assert_distinct_seats(seat_a: &JVal, seat_b: &JVal) {
    assert_ne!(seat_a.get("party_id").as_str(), seat_b.get("party_id").as_str());
    let sa: BTreeSet<String> = seat_a
        .get("field_mappings")
        .as_arr()
        .iter()
        .map(|m| m.get("seat_field").as_str().to_string())
        .collect();
    let sb: BTreeSet<String> = seat_b
        .get("field_mappings")
        .as_arr()
        .iter()
        .map(|m| m.get("seat_field").as_str().to_string())
        .collect();
    assert_ne!(sa, sb, "opposing party seat terminology must differ");
}

fn to_director_input(v: &JVal) -> DirectorInsolvencyInput {
    DirectorInsolvencyInput {
        due_obligations_cents: v.get_i64("due_obligations_cents"),
        liquid_assets_3w_cents: v.get_i64("liquid_assets_3w_cents"),
        liquidity_gap_duration_days: v.get_i64("liquidity_gap_duration_days"),
        assets_cents: v.get_i64("assets_cents"),
        liabilities_cents: v.get_i64("liabilities_cents"),
        subordinated_loans_19_2_cents: v.get_i64("subordinated_loans_19_2_cents"),
        fortfuehrungsprognose_positive: v.get_bool("fortfuehrungsprognose_positive"),
        share_capital_cents: v.get_i64("share_capital_cents"),
        equity_cents: v.get_i64("equity_cents"),
        upstream_payment_cents: v.get_i64("upstream_payment_cents"),
        upstream_adequate_consideration: v.get_bool("upstream_adequate_consideration"),
        charter_authorizes_upstream: v.get_bool("charter_authorizes_upstream"),
        trigger_year: v.get_i64("trigger_year"),
        trigger_month: v.get_i64("trigger_month"),
        trigger_day: v.get_i64("trigger_day"),
        days_since_insolvency: v.get_i64("days_since_insolvency"),
        holiday_mask: v.get_i64("holiday_mask"),
        petition_filed: v.get_bool("petition_filed"),
        provisional_admin_appointed: v.get_bool("provisional_admin_appointed"),
        provisional_admin_consent: v.get_bool("provisional_admin_consent"),
        restructuring_measures_viable: v.get_bool("restructuring_measures_viable"),
        restructuring_plan_certified: v.get_bool("restructuring_plan_certified"),
        sv_contribution_due_cents: v.get_i64("sv_contribution_due_cents"),
        sv_due_date_contested: v.get_bool("sv_due_date_contested"),
        tax_claim_due_cents: v.get_i64("tax_claim_due_cents"),
        self_disclosure_266a6_filed: v.get_bool("self_disclosure_266a6_filed"),
        insolvency_opened_or_non_fault_rejection: v.get_bool("insolvency_opened_or_non_fault_rejection"),
        as_of_ymd: v.get_i64("as_of_ymd"),
        epistemic_mode: v.get_i64("epistemic_mode"),
        enable_layer_b: v.get_bool("enable_layer_b"),
        enable_layer_c: v.get_bool("enable_layer_c"),
        sorgfalt_epistemic: v.get_i64("sorgfalt_epistemic"),
        disclosure_266a6_epistemic: v.get_i64("disclosure_266a6_epistemic"),
        upstream_consideration_epistemic: v.get_i64("upstream_consideration_epistemic"),
        creditor_deferral_epistemic: v.get_i64("creditor_deferral_epistemic"),
    }
}

fn to_household_input(v: &JVal) -> HouseholdInput2026 {
    HouseholdInput2026 {
        monthly_gross_cents: v.get_i64("monthly_gross_cents"),
        adults: v.get_i64("adults"),
        children_0_5: v.get_i64("children_0_5"),
        children_6_13: v.get_i64("children_6_13"),
        children_14_17: v.get_i64("children_14_17"),
        mietenstufe: v.get_i64("mietenstufe"),
        actual_cold_rent_cents: v.get_i64("actual_cold_rent_cents"),
        heating_cents: v.get_i64("heating_cents"),
        social_sec_bps: v.get_i64("social_sec_bps"),
        kiz_max_per_child_cents: v.get_i64("kiz_max_per_child_cents"),
        parent_housing_share_bps: v.get_i64("parent_housing_share_bps"),
        pays_kv: v.get_bool("pays_kv"),
        pays_rv: v.get_bool("pays_rv"),
        wogg_21_3_abuse_penumbra: v.get_i64("wogg_21_3_abuse_penumbra"),
    }
}

fn to_erbstg_input(v: &JVal) -> ErbStGInput {
    ErbStGInput {
        gemeiner_wert_cents: v.get_i64("gemeiner_wert_cents"),
        vw_1_to_4_non_young_cents: v.get_i64("vw_1_to_4_non_young_cents"),
        junges_vw_cents: v.get_i64("junges_vw_cents"),
        finanzmittel_non_young_cents: v.get_i64("finanzmittel_non_young_cents"),
        junge_fm_cents: v.get_i64("junge_fm_cents"),
        altersvorsorge_cents: v.get_i64("altersvorsorge_cents"),
        altersvorsorge_schulden_cents: v.get_i64("altersvorsorge_schulden_cents"),
        schulden_cents: v.get_i64("schulden_cents"),
        schulden_3y_avg_cents: v.get_i64("schulden_3y_avg_cents"),
        ninety_pct_mode: v.get_i64("ninety_pct_mode"),
        hauptzweck_kleene: v.get_i64("hauptzweck_kleene"),
        optionsverschonung: v.get_bool("optionsverschonung"),
        vorweg_pct_bps: v.get_i64("vorweg_pct_bps"),
        vorweg_practice_kleene: v.get_i64("vorweg_practice_kleene"),
        use_28a_erlass: v.get_bool("use_28a_erlass"),
        steuerklasse: v.get_i64("steuerklasse"),
        personal_exemption_kind: v.get_i64("personal_exemption_kind"),
        non_business_net_cents: v.get_i64("non_business_net_cents"),
        acquirer_existing_non_beg_cents: v.get_i64("acquirer_existing_non_beg_cents"),
        prior_10y_beg_cents: v.get_i64("prior_10y_beg_cents"),
        prior_10y_total_cents: v.get_i64("prior_10y_total_cents"),
        prior_10y_actual_tax_cents: v.get_i64("prior_10y_actual_tax_cents"),
        reform_scenario: v.get_i64("reform_scenario"),
    }
}

#[test]
fn kleene_statutory_verdict_truth_table_all_9_pairs() {
    let vals = [
        StatutoryVerdict::Silent,
        StatutoryVerdict::Holds,
        StatutoryVerdict::Negated,
    ];
    for &a in &vals {
        assert_eq!(kleene_not(kleene_not(a)), a);
        assert_eq!(kleene_and(StatutoryVerdict::Negated, a), StatutoryVerdict::Negated);
        assert_eq!(kleene_or(StatutoryVerdict::Holds, a), StatutoryVerdict::Holds);
        for &b in &vals {
            assert_eq!(kleene_and(a, b), kleene_and(b, a));
            assert_eq!(kleene_or(a, b), kleene_or(b, a));
        }
    }
    let empty = DeonticActionStatus::default();
    assert_eq!(eval_action_verdict(&empty), StatutoryVerdict::Silent);
    let mut perm = empty;
    perm.strict_permitted = true;
    assert_eq!(eval_action_verdict(&perm), StatutoryVerdict::Holds);
    let mut forb = perm;
    forb.strict_forbidden = true;
    assert_eq!(eval_action_verdict(&forb), StatutoryVerdict::Negated);
}

#[test]
fn mirror_invariance_cluster1_insolvency_all_24_plus_cases() {
    let seat_gf = parse_json("clusters/bridges/inso_15b_x_stgb_266a/seats/geschaeftsfuehrer.json");
    let seat_iv = parse_json("clusters/bridges/inso_15b_x_stgb_266a/seats/insolvenzverwalter.json");
    assert_distinct_seats(&seat_gf, &seat_iv);

    let mc = parse_json("clusters/bridges/inso_15b_x_stgb_266a/tests/mirror_cases.json");
    let f24 = parse_json("fixtures/cluster_1.json");
    for case in mc.get("cases").as_arr().iter().chain(f24.get("fixtures").as_arr().iter()) {
        let inp = case.get("input");
        let a = eval_director_insolvency_2026(to_director_input(&project_seat(inp, &seat_gf)));
        let b = eval_director_insolvency_2026(to_director_input(&project_seat(inp, &seat_iv)));
        assert_eq!(a, b, "mirror invariance violation in {}", case.get("id").as_str());
    }
}

#[test]
fn mirror_invariance_bkgg_and_erbstg_opposing_seats() {
    let seat_hh = parse_json("clusters/bkgg/s6a_kinderzuschlag/seats/haushalt.json");
    let seat_fk = parse_json("clusters/bkgg/s6a_kinderzuschlag/seats/familienkasse.json");
    assert_distinct_seats(&seat_hh, &seat_fk);
    let mc_bkgg = parse_json("clusters/bkgg/s6a_kinderzuschlag/tests/mirror_cases.json");
    for case in mc_bkgg.get("cases").as_arr() {
        let inp = case.get("input");
        let a = evaluate_household_2026(to_household_input(&project_seat(inp, &seat_hh)));
        let b = evaluate_household_2026(to_household_input(&project_seat(inp, &seat_fk)));
        assert_eq!(a, b, "BKGG mirror invariance violation in {}", case.get("id").as_str());
    }

    let seat_erbe = parse_json("clusters/erbstg/s13c_abschmelzung/seats/erbe.json");
    let seat_fa = parse_json("clusters/erbstg/s13c_abschmelzung/seats/finanzamt.json");
    assert_distinct_seats(&seat_erbe, &seat_fa);
    let mc_erb = parse_json("clusters/erbstg/s13c_abschmelzung/tests/mirror_cases.json");
    for case in mc_erb.get("cases").as_arr() {
        let inp = case.get("input");
        let a = eval_erbstg_2026(to_erbstg_input(&project_seat(inp, &seat_erbe)));
        let b = eval_erbstg_2026(to_erbstg_input(&project_seat(inp, &seat_fa)));
        assert_eq!(a, b, "ErbStG mirror invariance violation in {}", case.get("id").as_str());
    }
}
