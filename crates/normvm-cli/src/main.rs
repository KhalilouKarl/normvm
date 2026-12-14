// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use std::env;
use std::ffi::OsStr;
use std::fs;
use std::io::{self, BufRead, BufReader, BufWriter, Read, Write};
use std::path::{Component, Path, PathBuf};
use std::process;
use std::time::Instant;

use normvm_core::deadlines_bgb::{
    bgb_192_month_marker, eval_bgb_deadline, is_valid_date, try_eval_bgb_deadline, BgbInput,
    BgbOutput, DateYMD,
};
use normvm_core::cliffmap_2026::{
    eval_cliffmap_2026, try_eval_cliffmap_2026, CliffMap2026Input, CliffMap2026Output,
};
use normvm_core::corp_ebilanz_2026::{
    eval_corp_ebilanz_2026, CorpEBilanzInput, CorpEBilanzOutput,
};
use normvm_core::erbstg_2026::{
    eval_erbstg_2026, eval_verbund_13b9, scan_erbstg_cliff_2026, ErbStGCliffEvent, ErbStGInput,
    ErbStGOutput, ErbStGScanPoint, ErbStGSweepField, Verbund13b9Input, Verbund13b9Output,
    VerbundEntityInput,
};
use normvm_core::tax_transfer::{
    evaluate_household_2026, try_estg_32a_1_2026, try_estg_32a_5_splitting_2026,
    try_evaluate_household_2026, HouseholdInput2026, HouseholdOutput2026,
};
use normvm_core::xjustiz_ebnf::{parse_xjustiz_rep_clause, XJustizRepOutput};
use normvm_core::waterfall_de::{
    eval_gmbhg_governance_2026, eval_waterfall_nash_2026, scan_waterfall_breakpoints_2026,
    try_eval_gmbhg_governance_2026, try_eval_waterfall_nash_2026,
    try_scan_waterfall_breakpoints_2026, GmbhgGovernanceInput, GmbhgGovernanceOutput,
    WaterfallBreakpointPoint, WaterfallBreakpointScanInput, WaterfallBreakpointScanOutput,
    WaterfallInput, WaterfallOutput, WaterfallSeriesInput,
};
use normvm_core::deontic::{
    eval_deontic_query, validate_deontic_input, BurdenBearer, DeonticActionStatus,
    DeonticQueryInput, DeonticQueryOutput, EpistemicMode, NormRule, RuleLayer,
    MAX_DEFEATS_PER_RULE, MAX_DEONTIC_RULES,
};
use normvm_core::horty::{
    eval_horty_query, validate_horty_input, HortyQueryInput, HortyQueryOutput, PrecedentCase,
    MAX_HORTY_CASES,
};
use normvm_core::cluster1_inso::{
    eval_director_insolvency_2026, scan_cluster1_phase_grid, synthesize_survival_plan_c1,
    DirectorInsolvencyInput, DirectorInsolvencyOutput, PhaseGridCell, PhaseGridRequest,
    PhaseGridResult, SurvivalPlanOutput,
};
use normvm_core::cluster2_deal::{
    eval_corporate_deal_2026, synthesize_clause_rewrite_c2,
    try_eval_corporate_deal_2026, try_scan_cluster2_phase_grid, try_synthesize_clause_rewrite_c2,
    ClauseRewriteOutput, CorporateDealInput, CorporateDealOutput, PhaseGridCellC2,
    PhaseGridRequestC2, PhaseGridResultC2,
};
use normvm_core::cluster3_eu_reg::{
    eval_eu_de_regulatory_2026, scan_cluster3_phase_grid, synthesize_compliance_repair_c3,
    ComplianceRepairOutput, EuDeRegulatoryInput, EuDeRegulatoryOutput, PhaseGridCellC3,
    PhaseGridRequestC3, PhaseGridResultC3,
};
use normvm_core::{
    find_min_cost_cure, run_trace, try_find_min_cost_cure, try_run_trace, try_step, Action,
    EinheitsKGState, MAX_CURE_DEPTH,
};
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct StateDto {
    gf_count: i64,
    gf_cooperative: bool,
    gf_exempt_181_gmbh: bool,
    gmbh_exempt_181_kg: bool,
    kg_kommanditist_vollmacht: bool,
    notgf_active: bool,
    contract_executed: bool,
    pending_deal_cents: i64,
    total_cost_cents: i64,
}

impl From<EinheitsKGState> for StateDto {
    fn from(s: EinheitsKGState) -> Self {
        Self {
            gf_count: s.gf_count,
            gf_cooperative: s.gf_cooperative,
            gf_exempt_181_gmbh: s.gf_exempt_181_gmbh,
            gmbh_exempt_181_kg: s.gmbh_exempt_181_kg,
            kg_kommanditist_vollmacht: s.kg_kommanditist_vollmacht,
            notgf_active: s.notgf_active,
            contract_executed: s.contract_executed,
            pending_deal_cents: s.pending_deal_cents,
            total_cost_cents: s.total_cost_cents,
        }
    }
}

impl From<StateDto> for EinheitsKGState {
    fn from(d: StateDto) -> Self {
        Self {
            gf_count: d.gf_count,
            gf_cooperative: d.gf_cooperative,
            gf_exempt_181_gmbh: d.gf_exempt_181_gmbh,
            gmbh_exempt_181_kg: d.gmbh_exempt_181_kg,
            kg_kommanditist_vollmacht: d.kg_kommanditist_vollmacht,
            notgf_active: d.notgf_active,
            contract_executed: d.contract_executed,
            pending_deal_cents: d.pending_deal_cents,
            total_cost_cents: d.total_cost_cents,
        }
    }
}

#[derive(Debug, Deserialize)]
struct FixtureFile {
    week: u32,
    pillar: String,
    fixtures: Vec<Fixture>,
}

#[derive(Debug, Deserialize)]
struct Fixture {
    id: String,
    description: String,
    initial_state: StateDto,
    actions: Vec<u8>,
    #[serde(default)]
    action_names: Vec<String>,
    expected: ExpectedDto,
}

#[derive(Debug, Deserialize)]
struct ExpectedDto {
    status: String,
    error_id: Option<u8>,
    error_name: Option<String>,
    state: Option<StateDto>,
}

#[derive(Debug, Serialize)]
struct CureResponse {
    found: bool,
    actions: Vec<&'static str>,
    action_ids: Vec<u8>,
    final_state: Option<StateDto>,
}

fn parse_bool_01(tok: &str) -> Result<bool, String> {
    match tok {
        "0" => Ok(false),
        "1" => Ok(true),
        _ => Err(format!("invalid bool token '{tok}', expected 0 or 1")),
    }
}

#[inline]
fn bool_to_01(b: bool) -> u8 {
    if b {
        1
    } else {
        0
    }
}

fn run_batch() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());

    let mut line = String::with_capacity(256);
    let mut actions: Vec<Action> = Vec::with_capacity(16);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }

        fn next_tok<'a>(
            it: &mut std::str::SplitAsciiWhitespace<'a>,
            field: &str,
            trimmed: &str,
        ) -> Result<&'a str, String> {
            it.next()
                .ok_or_else(|| format!("missing field '{field}' in line: {trimmed}"))
        }

        let mut it = trimmed.split_ascii_whitespace();
        let gf_count: i64 = next_tok(&mut it, "gf_count", trimmed)?
            .parse()
            .map_err(|e| format!("bad gf_count: {e}"))?;
        let gf_cooperative = parse_bool_01(next_tok(&mut it, "gf_cooperative", trimmed)?)?;
        let gf_exempt_181_gmbh = parse_bool_01(next_tok(&mut it, "gf_exempt_181_gmbh", trimmed)?)?;
        let gmbh_exempt_181_kg = parse_bool_01(next_tok(&mut it, "gmbh_exempt_181_kg", trimmed)?)?;
        let kg_kommanditist_vollmacht =
            parse_bool_01(next_tok(&mut it, "kg_kommanditist_vollmacht", trimmed)?)?;
        let notgf_active = parse_bool_01(next_tok(&mut it, "notgf_active", trimmed)?)?;
        let contract_executed = parse_bool_01(next_tok(&mut it, "contract_executed", trimmed)?)?;
        let pending_deal_cents: i64 = next_tok(&mut it, "pending_deal_cents", trimmed)?
            .parse()
            .map_err(|e| format!("bad pending_deal_cents: {e}"))?;
        let total_cost_cents: i64 = next_tok(&mut it, "total_cost_cents", trimmed)?
            .parse()
            .map_err(|e| format!("bad total_cost_cents: {e}"))?;
        let action_len: usize = next_tok(&mut it, "action_len", trimmed)?
            .parse()
            .map_err(|e| format!("bad action_len: {e}"))?;

        actions.clear();
        for idx in 0..action_len {
            let aid: u8 = next_tok(&mut it, "action_id", trimmed)?
                .parse()
                .map_err(|e| format!("bad action_id at index {idx}: {e}"))?;
            let action = Action::from_id(aid)
                .ok_or_else(|| format!("unknown action_id {aid} at index {idx}"))?;
            actions.push(action);
        }
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }

        let state = EinheitsKGState {
            gf_count,
            gf_cooperative,
            gf_exempt_181_gmbh,
            gmbh_exempt_181_kg,
            kg_kommanditist_vollmacht,
            notgf_active,
            contract_executed,
            pending_deal_cents,
            total_cost_cents,
        };

        match run_trace(state, &actions) {
            Ok(out) => {
                writeln!(
                    writer,
                    "OK {} {} {} {} {} {} {} {} {}",
                    out.gf_count,
                    bool_to_01(out.gf_cooperative),
                    bool_to_01(out.gf_exempt_181_gmbh),
                    bool_to_01(out.gmbh_exempt_181_kg),
                    bool_to_01(out.kg_kommanditist_vollmacht),
                    bool_to_01(out.notgf_active),
                    bool_to_01(out.contract_executed),
                    out.pending_deal_cents,
                    out.total_cost_cents,
                )
                .map_err(|e| format!("stdout write error: {e}"))?;
            }
            Err(err) => {
                writeln!(writer, "ERR {}", err.id())
                    .map_err(|e| format!("stdout write error: {e}"))?;
            }
        }

        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }

    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_fixtures(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureFile =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    let mut passed = 0usize;

    println!(
        "Running {} fixtures for Week {} ({})",
        total, file.week, file.pillar
    );

    for f in &file.fixtures {
        let mut actions = Vec::with_capacity(f.actions.len());
        let mut parse_ok = true;
        for (idx, &aid) in f.actions.iter().enumerate() {
            match Action::from_id(aid) {
                Some(a) => {
                    if let Some(expected_name) = f.action_names.get(idx) {
                        if expected_name != a.name() {
                            eprintln!(
                                "FAIL {}: action name mismatch at {}: expected {}, got {}",
                                f.id,
                                idx,
                                expected_name,
                                a.name()
                            );
                            parse_ok = false;
                        }
                    }
                    actions.push(a);
                }
                None => {
                    eprintln!("FAIL {}: invalid action id {}", f.id, aid);
                    parse_ok = false;
                }
            }
        }
        if !parse_ok {
            continue;
        }

        let init: EinheitsKGState = f.initial_state.clone().into();
        let actual = run_trace(init, &actions);

        let ok = match f.expected.status.as_str() {
            "Ok" => match (actual, &f.expected.state) {
                (Ok(got), Some(exp)) => {
                    let got_dto = StateDto::from(got);
                    if &got_dto == exp {
                        true
                    } else {
                        eprintln!(
                            "FAIL {} ({}): state mismatch\n  expected: {:?}\n  got:      {:?}",
                            f.id, f.description, exp, got_dto
                        );
                        false
                    }
                }
                (Ok(_), None) => {
                    eprintln!("FAIL {}: fixture expected Ok without state", f.id);
                    false
                }
                (Err(err), _) => {
                    eprintln!(
                        "FAIL {} ({}): expected Ok, got Err({}: {})",
                        f.id,
                        f.description,
                        err.id(),
                        err.name()
                    );
                    false
                }
            },
            "Err" => match actual {
                Ok(got) => {
                    eprintln!(
                        "FAIL {} ({}): expected Err({:?}), got Ok({:?})",
                        f.id,
                        f.description,
                        f.expected.error_name,
                        StateDto::from(got)
                    );
                    false
                }
                Err(err) => {
                    let id_ok = f.expected.error_id.map_or(true, |eid| eid == err.id());
                    let name_ok = f
                        .expected
                        .error_name
                        .as_ref()
                        .map_or(true, |ename| ename == err.name());
                    if id_ok && name_ok {
                        true
                    } else {
                        eprintln!(
                            "FAIL {} ({}): error mismatch: expected ({:?}, {:?}), got ({}, {})",
                            f.id,
                            f.description,
                            f.expected.error_id,
                            f.expected.error_name,
                            err.id(),
                            err.name()
                        );
                        false
                    }
                }
            },
            other => {
                eprintln!("FAIL {}: unknown expected status '{other}'", f.id);
                false
            }
        };

        if ok {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_cure(state_json: &str, max_depth: usize) -> Result<(), String> {
    let dto: StateDto =
        serde_json::from_str(state_json).map_err(|e| format!("invalid state JSON: {e}"))?;
    let state: EinheitsKGState = dto.into();

    let resp = match find_min_cost_cure(state, max_depth) {
        Some((seq, len, final_state)) => CureResponse {
            found: true,
            actions: seq[..len].iter().map(|a| a.name()).collect(),
            action_ids: seq[..len].iter().map(|a| a.id()).collect(),
            final_state: Some(final_state.into()),
        },
        None => CureResponse {
            found: false,
            actions: Vec::new(),
            action_ids: Vec::new(),
            final_state: None,
        },
    };

    let out = serde_json::to_string(&resp).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{out}");
    Ok(())
}

#[derive(Debug, Deserialize)]
struct JsonToolRequest {
    tool: String,
    #[serde(default)]
    arguments: Value,
}

const FIXTURES_ROOT_DIR: &str = "fixtures";
const MAX_FIXTURE_FILE_BYTES: u64 = 1024 * 1024;
const INVALID_FIXTURE_PATH_MSG: &str = "invalid or disallowed fixture path";
const OVERSIZED_FIXTURE_MSG: &str = "fixture file exceeds maximum allowed size";
const INVALID_FIXTURE_JSON_MSG: &str = "invalid fixture JSON";

fn resolve_confined_fixture_path(base_dir: &Path, requested: &str) -> Result<PathBuf, String> {
    if requested.is_empty() || requested.contains('\0') || requested.contains('\\') {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    let req_path = Path::new(requested);
    if req_path.is_absolute() {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    let mut normal_components = Vec::new();
    for comp in req_path.components() {
        match comp {
            Component::Normal(c) => normal_components.push(c),
            Component::CurDir => {}
            Component::ParentDir | Component::RootDir | Component::Prefix(_) => {
                return Err(INVALID_FIXTURE_PATH_MSG.to_string());
            }
        }
    }

    if normal_components.is_empty() {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    let start_idx = if normal_components.len() > 1
        && normal_components[0] == OsStr::new(FIXTURES_ROOT_DIR)
    {
        1
    } else {
        0
    };

    let mut rel_path = PathBuf::new();
    for comp in &normal_components[start_idx..] {
        rel_path.push(comp);
    }

    if rel_path.extension() != Some(OsStr::new("json")) {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    let canonical_base =
        fs::canonicalize(base_dir).map_err(|_| INVALID_FIXTURE_PATH_MSG.to_string())?;
    let candidate = canonical_base.join(&rel_path);
    let canonical_candidate =
        fs::canonicalize(&candidate).map_err(|_| INVALID_FIXTURE_PATH_MSG.to_string())?;

    if !canonical_candidate.starts_with(&canonical_base) || canonical_candidate == canonical_base {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    if canonical_candidate.extension() != Some(OsStr::new("json")) {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    Ok(canonical_candidate)
}

fn read_confined_fixture_file(path: &Path) -> Result<String, String> {
    let pre_meta = fs::metadata(path).map_err(|_| INVALID_FIXTURE_PATH_MSG.to_string())?;
    if !pre_meta.is_file() {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }
    if pre_meta.len() > MAX_FIXTURE_FILE_BYTES {
        return Err(OVERSIZED_FIXTURE_MSG.to_string());
    }

    let file = fs::File::open(path).map_err(|_| INVALID_FIXTURE_PATH_MSG.to_string())?;
    let meta = file
        .metadata()
        .map_err(|_| INVALID_FIXTURE_PATH_MSG.to_string())?;
    if !meta.is_file() {
        return Err(INVALID_FIXTURE_PATH_MSG.to_string());
    }

    let mut bytes = Vec::new();
    file.take(MAX_FIXTURE_FILE_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| INVALID_FIXTURE_PATH_MSG.to_string())?;
    if bytes.len() as u64 > MAX_FIXTURE_FILE_BYTES {
        return Err(OVERSIZED_FIXTURE_MSG.to_string());
    }

    String::from_utf8(bytes).map_err(|_| INVALID_FIXTURE_JSON_MSG.to_string())
}

fn eval_fixtures_json(path: &str) -> Result<Value, String> {
    eval_fixtures_json_in(Path::new(FIXTURES_ROOT_DIR), path)
}

fn eval_fixtures_json_in(base_dir: &Path, path: &str) -> Result<Value, String> {
    let validated_path = resolve_confined_fixture_path(base_dir, path)?;
    let raw = read_confined_fixture_file(&validated_path)?;
    let file: FixtureFile =
        serde_json::from_str(&raw).map_err(|_| INVALID_FIXTURE_JSON_MSG.to_string())?;
    let total = file.fixtures.len();
    let mut passed = 0usize;
    let mut details = Vec::with_capacity(total);

    for f in &file.fixtures {
        let mut actions = Vec::with_capacity(f.actions.len());
        let mut parse_ok = true;
        for &aid in &f.actions {
            match Action::from_id(aid) {
                Some(a) => actions.push(a),
                None => parse_ok = false,
            }
        }
        let ok = if !parse_ok {
            false
        } else {
            let init: EinheitsKGState = f.initial_state.clone().into();
            match (f.expected.status.as_str(), run_trace(init, &actions)) {
                ("Ok", Ok(got)) => f.expected.state.as_ref().map_or(false, |exp| &StateDto::from(got) == exp),
                ("Err", Err(err)) => {
                    f.expected.error_id.map_or(true, |eid| eid == err.id())
                        && f.expected.error_name.as_ref().map_or(true, |n| n == err.name())
                }
                _ => false,
            }
        };
        if ok {
            passed += 1;
        }
        details.push(json!({ "id": f.id, "passed": ok }));
    }

    Ok(json!({
        "week": file.week,
        "pillar": file.pillar,
        "total": total,
        "passed": passed,
        "all_passed": passed == total && total > 0,
        "results": details
    }))
}

#[derive(Debug, Clone, Deserialize)]
#[serde(deny_unknown_fields)]
#[allow(dead_code)]
struct Ustg1980InputDto {
    prev_year_turnover_cents: i64,
    curr_year_turnover_cents: i64,
    std_taxable_supply_cents: i64,
    reduced_taxable_supply_cents: i64,
    inbound_13b_net_cents: i64,
    input_vat_paid_cents: i64,
    improper_invoiced_vat_14c_cents: i64,
    opted_out_19_3: bool,
    tax_exempt_4_no_option: bool,
    prev_year_vat_cents: i64,
    period_year: i64,
    next_month: i64,
    holiday_mask: i64,
}

fn reject_unknown_keys(args: &Value, allowed: &[&str]) -> Result<(), String> {
    let obj = args
        .as_object()
        .ok_or_else(|| "tool arguments must be a JSON object".to_string())?;
    for key in obj.keys() {
        if !allowed.contains(&key.as_str()) {
            return Err(format!("unexpected argument '{key}'"));
        }
    }
    Ok(())
}

fn require_input(args: &Value) -> Result<&Value, String> {
    args.get("input")
        .ok_or_else(|| "missing required argument 'input'".to_string())
}

fn allowed_top_level_keys(tool: &str) -> Option<&'static [&'static str]> {
    match tool {
        // Tools omitting `additionalProperties: false` at top level in schemas/mcp_tools.json:
        "normvm_bgb_deadline" | "normvm_estg_32a_2026" | "normvm_household_2026" => None,
        // Tools with custom top-level keys (`additionalProperties: false`):
        "normvm_einheits_kg_step" => Some(&["state", "action_id"]),
        "normvm_einheits_kg_run_trace" => Some(&["state", "action_ids"]),
        "normvm_einheits_kg_find_cure" => Some(&["state", "max_depth"]),
        "normvm_einheits_kg_verify_fixtures" => Some(&["fixtures_path"]),
        "normvm_bgb_192_month_marker" => Some(&["year", "month", "marker"]),
        "normvm_bgb_is_valid_date" => Some(&["year", "month", "day"]),
        "eval_statute_v2" => Some(&["slug", "input"]),
        "eval_tatbestand_v1" | "eval_tatbestand_v2" => Some(&["spec", "input", "inputs"]),
        "eval_norm_graph_v2" => Some(&["spec", "input", "bindings"]),
        // All remaining 40 tools accept only `{ "input": ... }` (`additionalProperties: false`):
        "eval_erbstg_2026"
        | "eval_verbund_13b9"
        | "eval_cliffmap_2026"
        | "scan_erbstg_cliff_2026"
        | "eval_corp_ebilanz_2026"
        | "parse_xjustiz_rep_clause"
        | "eval_waterfall_nash_2026"
        | "eval_gmbhg_governance_2026"
        | "scan_waterfall_breakpoints_2026"
        | "eval_deontic_ruleset_v2"
        | "eval_horty_precedent_v2"
        | "eval_director_insolvency_2026"
        | "synthesize_survival_plan_c1"
        | "scan_cluster1_phase_grid"
        | "eval_corporate_deal_2026"
        | "synthesize_clause_rewrite_c2"
        | "scan_cluster2_phase_grid"
        | "eval_eu_de_regulatory_2026"
        | "synthesize_compliance_repair_c3"
        | "scan_cluster3_phase_grid"
        | "eval_norm_ir_farkas"
        | "eval_norm_ir_horty_extreme"
        | "eval_norm_ir_date_3mode"
        | "eval_norm_ir_ctd"
        | "eval_norm_ir_lex_dominates"
        | "eval_starug_cramdown_2026"
        | "eval_inso_doctrine_2026"
        | "eval_corporate_validity_bghz18"
        | "eval_erbstg_13c_vs_28a_tradeoff"
        | "verify_inso_15b8_legislative_patch"
        | "eval_eu_crr3_2026"
        | "eval_wphg_2026"
        | "eval_kagb_2026"
        | "eval_vag_solvency2_2026"
        | "eval_vvg_insurance_2026"
        | "eval_zpo_2026"
        | "eval_vwvfg_2026"
        | "eval_vwgo_2026"
        | "eval_famfg_2026"
        | "eval_sgb2_reform_2026" => Some(&["input"]),
        _ => None,
    }
}

fn handle_json_request(req: JsonToolRequest) -> Result<Value, String> {
    if let Some(allowed) = allowed_top_level_keys(req.tool.as_str()) {
        reject_unknown_keys(&req.arguments, allowed)?;
    }
    match req.tool.as_str() {
        "normvm_einheits_kg_step" => {
            let state_val = req
                .arguments
                .get("state")
                .ok_or_else(|| "missing required argument 'state'".to_string())?;
            let state_dto: StateDto = serde_json::from_value(state_val.clone())
                .map_err(|e| format!("invalid 'state': {e}"))?;
            let action_u64 = req
                .arguments
                .get("action_id")
                .and_then(|v| v.as_u64())
                .ok_or_else(|| "missing or non-integer 'action_id'".to_string())?;
            let aid = u8::try_from(action_u64)
                .ok()
                .and_then(Action::from_id)
                .ok_or_else(|| format!("action_id {action_u64} out of range 0..=8"))?;
            let step_res = try_step(state_dto.into(), aid).map_err(|e| e.to_string())?;
            match step_res {
                Ok(out) => Ok(json!({
                    "status": "Ok",
                    "action": aid.name(),
                    "action_id": aid.id(),
                    "state": StateDto::from(out)
                })),
                Err(err) => Ok(json!({
                    "status": "Err",
                    "action": aid.name(),
                    "action_id": aid.id(),
                    "error_id": err.id(),
                    "error_name": err.name(),
                    "citation": err.citation()
                })),
            }
        }
        "normvm_einheits_kg_run_trace" => {
            let state_val = req
                .arguments
                .get("state")
                .ok_or_else(|| "missing required argument 'state'".to_string())?;
            let state_dto: StateDto = serde_json::from_value(state_val.clone())
                .map_err(|e| format!("invalid 'state': {e}"))?;
            let ids_val = req
                .arguments
                .get("action_ids")
                .and_then(|v| v.as_array())
                .ok_or_else(|| "missing or invalid 'action_ids' array".to_string())?;
            let mut actions = Vec::with_capacity(ids_val.len());
            for (idx, item) in ids_val.iter().enumerate() {
                let raw = item
                    .as_u64()
                    .ok_or_else(|| format!("action_ids[{idx}] is not a valid u8"))?;
                let act = u8::try_from(raw)
                    .ok()
                    .and_then(Action::from_id)
                    .ok_or_else(|| format!("action_ids[{idx}]={raw} out of range 0..=8"))?;
                actions.push(act);
            }
            let trace_res = try_run_trace(state_dto.into(), &actions).map_err(|e| e.to_string())?;
            match trace_res {
                Ok(out) => Ok(json!({
                    "status": "Ok",
                    "state": StateDto::from(out)
                })),
                Err(err) => Ok(json!({
                    "status": "Err",
                    "error_id": err.id(),
                    "error_name": err.name(),
                    "citation": err.citation()
                })),
            }
        }
        "normvm_einheits_kg_find_cure" => {
            let state_val = req
                .arguments
                .get("state")
                .ok_or_else(|| "missing required argument 'state'".to_string())?;
            let state_dto: StateDto = serde_json::from_value(state_val.clone())
                .map_err(|e| format!("invalid 'state': {e}"))?;
            let max_depth = req
                .arguments
                .get("max_depth")
                .and_then(|v| v.as_u64())
                .map(|d| d as usize)
                .unwrap_or(MAX_CURE_DEPTH)
                .clamp(1, MAX_CURE_DEPTH);
            let cure_opt =
                try_find_min_cost_cure(state_dto.into(), max_depth).map_err(|e| e.to_string())?;
            let resp = match cure_opt {
                Some((seq, len, final_state)) => CureResponse {
                    found: true,
                    actions: seq[..len].iter().map(|a| a.name()).collect(),
                    action_ids: seq[..len].iter().map(|a| a.id()).collect(),
                    final_state: Some(final_state.into()),
                },
                None => CureResponse {
                    found: false,
                    actions: Vec::new(),
                    action_ids: Vec::new(),
                    final_state: None,
                },
            };
            serde_json::to_value(resp).map_err(|e| format!("serialize cure: {e}"))
        }
        "normvm_einheits_kg_verify_fixtures" => {
            let path = req
                .arguments
                .get("fixtures_path")
                .and_then(|v| v.as_str())
                .ok_or_else(|| "missing string argument 'fixtures_path'".to_string())?;
            eval_fixtures_json(path)
        }
        "normvm_bgb_deadline" => {
            let input_val = req.arguments.get("input").unwrap_or(&req.arguments);
            let input_dto: BgbInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid BGB input: {e}"))?;
            let out: BgbOutputDto = try_eval_bgb_deadline(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize BGB output: {e}"))
        }
        "normvm_estg_32a_2026" => {
            let zve_eur = req
                .arguments
                .get("zve_eur")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'zve_eur'".to_string())?;
            let splitting = match req.arguments.get("splitting").and_then(|v| v.as_bool()) {
                Some(s) => s,
                None => req
                    .arguments
                    .get("adults")
                    .and_then(|v| v.as_i64())
                    .map_or(false, |a| a >= 2),
            };
            let annual_est_eur = if splitting {
                try_estg_32a_5_splitting_2026(zve_eur).map_err(|e| e.to_string())?
            } else {
                try_estg_32a_1_2026(zve_eur).map_err(|e| e.to_string())?
            };
            let monthly_est_cents = if annual_est_eur <= 0 {
                0
            } else {
                ((annual_est_eur as i128) * 100 / 12) as i64
            };
            Ok(json!({
                "zve_eur": zve_eur,
                "splitting": splitting,
                "annual_est_eur": annual_est_eur,
                "monthly_est_cents": monthly_est_cents
            }))
        }
        "normvm_bgb_192_month_marker" => {
            let year = req
                .arguments
                .get("year")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'year'".to_string())?;
            let month = req
                .arguments
                .get("month")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'month'".to_string())?;
            let marker = req
                .arguments
                .get("marker")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'marker'".to_string())?;
            match bgb_192_month_marker(year, month, marker) {
                Some(d) => Ok(json!({
                    "valid": true,
                    "year": d.year,
                    "month": d.month,
                    "day": d.day
                })),
                None => Ok(json!({ "valid": false })),
            }
        }
        "normvm_bgb_is_valid_date" => {
            let year = req
                .arguments
                .get("year")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'year'".to_string())?;
            let month = req
                .arguments
                .get("month")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'month'".to_string())?;
            let day = req
                .arguments
                .get("day")
                .and_then(|v| v.as_i64())
                .ok_or_else(|| "missing or non-integer 'day'".to_string())?;
            let valid = is_valid_date(DateYMD { year, month, day });
            Ok(json!({ "valid": valid }))
        }
        "normvm_household_2026" => {
            let input_val = req.arguments.get("input").unwrap_or(&req.arguments);
            let input_dto: HouseholdInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid household input: {e}"))?;
            let out: HouseholdOutputDto = try_evaluate_household_2026(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize household output: {e}"))
        }
        "eval_erbstg_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: ErbStGInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid ErbStG input: {e}"))?;
            let out: ErbStGOutputDto = eval_erbstg_2026(input_dto.into()).into();
            serde_json::to_value(out).map_err(|e| format!("serialize ErbStG output: {e}"))
        }
        "eval_verbund_13b9" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: Verbund13b9InputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid Verbund13b9 input: {e}"))?;
            let core_in: Verbund13b9Input = input_dto.try_into()?;
            let out: Verbund13b9OutputDto = eval_verbund_13b9(core_in).into();
            serde_json::to_value(out).map_err(|e| format!("serialize Verbund13b9 output: {e}"))
        }
        "eval_cliffmap_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: CliffMap2026InputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid CliffMap2026 input: {e}"))?;
            let out: CliffMap2026OutputDto = try_eval_cliffmap_2026(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize CliffMap2026 output: {e}"))
        }
        "scan_erbstg_cliff_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: ErbStGCliffScanInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid ErbStGCliffScan input: {e}"))?;
            let resp = eval_scan_erbstg_cliff(input_dto)?;
            serde_json::to_value(resp).map_err(|e| format!("serialize scan output: {e}"))
        }
        "eval_corp_ebilanz_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: CorpEBilanzInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid CorpEBilanz input: {e}"))?;
            let out: CorpEBilanzOutputDto = eval_corp_ebilanz_2026(input_dto.into()).into();
            serde_json::to_value(out).map_err(|e| format!("serialize CorpEBilanz output: {e}"))
        }
        "parse_xjustiz_rep_clause" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: XJustizRepInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid XJustizRep input: {e}"))?;
            let out: XJustizRepOutputDto = parse_xjustiz_rep_clause(&input_dto.clause_text).into();
            serde_json::to_value(out).map_err(|e| format!("serialize XJustizRep output: {e}"))
        }
        "eval_waterfall_nash_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: WaterfallInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid WaterfallInput: {e}"))?;
            let out: WaterfallOutputDto = try_eval_waterfall_nash_2026(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize Waterfall output: {e}"))
        }
        "eval_gmbhg_governance_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: GmbhgGovernanceInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid GmbhgGovernanceInput: {e}"))?;
            let out: GmbhgGovernanceOutputDto = try_eval_gmbhg_governance_2026(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out)
                .map_err(|e| format!("serialize GmbhgGovernance output: {e}"))
        }
        "scan_waterfall_breakpoints_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: WaterfallBreakpointScanInputDto =
                serde_json::from_value(input_val.clone())
                    .map_err(|e| format!("invalid WaterfallBreakpointScanInput: {e}"))?;
            let out: WaterfallBreakpointScanOutputDto =
                try_scan_waterfall_breakpoints_2026(input_dto.into())
                    .map_err(|e| e.to_string())?
                    .into();
            serde_json::to_value(out)
                .map_err(|e| format!("serialize WaterfallBreakpointScan output: {e}"))
        }
        "eval_deontic_ruleset_v2" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: DeonticQueryInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid DeonticQueryInput: {e}"))?;
            let core_in: DeonticQueryInput = input_dto.try_into()?;
            let out: DeonticQueryOutputDto = eval_deontic_query(&core_in).into();
            serde_json::to_value(out)
                .map_err(|e| format!("serialize DeonticQueryOutput: {e}"))
        }
        "eval_horty_precedent_v2" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: HortyQueryInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid HortyQueryInput: {e}"))?;
            let core_in: HortyQueryInput = input_dto.try_into()?;
            let out: HortyQueryOutputDto = eval_horty_query(&core_in).into();
            serde_json::to_value(out)
                .map_err(|e| format!("serialize HortyQueryOutput: {e}"))
        }
        "eval_director_insolvency_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: DirectorInsolvencyInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid DirectorInsolvencyInput: {e}"))?;
            let out: DirectorInsolvencyOutputDto =
                eval_director_insolvency_2026(input_dto.into()).into();
            serde_json::to_value(out)
                .map_err(|e| format!("serialize DirectorInsolvencyOutput: {e}"))
        }
        "synthesize_survival_plan_c1" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: DirectorInsolvencyInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid DirectorInsolvencyInput: {e}"))?;
            let out: SurvivalPlanOutputDto = synthesize_survival_plan_c1(input_dto.into()).into();
            serde_json::to_value(out)
                .map_err(|e| format!("serialize SurvivalPlanOutput: {e}"))
        }
        "scan_cluster1_phase_grid" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: PhaseGridRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid PhaseGridRequest: {e}"))?;
            let out: PhaseGridResultDto = scan_cluster1_phase_grid(input_dto.into()).into();
            serde_json::to_value(out).map_err(|e| format!("serialize PhaseGridResult: {e}"))
        }
        "eval_corporate_deal_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: CorporateDealInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid CorporateDealInput: {e}"))?;
            let out: CorporateDealOutputDto = try_eval_corporate_deal_2026(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize CorporateDealOutput: {e}"))
        }
        "synthesize_clause_rewrite_c2" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: CorporateDealInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid CorporateDealInput: {e}"))?;
            let out: ClauseRewriteOutputDto = try_synthesize_clause_rewrite_c2(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize ClauseRewriteOutput: {e}"))
        }
        "scan_cluster2_phase_grid" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: PhaseGridRequestC2Dto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid PhaseGridRequestC2: {e}"))?;
            let out: PhaseGridResultC2Dto = try_scan_cluster2_phase_grid(input_dto.into())
                .map_err(|e| e.to_string())?
                .into();
            serde_json::to_value(out).map_err(|e| format!("serialize PhaseGridResultC2: {e}"))
        }
        "eval_eu_de_regulatory_2026" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: EuDeRegulatoryInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid EuDeRegulatoryInput: {e}"))?;
            let out: EuDeRegulatoryOutputDto = eval_eu_de_regulatory_2026(input_dto.into()).into();
            serde_json::to_value(out).map_err(|e| format!("serialize EuDeRegulatoryOutput: {e}"))
        }
        "synthesize_compliance_repair_c3" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: EuDeRegulatoryInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid EuDeRegulatoryInput: {e}"))?;
            let out: ComplianceRepairOutputDto =
                synthesize_compliance_repair_c3(input_dto.into()).into();
            serde_json::to_value(out).map_err(|e| format!("serialize ComplianceRepairOutput: {e}"))
        }
        "scan_cluster3_phase_grid" => {
            let input_val = require_input(&req.arguments)?;
            let input_dto: PhaseGridRequestC3Dto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid PhaseGridRequestC3: {e}"))?;
            let out: PhaseGridResultC3Dto = scan_cluster3_phase_grid(input_dto.into()).into();
            serde_json::to_value(out).map_err(|e| format!("serialize PhaseGridResultC3: {e}"))
        }
        "eval_norm_ir_farkas" => {
            let input_val = require_input(&req.arguments)?;
            let dto: NormIrFarkasRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid NormIrFarkasRequest: {e}"))?;
            let rows = dto.a_matrix.len();
            let cols = dto.c.len();
            if dto.a_matrix.iter().any(|r| r.len() != cols) {
                return Ok(serde_json::json!({
                    "verified": false,
                    "rows": rows,
                    "cols": cols
                }));
            }
            let a_flat: Vec<i128> = dto.a_matrix.iter().flatten().map(|&v| v as i128).collect();
            let b_vec: Vec<i128> = dto.b.iter().map(|&v| v as i128).collect();
            let c_vec: Vec<i128> = dto.c.iter().map(|&v| v as i128).collect();
            let lam_vec: Vec<i128> = dto.lam.iter().map(|&v| v as i128).collect();
            let verified = normvm_core::norm_ir::verify_farkas_cert_flat(
                rows,
                cols,
                &a_flat,
                &b_vec,
                &c_vec,
                &lam_vec,
                dto.k as i128,
                dto.tau as i128,
            );
            Ok(serde_json::json!({
                "verified": verified,
                "rows": rows,
                "cols": cols
            }))
        }
        "eval_norm_ir_horty_extreme" => {
            let input_val = require_input(&req.arguments)?;
            let dto: NormIrHortyExtremeRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid NormIrHortyExtremeRequest: {e}"))?;
            let mut facts = Vec::with_capacity(dto.facts.len());
            for f in &dto.facts {
                let parsed = normvm_core::norm_ir::EvidentiaryFact::from_u8(*f)
                    .ok_or_else(|| format!("invalid EvidentiaryFact code {f}"))?;
                facts.push(parsed);
            }
            let mut pols = Vec::with_capacity(dto.polarities.len());
            for p in &dto.polarities {
                let parsed = normvm_core::norm_ir::FactorPolarity::from_u8(*p)
                    .ok_or_else(|| format!("invalid FactorPolarity code {p}"))?;
                pols.push(parsed);
            }
            let verdict = normvm_core::norm_ir::horty_extreme_decide(
                |bits| normvm_core::norm_ir::eval_monotone_polar_threshold(bits, &pols, dto.threshold),
                &facts,
                &pols,
            )
            .ok_or_else(|| "facts/polarities length mismatch or >64".to_string())?;
            let rosenberg_resolved: Vec<bool> = facts
                .iter()
                .zip(pols.iter())
                .map(|(&f, &p)| normvm_core::norm_ir::rosenberg_resolve(f, p))
                .collect();
            let (verdict_str, verdict_code) = match verdict {
                normvm_core::norm_ir::HortyVerdict::AFortioriClaimantWins => ("A_FORTIORI_CLAIMANT_WINS", 0u8),
                normvm_core::norm_ir::HortyVerdict::AFortioriDefenseWins => ("A_FORTIORI_DEFENSE_WINS", 1u8),
                normvm_core::norm_ir::HortyVerdict::ContestedPenumbra => ("CONTESTED_PENUMBRA", 2u8),
            };
            Ok(serde_json::json!({
                "verdict": verdict_str,
                "verdict_code": verdict_code,
                "rosenberg_resolved": rosenberg_resolved
            }))
        }
        "eval_norm_ir_date_3mode" => {
            let input_val = require_input(&req.arguments)?;
            let dto: NormIrDate3ModeRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid NormIrDate3ModeRequest: {e}"))?;
            let mode = normvm_core::norm_ir::RoundMode::from_u8(dto.round_mode)
                .ok_or_else(|| format!("invalid round_mode {}", dto.round_mode))?;
            let d = normvm_core::norm_ir::YmdDate {
                year: dto.year,
                month: dto.month,
                day: dto.day,
            };
            let added_1_ymd = normvm_core::norm_ir::add_months_3mode(d, dto.months_1, mode)
                .map(|x| format!("{:04}-{:02}-{:02}", x.year, x.month, x.day));
            let non_associative = normvm_core::norm_ir::detect_date_non_associativity(
                d,
                dto.months_1,
                dto.months_2,
                mode,
            );
            let sgb4_sec23_due_ymd = normvm_core::norm_ir::sgb4_sec23_due_day(
                dto.year,
                dto.month,
                dto.holiday_mask,
            )
            .map(|x| format!("{:04}-{:02}-{:02}", x.year, x.month, x.day));
            Ok(serde_json::json!({
                "added_1_ymd": added_1_ymd,
                "non_associative": non_associative,
                "sgb4_sec23_due_ymd": sgb4_sec23_due_ymd
            }))
        }
        "eval_norm_ir_ctd" => {
            let input_val = require_input(&req.arguments)?;
            let dto: NormIrCtdRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid NormIrCtdRequest: {e}"))?;
            let effective = normvm_core::norm_ir::eval_reparational_steps(
                0,
                &dto.duties_satisfied,
                dto.terminal_sanction as i128,
            );
            Ok(serde_json::json!({
                "effective_sanction": effective as i64,
                "extinguished": effective == 0
            }))
        }
        "eval_norm_ir_lex_dominates" => {
            let input_val = require_input(&req.arguments)?;
            let dto: NormIrLexDominatesRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid NormIrLexDominatesRequest: {e}"))?;
            let a = normvm_core::norm_ir::LexLoss {
                crim: dto.a.crim as i128,
                pers: dto.a.pers as i128,
                neg_net_value: dto.a.neg_net_value as i128,
                proc: dto.a.proc as i128,
            };
            let b = normvm_core::norm_ir::LexLoss {
                crim: dto.b.crim as i128,
                pers: dto.b.pers as i128,
                neg_net_value: dto.b.neg_net_value as i128,
                proc: dto.b.proc as i128,
            };
            Ok(serde_json::json!({
                "a_strictly_dominates_b": normvm_core::norm_ir::lex_dominates(a, b)
            }))
        }
        "eval_starug_cramdown_2026" => {
            use normvm_core::starug_cramdown::{
                eval_inso245_cramdown, eval_starug_cramdown, verify_cramdown_farkas_robust,
                ClassPlanState, ClassRole,
            };
            let input_val = require_input(&req.arguments)?;
            let dto: StarugCramDownRequestDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid StarugCramDownRequest: {e}"))?;
            let mut classes = Vec::with_capacity(dto.classes.len());
            for c in &dto.classes {
                let role = ClassRole::from_u8(c.role)
                    .ok_or_else(|| format!("invalid ClassRole code {}", c.role))?;
                classes.push(ClassPlanState {
                    role,
                    rank: c.rank,
                    claim_cents: c.claim_cents as i128,
                    liquidation_payout_cents: c.liquidation_payout_cents as i128,
                    plan_payout_cents: c.plan_payout_cents as i128,
                    yes_votes: c.yes_votes,
                    total_votes: c.total_votes,
                    yes_heads: c.yes_heads,
                    total_heads: c.total_heads,
                    new_value_contribution_cents: c.new_value_contribution_cents as i128,
                    maturity_deferral_months: c.maturity_deferral_months,
                    is_withheld_trust_tax: c.is_withheld_trust_tax,
                    sgb76_hardship_and_safe: c.sgb76_hardship_and_safe,
                    indispensable_5y_covenant: c.indispensable_5y_covenant,
                    sachgerecht_equal_rank: c.sachgerecht_equal_rank,
                });
            }
            let res = if dto.use_inso245 {
                eval_inso245_cramdown(&classes)
            } else {
                eval_starug_cramdown(&classes)
            };
            let farkas_robust_verified = dto.farkas_cert.as_ref().map(|f| {
                let rows = f.a_matrix.len();
                let cols = f.c.len();
                if f.a_matrix.iter().any(|r| r.len() != cols) {
                    false
                } else {
                    let a_flat: Vec<i128> = f.a_matrix.iter().flatten().map(|&v| v as i128).collect();
                    let b_vec: Vec<i128> = f.b.iter().map(|&v| v as i128).collect();
                    let c_vec: Vec<i128> = f.c.iter().map(|&v| v as i128).collect();
                    let lam_vec: Vec<i128> = f.lam.iter().map(|&v| v as i128).collect();
                    verify_cramdown_farkas_robust(
                        rows,
                        cols,
                        &a_flat,
                        &b_vec,
                        &c_vec,
                        &lam_vec,
                        f.k as i128,
                        f.tau as i128,
                    )
                }
            });
            Ok(serde_json::json!({
                "mode": if dto.use_inso245 { "inso245" } else { "starug" },
                "approved": res.approved,
                "unanimous": res.unanimous,
                "cram_down_applied": res.cram_down_applied,
                "accepting_groups": res.accepting_groups,
                "total_groups": res.total_groups,
                "ao222_ok": res.ao222_ok,
                "sgb76_ok": res.sgb76_ok,
                "no_worse_off_ok": res.no_worse_off_ok,
                "group_majority_ok": res.group_majority_ok,
                "non_equity_accept_ok": res.non_equity_accept_ok,
                "absolute_priority_ok": res.absolute_priority_ok,
                "total_liquidation_cents": res.total_liquidation_cents as i64,
                "total_plan_payout_cents": res.total_plan_payout_cents as i64,
                "farkas_robust_verified": farkas_robust_verified
            }))
        }
        "eval_inso_doctrine_2026" => {
            use normvm_core::inso_doctrine_2026::{
                eval_inso_doctrine_2026, validity_code, validity_str, InsoDoctrineInput,
            };
            use normvm_core::norm_ir::InstitutionalValidity;
            let input_val = require_input(&req.arguments)?;
            let dto: InsoDoctrine2026InputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid InsoDoctrine2026Input: {e}"))?;
            let inp = InsoDoctrineInput {
                gap_bps: dto.gap_bps as i128,
                duration_days: dto.duration_days as i128,
                aktiva2_lower_bps: dto.aktiva2_lower_bps as i128,
                aktiva2_upper_bps: dto.aktiva2_upper_bps as i128,
                fact_year: dto.fact_year,
                fact_month: dto.fact_month,
                fact_day: dto.fact_day,
                holiday_mask: dto.holiday_mask,
                t_fact: dto.t_fact,
                t_bgbl: dto.t_bgbl,
                t_eval: dto.t_eval,
                t_organ_exit: dto.t_organ_exit,
                timely_15a_filing: dto.timely_15a_filing,
                insolvency_refused_fault: dto.insolvency_refused_fault,
                sgb4_paid_on_time: dto.sgb4_paid_on_time,
                self_disclosure_266a6_s1: dto.self_disclosure_266a6_s1,
                grace_payment_266a6_s2: dto.grace_payment_266a6_s2,
                employee_sv_withheld_cents: dto.employee_sv_withheld_cents as i128,
                sv_paid_after_trigger: dto.sv_paid_after_trigger,
                tax_withheld_cents: dto.tax_withheld_cents as i128,
                tax_paid_after_trigger: dto.tax_paid_after_trigger,
                gross_outflows_cents: dto.gross_outflows_cents as i128,
                estate_inflows_cents: dto.estate_inflows_cents as i128,
                include_social_security_in_15b8: dto.include_social_security_in_15b8,
                ao_basis_swapped_71: dto.ao_basis_swapped_71,
                criminal_sanction_cents: dto.criminal_sanction_cents as i128,
            };
            let o = eval_inso_doctrine_2026(&inp);
            let contest_days = match o.ao191_validity {
                InstitutionalValidity::RechtswidrigWirksam { contest_days, .. } => contest_days,
                _ => 0,
            };
            Ok(serde_json::json!({
                "bghz163_zone": o.bghz163_zone.as_str(),
                "bghz163_zone_code": o.bghz163_zone.code(),
                "sgb4_due_ymd": o.sgb4_due_ymd,
                "sgb4_due_passed": o.sgb4_due_passed,
                "regime": o.regime.as_str(),
                "regime_code": o.regime.code(),
                "organ_active_at_fact": o.organ_active_at_fact,
                "stgb266a_ctd_sanction_cents": o.stgb266a_ctd_sanction_cents as i64,
                "stgb266a_criminal_exposed": o.stgb266a_criminal_exposed,
                "tax_15b8_shielded": o.tax_15b8_shielded,
                "sv_15b8_shielded": o.sv_15b8_shielded,
                "ao34_69_tax_liability_cents": o.ao34_69_tax_liability_cents as i64,
                "hamm_cents": o.hamm_cents as i64,
                "karlsruhe_cents": o.karlsruhe_cents as i64,
                "sv_15b4_liability_cents": o.sv_15b4_liability_cents as i64,
                "ao191_validity": validity_str(o.ao191_validity),
                "ao191_validity_code": validity_code(o.ao191_validity),
                "ao191_contest_days": contest_days,
                "ao191_currently_binding": o.ao191_validity.is_currently_binding(),
                "timely_double_bind_active": o.timely_double_bind_active
            }))
        }
        "eval_corporate_validity_bghz18" => {
            use normvm_core::inso_doctrine_2026::{
                eval_corporate_validity_bghz18, validity_code, validity_str,
                CorporateValidityBghz18Input,
            };
            let input_val = require_input(&req.arguments)?;
            let dto: CorporateValidityBghz18InputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid CorporateValidityBghz18Input: {e}"))?;
            let inp = CorporateValidityBghz18Input {
                violates_bgb_181: dto.violates_bgb_181,
                violates_hgb_49_2_prokura_real_estate: dto.violates_hgb_49_2_prokura_real_estate,
                exceeds_gmbhg_37_2_internal_cap: dto.exceeds_gmbhg_37_2_internal_cap,
                ratified_ex_post: dto.ratified_ex_post,
                is_umwg_merger: dto.is_umwg_merger,
                is_self_deal_or_discharge: dto.is_self_deal_or_discharge,
                total_yes: dto.total_yes,
                total_shares: dto.total_shares,
                conflicted_yes: dto.conflicted_yes,
                conflicted_shares: dto.conflicted_shares,
            };
            let o = eval_corporate_validity_bghz18(&inp);
            Ok(serde_json::json!({
                "raw_validity": validity_str(o.raw_validity),
                "raw_validity_code": validity_code(o.raw_validity),
                "effective_validity": validity_str(o.effective_validity),
                "effective_validity_code": validity_code(o.effective_validity),
                "currently_binding": o.currently_binding,
                "ratifiable_ex_tunc": o.ratifiable_ex_tunc,
                "eff_yes": o.eff_yes,
                "eff_denom": o.eff_denom,
                "majority_over_50": o.majority_over_50,
                "supermajority_75": o.supermajority_75
            }))
        }
        "eval_erbstg_13c_vs_28a_tradeoff" => {
            use normvm_core::inso_doctrine_2026::{eval_erbstg_13c_vs_28a, ErbStg13c28aInput};
            let input_val = require_input(&req.arguments)?;
            let dto: ErbStg13c28aInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid ErbStg13c28aInput: {e}"))?;
            let inp = ErbStg13c28aInput {
                favored_business_cents: dto.favored_business_cents as i128,
                non_favored_inherited_cents: dto.non_favored_inherited_cents as i128,
                existing_private_wealth_cents: dto.existing_private_wealth_cents as i128,
                steuerklasse: dto.steuerklasse as i128,
                personal_exemption_cents: dto.personal_exemption_cents as i128,
                option_20_eligible: dto.option_20_eligible,
            };
            let o = eval_erbstg_13c_vs_28a(&inp);
            Ok(serde_json::json!({
                "unmitigated_tax_cents": o.unmitigated_tax_cents as i64,
                "regel_13c_tax_cents": o.regel_13c_tax_cents as i64,
                "option_13c_tax_cents": o.option_13c_tax_cents as i64,
                "erlass_28a_payable_cents": o.erlass_28a_payable_cents as i64,
                "erlass_28a_remitted_cents": o.erlass_28a_remitted_cents as i64,
                "max_private_wealth_for_28a_domination_cents": o.max_private_wealth_for_28a_domination_cents as i64,
                "optimal_election": o.optimal_election.as_str(),
                "optimal_election_code": o.optimal_election.code(),
                "optimal_tax_cents": o.optimal_tax_cents as i64
            }))
        }
        "verify_inso_15b8_legislative_patch" => {
            use normvm_core::inso_doctrine_2026::{eval_inso_15b8_with_patch, Patch15b8Input};
            let input_val = require_input(&req.arguments)?;
            let dto: Patch15b8InputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid Patch15b8Input: {e}"))?;
            let inp = Patch15b8Input {
                timely_15a_filing: dto.timely_15a_filing,
                insolvency_refused_fault: dto.insolvency_refused_fault,
                insolvency_triggered: dto.insolvency_triggered,
                sv_withheld_cents: dto.sv_withheld_cents as i128,
                pay_sv: dto.pay_sv,
                tax_withheld_cents: dto.tax_withheld_cents as i128,
                pay_tax: dto.pay_tax,
                general_outflows_cents: dto.general_outflows_cents as i128,
                pay_general: dto.pay_general,
                self_disclosure_266a6_s1: dto.self_disclosure_266a6_s1,
                grace_payment_266a6_s2: dto.grace_payment_266a6_s2,
                include_social_security_in_15b8: dto.include_social_security_in_15b8,
            };
            let o = eval_inso_15b8_with_patch(&inp);
            Ok(serde_json::json!({
                "tax_shielded": o.tax_shielded,
                "sv_shielded": o.sv_shielded,
                "tax_liability_15b_cents": o.tax_liability_15b_cents as i64,
                "sv_liability_15b_cents": o.sv_liability_15b_cents as i64,
                "general_liability_15b_cents": o.general_liability_15b_cents as i64,
                "total_civil_liability_cents": o.total_civil_liability_cents as i64,
                "criminal_266a_exposed": o.criminal_266a_exposed,
                "timely_double_bind_active": o.timely_double_bind_active,
                "safe_timely_exit_exists": o.safe_timely_exit_exists
            }))
        }
        "eval_eu_crr3_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: Crr3InputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid Crr3Input: {e}"))?;
            Ok(eval_crr3_dto_json(&dto))
        }
        "eval_wphg_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: WphgInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid WphgInput: {e}"))?;
            Ok(eval_wphg_dto_json(&dto))
        }
        "eval_kagb_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: KagbInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid KagbInput: {e}"))?;
            Ok(eval_kagb_dto_json(&dto))
        }
        "eval_vag_solvency2_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: VagInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid VagInput: {e}"))?;
            eval_vag_dto_json(&dto)
        }
        "eval_vvg_insurance_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: VvgInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid VvgInput: {e}"))?;
            eval_vvg_dto_json(&dto)
        }
        "eval_zpo_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: ZpoInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid ZpoInput: {e}"))?;
            eval_zpo_dto_json(&dto)
        }
        "eval_tatbestand_v1" => tatbestand_cli::eval_json(&req.arguments),
        "eval_tatbestand_v2" => tatbestand_cli::eval_v2_json(&req.arguments),
        "eval_norm_graph_v2" => tatbestand_cli::eval_graph_v2_json(&req.arguments),
        "eval_vwvfg_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: VwvfgInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid VwvfgInput: {e}"))?;
            eval_vwvfg_dto_json(&dto)
        }
        "eval_vwgo_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: VwgoInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid VwgoInput: {e}"))?;
            eval_vwgo_dto_json(&dto)
        }
        "eval_famfg_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: FamfgInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid FamfgInput: {e}"))?;
            eval_famfg_dto_json(&dto)
        }
        "eval_statute_v2" => {
            let slug = req
                .arguments
                .get("slug")
                .and_then(|v| v.as_str())
                .ok_or_else(|| "missing string field 'slug'".to_string())?;
            let input_val = require_input(&req.arguments)?;
            if slug == "ustg_1980" || slug == "ustg" {
                let _: Ustg1980InputDto = serde_json::from_value(input_val.clone())
                    .map_err(|e| format!("invalid Ustg1980Input: {e}"))?;
            }
            let input_str = serde_json::to_string(input_val)
                .map_err(|e| format!("invalid input JSON: {e}"))?;
            let out_str =
                normvm_core::statutes::registry::dispatch_statute_json(slug, &input_str)
                    .map_err(|e| format!("eval_statute_v2 failed for '{slug}': {e}"))?;
            serde_json::from_str::<Value>(&out_str)
                .map_err(|e| format!("invalid internal registry JSON: {e}"))
        }
        "eval_sgb2_reform_2026" => {
            let input_val = require_input(&req.arguments)?;
            let dto: Sgb2ReformInputDto = serde_json::from_value(input_val.clone())
                .map_err(|e| format!("invalid Sgb2ReformInput: {e}"))?;
            Ok(eval_sgb2_reform_dto_json(&dto))
        }
        other => Err(format!("unknown tool '{other}'")),
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct Sgb2ReformInputDto {
    child_age_months: u64,
    beeg_15_elternzeit_active: bool,
    childcare_secured_ep: i64,
    wichtiger_grund_ep: i64,
    exceptional_hardship_31a3_ep: i64,
    employer_part_time_available_ep: i64,
    duty_breach_type: u8,
    cured_or_committed_31a1_s2: bool,
    personal_hearing_requested_31a2: bool,
    regelsatz_cents: i64,
    kdu_cents: i64,
}

fn eval_sgb2_reform_dto_json(d: &Sgb2ReformInputDto) -> Value {
    use normvm_core::deontic::EpistemicVal;
    use normvm_core::sgb2_reform_2026::{
        eval_sgb2_reform_2026, eval_sgb2_reform_2026_patched, Sgb2ElternzeitInput,
        BEEG_XML_SHA256, SGB2_XML_SHA256,
    };
    let inp = Sgb2ElternzeitInput {
        child_age_months: d.child_age_months,
        beeg_15_elternzeit_active: d.beeg_15_elternzeit_active,
        childcare_secured_ep: EpistemicVal::from_i64(d.childcare_secured_ep),
        wichtiger_grund_ep: EpistemicVal::from_i64(d.wichtiger_grund_ep),
        exceptional_hardship_31a3_ep: EpistemicVal::from_i64(d.exceptional_hardship_31a3_ep),
        employer_part_time_available_ep: EpistemicVal::from_i64(d.employer_part_time_available_ep),
        duty_breach_type: d.duty_breach_type.min(2),
        cured_or_committed_31a1_s2: d.cured_or_committed_31a1_s2,
        personal_hearing_requested_31a2: d.personal_hearing_requested_31a2,
        regelsatz_cents: d.regelsatz_cents.max(0),
        kdu_cents: d.kdu_cents.max(0),
    };
    let u = eval_sgb2_reform_2026(inp);
    let p = eval_sgb2_reform_2026_patched(inp);
    serde_json::json!({
        "zumutbarkeit_verdict": u.zumutbarkeit_verdict.to_i64(),
        "elternzeit_collision": u.elternzeit_collision,
        "sanction_pct": u.sanction_pct,
        "sanction_cents": u.sanction_cents,
        "payable_regelsatz_cents": u.payable_regelsatz_cents,
        "bridge_grant_euro_100_cents": u.bridge_grant_euro_100_cents,
        "kdu_payable_cents": u.kdu_payable_cents,
        "kdu_direct_to_landlord": u.kdu_direct_to_landlord,
        "vwvfg_35a_automation_allowed": u.vwvfg_35a_automation_allowed,
        "vwvfg_24_fact_elicitation_required": u.vwvfg_24_fact_elicitation_required,
        "missing_facts_mask": u.missing_facts_mask,
        "patched": {
            "zumutbarkeit_verdict": p.zumutbarkeit_verdict.to_i64(),
            "elternzeit_collision": p.elternzeit_collision,
            "sanction_pct": p.sanction_pct,
            "sanction_cents": p.sanction_cents,
            "payable_regelsatz_cents": p.payable_regelsatz_cents,
            "bridge_grant_euro_100_cents": p.bridge_grant_euro_100_cents,
            "kdu_payable_cents": p.kdu_payable_cents,
            "kdu_direct_to_landlord": p.kdu_direct_to_landlord,
            "vwvfg_35a_automation_allowed": p.vwvfg_35a_automation_allowed,
            "vwvfg_24_fact_elicitation_required": p.vwvfg_24_fact_elicitation_required,
            "missing_facts_mask": p.missing_facts_mask,
        },
        "sgb2_xml_sha256": SGB2_XML_SHA256,
        "beeg_xml_sha256": BEEG_XML_SHA256,
    })
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct ZpoInputDto {
    venue_general_or_29_ok: bool,
    grievance_cents: i64,
    leave_granted_511_2_2: bool,
    is_default_judgment_339: bool,
    service_abroad_339_2: bool,
    judgment_served_517: bool,
    event_year: i64,
    event_month: i64,
    event_day: i64,
    filing_year: i64,
    filing_month: i64,
    filing_day: i64,
    holiday_mask: i64,
    claimant_fact_proven: bool,
    respondent_defense_proven: bool,
    epistemic_mode: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct VwvfgInputDto {
    is_administrative_act_35: bool,
    dispatch_mode_41: i64,
    dispatch_year: i64,
    dispatch_month: i64,
    dispatch_day: i64,
    actual_receipt_days_after_dispatch: i64,
    holiday_mask: i64,
    is_lawful: bool,
    nullity_catalogue_44_2: bool,
    grave_manifest_defect_44_1: bool,
    is_beneficial_money_va_48_2: bool,
    trust_worthy_48_2: bool,
    trust_excluded_48_2_s3: bool,
    fraud_or_coercion_48_2_s3_1: bool,
    years_since_knowledge_48_4: i64,
    revocation_ground_49_2: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct VwgoInputDto {
    public_law_non_const_40: bool,
    special_court_assigned_40: bool,
    standing_42_2: bool,
    remedy_instruction_valid_58: bool,
    vorverfahren_completed_68: bool,
    vorverfahren_waived_68_1: bool,
    months_without_decision_75: i64,
    sufficient_cause_75: bool,
    service_year: i64,
    service_month: i64,
    service_day: i64,
    filing_year: i64,
    filing_month: i64,
    filing_day: i64,
    holiday_mask: i64,
    immediate_exec_kind_80_2: i64,
    written_reason_80_3: bool,
    prior_agency_stay_denied_80_6: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct FamfgInputDto {
    is_family_dispute_113: bool,
    is_pecuniary_matter_61: bool,
    grievance_cents: i64,
    leave_granted_61_2: bool,
    is_expedited_2w_63_2: bool,
    remedy_instruction_valid_17_2: bool,
    notice_year: i64,
    notice_month: i64,
    notice_day: i64,
    filing_year: i64,
    filing_month: i64,
    filing_day: i64,
    holiday_mask: i64,
    horty_pro_mask: i64,
    horty_con_mask: i64,
}

fn eval_zpo_dto_json(d: &ZpoInputDto) -> Result<Value, String> {
    use normvm_core::cluster5_proc::{try_eval_zpo_2026, ZpoInput};
    let o = try_eval_zpo_2026(ZpoInput {
        venue_general_or_29_ok: d.venue_general_or_29_ok,
        grievance_cents: d.grievance_cents,
        leave_granted_511_2_2: d.leave_granted_511_2_2,
        is_default_judgment_339: d.is_default_judgment_339,
        service_abroad_339_2: d.service_abroad_339_2,
        judgment_served_517: d.judgment_served_517,
        event_year: d.event_year,
        event_month: d.event_month,
        event_day: d.event_day,
        filing_year: d.filing_year,
        filing_month: d.filing_month,
        filing_day: d.filing_day,
        holiday_mask: d.holiday_mask,
        claimant_fact_proven: d.claimant_fact_proven,
        respondent_defense_proven: d.respondent_defense_proven,
        epistemic_mode: d.epistemic_mode,
    })
    .map_err(|e| e.to_string())?;
    Ok(serde_json::json!({
        "venue_ok": o.venue_ok,
        "appeal_admissible_511": o.appeal_admissible_511,
        "deadline_ymd": o.deadline_ymd,
        "brief_deadline_ymd": o.brief_deadline_ymd,
        "filing_timely": o.filing_timely,
        "default_judgment_risk_331": o.default_judgment_risk_331,
        "claimant_claim_strict": o.claimant_claim_strict,
        "respondent_defense_strict": o.respondent_defense_strict,
        "non_liquet_claim_defeated": o.non_liquet_claim_defeated
    }))
}

fn eval_vwvfg_dto_json(d: &VwvfgInputDto) -> Result<Value, String> {
    use normvm_core::cluster5_proc::{try_eval_vwvfg_2026, VwvfgInput};
    let o = try_eval_vwvfg_2026(VwvfgInput {
        is_administrative_act_35: d.is_administrative_act_35,
        dispatch_mode_41: d.dispatch_mode_41,
        dispatch_year: d.dispatch_year,
        dispatch_month: d.dispatch_month,
        dispatch_day: d.dispatch_day,
        actual_receipt_days_after_dispatch: d.actual_receipt_days_after_dispatch,
        holiday_mask: d.holiday_mask,
        is_lawful: d.is_lawful,
        nullity_catalogue_44_2: d.nullity_catalogue_44_2,
        grave_manifest_defect_44_1: d.grave_manifest_defect_44_1,
        is_beneficial_money_va_48_2: d.is_beneficial_money_va_48_2,
        trust_worthy_48_2: d.trust_worthy_48_2,
        trust_excluded_48_2_s3: d.trust_excluded_48_2_s3,
        fraud_or_coercion_48_2_s3_1: d.fraud_or_coercion_48_2_s3_1,
        years_since_knowledge_48_4: d.years_since_knowledge_48_4,
        revocation_ground_49_2: d.revocation_ground_49_2,
    })
    .map_err(|e| e.to_string())?;
    Ok(serde_json::json!({
        "service_effective_ymd": o.service_effective_ymd,
        "va_validity_code": o.va_validity_code,
        "va_legally_effective_43": o.va_legally_effective_43,
        "withdrawal_48_permitted": o.withdrawal_48_permitted,
        "revocation_49_permitted": o.revocation_49_permitted,
        "limitation_tolled_53": o.limitation_tolled_53
    }))
}

fn eval_vwgo_dto_json(d: &VwgoInputDto) -> Result<Value, String> {
    use normvm_core::cluster5_proc::{try_eval_vwgo_2026, VwgoInput};
    let o = try_eval_vwgo_2026(VwgoInput {
        public_law_non_const_40: d.public_law_non_const_40,
        special_court_assigned_40: d.special_court_assigned_40,
        standing_42_2: d.standing_42_2,
        remedy_instruction_valid_58: d.remedy_instruction_valid_58,
        vorverfahren_completed_68: d.vorverfahren_completed_68,
        vorverfahren_waived_68_1: d.vorverfahren_waived_68_1,
        months_without_decision_75: d.months_without_decision_75,
        sufficient_cause_75: d.sufficient_cause_75,
        service_year: d.service_year,
        service_month: d.service_month,
        service_day: d.service_day,
        filing_year: d.filing_year,
        filing_month: d.filing_month,
        filing_day: d.filing_day,
        holiday_mask: d.holiday_mask,
        immediate_exec_kind_80_2: d.immediate_exec_kind_80_2,
        written_reason_80_3: d.written_reason_80_3,
        prior_agency_stay_denied_80_6: d.prior_agency_stay_denied_80_6,
    })
    .map_err(|e| e.to_string())?;
    Ok(serde_json::json!({
        "recourse_40_ok": o.recourse_40_ok,
        "vorverfahren_satisfied": o.vorverfahren_satisfied,
        "deadline_months_58": o.deadline_months_58,
        "action_deadline_ymd": o.action_deadline_ymd,
        "filing_timely": o.filing_timely,
        "action_admissible": o.action_admissible,
        "suspensive_effect_80_1": o.suspensive_effect_80_1,
        "interim_80_5_admissible": o.interim_80_5_admissible
    }))
}

fn eval_famfg_dto_json(d: &FamfgInputDto) -> Result<Value, String> {
    use normvm_core::cluster5_proc::{try_eval_famfg_2026, FamfgInput};
    let o = try_eval_famfg_2026(FamfgInput {
        is_family_dispute_113: d.is_family_dispute_113,
        is_pecuniary_matter_61: d.is_pecuniary_matter_61,
        grievance_cents: d.grievance_cents,
        leave_granted_61_2: d.leave_granted_61_2,
        is_expedited_2w_63_2: d.is_expedited_2w_63_2,
        remedy_instruction_valid_17_2: d.remedy_instruction_valid_17_2,
        notice_year: d.notice_year,
        notice_month: d.notice_month,
        notice_day: d.notice_day,
        filing_year: d.filing_year,
        filing_month: d.filing_month,
        filing_day: d.filing_day,
        holiday_mask: d.holiday_mask,
        horty_pro_mask: d.horty_pro_mask,
        horty_con_mask: d.horty_con_mask,
    })
    .map_err(|e| e.to_string())?;
    Ok(serde_json::json!({
        "ex_officio_investigation_26": o.ex_officio_investigation_26,
        "zpo_regime_113": o.zpo_regime_113,
        "complaint_admissible_61": o.complaint_admissible_61,
        "deadline_ymd": o.deadline_ymd,
        "filing_timely_63": o.filing_timely_63,
        "reinstatement_no_fault_presumed_17_2": o.reinstatement_no_fault_presumed_17_2,
        "horty_reinstatement_code": o.horty_reinstatement_code
    }))
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct Crr3InputDto {
    reporting_year: i64,
    cet1_cents: i64,
    at1_cents: i64,
    tier2_cents: i64,
    modelled_rwa_non_sme_cents: i64,
    standardized_rwa_non_sme_cents: i64,
    sme_qualifying_exposure_cents: i64,
    sme_risk_weight_bps: i64,
    sme_eligible_art501: bool,
    extra_buffer_bps: i64,
    max_single_exposure_cents: i64,
    is_gsii_to_gsii_exposure: bool,
    kwg_national_waiver_claimed: bool,
    epistemic_mode: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct WphgInputDto {
    prev_voting_bps: i64,
    curr_voting_bps: i64,
    reported_voting_bps: i64,
    is_initial_admission_33_2: bool,
    notice_filed: bool,
    notice_trading_days_since_knowledge: i64,
    issuer_publish_trading_days: i64,
    fault_tier: i64,
    cured_late: bool,
    is_investment_advice_64: bool,
    is_retail_client: bool,
    conflict_disclosed_63_2: bool,
    product_governance_ok_63_4: bool,
    suitability_assessed_64_3: bool,
    suitability_report_given_64_4: bool,
    org_and_dora_ict_ok_80_1: bool,
    annual_turnover_cents: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct KagbInputDto {
    is_collective_investment_1_1: bool,
    is_ogaw_1_2: bool,
    is_spezial_aif_only: bool,
    is_open_ended_publikums_aif: bool,
    uses_leverage: bool,
    redemption_lockup_years: i64,
    aum_incl_leverage_cents: i64,
    opted_into_full_kagb: bool,
    has_kagb20_license: bool,
    has_kagb44_registration: bool,
    risk_diversified_214: bool,
    fair_value_determinable_285: bool,
    leverage_bps: i64,
    max_permitted_leverage_bps: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct VagInputDto {
    basic_own_funds_cents: i64,
    ancillary_own_funds_approved_cents: i64,
    scr_cents: i64,
    mcr_cents: i64,
    threatened_breach_3m: bool,
    eiopa_adverse_situation_134_4: bool,
    detect_year: i64,
    detect_month: i64,
    detect_day: i64,
    holiday_mask: i64,
    bafin_notified_immediately: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct VvgInputDto {
    claim_cents: i64,
    disclosure_breach_19: bool,
    disclosure_fault_tier: i64,
    textform_warning_19_5: bool,
    insurer_knew_fact_19_5: bool,
    would_contract_other_terms_19_4: bool,
    disclosure_breach_causal_21_2: bool,
    years_since_contract_21_3: i64,
    obligation_breach_28: bool,
    obligation_fault_tier: i64,
    obligation_causal_28_3: bool,
    post_claim_info_warning_28_4: bool,
    insured_event_fault_tier_81: i64,
    gross_negligence_cut_bps: i64,
    first_premium_unpaid_37: bool,
    first_premium_fault_37: bool,
    first_premium_warning_37_2: bool,
    subseq_dunning_valid_38_1: bool,
    subseq_grace_days_specified: i64,
    dunning_year: i64,
    dunning_month: i64,
    dunning_day: i64,
    claim_year: i64,
    claim_month: i64,
    claim_day: i64,
    subseq_unpaid_at_claim: bool,
    holiday_mask_grace: i64,
    holiday_mask_cure: i64,
    horty_pro_mask: i64,
    horty_con_mask: i64,
}

fn eval_crr3_dto_json(d: &Crr3InputDto) -> Value {
    use normvm_core::cluster4_capital::{eval_crr3_2026, Crr3Input};
    let o = eval_crr3_2026(Crr3Input {
        reporting_year: d.reporting_year,
        cet1_cents: d.cet1_cents,
        at1_cents: d.at1_cents,
        tier2_cents: d.tier2_cents,
        modelled_rwa_non_sme_cents: d.modelled_rwa_non_sme_cents,
        standardized_rwa_non_sme_cents: d.standardized_rwa_non_sme_cents,
        sme_qualifying_exposure_cents: d.sme_qualifying_exposure_cents,
        sme_risk_weight_bps: d.sme_risk_weight_bps,
        sme_eligible_art501: d.sme_eligible_art501,
        extra_buffer_bps: d.extra_buffer_bps,
        max_single_exposure_cents: d.max_single_exposure_cents,
        is_gsii_to_gsii_exposure: d.is_gsii_to_gsii_exposure,
        kwg_national_waiver_claimed: d.kwg_national_waiver_claimed,
        epistemic_mode: d.epistemic_mode,
    });
    serde_json::json!({
        "output_floor_bps": o.output_floor_bps,
        "sme_adj_rwa_cents": o.sme_adj_rwa_cents,
        "sme_rwa_relief_cents": o.sme_rwa_relief_cents,
        "floor_trea_cents": o.floor_trea_cents,
        "effective_trea_cents": o.effective_trea_cents,
        "output_floor_binding": o.output_floor_binding,
        "cet1_ratio_bps": o.cet1_ratio_bps,
        "tier1_ratio_bps": o.tier1_ratio_bps,
        "total_cap_ratio_bps": o.total_cap_ratio_bps,
        "pillar1_compliant": o.pillar1_compliant,
        "mda_restriction_triggered": o.mda_restriction_triggered,
        "large_exposure_breach": o.large_exposure_breach,
        "eu_primacy_preempted_kwg": o.eu_primacy_preempted_kwg,
        "deontic_strict_forbidden": o.deontic_strict_forbidden
    })
}

fn eval_wphg_dto_json(d: &WphgInputDto) -> Value {
    use normvm_core::cluster4_capital::{eval_wphg_2026, WphgInput};
    let o = eval_wphg_2026(WphgInput {
        prev_voting_bps: d.prev_voting_bps,
        curr_voting_bps: d.curr_voting_bps,
        reported_voting_bps: d.reported_voting_bps,
        is_initial_admission_33_2: d.is_initial_admission_33_2,
        notice_filed: d.notice_filed,
        notice_trading_days_since_knowledge: d.notice_trading_days_since_knowledge,
        issuer_publish_trading_days: d.issuer_publish_trading_days,
        fault_tier: d.fault_tier,
        cured_late: d.cured_late,
        is_investment_advice_64: d.is_investment_advice_64,
        is_retail_client: d.is_retail_client,
        conflict_disclosed_63_2: d.conflict_disclosed_63_2,
        product_governance_ok_63_4: d.product_governance_ok_63_4,
        suitability_assessed_64_3: d.suitability_assessed_64_3,
        suitability_report_given_64_4: d.suitability_report_given_64_4,
        org_and_dora_ict_ok_80_1: d.org_and_dora_ict_ok_80_1,
        annual_turnover_cents: d.annual_turnover_cents,
    });
    serde_json::json!({
        "prev_band": o.prev_band,
        "curr_band": o.curr_band,
        "threshold_crossed_33": o.threshold_crossed_33,
        "notice_timely_33": o.notice_timely_33,
        "issuer_publish_timely_40": o.issuer_publish_timely_40,
        "voting_rights_suspended_44": o.voting_rights_suspended_44,
        "extended_6m_suspension_44": o.extended_6m_suspension_44,
        "dividend_claims_preserved_44_1_s2": o.dividend_claims_preserved_44_1_s2,
        "mifid_conduct_breach": o.mifid_conduct_breach,
        "max_corporate_fine_120_cents": o.max_corporate_fine_120_cents
    })
}

fn eval_kagb_dto_json(d: &KagbInputDto) -> Value {
    use normvm_core::cluster4_capital::{eval_kagb_2026, KagbInput};
    let o = eval_kagb_2026(KagbInput {
        is_collective_investment_1_1: d.is_collective_investment_1_1,
        is_ogaw_1_2: d.is_ogaw_1_2,
        is_spezial_aif_only: d.is_spezial_aif_only,
        is_open_ended_publikums_aif: d.is_open_ended_publikums_aif,
        uses_leverage: d.uses_leverage,
        redemption_lockup_years: d.redemption_lockup_years,
        aum_incl_leverage_cents: d.aum_incl_leverage_cents,
        opted_into_full_kagb: d.opted_into_full_kagb,
        has_kagb20_license: d.has_kagb20_license,
        has_kagb44_registration: d.has_kagb44_registration,
        risk_diversified_214: d.risk_diversified_214,
        fair_value_determinable_285: d.fair_value_determinable_285,
        leverage_bps: d.leverage_bps,
        max_permitted_leverage_bps: d.max_permitted_leverage_bps,
    });
    serde_json::json!({
        "kagb_regime_code": o.kagb_regime_code,
        "active_threshold_cents": o.active_threshold_cents,
        "full_license_20_required": o.full_license_20_required,
        "registration_44_only": o.registration_44_only,
        "authorization_breach": o.authorization_breach,
        "risk_diversification_breach_214": o.risk_diversification_breach_214,
        "asset_valuation_breach_285": o.asset_valuation_breach_285,
        "leverage_limit_breach": o.leverage_limit_breach
    })
}

fn eval_vag_dto_json(d: &VagInputDto) -> Result<Value, String> {
    use normvm_core::cluster4_capital::{try_eval_vag_2026, VagInput};
    let o = try_eval_vag_2026(VagInput {
        basic_own_funds_cents: d.basic_own_funds_cents,
        ancillary_own_funds_approved_cents: d.ancillary_own_funds_approved_cents,
        scr_cents: d.scr_cents,
        mcr_cents: d.mcr_cents,
        threatened_breach_3m: d.threatened_breach_3m,
        eiopa_adverse_situation_134_4: d.eiopa_adverse_situation_134_4,
        detect_year: d.detect_year,
        detect_month: d.detect_month,
        detect_day: d.detect_day,
        holiday_mask: d.holiday_mask,
        bafin_notified_immediately: d.bafin_notified_immediately,
    })
    .map_err(|e| e.to_string())?;
    Ok(serde_json::json!({
        "total_own_funds_cents": o.total_own_funds_cents,
        "scr_ratio_bps": o.scr_ratio_bps,
        "mcr_ratio_bps": o.mcr_ratio_bps,
        "scr_covered": o.scr_covered,
        "mcr_covered": o.mcr_covered,
        "intervention_level": o.intervention_level,
        "plan_submission_months": o.plan_submission_months,
        "restore_deadline_months": o.restore_deadline_months,
        "plan_due_ymd": o.plan_due_ymd,
        "immediate_notify_breach": o.immediate_notify_breach
    }))
}

fn eval_vvg_dto_json(d: &VvgInputDto) -> Result<Value, String> {
    use normvm_core::cluster4_capital::{try_eval_vvg_2026, VvgInput};
    let o = try_eval_vvg_2026(VvgInput {
        claim_cents: d.claim_cents,
        disclosure_breach_19: d.disclosure_breach_19,
        disclosure_fault_tier: d.disclosure_fault_tier,
        textform_warning_19_5: d.textform_warning_19_5,
        insurer_knew_fact_19_5: d.insurer_knew_fact_19_5,
        would_contract_other_terms_19_4: d.would_contract_other_terms_19_4,
        disclosure_breach_causal_21_2: d.disclosure_breach_causal_21_2,
        years_since_contract_21_3: d.years_since_contract_21_3,
        obligation_breach_28: d.obligation_breach_28,
        obligation_fault_tier: d.obligation_fault_tier,
        obligation_causal_28_3: d.obligation_causal_28_3,
        post_claim_info_warning_28_4: d.post_claim_info_warning_28_4,
        insured_event_fault_tier_81: d.insured_event_fault_tier_81,
        gross_negligence_cut_bps: d.gross_negligence_cut_bps,
        first_premium_unpaid_37: d.first_premium_unpaid_37,
        first_premium_fault_37: d.first_premium_fault_37,
        first_premium_warning_37_2: d.first_premium_warning_37_2,
        subseq_dunning_valid_38_1: d.subseq_dunning_valid_38_1,
        subseq_grace_days_specified: d.subseq_grace_days_specified,
        dunning_year: d.dunning_year,
        dunning_month: d.dunning_month,
        dunning_day: d.dunning_day,
        claim_year: d.claim_year,
        claim_month: d.claim_month,
        claim_day: d.claim_day,
        subseq_unpaid_at_claim: d.subseq_unpaid_at_claim,
        holiday_mask_grace: d.holiday_mask_grace,
        holiday_mask_cure: d.holiday_mask_cure,
        horty_pro_mask: d.horty_pro_mask,
        horty_con_mask: d.horty_con_mask,
    })
    .map_err(|e| e.to_string())?;
    Ok(serde_json::json!({
        "remedy_19_code": o.remedy_19_code,
        "expiry_years_21_3": o.expiry_years_21_3,
        "disclosure_bars_payout": o.disclosure_bars_payout,
        "first_premium_bars_payout": o.first_premium_bars_payout,
        "subseq_premium_bars_payout": o.subseq_premium_bars_payout,
        "grace_due_ymd": o.grace_due_ymd,
        "cancel_cure_due_ymd": o.cancel_cure_due_ymd,
        "cut_28_bps": o.cut_28_bps,
        "cut_81_bps": o.cut_81_bps,
        "total_reduction_bps": o.total_reduction_bps,
        "payout_cents": o.payout_cents,
        "horty_classification_code": o.horty_classification_code
    }))
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormIrFarkasRequestDto {
    a_matrix: Vec<Vec<i64>>,
    b: Vec<i64>,
    c: Vec<i64>,
    lam: Vec<i64>,
    k: i64,
    tau: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormIrHortyExtremeRequestDto {
    threshold: i32,
    facts: Vec<u8>,
    polarities: Vec<u8>,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormIrDate3ModeRequestDto {
    year: u32,
    month: u8,
    day: u8,
    months_1: i64,
    #[serde(default)]
    months_2: i64,
    round_mode: u8,
    #[serde(default)]
    holiday_mask: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormIrCtdRequestDto {
    duties_satisfied: Vec<bool>,
    terminal_sanction: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormIrLexLossDto {
    crim: i64,
    pers: i64,
    neg_net_value: i64,
    proc: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormIrLexDominatesRequestDto {
    a: NormIrLexLossDto,
    b: NormIrLexLossDto,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct StarugClassPlanStateDto {
    role: u8,
    rank: u32,
    claim_cents: i64,
    liquidation_payout_cents: i64,
    plan_payout_cents: i64,
    yes_votes: u64,
    total_votes: u64,
    yes_heads: u64,
    total_heads: u64,
    new_value_contribution_cents: i64,
    maturity_deferral_months: u32,
    is_withheld_trust_tax: bool,
    sgb76_hardship_and_safe: bool,
    indispensable_5y_covenant: bool,
    sachgerecht_equal_rank: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct StarugCramDownRequestDto {
    classes: Vec<StarugClassPlanStateDto>,
    #[serde(default)]
    use_inso245: bool,
    #[serde(default)]
    farkas_cert: Option<NormIrFarkasRequestDto>,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct InsoDoctrine2026InputDto {
    gap_bps: i64,
    duration_days: i64,
    aktiva2_lower_bps: i64,
    aktiva2_upper_bps: i64,
    fact_year: u32,
    fact_month: u32,
    fact_day: u32,
    holiday_mask: u32,
    t_fact: u64,
    t_bgbl: u64,
    t_eval: u64,
    t_organ_exit: u64,
    timely_15a_filing: bool,
    insolvency_refused_fault: bool,
    sgb4_paid_on_time: bool,
    self_disclosure_266a6_s1: bool,
    grace_payment_266a6_s2: bool,
    employee_sv_withheld_cents: i64,
    sv_paid_after_trigger: bool,
    tax_withheld_cents: i64,
    tax_paid_after_trigger: bool,
    gross_outflows_cents: i64,
    estate_inflows_cents: i64,
    include_social_security_in_15b8: bool,
    ao_basis_swapped_71: bool,
    criminal_sanction_cents: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct CorporateValidityBghz18InputDto {
    violates_bgb_181: bool,
    violates_hgb_49_2_prokura_real_estate: bool,
    exceeds_gmbhg_37_2_internal_cap: bool,
    ratified_ex_post: bool,
    is_umwg_merger: bool,
    is_self_deal_or_discharge: bool,
    total_yes: u64,
    total_shares: u64,
    conflicted_yes: u64,
    conflicted_shares: u64,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct ErbStg13c28aInputDto {
    favored_business_cents: i64,
    non_favored_inherited_cents: i64,
    existing_private_wealth_cents: i64,
    steuerklasse: u8,
    personal_exemption_cents: i64,
    option_20_eligible: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct Patch15b8InputDto {
    timely_15a_filing: bool,
    insolvency_refused_fault: bool,
    insolvency_triggered: bool,
    sv_withheld_cents: i64,
    pay_sv: bool,
    tax_withheld_cents: i64,
    pay_tax: bool,
    general_outflows_cents: i64,
    pay_general: bool,
    self_disclosure_266a6_s1: bool,
    grace_payment_266a6_s2: bool,
    include_social_security_in_15b8: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct BgbInputDto {
    start_year: i64,
    start_month: i64,
    start_day: i64,
    add_months: i64,
    extra_half_month: bool,
    ext_months: i64,
    noncontig_months: i64,
    noncontig_years: i64,
    frist_kind: i64,
    act_kind: i64,
    holiday_mask: i64,
}

impl From<BgbInputDto> for BgbInput {
    fn from(d: BgbInputDto) -> Self {
        Self {
            start_year: d.start_year,
            start_month: d.start_month,
            start_day: d.start_day,
            add_months: d.add_months,
            extra_half_month: d.extra_half_month,
            ext_months: d.ext_months,
            noncontig_months: d.noncontig_months,
            noncontig_years: d.noncontig_years,
            frist_kind: d.frist_kind,
            act_kind: d.act_kind,
            holiday_mask: d.holiday_mask,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct BgbOutputDto {
    base_year: i64,
    base_month: i64,
    base_day: i64,
    ext_year: i64,
    ext_month: i64,
    ext_day: i64,
    final_year: i64,
    final_month: i64,
    final_day: i64,
    noncontig_days: i64,
}

impl From<BgbOutput> for BgbOutputDto {
    fn from(o: BgbOutput) -> Self {
        Self {
            base_year: o.base_year,
            base_month: o.base_month,
            base_day: o.base_day,
            ext_year: o.ext_year,
            ext_month: o.ext_month,
            ext_day: o.ext_day,
            final_year: o.final_year,
            final_month: o.final_month,
            final_day: o.final_day,
            noncontig_days: o.noncontig_days,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct HouseholdInputDto {
    monthly_gross_cents: i64,
    adults: i64,
    children_0_5: i64,
    children_6_13: i64,
    children_14_17: i64,
    mietenstufe: i64,
    actual_cold_rent_cents: i64,
    heating_cents: i64,
    social_sec_bps: i64,
    kiz_max_per_child_cents: i64,
    parent_housing_share_bps: i64,
    pays_kv: bool,
    pays_rv: bool,
    wogg_21_3_abuse_penumbra: i64,
}

impl From<HouseholdInputDto> for HouseholdInput2026 {
    fn from(d: HouseholdInputDto) -> Self {
        Self {
            monthly_gross_cents: d.monthly_gross_cents,
            adults: d.adults,
            children_0_5: d.children_0_5,
            children_6_13: d.children_6_13,
            children_14_17: d.children_14_17,
            mietenstufe: d.mietenstufe,
            actual_cold_rent_cents: d.actual_cold_rent_cents,
            heating_cents: d.heating_cents,
            social_sec_bps: d.social_sec_bps,
            kiz_max_per_child_cents: d.kiz_max_per_child_cents,
            parent_housing_share_bps: d.parent_housing_share_bps,
            pays_kv: d.pays_kv,
            pays_rv: d.pays_rv,
            wogg_21_3_abuse_penumbra: d.wogg_21_3_abuse_penumbra,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct HouseholdOutputDto {
    zve_eur: i64,
    annual_est_eur: i64,
    monthly_est_cents: i64,
    monthly_social_sec_cents: i64,
    kindergeld_cents: i64,
    sgb2_freibetrag_cents: i64,
    sgb2_countable_cents: i64,
    wogg_eligible_rent_cents: i64,
    wogg_countable_cents: i64,
    wogg_low_cents: i64,
    wogg_high_cents: i64,
    wogg_cents: i64,
    kiz_cents: i64,
    sgb2_cents: i64,
    net_disposable_cents: i64,
    kiz_eligible: bool,
    kiz_low_cents: i64,
    kiz_high_cents: i64,
    sgb2_low_cents: i64,
    sgb2_high_cents: i64,
    net_low_cents: i64,
    net_high_cents: i64,
    kiz_eligible_low: bool,
    kiz_eligible_high: bool,
}

impl From<HouseholdOutput2026> for HouseholdOutputDto {
    fn from(o: HouseholdOutput2026) -> Self {
        Self {
            zve_eur: o.zve_eur,
            annual_est_eur: o.annual_est_eur,
            monthly_est_cents: o.monthly_est_cents,
            monthly_social_sec_cents: o.monthly_social_sec_cents,
            kindergeld_cents: o.kindergeld_cents,
            sgb2_freibetrag_cents: o.sgb2_freibetrag_cents,
            sgb2_countable_cents: o.sgb2_countable_cents,
            wogg_eligible_rent_cents: o.wogg_eligible_rent_cents,
            wogg_countable_cents: o.wogg_countable_cents,
            wogg_low_cents: o.wogg_low_cents,
            wogg_high_cents: o.wogg_high_cents,
            wogg_cents: o.wogg_cents,
            kiz_cents: o.kiz_cents,
            sgb2_cents: o.sgb2_cents,
            net_disposable_cents: o.net_disposable_cents,
            kiz_eligible: o.kiz_eligible,
            kiz_low_cents: o.kiz_low_cents,
            kiz_high_cents: o.kiz_high_cents,
            sgb2_low_cents: o.sgb2_low_cents,
            sgb2_high_cents: o.sgb2_high_cents,
            net_low_cents: o.net_low_cents,
            net_high_cents: o.net_high_cents,
            kiz_eligible_low: o.kiz_eligible_low,
            kiz_eligible_high: o.kiz_eligible_high,
        }
    }
}

#[derive(Debug, Deserialize)]
struct FixtureB1File {
    epic: String,
    #[serde(default)]
    count: usize,
    fixtures: Vec<FixtureB1>,
}

#[derive(Debug, Deserialize)]
struct FixtureB1 {
    id: String,
    domain: String,
    description: String,
    input: Value,
    expected: Value,
}

fn next_batch_tok<'a>(
    it: &mut std::str::SplitAsciiWhitespace<'a>,
    field: &str,
    trimmed: &str,
) -> Result<&'a str, String> {
    it.next()
        .ok_or_else(|| format!("missing field '{field}' in line: {trimmed}"))
}

fn parse_i64_tok(
    it: &mut std::str::SplitAsciiWhitespace<'_>,
    field: &str,
    trimmed: &str,
) -> Result<i64, String> {
    next_batch_tok(it, field, trimmed)?
        .parse()
        .map_err(|e| format!("bad {field}: {e}"))
}

fn run_batch_b1_bgb() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(256);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = BgbInput {
            start_year: parse_i64_tok(&mut it, "start_year", trimmed)?,
            start_month: parse_i64_tok(&mut it, "start_month", trimmed)?,
            start_day: parse_i64_tok(&mut it, "start_day", trimmed)?,
            add_months: parse_i64_tok(&mut it, "add_months", trimmed)?,
            extra_half_month: parse_bool_01(next_batch_tok(&mut it, "extra_half_month", trimmed)?)?,
            ext_months: parse_i64_tok(&mut it, "ext_months", trimmed)?,
            noncontig_months: parse_i64_tok(&mut it, "noncontig_months", trimmed)?,
            noncontig_years: parse_i64_tok(&mut it, "noncontig_years", trimmed)?,
            frist_kind: parse_i64_tok(&mut it, "frist_kind", trimmed)?,
            act_kind: parse_i64_tok(&mut it, "act_kind", trimmed)?,
            holiday_mask: parse_i64_tok(&mut it, "holiday_mask", trimmed)?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = eval_bgb_deadline(input);
        writeln!(
            writer,
            "BGB {} {} {} {} {} {} {} {} {} {}",
            out.base_year,
            out.base_month,
            out.base_day,
            out.ext_year,
            out.ext_month,
            out.ext_day,
            out.final_year,
            out.final_month,
            out.final_day,
            out.noncontig_days
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_b1_tax() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(256);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = HouseholdInput2026 {
            monthly_gross_cents: parse_i64_tok(&mut it, "monthly_gross_cents", trimmed)?,
            adults: parse_i64_tok(&mut it, "adults", trimmed)?,
            children_0_5: parse_i64_tok(&mut it, "children_0_5", trimmed)?,
            children_6_13: parse_i64_tok(&mut it, "children_6_13", trimmed)?,
            children_14_17: parse_i64_tok(&mut it, "children_14_17", trimmed)?,
            mietenstufe: parse_i64_tok(&mut it, "mietenstufe", trimmed)?,
            actual_cold_rent_cents: parse_i64_tok(&mut it, "actual_cold_rent_cents", trimmed)?,
            heating_cents: parse_i64_tok(&mut it, "heating_cents", trimmed)?,
            social_sec_bps: parse_i64_tok(&mut it, "social_sec_bps", trimmed)?,
            kiz_max_per_child_cents: parse_i64_tok(&mut it, "kiz_max_per_child_cents", trimmed)?,
            parent_housing_share_bps: parse_i64_tok(&mut it, "parent_housing_share_bps", trimmed)?,
            pays_kv: parse_bool_01(next_batch_tok(&mut it, "pays_kv", trimmed)?)?,
            pays_rv: parse_bool_01(next_batch_tok(&mut it, "pays_rv", trimmed)?)?,
            wogg_21_3_abuse_penumbra: parse_i64_tok(
                &mut it,
                "wogg_21_3_abuse_penumbra",
                trimmed,
            )?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = evaluate_household_2026(input);
        writeln!(
            writer,
            "TAX {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            out.zve_eur,
            out.annual_est_eur,
            out.monthly_est_cents,
            out.monthly_social_sec_cents,
            out.kindergeld_cents,
            out.sgb2_freibetrag_cents,
            out.sgb2_countable_cents,
            out.wogg_eligible_rent_cents,
            out.wogg_countable_cents,
            out.wogg_low_cents,
            out.wogg_high_cents,
            out.wogg_cents,
            out.kiz_cents,
            out.sgb2_cents,
            out.net_disposable_cents,
            bool_to_01(out.kiz_eligible),
            out.kiz_low_cents,
            out.kiz_high_cents,
            out.sgb2_low_cents,
            out.sgb2_high_cents,
            out.net_low_cents,
            out.net_high_cents,
            bool_to_01(out.kiz_eligible_low),
            bool_to_01(out.kiz_eligible_high),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_fixtures_b1(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureB1File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.count != 0 && file.count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header count {} != actual {}",
            file.count, total
        ));
    }
    let mut passed = 0usize;
    println!("Running {} fixtures for {}", total, file.epic);

    for f in &file.fixtures {
        let ok = match f.domain.as_str() {
            "bgb_deadlines" => {
                let inp: BgbInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad BGB input: {e}", f.id))?;
                let exp: BgbOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad BGB expected: {e}", f.id))?;
                let got: BgbOutputDto = eval_bgb_deadline(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            "tax_transfer_2026" => {
                let inp: HouseholdInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad TAX input: {e}", f.id))?;
                let exp: HouseholdOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad TAX expected: {e}", f.id))?;
                let got: HouseholdOutputDto = evaluate_household_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            other => {
                eprintln!("FAIL {}: unknown domain '{other}'", f.id);
                false
            }
        };

        if ok {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_json() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let reader = BufReader::new(stdin.lock());
    let mut writer = BufWriter::new(stdout.lock());

    for raw_line in reader.lines() {
        let line = raw_line.map_err(|e| format!("stdin read error: {e}"))?;
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let t0 = Instant::now();
        let resp = match serde_json::from_str::<JsonToolRequest>(trimmed) {
            Ok(req) => {
                let tool_name = req.tool.clone();
                match handle_json_request(req) {
                    Ok(result) => json!({
                        "tool": tool_name,
                        "ok": true,
                        "elapsed_ns": t0.elapsed().as_nanos() as u64,
                        "result": result
                    }),
                    Err(msg) => json!({
                        "tool": tool_name,
                        "ok": false,
                        "elapsed_ns": t0.elapsed().as_nanos() as u64,
                        "error": { "message": msg }
                    }),
                }
            }
            Err(e) => json!({
                "tool": "",
                "ok": false,
                "elapsed_ns": t0.elapsed().as_nanos() as u64,
                "error": { "message": format!("invalid request JSON: {e}") }
            }),
        };
        let encoded = serde_json::to_string(&resp).map_err(|e| format!("JSON write error: {e}"))?;
        writeln!(writer, "{encoded}").map_err(|e| format!("stdout write error: {e}"))?;
        writer.flush().map_err(|e| format!("stdout flush error: {e}"))?;
    }
    Ok(())
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct VerbundEntityInputDto {
    share_bps: i64,
    gemeiner_wert_cents: i64,
    vw_1_to_4_non_young_cents: i64,
    junges_vw_cents: i64,
    finanzmittel_non_young_cents: i64,
    junge_fm_cents: i64,
    altersvorsorge_cents: i64,
    altersvorsorge_schulden_cents: i64,
    schulden_cents: i64,
    schulden_3y_avg_cents: i64,
}

impl VerbundEntityInputDto {
    const fn zero() -> Self {
        Self {
            share_bps: 0,
            gemeiner_wert_cents: 0,
            vw_1_to_4_non_young_cents: 0,
            junges_vw_cents: 0,
            finanzmittel_non_young_cents: 0,
            junge_fm_cents: 0,
            altersvorsorge_cents: 0,
            altersvorsorge_schulden_cents: 0,
            schulden_cents: 0,
            schulden_3y_avg_cents: 0,
        }
    }
}

impl From<VerbundEntityInputDto> for VerbundEntityInput {
    fn from(d: VerbundEntityInputDto) -> Self {
        Self {
            share_bps: d.share_bps,
            gemeiner_wert_cents: d.gemeiner_wert_cents,
            vw_1_to_4_non_young_cents: d.vw_1_to_4_non_young_cents,
            junges_vw_cents: d.junges_vw_cents,
            finanzmittel_non_young_cents: d.finanzmittel_non_young_cents,
            junge_fm_cents: d.junge_fm_cents,
            altersvorsorge_cents: d.altersvorsorge_cents,
            altersvorsorge_schulden_cents: d.altersvorsorge_schulden_cents,
            schulden_cents: d.schulden_cents,
            schulden_3y_avg_cents: d.schulden_3y_avg_cents,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct Verbund13b9InputDto {
    entities: Vec<VerbundEntityInputDto>,
    intercompany_loan_cents: i64,
    intercompany_common_share_bps: i64,
}

impl TryFrom<Verbund13b9InputDto> for Verbund13b9Input {
    type Error = String;
    fn try_from(d: Verbund13b9InputDto) -> Result<Self, String> {
        if d.entities.is_empty() || d.entities.len() > 4 {
            return Err(format!(
                "Verbund13b9Input.entities must contain 1..=4 items, got {}",
                d.entities.len()
            ));
        }
        let z = VerbundEntityInput::from(VerbundEntityInputDto::zero());
        let mut arr = [z; 4];
        for (i, item) in d.entities.into_iter().enumerate() {
            arr[i] = item.into();
        }
        Ok(Self {
            entities: arr,
            intercompany_loan_cents: d.intercompany_loan_cents,
            intercompany_common_share_bps: d.intercompany_common_share_bps,
        })
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct Verbund13b9OutputDto {
    gemeiner_wert_cents: i64,
    vw_1_to_4_non_young_cents: i64,
    junges_vw_cents: i64,
    finanzmittel_non_young_cents: i64,
    junge_fm_cents: i64,
    altersvorsorge_cents: i64,
    altersvorsorge_schulden_cents: i64,
    schulden_cents: i64,
    schulden_3y_avg_cents: i64,
    eliminated_loan_cents: i64,
}

impl From<Verbund13b9Output> for Verbund13b9OutputDto {
    fn from(o: Verbund13b9Output) -> Self {
        Self {
            gemeiner_wert_cents: o.gemeiner_wert_cents,
            vw_1_to_4_non_young_cents: o.vw_1_to_4_non_young_cents,
            junges_vw_cents: o.junges_vw_cents,
            finanzmittel_non_young_cents: o.finanzmittel_non_young_cents,
            junge_fm_cents: o.junge_fm_cents,
            altersvorsorge_cents: o.altersvorsorge_cents,
            altersvorsorge_schulden_cents: o.altersvorsorge_schulden_cents,
            schulden_cents: o.schulden_cents,
            schulden_3y_avg_cents: o.schulden_3y_avg_cents,
            eliminated_loan_cents: o.eliminated_loan_cents,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct ErbStGInputDto {
    gemeiner_wert_cents: i64,
    vw_1_to_4_non_young_cents: i64,
    junges_vw_cents: i64,
    finanzmittel_non_young_cents: i64,
    junge_fm_cents: i64,
    altersvorsorge_cents: i64,
    altersvorsorge_schulden_cents: i64,
    schulden_cents: i64,
    schulden_3y_avg_cents: i64,
    ninety_pct_mode: i64,
    hauptzweck_kleene: i64,
    optionsverschonung: bool,
    vorweg_pct_bps: i64,
    vorweg_practice_kleene: i64,
    use_28a_erlass: bool,
    steuerklasse: i64,
    personal_exemption_kind: i64,
    non_business_net_cents: i64,
    acquirer_existing_non_beg_cents: i64,
    prior_10y_beg_cents: i64,
    prior_10y_total_cents: i64,
    prior_10y_actual_tax_cents: i64,
    reform_scenario: i64,
}

impl From<ErbStGInputDto> for ErbStGInput {
    fn from(d: ErbStGInputDto) -> Self {
        Self {
            gemeiner_wert_cents: d.gemeiner_wert_cents,
            vw_1_to_4_non_young_cents: d.vw_1_to_4_non_young_cents,
            junges_vw_cents: d.junges_vw_cents,
            finanzmittel_non_young_cents: d.finanzmittel_non_young_cents,
            junge_fm_cents: d.junge_fm_cents,
            altersvorsorge_cents: d.altersvorsorge_cents,
            altersvorsorge_schulden_cents: d.altersvorsorge_schulden_cents,
            schulden_cents: d.schulden_cents,
            schulden_3y_avg_cents: d.schulden_3y_avg_cents,
            ninety_pct_mode: d.ninety_pct_mode,
            hauptzweck_kleene: d.hauptzweck_kleene,
            optionsverschonung: d.optionsverschonung,
            vorweg_pct_bps: d.vorweg_pct_bps,
            vorweg_practice_kleene: d.vorweg_practice_kleene,
            use_28a_erlass: d.use_28a_erlass,
            steuerklasse: d.steuerklasse,
            personal_exemption_kind: d.personal_exemption_kind,
            non_business_net_cents: d.non_business_net_cents,
            acquirer_existing_non_beg_cents: d.acquirer_existing_non_beg_cents,
            prior_10y_beg_cents: d.prior_10y_beg_cents,
            prior_10y_total_cents: d.prior_10y_total_cents,
            prior_10y_actual_tax_cents: d.prior_10y_actual_tax_cents,
            reform_scenario: d.reform_scenario,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct ErbStGOutputDto {
    beguenstigtes_vermoegen_cents: i64,
    beg_after_vorweg_cents: i64,
    harmful_vw_cents: i64,
    verschonung_bps: i64,
    abzugsbetrag_cents: i64,
    taxable_beg_cents: i64,
    taxable_erwerb_cents: i64,
    tarif_tax_cents: i64,
    entlastung_19a_cents: i64,
    erlass_28a_cents: i64,
    final_tax_cents: i64,
    tax_low_cents: i64,
    tax_high_cents: i64,
    beg_low_cents: i64,
    beg_high_cents: i64,
    effective_tax_rate_bps: i64,
    private_benchmark_tax_cents: i64,
    tax_privilege_delta_cents: i64,
    fails_90_test: bool,
    option_20_ok: bool,
    penumbra_active: bool,
    art3_gg_privilege_witness: bool,
    is_policy_scenario_model: bool,
}

impl From<ErbStGOutput> for ErbStGOutputDto {
    fn from(o: ErbStGOutput) -> Self {
        Self {
            beguenstigtes_vermoegen_cents: o.beguenstigtes_vermoegen_cents,
            beg_after_vorweg_cents: o.beg_after_vorweg_cents,
            harmful_vw_cents: o.harmful_vw_cents,
            verschonung_bps: o.verschonung_bps,
            abzugsbetrag_cents: o.abzugsbetrag_cents,
            taxable_beg_cents: o.taxable_beg_cents,
            taxable_erwerb_cents: o.taxable_erwerb_cents,
            tarif_tax_cents: o.tarif_tax_cents,
            entlastung_19a_cents: o.entlastung_19a_cents,
            erlass_28a_cents: o.erlass_28a_cents,
            final_tax_cents: o.final_tax_cents,
            tax_low_cents: o.tax_low_cents,
            tax_high_cents: o.tax_high_cents,
            beg_low_cents: o.beg_low_cents,
            beg_high_cents: o.beg_high_cents,
            effective_tax_rate_bps: o.effective_tax_rate_bps,
            private_benchmark_tax_cents: o.private_benchmark_tax_cents,
            tax_privilege_delta_cents: o.tax_privilege_delta_cents,
            fails_90_test: o.fails_90_test,
            option_20_ok: o.option_20_ok,
            penumbra_active: o.penumbra_active,
            art3_gg_privilege_witness: o.art3_gg_privilege_witness,
            is_policy_scenario_model: o.is_policy_scenario_model,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct CliffMap2026InputDto {
    household: HouseholdInputDto,
    single_parent_24b: bool,
}

impl From<CliffMap2026InputDto> for CliffMap2026Input {
    fn from(d: CliffMap2026InputDto) -> Self {
        Self {
            household: d.household.into(),
            single_parent_24b: d.single_parent_24b,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct CliffMap2026OutputDto {
    entlastung_24b_annual_cents: i64,
    zve_eur: i64,
    annual_est_eur: i64,
    monthly_est_cents: i64,
    solz_threshold_cents: i64,
    annual_solz_cents: i64,
    monthly_solz_cents: i64,
    solz_in_milderungszone: bool,
    monthly_social_sec_cents: i64,
    kindergeld_cents: i64,
    sgb2_freibetrag_cents: i64,
    sgb2_countable_cents: i64,
    wogg_eligible_rent_cents: i64,
    wogg_countable_cents: i64,
    wogg_low_cents: i64,
    wogg_high_cents: i64,
    wogg_cents: i64,
    kiz_cents: i64,
    sgb2_cents: i64,
    net_disposable_cents: i64,
    kiz_eligible: bool,
    kiz_low_cents: i64,
    kiz_high_cents: i64,
    sgb2_low_cents: i64,
    sgb2_high_cents: i64,
    net_low_cents: i64,
    net_high_cents: i64,
    kiz_eligible_low: bool,
    kiz_eligible_high: bool,
}

impl From<CliffMap2026Output> for CliffMap2026OutputDto {
    fn from(o: CliffMap2026Output) -> Self {
        Self {
            entlastung_24b_annual_cents: o.entlastung_24b_annual_cents,
            zve_eur: o.zve_eur,
            annual_est_eur: o.annual_est_eur,
            monthly_est_cents: o.monthly_est_cents,
            solz_threshold_cents: o.solz_threshold_cents,
            annual_solz_cents: o.annual_solz_cents,
            monthly_solz_cents: o.monthly_solz_cents,
            solz_in_milderungszone: o.solz_in_milderungszone,
            monthly_social_sec_cents: o.monthly_social_sec_cents,
            kindergeld_cents: o.kindergeld_cents,
            sgb2_freibetrag_cents: o.sgb2_freibetrag_cents,
            sgb2_countable_cents: o.sgb2_countable_cents,
            wogg_eligible_rent_cents: o.wogg_eligible_rent_cents,
            wogg_countable_cents: o.wogg_countable_cents,
            wogg_low_cents: o.wogg_low_cents,
            wogg_high_cents: o.wogg_high_cents,
            wogg_cents: o.wogg_cents,
            kiz_cents: o.kiz_cents,
            sgb2_cents: o.sgb2_cents,
            net_disposable_cents: o.net_disposable_cents,
            kiz_eligible: o.kiz_eligible,
            kiz_low_cents: o.kiz_low_cents,
            kiz_high_cents: o.kiz_high_cents,
            sgb2_low_cents: o.sgb2_low_cents,
            sgb2_high_cents: o.sgb2_high_cents,
            net_low_cents: o.net_low_cents,
            net_high_cents: o.net_high_cents,
            kiz_eligible_low: o.kiz_eligible_low,
            kiz_eligible_high: o.kiz_eligible_high,
        }
    }
}

#[derive(Debug, Clone, Deserialize)]
#[serde(deny_unknown_fields)]
struct ErbStGCliffScanInputDto {
    base_input: ErbStGInputDto,
    sweep_field: String,
    start_cents: i64,
    step_cents: i64,
    steps: usize,
}

#[derive(Debug, Clone, Serialize)]
struct ErbStGScanPointDto {
    param_cents: i64,
    beguenstigtes_vermoegen_cents: i64,
    verschonung_bps: i64,
    final_tax_cents: i64,
    effective_tax_rate_bps: i64,
    fails_90_test: bool,
    option_20_ok: bool,
}

impl From<ErbStGScanPoint> for ErbStGScanPointDto {
    fn from(p: ErbStGScanPoint) -> Self {
        Self {
            param_cents: p.param_cents,
            beguenstigtes_vermoegen_cents: p.beguenstigtes_vermoegen_cents,
            verschonung_bps: p.verschonung_bps,
            final_tax_cents: p.final_tax_cents,
            effective_tax_rate_bps: p.effective_tax_rate_bps,
            fails_90_test: p.fails_90_test,
            option_20_ok: p.option_20_ok,
        }
    }
}

#[derive(Debug, Clone, Serialize)]
struct ErbStGCliffEventDto {
    prev_param_cents: i64,
    param_cents: i64,
    prev_tax_cents: i64,
    tax_cents: i64,
    delta_tax_cents: i64,
    step_cents: i64,
    marginal_rate_bps: i64,
}

impl From<ErbStGCliffEvent> for ErbStGCliffEventDto {
    fn from(c: ErbStGCliffEvent) -> Self {
        Self {
            prev_param_cents: c.prev_param_cents,
            param_cents: c.param_cents,
            prev_tax_cents: c.prev_tax_cents,
            tax_cents: c.tax_cents,
            delta_tax_cents: c.delta_tax_cents,
            step_cents: c.step_cents,
            marginal_rate_bps: c.marginal_rate_bps,
        }
    }
}

#[derive(Debug, Clone, Serialize)]
struct ErbStGCliffScanResponseDto {
    sweep_field: String,
    start_cents: i64,
    step_cents: i64,
    point_count: usize,
    cliff_count: usize,
    cliffs: Vec<ErbStGCliffEventDto>,
    points: Vec<ErbStGScanPointDto>,
}

fn eval_scan_erbstg_cliff(dto: ErbStGCliffScanInputDto) -> Result<ErbStGCliffScanResponseDto, String> {
    let field = match dto.sweep_field.as_str() {
        "gemeiner_wert_cents" => ErbStGSweepField::GemeinerWertCents,
        "finanzmittel_non_young_cents" => ErbStGSweepField::FinanzmittelNonYoungCents,
        "vw_1_to_4_non_young_cents" => ErbStGSweepField::Vw1To4NonYoungCents,
        other => return Err(format!("unsupported sweep_field '{other}'")),
    };
    if dto.start_cents < 0 {
        return Err("start_cents must be >= 0".to_string());
    }
    if dto.step_cents < 1 {
        return Err("step_cents must be >= 1".to_string());
    }
    if dto.steps < 2 || dto.steps > 1000 {
        return Err("steps must be in 2..=1000".to_string());
    }

    let zero_pt = ErbStGScanPoint {
        param_cents: 0,
        beguenstigtes_vermoegen_cents: 0,
        verschonung_bps: 0,
        final_tax_cents: 0,
        effective_tax_rate_bps: 0,
        fails_90_test: false,
        option_20_ok: false,
    };
    let zero_cl = ErbStGCliffEvent {
        prev_param_cents: 0,
        param_cents: 0,
        prev_tax_cents: 0,
        tax_cents: 0,
        delta_tax_cents: 0,
        step_cents: 0,
        marginal_rate_bps: 0,
    };
    let mut pt_buf = vec![zero_pt; dto.steps];
    let mut cl_buf = vec![zero_cl; dto.steps];
    let (pt_n, cl_n) = scan_erbstg_cliff_2026(
        dto.base_input.into(),
        field,
        dto.start_cents,
        dto.step_cents,
        dto.steps,
        &mut pt_buf,
        &mut cl_buf,
    );

    Ok(ErbStGCliffScanResponseDto {
        sweep_field: dto.sweep_field,
        start_cents: dto.start_cents,
        step_cents: dto.step_cents,
        point_count: pt_n,
        cliff_count: cl_n,
        cliffs: cl_buf[..cl_n].iter().copied().map(Into::into).collect(),
        points: pt_buf[..pt_n].iter().copied().map(Into::into).collect(),
    })
}

#[derive(Debug, Deserialize)]
struct FixtureB2File {
    #[serde(default)]
    fixture_count: usize,
    fixtures: Vec<FixtureB2>,
}

#[derive(Debug, Deserialize)]
struct FixtureB2 {
    id: String,
    tool: String,
    description: String,
    input: Value,
    expected: Value,
}

fn run_fixtures_b2(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureB2File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.fixture_count != 0 && file.fixture_count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header fixture_count {} != actual {}",
            file.fixture_count, total
        ));
    }
    let mut passed = 0usize;
    println!("Running {} fixtures for Banger #2", total);

    for f in &file.fixtures {
        let ok = match f.tool.as_str() {
            "eval_erbstg_2026" => {
                let inp: ErbStGInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad ErbStG input: {e}", f.id))?;
                let exp: ErbStGOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad ErbStG expected: {e}", f.id))?;
                let got: ErbStGOutputDto = eval_erbstg_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            "eval_verbund_13b9" => {
                let inp: Verbund13b9InputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad Verbund13b9 input: {e}", f.id))?;
                let exp: Verbund13b9OutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad Verbund13b9 expected: {e}", f.id))?;
                let core_in: Verbund13b9Input = inp.try_into()?;
                let got: Verbund13b9OutputDto = eval_verbund_13b9(core_in).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            "eval_cliffmap_2026" => {
                let inp: CliffMap2026InputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad CliffMap2026 input: {e}", f.id))?;
                let exp: CliffMap2026OutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad CliffMap2026 expected: {e}", f.id))?;
                let got: CliffMap2026OutputDto = eval_cliffmap_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            other => {
                eprintln!("FAIL {}: unknown tool '{other}'", f.id);
                false
            }
        };

        if ok {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_batch_b2_erbstg() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(256);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = ErbStGInput {
            gemeiner_wert_cents: parse_i64_tok(&mut it, "gemeiner_wert_cents", trimmed)?,
            vw_1_to_4_non_young_cents: parse_i64_tok(&mut it, "vw_1_to_4_non_young_cents", trimmed)?,
            junges_vw_cents: parse_i64_tok(&mut it, "junges_vw_cents", trimmed)?,
            finanzmittel_non_young_cents: parse_i64_tok(
                &mut it,
                "finanzmittel_non_young_cents",
                trimmed,
            )?,
            junge_fm_cents: parse_i64_tok(&mut it, "junge_fm_cents", trimmed)?,
            altersvorsorge_cents: parse_i64_tok(&mut it, "altersvorsorge_cents", trimmed)?,
            altersvorsorge_schulden_cents: parse_i64_tok(
                &mut it,
                "altersvorsorge_schulden_cents",
                trimmed,
            )?,
            schulden_cents: parse_i64_tok(&mut it, "schulden_cents", trimmed)?,
            schulden_3y_avg_cents: parse_i64_tok(&mut it, "schulden_3y_avg_cents", trimmed)?,
            ninety_pct_mode: parse_i64_tok(&mut it, "ninety_pct_mode", trimmed)?,
            hauptzweck_kleene: parse_i64_tok(&mut it, "hauptzweck_kleene", trimmed)?,
            optionsverschonung: parse_bool_01(next_batch_tok(
                &mut it,
                "optionsverschonung",
                trimmed,
            )?)?,
            vorweg_pct_bps: parse_i64_tok(&mut it, "vorweg_pct_bps", trimmed)?,
            vorweg_practice_kleene: parse_i64_tok(&mut it, "vorweg_practice_kleene", trimmed)?,
            use_28a_erlass: parse_bool_01(next_batch_tok(&mut it, "use_28a_erlass", trimmed)?)?,
            steuerklasse: parse_i64_tok(&mut it, "steuerklasse", trimmed)?,
            personal_exemption_kind: parse_i64_tok(&mut it, "personal_exemption_kind", trimmed)?,
            non_business_net_cents: parse_i64_tok(&mut it, "non_business_net_cents", trimmed)?,
            acquirer_existing_non_beg_cents: parse_i64_tok(
                &mut it,
                "acquirer_existing_non_beg_cents",
                trimmed,
            )?,
            prior_10y_beg_cents: parse_i64_tok(&mut it, "prior_10y_beg_cents", trimmed)?,
            prior_10y_total_cents: parse_i64_tok(&mut it, "prior_10y_total_cents", trimmed)?,
            prior_10y_actual_tax_cents: parse_i64_tok(
                &mut it,
                "prior_10y_actual_tax_cents",
                trimmed,
            )?,
            reform_scenario: parse_i64_tok(&mut it, "reform_scenario", trimmed)?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = eval_erbstg_2026(input);
        writeln!(
            writer,
            "ERBSTG {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            out.beguenstigtes_vermoegen_cents,
            out.beg_after_vorweg_cents,
            out.harmful_vw_cents,
            out.verschonung_bps,
            out.abzugsbetrag_cents,
            out.taxable_beg_cents,
            out.taxable_erwerb_cents,
            out.tarif_tax_cents,
            out.entlastung_19a_cents,
            out.erlass_28a_cents,
            out.final_tax_cents,
            out.tax_low_cents,
            out.tax_high_cents,
            out.beg_low_cents,
            out.beg_high_cents,
            out.effective_tax_rate_bps,
            out.private_benchmark_tax_cents,
            out.tax_privilege_delta_cents,
            bool_to_01(out.fails_90_test),
            bool_to_01(out.option_20_ok),
            bool_to_01(out.penumbra_active),
            bool_to_01(out.art3_gg_privilege_witness),
            bool_to_01(out.is_policy_scenario_model),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_b2_cliffmap() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(256);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let household = HouseholdInput2026 {
            monthly_gross_cents: parse_i64_tok(&mut it, "monthly_gross_cents", trimmed)?,
            adults: parse_i64_tok(&mut it, "adults", trimmed)?,
            children_0_5: parse_i64_tok(&mut it, "children_0_5", trimmed)?,
            children_6_13: parse_i64_tok(&mut it, "children_6_13", trimmed)?,
            children_14_17: parse_i64_tok(&mut it, "children_14_17", trimmed)?,
            mietenstufe: parse_i64_tok(&mut it, "mietenstufe", trimmed)?,
            actual_cold_rent_cents: parse_i64_tok(&mut it, "actual_cold_rent_cents", trimmed)?,
            heating_cents: parse_i64_tok(&mut it, "heating_cents", trimmed)?,
            social_sec_bps: parse_i64_tok(&mut it, "social_sec_bps", trimmed)?,
            kiz_max_per_child_cents: parse_i64_tok(&mut it, "kiz_max_per_child_cents", trimmed)?,
            parent_housing_share_bps: parse_i64_tok(&mut it, "parent_housing_share_bps", trimmed)?,
            pays_kv: parse_bool_01(next_batch_tok(&mut it, "pays_kv", trimmed)?)?,
            pays_rv: parse_bool_01(next_batch_tok(&mut it, "pays_rv", trimmed)?)?,
            wogg_21_3_abuse_penumbra: parse_i64_tok(
                &mut it,
                "wogg_21_3_abuse_penumbra",
                trimmed,
            )?,
        };
        let single_parent_24b =
            parse_bool_01(next_batch_tok(&mut it, "single_parent_24b", trimmed)?)?;
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = eval_cliffmap_2026(CliffMap2026Input {
            household,
            single_parent_24b,
        });
        writeln!(
            writer,
            "CLIFFMAP {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            out.entlastung_24b_annual_cents,
            out.zve_eur,
            out.annual_est_eur,
            out.monthly_est_cents,
            out.solz_threshold_cents,
            out.annual_solz_cents,
            out.monthly_solz_cents,
            bool_to_01(out.solz_in_milderungszone),
            out.monthly_social_sec_cents,
            out.kindergeld_cents,
            out.sgb2_freibetrag_cents,
            out.sgb2_countable_cents,
            out.wogg_eligible_rent_cents,
            out.wogg_countable_cents,
            out.wogg_low_cents,
            out.wogg_high_cents,
            out.wogg_cents,
            out.kiz_cents,
            out.sgb2_cents,
            out.net_disposable_cents,
            bool_to_01(out.kiz_eligible),
            out.kiz_low_cents,
            out.kiz_high_cents,
            out.sgb2_low_cents,
            out.sgb2_high_cents,
            out.net_low_cents,
            out.net_high_cents,
            bool_to_01(out.kiz_eligible_low),
            bool_to_01(out.kiz_eligible_high),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn read_json_arg_or_stdin(arg: Option<&String>) -> Result<String, String> {
    match arg.map(String::as_str) {
        None | Some("-") => {
            let mut buf = String::new();
            io::Read::read_to_string(&mut io::stdin(), &mut buf)
                .map_err(|e| format!("stdin read error: {e}"))?;
            Ok(buf)
        }
        Some(s) => Ok(s.to_string()),
    }
}

fn unwrap_input_json<T: serde::de::DeserializeOwned>(raw: &str, label: &str) -> Result<T, String> {
    let val: Value =
        serde_json::from_str(raw).map_err(|e| format!("invalid {label} JSON: {e}"))?;
    let target = val.get("input").unwrap_or(&val);
    serde_json::from_value(target.clone()).map_err(|e| format!("invalid {label}: {e}"))
}

fn run_eval_erbstg_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: ErbStGInputDto = unwrap_input_json(&raw, "ErbStGInput")?;
    let out: ErbStGOutputDto = eval_erbstg_2026(dto.into()).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_eval_verbund_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: Verbund13b9InputDto = unwrap_input_json(&raw, "Verbund13b9Input")?;
    let core_in: Verbund13b9Input = dto.try_into()?;
    let out: Verbund13b9OutputDto = eval_verbund_13b9(core_in).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_eval_cliffmap_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: CliffMap2026InputDto = unwrap_input_json(&raw, "CliffMap2026Input")?;
    let out: CliffMap2026OutputDto = eval_cliffmap_2026(dto.into()).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_scan_erbstg_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: ErbStGCliffScanInputDto = unwrap_input_json(&raw, "ErbStGCliffScanInput")?;
    let resp = eval_scan_erbstg_cliff(dto)?;
    let encoded = serde_json::to_string(&resp).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct CorpEBilanzInputDto {
    is_ug_5a: bool,
    stammkapital_cents: i64,
    total_equity_cents: i64,
    free_revenue_reserves_cents: i64,
    retained_earnings_cents: i64,
    net_income_cents: i64,
    planned_dividend_cents: i64,
    self_created_intangibles_cents: i64,
    dtl_for_intangibles_cents: i64,
    dta_total_cents: i64,
    dtl_total_cents: i64,
    plan_assets_excess_246_cents: i64,
    dtl_for_plan_assets_cents: i64,
    has_bgav_291: bool,
    vollwertig_counterclaim_kleene: i64,
    total_assets_insolvency_cents: i64,
    total_liabilities_cents: i64,
    subordinated_shareholder_loans_39_2_cents: i64,
    fortfuehrungsprognose_12m_kleene: i64,
    liquidity_gap_bps: i64,
    liquidity_gap_days: i64,
    drohende_zu_18: bool,
    umwstg_22_fmv_cents: i64,
    umwstg_22_costs_cents: i64,
    umwstg_22_book_cents: i64,
    umwstg_22_elapsed_years: i64,
}

impl From<CorpEBilanzInputDto> for CorpEBilanzInput {
    fn from(d: CorpEBilanzInputDto) -> Self {
        Self {
            is_ug_5a: d.is_ug_5a,
            stammkapital_cents: d.stammkapital_cents,
            total_equity_cents: d.total_equity_cents,
            free_revenue_reserves_cents: d.free_revenue_reserves_cents,
            retained_earnings_cents: d.retained_earnings_cents,
            net_income_cents: d.net_income_cents,
            planned_dividend_cents: d.planned_dividend_cents,
            self_created_intangibles_cents: d.self_created_intangibles_cents,
            dtl_for_intangibles_cents: d.dtl_for_intangibles_cents,
            dta_total_cents: d.dta_total_cents,
            dtl_total_cents: d.dtl_total_cents,
            plan_assets_excess_246_cents: d.plan_assets_excess_246_cents,
            dtl_for_plan_assets_cents: d.dtl_for_plan_assets_cents,
            has_bgav_291: d.has_bgav_291,
            vollwertig_counterclaim_kleene: d.vollwertig_counterclaim_kleene,
            total_assets_insolvency_cents: d.total_assets_insolvency_cents,
            total_liabilities_cents: d.total_liabilities_cents,
            subordinated_shareholder_loans_39_2_cents: d.subordinated_shareholder_loans_39_2_cents,
            fortfuehrungsprognose_12m_kleene: d.fortfuehrungsprognose_12m_kleene,
            liquidity_gap_bps: d.liquidity_gap_bps,
            liquidity_gap_days: d.liquidity_gap_days,
            drohende_zu_18: d.drohende_zu_18,
            umwstg_22_fmv_cents: d.umwstg_22_fmv_cents,
            umwstg_22_costs_cents: d.umwstg_22_costs_cents,
            umwstg_22_book_cents: d.umwstg_22_book_cents,
            umwstg_22_elapsed_years: d.umwstg_22_elapsed_years,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct CorpEBilanzOutputDto {
    ug_mandatory_reserve_5a_cents: i64,
    blocked_268_8_cents: i64,
    available_pool_268_8_cents: i64,
    max_dividend_268_8_cents: i64,
    max_dividend_30_low_cents: i64,
    max_dividend_30_high_cents: i64,
    max_legal_dividend_low_cents: i64,
    max_legal_dividend_high_cents: i64,
    planned_dividend_legal_low: bool,
    planned_dividend_legal_high: bool,
    loss_half_capital_49_3: bool,
    ug_meeting_5a_4: bool,
    overindebted_balance_19: bool,
    insolvency_17_illiquid: bool,
    insolvency_19_low: bool,
    insolvency_19_high: bool,
    filing_deadline_days_min: i64,
    filing_deadline_days_max: i64,
    umwstg_22_einbringungsgewinn_1_cents: i64,
    penumbra_active: bool,
}

impl From<CorpEBilanzOutput> for CorpEBilanzOutputDto {
    fn from(o: CorpEBilanzOutput) -> Self {
        Self {
            ug_mandatory_reserve_5a_cents: o.ug_mandatory_reserve_5a_cents,
            blocked_268_8_cents: o.blocked_268_8_cents,
            available_pool_268_8_cents: o.available_pool_268_8_cents,
            max_dividend_268_8_cents: o.max_dividend_268_8_cents,
            max_dividend_30_low_cents: o.max_dividend_30_low_cents,
            max_dividend_30_high_cents: o.max_dividend_30_high_cents,
            max_legal_dividend_low_cents: o.max_legal_dividend_low_cents,
            max_legal_dividend_high_cents: o.max_legal_dividend_high_cents,
            planned_dividend_legal_low: o.planned_dividend_legal_low,
            planned_dividend_legal_high: o.planned_dividend_legal_high,
            loss_half_capital_49_3: o.loss_half_capital_49_3,
            ug_meeting_5a_4: o.ug_meeting_5a_4,
            overindebted_balance_19: o.overindebted_balance_19,
            insolvency_17_illiquid: o.insolvency_17_illiquid,
            insolvency_19_low: o.insolvency_19_low,
            insolvency_19_high: o.insolvency_19_high,
            filing_deadline_days_min: o.filing_deadline_days_min,
            filing_deadline_days_max: o.filing_deadline_days_max,
            umwstg_22_einbringungsgewinn_1_cents: o.umwstg_22_einbringungsgewinn_1_cents,
            penumbra_active: o.penumbra_active,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct XJustizRepInputDto {
    clause_text: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct XJustizRepOutputDto {
    status: String,
    authority_mode: String,
    exempt_181: String,
    abstain_reason: String,
    matched_rule_id: String,
}

impl From<XJustizRepOutput> for XJustizRepOutputDto {
    fn from(o: XJustizRepOutput) -> Self {
        Self {
            status: o.status,
            authority_mode: o.authority_mode,
            exempt_181: o.exempt_181,
            abstain_reason: o.abstain_reason,
            matched_rule_id: o.matched_rule_id,
        }
    }
}

fn run_eval_ebilanz_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: CorpEBilanzInputDto = unwrap_input_json(&raw, "CorpEBilanzInput")?;
    let out: CorpEBilanzOutputDto = eval_corp_ebilanz_2026(dto.into()).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_parse_xjustiz_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: XJustizRepInputDto = unwrap_input_json(&raw, "XJustizRepInput")?;
    let out: XJustizRepOutputDto = parse_xjustiz_rep_clause(&dto.clause_text).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_fixtures_b3(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureB2File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.fixture_count != 0 && file.fixture_count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header fixture_count {} != actual {}",
            file.fixture_count, total
        ));
    }
    let mut passed = 0usize;
    println!("Running {} fixtures for Banger #3", total);

    for f in &file.fixtures {
        let ok = match f.tool.as_str() {
            "eval_corp_ebilanz_2026" => {
                let inp: CorpEBilanzInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad CorpEBilanz input: {e}", f.id))?;
                let exp: CorpEBilanzOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad CorpEBilanz expected: {e}", f.id))?;
                let got: CorpEBilanzOutputDto = eval_corp_ebilanz_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            "parse_xjustiz_rep_clause" => {
                let inp: XJustizRepInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad XJustizRep input: {e}", f.id))?;
                let exp: XJustizRepOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad XJustizRep expected: {e}", f.id))?;
                let got: XJustizRepOutputDto = parse_xjustiz_rep_clause(&inp.clause_text).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            other => {
                eprintln!("FAIL {}: unknown tool '{other}'", f.id);
                false
            }
        };

        if ok {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_batch_b3_ebilanz() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = CorpEBilanzInput {
            is_ug_5a: parse_bool_01(next_batch_tok(&mut it, "is_ug_5a", trimmed)?)?,
            stammkapital_cents: parse_i64_tok(&mut it, "stammkapital_cents", trimmed)?,
            total_equity_cents: parse_i64_tok(&mut it, "total_equity_cents", trimmed)?,
            free_revenue_reserves_cents: parse_i64_tok(
                &mut it,
                "free_revenue_reserves_cents",
                trimmed,
            )?,
            retained_earnings_cents: parse_i64_tok(&mut it, "retained_earnings_cents", trimmed)?,
            net_income_cents: parse_i64_tok(&mut it, "net_income_cents", trimmed)?,
            planned_dividend_cents: parse_i64_tok(&mut it, "planned_dividend_cents", trimmed)?,
            self_created_intangibles_cents: parse_i64_tok(
                &mut it,
                "self_created_intangibles_cents",
                trimmed,
            )?,
            dtl_for_intangibles_cents: parse_i64_tok(
                &mut it,
                "dtl_for_intangibles_cents",
                trimmed,
            )?,
            dta_total_cents: parse_i64_tok(&mut it, "dta_total_cents", trimmed)?,
            dtl_total_cents: parse_i64_tok(&mut it, "dtl_total_cents", trimmed)?,
            plan_assets_excess_246_cents: parse_i64_tok(
                &mut it,
                "plan_assets_excess_246_cents",
                trimmed,
            )?,
            dtl_for_plan_assets_cents: parse_i64_tok(
                &mut it,
                "dtl_for_plan_assets_cents",
                trimmed,
            )?,
            has_bgav_291: parse_bool_01(next_batch_tok(&mut it, "has_bgav_291", trimmed)?)?,
            vollwertig_counterclaim_kleene: parse_i64_tok(
                &mut it,
                "vollwertig_counterclaim_kleene",
                trimmed,
            )?,
            total_assets_insolvency_cents: parse_i64_tok(
                &mut it,
                "total_assets_insolvency_cents",
                trimmed,
            )?,
            total_liabilities_cents: parse_i64_tok(&mut it, "total_liabilities_cents", trimmed)?,
            subordinated_shareholder_loans_39_2_cents: parse_i64_tok(
                &mut it,
                "subordinated_shareholder_loans_39_2_cents",
                trimmed,
            )?,
            fortfuehrungsprognose_12m_kleene: parse_i64_tok(
                &mut it,
                "fortfuehrungsprognose_12m_kleene",
                trimmed,
            )?,
            liquidity_gap_bps: parse_i64_tok(&mut it, "liquidity_gap_bps", trimmed)?,
            liquidity_gap_days: parse_i64_tok(&mut it, "liquidity_gap_days", trimmed)?,
            drohende_zu_18: parse_bool_01(next_batch_tok(&mut it, "drohende_zu_18", trimmed)?)?,
            umwstg_22_fmv_cents: parse_i64_tok(&mut it, "umwstg_22_fmv_cents", trimmed)?,
            umwstg_22_costs_cents: parse_i64_tok(&mut it, "umwstg_22_costs_cents", trimmed)?,
            umwstg_22_book_cents: parse_i64_tok(&mut it, "umwstg_22_book_cents", trimmed)?,
            umwstg_22_elapsed_years: parse_i64_tok(&mut it, "umwstg_22_elapsed_years", trimmed)?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = eval_corp_ebilanz_2026(input);
        writeln!(
            writer,
            "CORP {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            out.ug_mandatory_reserve_5a_cents,
            out.blocked_268_8_cents,
            out.available_pool_268_8_cents,
            out.max_dividend_268_8_cents,
            out.max_dividend_30_low_cents,
            out.max_dividend_30_high_cents,
            out.max_legal_dividend_low_cents,
            out.max_legal_dividend_high_cents,
            bool_to_01(out.planned_dividend_legal_low),
            bool_to_01(out.planned_dividend_legal_high),
            bool_to_01(out.loss_half_capital_49_3),
            bool_to_01(out.ug_meeting_5a_4),
            bool_to_01(out.overindebted_balance_19),
            bool_to_01(out.insolvency_17_illiquid),
            bool_to_01(out.insolvency_19_low),
            bool_to_01(out.insolvency_19_high),
            out.filing_deadline_days_min,
            out.filing_deadline_days_max,
            out.umwstg_22_einbringungsgewinn_1_cents,
            bool_to_01(out.penumbra_active),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_b3_xjustiz() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let clause = line.trim_end_matches(&['\r', '\n'][..]);
        let out = parse_xjustiz_rep_clause(clause);
        let abstain_reason = if out.abstain_reason.is_empty() {
            "NONE"
        } else {
            out.abstain_reason.as_str()
        };
        let matched_rule_id = if out.matched_rule_id.is_empty() {
            "NONE"
        } else {
            out.matched_rule_id.as_str()
        };
        writeln!(
            writer,
            "XJUSTIZ {}|{}|{}|{}|{}",
            out.status, out.authority_mode, out.exempt_181, abstain_reason, matched_rule_id
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct WaterfallSeriesInputDto {
    shares: i64,
    invested_cents: i64,
    pref_multiple_bps: i64,
    seniority_rank: i64,
    pref_kind: i64,
    cap_multiple_bps: i64,
    anti_dilution_kind: i64,
    issue_price_cents: i64,
}

impl From<WaterfallSeriesInputDto> for WaterfallSeriesInput {
    fn from(d: WaterfallSeriesInputDto) -> Self {
        Self {
            shares: d.shares,
            invested_cents: d.invested_cents,
            pref_multiple_bps: d.pref_multiple_bps,
            seniority_rank: d.seniority_rank,
            pref_kind: d.pref_kind,
            cap_multiple_bps: d.cap_multiple_bps,
            anti_dilution_kind: d.anti_dilution_kind,
            issue_price_cents: d.issue_price_cents,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct WaterfallInputDto {
    exit_proceeds_cents: i64,
    common_shares: i64,
    vsop_units: i64,
    vsop_strike_cents_per_unit: i64,
    vsop_hurdle_exit_cents: i64,
    vsop_cliff_hurdle: bool,
    vsop_cliff_bps: i64,
    down_round_active: bool,
    down_round_price_cents: i64,
    down_round_new_money_cents: i64,
    s0: WaterfallSeriesInputDto,
    s1: WaterfallSeriesInputDto,
    s2: WaterfallSeriesInputDto,
    s3: WaterfallSeriesInputDto,
}

impl From<WaterfallInputDto> for WaterfallInput {
    fn from(d: WaterfallInputDto) -> Self {
        Self {
            exit_proceeds_cents: d.exit_proceeds_cents,
            common_shares: d.common_shares,
            vsop_units: d.vsop_units,
            vsop_strike_cents_per_unit: d.vsop_strike_cents_per_unit,
            vsop_hurdle_exit_cents: d.vsop_hurdle_exit_cents,
            vsop_cliff_hurdle: d.vsop_cliff_hurdle,
            vsop_cliff_bps: d.vsop_cliff_bps,
            down_round_active: d.down_round_active,
            down_round_price_cents: d.down_round_price_cents,
            down_round_new_money_cents: d.down_round_new_money_cents,
            s0: d.s0.into(),
            s1: d.s1.into(),
            s2: d.s2.into(),
            s3: d.s3.into(),
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallOutputDto {
    selected_mask: i64,
    nash_count: i64,
    no_pure_nash: bool,
    common_payout_cents: i64,
    vsop_payout_cents: i64,
    s0_payout_cents: i64,
    s1_payout_cents: i64,
    s2_payout_cents: i64,
    s3_payout_cents: i64,
    s0_adj_shares: i64,
    s1_adj_shares: i64,
    s2_adj_shares: i64,
    s3_adj_shares: i64,
    nash_founder_min_cents: i64,
    nash_founder_max_cents: i64,
    total_distributed_cents: i64,
}

impl From<WaterfallOutput> for WaterfallOutputDto {
    fn from(o: WaterfallOutput) -> Self {
        Self {
            selected_mask: o.selected_mask,
            nash_count: o.nash_count,
            no_pure_nash: o.no_pure_nash,
            common_payout_cents: o.common_payout_cents,
            vsop_payout_cents: o.vsop_payout_cents,
            s0_payout_cents: o.s0_payout_cents,
            s1_payout_cents: o.s1_payout_cents,
            s2_payout_cents: o.s2_payout_cents,
            s3_payout_cents: o.s3_payout_cents,
            s0_adj_shares: o.s0_adj_shares,
            s1_adj_shares: o.s1_adj_shares,
            s2_adj_shares: o.s2_adj_shares,
            s3_adj_shares: o.s3_adj_shares,
            nash_founder_min_cents: o.nash_founder_min_cents,
            nash_founder_max_cents: o.nash_founder_max_cents,
            total_distributed_cents: o.total_distributed_cents,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct GmbhgGovernanceInputDto {
    resolution_kind: i64,
    eligible_shares_total: i64,
    votes_yes: i64,
    votes_no: i64,
    votes_abstain: i64,
    conflicted_yes_47_4: i64,
    conflicted_no_47_4: i64,
    conflicted_abstain_47_4: i64,
    charter_supermajority_bps: i64,
    affected_minority_no_53_4: i64,
    sha_veto_triggered: bool,
    notarized_53_3: bool,
    treuepflicht_abuse_kleene: i64,
}

impl From<GmbhgGovernanceInputDto> for GmbhgGovernanceInput {
    fn from(d: GmbhgGovernanceInputDto) -> Self {
        Self {
            resolution_kind: d.resolution_kind,
            eligible_shares_total: d.eligible_shares_total,
            votes_yes: d.votes_yes,
            votes_no: d.votes_no,
            votes_abstain: d.votes_abstain,
            conflicted_yes_47_4: d.conflicted_yes_47_4,
            conflicted_no_47_4: d.conflicted_no_47_4,
            conflicted_abstain_47_4: d.conflicted_abstain_47_4,
            charter_supermajority_bps: d.charter_supermajority_bps,
            affected_minority_no_53_4: d.affected_minority_no_53_4,
            sha_veto_triggered: d.sha_veto_triggered,
            notarized_53_3: d.notarized_53_3,
            treuepflicht_abuse_kleene: d.treuepflicht_abuse_kleene,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct GmbhgGovernanceOutputDto {
    eligible_votes_yes: i64,
    eligible_votes_no: i64,
    eligible_votes_cast: i64,
    excluded_conflicted_votes_47_4: i64,
    yes_share_bps: i64,
    required_bps: i64,
    statutory_majority_met: bool,
    unanimity_53_4_met: bool,
    notarial_form_ok: bool,
    resolution_passes_low: bool,
    resolution_passes_high: bool,
    penumbra_active: bool,
}

impl From<GmbhgGovernanceOutput> for GmbhgGovernanceOutputDto {
    fn from(o: GmbhgGovernanceOutput) -> Self {
        Self {
            eligible_votes_yes: o.eligible_votes_yes,
            eligible_votes_no: o.eligible_votes_no,
            eligible_votes_cast: o.eligible_votes_cast,
            excluded_conflicted_votes_47_4: o.excluded_conflicted_votes_47_4,
            yes_share_bps: o.yes_share_bps,
            required_bps: o.required_bps,
            statutory_majority_met: o.statutory_majority_met,
            unanimity_53_4_met: o.unanimity_53_4_met,
            notarial_form_ok: o.notarial_form_ok,
            resolution_passes_low: o.resolution_passes_low,
            resolution_passes_high: o.resolution_passes_high,
            penumbra_active: o.penumbra_active,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct WaterfallBreakpointScanInputDto {
    base_input: WaterfallInputDto,
    start_exit_cents: i64,
    end_exit_cents: i64,
    steps: i64,
    extra_critical_exits: Vec<i64>,
}

impl From<WaterfallBreakpointScanInputDto> for WaterfallBreakpointScanInput {
    fn from(d: WaterfallBreakpointScanInputDto) -> Self {
        Self {
            base_input: d.base_input.into(),
            start_exit_cents: d.start_exit_cents,
            end_exit_cents: d.end_exit_cents,
            steps: d.steps,
            extra_critical_exits: d.extra_critical_exits,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallBreakpointPointDto {
    exit_proceeds_cents: i64,
    selected_mask: i64,
    nash_count: i64,
    common_payout_cents: i64,
    nash_founder_min_cents: i64,
    nash_founder_max_cents: i64,
}

impl From<WaterfallBreakpointPoint> for WaterfallBreakpointPointDto {
    fn from(p: WaterfallBreakpointPoint) -> Self {
        Self {
            exit_proceeds_cents: p.exit_proceeds_cents,
            selected_mask: p.selected_mask,
            nash_count: p.nash_count,
            common_payout_cents: p.common_payout_cents,
            nash_founder_min_cents: p.nash_founder_min_cents,
            nash_founder_max_cents: p.nash_founder_max_cents,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallBreakpointScanOutputDto {
    points: Vec<WaterfallBreakpointPointDto>,
    non_monotonic_founder_detected: bool,
    paradox_exit_lo_cents: i64,
    paradox_exit_hi_cents: i64,
    paradox_founder_loss_cents: i64,
    multi_nash_detected: bool,
}

impl From<WaterfallBreakpointScanOutput> for WaterfallBreakpointScanOutputDto {
    fn from(o: WaterfallBreakpointScanOutput) -> Self {
        Self {
            points: o.points.into_iter().map(Into::into).collect(),
            non_monotonic_founder_detected: o.non_monotonic_founder_detected,
            paradox_exit_lo_cents: o.paradox_exit_lo_cents,
            paradox_exit_hi_cents: o.paradox_exit_hi_cents,
            paradox_founder_loss_cents: o.paradox_founder_loss_cents,
            multi_nash_detected: o.multi_nash_detected,
        }
    }
}

fn run_eval_waterfall_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: WaterfallInputDto = unwrap_input_json(&raw, "WaterfallInput")?;
    let out: WaterfallOutputDto = eval_waterfall_nash_2026(dto.into()).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_eval_gmbhg_gov_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: GmbhgGovernanceInputDto = unwrap_input_json(&raw, "GmbhgGovernanceInput")?;
    let out: GmbhgGovernanceOutputDto = eval_gmbhg_governance_2026(dto.into()).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_scan_waterfall_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_stdin(arg)?;
    let dto: WaterfallBreakpointScanInputDto =
        unwrap_input_json(&raw, "WaterfallBreakpointScanInput")?;
    let out: WaterfallBreakpointScanOutputDto = scan_waterfall_breakpoints_2026(dto.into()).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_fixtures_b4(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureB2File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.fixture_count != 0 && file.fixture_count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header fixture_count {} != actual {}",
            file.fixture_count, total
        ));
    }
    let mut passed = 0usize;
    println!("Running {} fixtures for Banger #4", total);

    for f in &file.fixtures {
        let ok = match f.tool.as_str() {
            "eval_waterfall_nash_2026" => {
                let inp: WaterfallInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad WaterfallInput: {e}", f.id))?;
                let exp: WaterfallOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad WaterfallOutput expected: {e}", f.id))?;
                let got: WaterfallOutputDto = eval_waterfall_nash_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            "eval_gmbhg_governance_2026" => {
                let inp: GmbhgGovernanceInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad GmbhgGovernanceInput: {e}", f.id))?;
                let exp: GmbhgGovernanceOutputDto = serde_json::from_value(f.expected.clone())
                    .map_err(|e| format!("FAIL {}: bad GmbhgGovernanceOutput expected: {e}", f.id))?;
                let got: GmbhgGovernanceOutputDto = eval_gmbhg_governance_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            "scan_waterfall_breakpoints_2026" => {
                let inp: WaterfallBreakpointScanInputDto = serde_json::from_value(f.input.clone())
                    .map_err(|e| format!("FAIL {}: bad WaterfallBreakpointScanInput: {e}", f.id))?;
                let exp: WaterfallBreakpointScanOutputDto =
                    serde_json::from_value(f.expected.clone()).map_err(|e| {
                        format!("FAIL {}: bad WaterfallBreakpointScanOutput expected: {e}", f.id)
                    })?;
                let got: WaterfallBreakpointScanOutputDto =
                    scan_waterfall_breakpoints_2026(inp.into()).into();
                if got == exp {
                    true
                } else {
                    eprintln!(
                        "FAIL {} ({}): mismatch\n  expected: {:?}\n  got:      {:?}",
                        f.id, f.description, exp, got
                    );
                    false
                }
            }
            other => {
                eprintln!("FAIL {}: unknown tool '{other}'", f.id);
                false
            }
        };

        if ok {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn parse_series_tokens(
    it: &mut std::str::SplitAsciiWhitespace<'_>,
    label: &str,
    trimmed: &str,
) -> Result<WaterfallSeriesInput, String> {
    Ok(WaterfallSeriesInput {
        shares: parse_i64_tok(it, &format!("{label}_shares"), trimmed)?,
        invested_cents: parse_i64_tok(it, &format!("{label}_invested_cents"), trimmed)?,
        pref_multiple_bps: parse_i64_tok(it, &format!("{label}_pref_multiple_bps"), trimmed)?,
        seniority_rank: parse_i64_tok(it, &format!("{label}_seniority_rank"), trimmed)?,
        pref_kind: parse_i64_tok(it, &format!("{label}_pref_kind"), trimmed)?,
        cap_multiple_bps: parse_i64_tok(it, &format!("{label}_cap_multiple_bps"), trimmed)?,
        anti_dilution_kind: parse_i64_tok(it, &format!("{label}_anti_dilution_kind"), trimmed)?,
        issue_price_cents: parse_i64_tok(it, &format!("{label}_issue_price_cents"), trimmed)?,
    })
}

fn run_batch_b4_waterfall() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = WaterfallInput {
            exit_proceeds_cents: parse_i64_tok(&mut it, "exit_proceeds_cents", trimmed)?,
            common_shares: parse_i64_tok(&mut it, "common_shares", trimmed)?,
            vsop_units: parse_i64_tok(&mut it, "vsop_units", trimmed)?,
            vsop_strike_cents_per_unit: parse_i64_tok(
                &mut it,
                "vsop_strike_cents_per_unit",
                trimmed,
            )?,
            vsop_hurdle_exit_cents: parse_i64_tok(&mut it, "vsop_hurdle_exit_cents", trimmed)?,
            vsop_cliff_hurdle: parse_bool_01(next_batch_tok(
                &mut it,
                "vsop_cliff_hurdle",
                trimmed,
            )?)?,
            vsop_cliff_bps: parse_i64_tok(&mut it, "vsop_cliff_bps", trimmed)?,
            down_round_active: parse_bool_01(next_batch_tok(
                &mut it,
                "down_round_active",
                trimmed,
            )?)?,
            down_round_price_cents: parse_i64_tok(&mut it, "down_round_price_cents", trimmed)?,
            down_round_new_money_cents: parse_i64_tok(
                &mut it,
                "down_round_new_money_cents",
                trimmed,
            )?,
            s0: parse_series_tokens(&mut it, "s0", trimmed)?,
            s1: parse_series_tokens(&mut it, "s1", trimmed)?,
            s2: parse_series_tokens(&mut it, "s2", trimmed)?,
            s3: parse_series_tokens(&mut it, "s3", trimmed)?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = eval_waterfall_nash_2026(input);
        writeln!(
            writer,
            "WF {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            out.selected_mask,
            out.nash_count,
            bool_to_01(out.no_pure_nash),
            out.common_payout_cents,
            out.vsop_payout_cents,
            out.s0_payout_cents,
            out.s1_payout_cents,
            out.s2_payout_cents,
            out.s3_payout_cents,
            out.s0_adj_shares,
            out.s1_adj_shares,
            out.s2_adj_shares,
            out.s3_adj_shares,
            out.nash_founder_min_cents,
            out.nash_founder_max_cents,
            out.total_distributed_cents,
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_b4_gov() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(256);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = GmbhgGovernanceInput {
            resolution_kind: parse_i64_tok(&mut it, "resolution_kind", trimmed)?,
            eligible_shares_total: parse_i64_tok(&mut it, "eligible_shares_total", trimmed)?,
            votes_yes: parse_i64_tok(&mut it, "votes_yes", trimmed)?,
            votes_no: parse_i64_tok(&mut it, "votes_no", trimmed)?,
            votes_abstain: parse_i64_tok(&mut it, "votes_abstain", trimmed)?,
            conflicted_yes_47_4: parse_i64_tok(&mut it, "conflicted_yes_47_4", trimmed)?,
            conflicted_no_47_4: parse_i64_tok(&mut it, "conflicted_no_47_4", trimmed)?,
            conflicted_abstain_47_4: parse_i64_tok(&mut it, "conflicted_abstain_47_4", trimmed)?,
            charter_supermajority_bps: parse_i64_tok(
                &mut it,
                "charter_supermajority_bps",
                trimmed,
            )?,
            affected_minority_no_53_4: parse_i64_tok(
                &mut it,
                "affected_minority_no_53_4",
                trimmed,
            )?,
            sha_veto_triggered: parse_bool_01(next_batch_tok(
                &mut it,
                "sha_veto_triggered",
                trimmed,
            )?)?,
            notarized_53_3: parse_bool_01(next_batch_tok(&mut it, "notarized_53_3", trimmed)?)?,
            treuepflicht_abuse_kleene: parse_i64_tok(
                &mut it,
                "treuepflicht_abuse_kleene",
                trimmed,
            )?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }
        let out = eval_gmbhg_governance_2026(input);
        writeln!(
            writer,
            "GOV {} {} {} {} {} {} {} {} {} {} {} {}",
            out.eligible_votes_yes,
            out.eligible_votes_no,
            out.eligible_votes_cast,
            out.excluded_conflicted_votes_47_4,
            out.yes_share_bps,
            out.required_bps,
            bool_to_01(out.statutory_majority_met),
            bool_to_01(out.unanimity_53_4_met),
            bool_to_01(out.notarial_form_ok),
            bool_to_01(out.resolution_passes_low),
            bool_to_01(out.resolution_passes_high),
            bool_to_01(out.penumbra_active),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn default_valid_to_ymd() -> i64 {
    99_991_231
}

fn default_as_of_ymd() -> i64 {
    20_261_209
}

fn default_true() -> bool {
    true
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct NormRuleDto {
    rule_id: i64,
    modality: i64,
    target_action: i64,
    priority_rank: i64,
    defeats: Vec<i64>,
    is_contested_bridge: bool,
    premise_kind: i64,
    premise_env_id: i64,
    #[serde(default)]
    beneficiary: i64,
    #[serde(default)]
    premise_burden: i64,
    #[serde(default)]
    rule_layer: i64,
    #[serde(default)]
    valid_from_ymd: i64,
    #[serde(default = "default_valid_to_ymd")]
    valid_to_ymd: i64,
}

impl From<NormRuleDto> for NormRule {
    fn from(d: NormRuleDto) -> Self {
        Self {
            rule_id: d.rule_id,
            modality: d.modality,
            target_action: d.target_action,
            priority_rank: d.priority_rank,
            defeats: d.defeats,
            is_contested_bridge: d.is_contested_bridge,
            premise_kind: d.premise_kind,
            premise_env_id: d.premise_env_id,
            beneficiary: BurdenBearer::from_i64(d.beneficiary),
            premise_burden: BurdenBearer::from_i64(d.premise_burden),
            rule_layer: RuleLayer::from_i64(d.rule_layer),
            valid_from_ymd: d.valid_from_ymd,
            valid_to_ymd: d.valid_to_ymd,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct DeonticQueryInputDto {
    rules: Vec<NormRuleDto>,
    do_action: i64,
    omit_action: i64,
    contested_dim_k: i64,
    #[serde(default)]
    epistemic_mode: i64,
    #[serde(default = "default_as_of_ymd")]
    as_of_ymd: i64,
    #[serde(default = "default_true")]
    enable_layer_b: bool,
    #[serde(default = "default_true")]
    enable_layer_c: bool,
}

impl TryFrom<DeonticQueryInputDto> for DeonticQueryInput {
    type Error = String;

    fn try_from(d: DeonticQueryInputDto) -> Result<Self, Self::Error> {
        let core_in = Self {
            rules: d.rules.into_iter().map(Into::into).collect(),
            do_action: d.do_action,
            omit_action: d.omit_action,
            contested_dim_k: d.contested_dim_k,
            epistemic_mode: EpistemicMode::from_i64(d.epistemic_mode),
            as_of_ymd: d.as_of_ymd,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
        };
        validate_deontic_input(&core_in).map_err(|e| e.to_string())?;
        Ok(core_in)
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct DeonticActionStatusDto {
    strict_obligated: bool,
    possible_obligated: bool,
    strict_permitted: bool,
    possible_permitted: bool,
    strict_forbidden: bool,
    possible_forbidden: bool,
    strict_liability: bool,
    possible_liability: bool,
    normative_deadlock_strict: bool,
    normative_deadlock_possible: bool,
}

impl From<DeonticActionStatus> for DeonticActionStatusDto {
    fn from(s: DeonticActionStatus) -> Self {
        Self {
            strict_obligated: s.strict_obligated,
            possible_obligated: s.possible_obligated,
            strict_permitted: s.strict_permitted,
            possible_permitted: s.possible_permitted,
            strict_forbidden: s.strict_forbidden,
            possible_forbidden: s.possible_forbidden,
            strict_liability: s.strict_liability,
            possible_liability: s.possible_liability,
            normative_deadlock_strict: s.normative_deadlock_strict,
            normative_deadlock_possible: s.normative_deadlock_possible,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct DeonticQueryOutputDto {
    rule_outcomes: Vec<i64>,
    do_status: DeonticActionStatusDto,
    omit_status: DeonticActionStatusDto,
    double_bind_strict: bool,
    double_bind_possible: bool,
    total_corners_count: i64,
    safe_corners_do_count: i64,
    universally_safe_do: bool,
}

impl From<DeonticQueryOutput> for DeonticQueryOutputDto {
    fn from(o: DeonticQueryOutput) -> Self {
        Self {
            rule_outcomes: o.rule_outcomes,
            do_status: o.do_status.into(),
            omit_status: o.omit_status.into(),
            double_bind_strict: o.double_bind_strict,
            double_bind_possible: o.double_bind_possible,
            total_corners_count: o.total_corners_count,
            safe_corners_do_count: o.safe_corners_do_count,
            universally_safe_do: o.universally_safe_do,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct PrecedentCaseDto {
    case_id: i64,
    pro_mask: i64,
    con_mask: i64,
    verdict: i64,
}

impl From<PrecedentCaseDto> for PrecedentCase {
    fn from(d: PrecedentCaseDto) -> Self {
        Self {
            case_id: d.case_id,
            pro_mask: d.pro_mask,
            con_mask: d.con_mask,
            verdict: d.verdict,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct HortyQueryInputDto {
    cases: Vec<PrecedentCaseDto>,
    query_pro_mask: i64,
    query_con_mask: i64,
}

impl TryFrom<HortyQueryInputDto> for HortyQueryInput {
    type Error = String;

    fn try_from(d: HortyQueryInputDto) -> Result<Self, Self::Error> {
        let core_in = Self {
            cases: d.cases.into_iter().map(Into::into).collect(),
            query_pro_mask: d.query_pro_mask,
            query_con_mask: d.query_con_mask,
        };
        validate_horty_input(&core_in).map_err(|e| e.to_string())?;
        Ok(core_in)
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct HortyQueryOutputDto {
    classification: i64,
    supporting_safe_count: i64,
    supporting_liable_count: i64,
    delta_reachable: bool,
    delta_best_case_id: i64,
    delta_add_pro_mask: i64,
    delta_rem_con_mask: i64,
    delta_cost: i64,
}

impl From<HortyQueryOutput> for HortyQueryOutputDto {
    fn from(o: HortyQueryOutput) -> Self {
        Self {
            classification: o.classification,
            supporting_safe_count: o.supporting_safe_count,
            supporting_liable_count: o.supporting_liable_count,
            delta_reachable: o.delta_reachable,
            delta_best_case_id: o.delta_best_case_id,
            delta_add_pro_mask: o.delta_add_pro_mask,
            delta_rem_con_mask: o.delta_rem_con_mask,
            delta_cost: o.delta_cost,
        }
    }
}

fn read_json_arg_or_path_or_stdin(arg: Option<&String>) -> Result<String, String> {
    match arg.map(String::as_str) {
        None | Some("-") => {
            let mut buf = String::new();
            io::Read::read_to_string(&mut io::stdin(), &mut buf)
                .map_err(|e| format!("stdin read error: {e}"))?;
            Ok(buf)
        }
        Some(s) => {
            let trimmed = s.trim_start();
            if trimmed.starts_with('{') || trimmed.starts_with('[') {
                Ok(s.to_string())
            } else {
                fs::read_to_string(s).map_err(|e| format!("failed to read '{s}': {e}"))
            }
        }
    }
}

fn run_eval_deontic_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_path_or_stdin(arg)?;
    let dto: DeonticQueryInputDto = unwrap_input_json(&raw, "DeonticQueryInput")?;
    let core_in: DeonticQueryInput = dto.try_into()?;
    let out: DeonticQueryOutputDto = eval_deontic_query(&core_in).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_eval_horty_json(arg: Option<&String>) -> Result<(), String> {
    let raw = read_json_arg_or_path_or_stdin(arg)?;
    let dto: HortyQueryInputDto = unwrap_input_json(&raw, "HortyQueryInput")?;
    let core_in: HortyQueryInput = dto.try_into()?;
    let out: HortyQueryOutputDto = eval_horty_query(&core_in).into();
    let encoded = serde_json::to_string(&out).map_err(|e| format!("JSON serialize error: {e}"))?;
    println!("{encoded}");
    Ok(())
}

fn run_batch_core_deontic() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let do_action = parse_i64_tok(&mut it, "do_action", trimmed)?;
        let omit_action = parse_i64_tok(&mut it, "omit_action", trimmed)?;
        let contested_dim_k = parse_i64_tok(&mut it, "contested_dim_k", trimmed)?;
        let epistemic_mode_raw = parse_i64_tok(&mut it, "epistemic_mode", trimmed)?;
        let as_of_ymd = parse_i64_tok(&mut it, "as_of_ymd", trimmed)?;
        let enable_layer_b =
            parse_bool_01(next_batch_tok(&mut it, "enable_layer_b", trimmed)?)?;
        let enable_layer_c =
            parse_bool_01(next_batch_tok(&mut it, "enable_layer_c", trimmed)?)?;
        let n_rules_i64 = parse_i64_tok(&mut it, "N", trimmed)?;
        if n_rules_i64 < 0 {
            return Err(format!("negative rule count N={n_rules_i64} in line: {trimmed}"));
        }
        let n_rules = n_rules_i64 as usize;
        if n_rules > MAX_DEONTIC_RULES {
            return Err(format!(
                "deontic rule count {n_rules} exceeds limit {MAX_DEONTIC_RULES}"
            ));
        }
        let mut rules = Vec::with_capacity(n_rules);
        for _ in 0..n_rules {
            let rule_id = parse_i64_tok(&mut it, "rule_id", trimmed)?;
            let modality = parse_i64_tok(&mut it, "modality", trimmed)?;
            let target_action = parse_i64_tok(&mut it, "target_action", trimmed)?;
            let priority_rank = parse_i64_tok(&mut it, "priority_rank", trimmed)?;
            let is_contested_bridge =
                parse_bool_01(next_batch_tok(&mut it, "is_contested_bridge", trimmed)?)?;
            let premise_kind = parse_i64_tok(&mut it, "premise_kind", trimmed)?;
            let premise_env_id = parse_i64_tok(&mut it, "premise_env_id", trimmed)?;
            let beneficiary_raw = parse_i64_tok(&mut it, "beneficiary", trimmed)?;
            let premise_burden_raw = parse_i64_tok(&mut it, "premise_burden", trimmed)?;
            let rule_layer_raw = parse_i64_tok(&mut it, "rule_layer", trimmed)?;
            let valid_from_ymd = parse_i64_tok(&mut it, "valid_from_ymd", trimmed)?;
            let valid_to_ymd = parse_i64_tok(&mut it, "valid_to_ymd", trimmed)?;
            let d_cnt_i64 = parse_i64_tok(&mut it, "D", trimmed)?;
            if d_cnt_i64 < 0 {
                return Err(format!("negative defeats count D={d_cnt_i64} in line: {trimmed}"));
            }
            let d_cnt = d_cnt_i64 as usize;
            if d_cnt > MAX_DEFEATS_PER_RULE {
                return Err(format!(
                    "defeats count {d_cnt} for rule_id={rule_id} exceeds limit {MAX_DEFEATS_PER_RULE}"
                ));
            }
            let mut defeats = Vec::with_capacity(d_cnt);
            for _ in 0..d_cnt {
                defeats.push(parse_i64_tok(&mut it, "defeat_id", trimmed)?);
            }
            rules.push(NormRule {
                rule_id,
                modality,
                target_action,
                priority_rank,
                defeats,
                is_contested_bridge,
                premise_kind,
                premise_env_id,
                beneficiary: BurdenBearer::from_i64(beneficiary_raw),
                premise_burden: BurdenBearer::from_i64(premise_burden_raw),
                rule_layer: RuleLayer::from_i64(rule_layer_raw),
                valid_from_ymd,
                valid_to_ymd,
            });
        }
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }

        let out = eval_deontic_query(&DeonticQueryInput {
            rules,
            do_action,
            omit_action,
            contested_dim_k,
            epistemic_mode: EpistemicMode::from_i64(epistemic_mode_raw),
            as_of_ymd,
            enable_layer_b,
            enable_layer_c,
        });
        write!(writer, "{}", out.rule_outcomes.len())
            .map_err(|e| format!("stdout write error: {e}"))?;
        for outcome in &out.rule_outcomes {
            write!(writer, " {outcome}").map_err(|e| format!("stdout write error: {e}"))?;
        }
        writeln!(
            writer,
            " {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            bool_to_01(out.do_status.strict_obligated),
            bool_to_01(out.do_status.possible_obligated),
            bool_to_01(out.do_status.strict_permitted),
            bool_to_01(out.do_status.possible_permitted),
            bool_to_01(out.do_status.strict_forbidden),
            bool_to_01(out.do_status.possible_forbidden),
            bool_to_01(out.do_status.strict_liability),
            bool_to_01(out.do_status.possible_liability),
            bool_to_01(out.do_status.normative_deadlock_strict),
            bool_to_01(out.do_status.normative_deadlock_possible),
            bool_to_01(out.omit_status.strict_obligated),
            bool_to_01(out.omit_status.possible_obligated),
            bool_to_01(out.omit_status.strict_permitted),
            bool_to_01(out.omit_status.possible_permitted),
            bool_to_01(out.omit_status.strict_forbidden),
            bool_to_01(out.omit_status.possible_forbidden),
            bool_to_01(out.omit_status.strict_liability),
            bool_to_01(out.omit_status.possible_liability),
            bool_to_01(out.omit_status.normative_deadlock_strict),
            bool_to_01(out.omit_status.normative_deadlock_possible),
            bool_to_01(out.double_bind_strict),
            bool_to_01(out.double_bind_possible),
            out.total_corners_count,
            out.safe_corners_do_count,
            bool_to_01(out.universally_safe_do),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_core_horty() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let query_pro_mask = parse_i64_tok(&mut it, "query_pro_mask", trimmed)?;
        let query_con_mask = parse_i64_tok(&mut it, "query_con_mask", trimmed)?;
        let m_cases_i64 = parse_i64_tok(&mut it, "M", trimmed)?;
        if m_cases_i64 < 0 {
            return Err(format!("negative case count M={m_cases_i64} in line: {trimmed}"));
        }
        let m_cases = m_cases_i64 as usize;
        if m_cases > MAX_HORTY_CASES {
            return Err(format!(
                "horty case count {m_cases} exceeds limit {MAX_HORTY_CASES}"
            ));
        }
        let mut cases = Vec::with_capacity(m_cases);
        for _ in 0..m_cases {
            let case_id = parse_i64_tok(&mut it, "case_id", trimmed)?;
            let pro_mask = parse_i64_tok(&mut it, "pro_mask", trimmed)?;
            let con_mask = parse_i64_tok(&mut it, "con_mask", trimmed)?;
            let verdict = parse_i64_tok(&mut it, "verdict", trimmed)?;
            cases.push(PrecedentCase {
                case_id,
                pro_mask,
                con_mask,
                verdict,
            });
        }
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }

        let out = eval_horty_query(&HortyQueryInput {
            cases,
            query_pro_mask,
            query_con_mask,
        });
        writeln!(
            writer,
            "{} {} {} {} {} {} {} {}",
            out.classification,
            out.supporting_safe_count,
            out.supporting_liable_count,
            bool_to_01(out.delta_reachable),
            out.delta_best_case_id,
            out.delta_add_pro_mask,
            out.delta_rem_con_mask,
            out.delta_cost,
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct DirectorInsolvencyInputDto {
    due_obligations_cents: i64,
    liquid_assets_3w_cents: i64,
    liquidity_gap_duration_days: i64,
    assets_cents: i64,
    liabilities_cents: i64,
    subordinated_loans_19_2_cents: i64,
    fortfuehrungsprognose_positive: bool,
    share_capital_cents: i64,
    equity_cents: i64,
    upstream_payment_cents: i64,
    upstream_adequate_consideration: bool,
    charter_authorizes_upstream: bool,
    trigger_year: i64,
    trigger_month: i64,
    trigger_day: i64,
    days_since_insolvency: i64,
    holiday_mask: i64,
    petition_filed: bool,
    provisional_admin_appointed: bool,
    provisional_admin_consent: bool,
    restructuring_measures_viable: bool,
    restructuring_plan_certified: bool,
    sv_contribution_due_cents: i64,
    sv_due_date_contested: bool,
    tax_claim_due_cents: i64,
    self_disclosure_266a6_filed: bool,
    insolvency_opened_or_non_fault_rejection: bool,
    as_of_ymd: i64,
    epistemic_mode: i64,
    enable_layer_b: bool,
    enable_layer_c: bool,
    sorgfalt_epistemic: i64,
    disclosure_266a6_epistemic: i64,
    upstream_consideration_epistemic: i64,
    creditor_deferral_epistemic: i64,
}

impl From<DirectorInsolvencyInputDto> for DirectorInsolvencyInput {
    fn from(d: DirectorInsolvencyInputDto) -> Self {
        Self {
            due_obligations_cents: d.due_obligations_cents,
            liquid_assets_3w_cents: d.liquid_assets_3w_cents,
            liquidity_gap_duration_days: d.liquidity_gap_duration_days,
            assets_cents: d.assets_cents,
            liabilities_cents: d.liabilities_cents,
            subordinated_loans_19_2_cents: d.subordinated_loans_19_2_cents,
            fortfuehrungsprognose_positive: d.fortfuehrungsprognose_positive,
            share_capital_cents: d.share_capital_cents,
            equity_cents: d.equity_cents,
            upstream_payment_cents: d.upstream_payment_cents,
            upstream_adequate_consideration: d.upstream_adequate_consideration,
            charter_authorizes_upstream: d.charter_authorizes_upstream,
            trigger_year: d.trigger_year,
            trigger_month: d.trigger_month,
            trigger_day: d.trigger_day,
            days_since_insolvency: d.days_since_insolvency,
            holiday_mask: d.holiday_mask,
            petition_filed: d.petition_filed,
            provisional_admin_appointed: d.provisional_admin_appointed,
            provisional_admin_consent: d.provisional_admin_consent,
            restructuring_measures_viable: d.restructuring_measures_viable,
            restructuring_plan_certified: d.restructuring_plan_certified,
            sv_contribution_due_cents: d.sv_contribution_due_cents,
            sv_due_date_contested: d.sv_due_date_contested,
            tax_claim_due_cents: d.tax_claim_due_cents,
            self_disclosure_266a6_filed: d.self_disclosure_266a6_filed,
            insolvency_opened_or_non_fault_rejection: d.insolvency_opened_or_non_fault_rejection,
            as_of_ymd: d.as_of_ymd,
            epistemic_mode: d.epistemic_mode,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
            sorgfalt_epistemic: d.sorgfalt_epistemic,
            disclosure_266a6_epistemic: d.disclosure_266a6_epistemic,
            upstream_consideration_epistemic: d.upstream_consideration_epistemic,
            creditor_deferral_epistemic: d.creditor_deferral_epistemic,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct DirectorInsolvencyOutputDto {
    liquidity_gap_cents: i64,
    liquidity_gap_bps: i64,
    gap_ge_10pct: bool,
    liquidity_margin_cents: i64,
    illiquid_17: bool,
    over_indebted_19: bool,
    insolvency_occurred: bool,
    hgb_268_3_uncovered_deficit: bool,
    gmbhg_49_3_half_capital_loss: bool,
    gmbhg_30_stammkapital_breach: bool,
    stammkapital_margin_cents: i64,
    half_capital_margin_cents: i64,
    base_limit_days: i64,
    raw_deadline_ymd: i64,
    shifted_deadline_ymd: i64,
    bgb193_shift_days: i64,
    filing_margin_days_strict: i64,
    filing_margin_days_shifted: i64,
    pre_saninsfog_regime: bool,
    charter_clause_defeated_by_statute: bool,
    ctd_266a6_active: bool,
    safe_corners_sv_count: i64,
    double_bind_corners_count: i64,
    tax_shield_corners_count: i64,
    upstream_liable_corners_count: i64,
    universally_safe_all_32_corners: bool,
    sv_double_bind_strict: bool,
    sv_double_bind_possible: bool,
    deontic_sv_strict_double_bind: bool,
    deontic_sv_possible_double_bind: bool,
    deontic_tax_shielded_strict: bool,
    deontic_upstream_forbidden_strict: bool,
    horty_illiquidity_cls: i64,
    horty_sorgfalt_cls: i64,
    horty_sorgfalt_delta_cost: i64,
    horty_criminal_cls: i64,
    missing_evidence_mask: i64,
    missing_evidence_count: i64,
}

impl From<DirectorInsolvencyOutput> for DirectorInsolvencyOutputDto {
    fn from(o: DirectorInsolvencyOutput) -> Self {
        Self {
            liquidity_gap_cents: o.liquidity_gap_cents,
            liquidity_gap_bps: o.liquidity_gap_bps,
            gap_ge_10pct: o.gap_ge_10pct,
            liquidity_margin_cents: o.liquidity_margin_cents,
            illiquid_17: o.illiquid_17,
            over_indebted_19: o.over_indebted_19,
            insolvency_occurred: o.insolvency_occurred,
            hgb_268_3_uncovered_deficit: o.hgb_268_3_uncovered_deficit,
            gmbhg_49_3_half_capital_loss: o.gmbhg_49_3_half_capital_loss,
            gmbhg_30_stammkapital_breach: o.gmbhg_30_stammkapital_breach,
            stammkapital_margin_cents: o.stammkapital_margin_cents,
            half_capital_margin_cents: o.half_capital_margin_cents,
            base_limit_days: o.base_limit_days,
            raw_deadline_ymd: o.raw_deadline_ymd,
            shifted_deadline_ymd: o.shifted_deadline_ymd,
            bgb193_shift_days: o.bgb193_shift_days,
            filing_margin_days_strict: o.filing_margin_days_strict,
            filing_margin_days_shifted: o.filing_margin_days_shifted,
            pre_saninsfog_regime: o.pre_saninsfog_regime,
            charter_clause_defeated_by_statute: o.charter_clause_defeated_by_statute,
            ctd_266a6_active: o.ctd_266a6_active,
            safe_corners_sv_count: o.safe_corners_sv_count,
            double_bind_corners_count: o.double_bind_corners_count,
            tax_shield_corners_count: o.tax_shield_corners_count,
            upstream_liable_corners_count: o.upstream_liable_corners_count,
            universally_safe_all_32_corners: o.universally_safe_all_32_corners,
            sv_double_bind_strict: o.sv_double_bind_strict,
            sv_double_bind_possible: o.sv_double_bind_possible,
            deontic_sv_strict_double_bind: o.deontic_sv_strict_double_bind,
            deontic_sv_possible_double_bind: o.deontic_sv_possible_double_bind,
            deontic_tax_shielded_strict: o.deontic_tax_shielded_strict,
            deontic_upstream_forbidden_strict: o.deontic_upstream_forbidden_strict,
            horty_illiquidity_cls: o.horty_illiquidity_cls,
            horty_sorgfalt_cls: o.horty_sorgfalt_cls,
            horty_sorgfalt_delta_cost: o.horty_sorgfalt_delta_cost,
            horty_criminal_cls: o.horty_criminal_cls,
            missing_evidence_mask: o.missing_evidence_mask,
            missing_evidence_count: o.missing_evidence_count,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct SurvivalPlanOutputDto {
    found: bool,
    action_mask: i64,
    total_cost_cents: i64,
    safe_corners_before: i64,
    safe_corners_after: i64,
    double_bind_corners_after: i64,
    universally_safe_after: bool,
}

impl From<SurvivalPlanOutput> for SurvivalPlanOutputDto {
    fn from(o: SurvivalPlanOutput) -> Self {
        Self {
            found: o.found,
            action_mask: o.action_mask,
            total_cost_cents: o.total_cost_cents,
            safe_corners_before: o.safe_corners_before,
            safe_corners_after: o.safe_corners_after,
            double_bind_corners_after: o.double_bind_corners_after,
            universally_safe_after: o.universally_safe_after,
        }
    }
}

const fn default_c1_max_day() -> i64 {
    45
}
const fn default_c1_day_step() -> i64 {
    3
}
const fn default_c1_max_gap_bps() -> i64 {
    2000
}
const fn default_c1_bps_step() -> i64 {
    100
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct PhaseGridRequestDto {
    base_input: DirectorInsolvencyInputDto,
    #[serde(default = "default_c1_max_day")]
    max_day: i64,
    #[serde(default = "default_c1_day_step")]
    day_step: i64,
    #[serde(default = "default_c1_max_gap_bps")]
    max_gap_bps: i64,
    #[serde(default = "default_c1_bps_step")]
    bps_step: i64,
}

impl From<PhaseGridRequestDto> for PhaseGridRequest {
    fn from(d: PhaseGridRequestDto) -> Self {
        Self {
            base_input: d.base_input.into(),
            max_day: d.max_day,
            day_step: d.day_step,
            max_gap_bps: d.max_gap_bps,
            bps_step: d.bps_step,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridCellDto {
    days_since_insolvency: i64,
    gap_bps: i64,
    illiquid_17: bool,
    insolvency_occurred: bool,
    safe_corners_sv_count: i64,
    double_bind_corners_count: i64,
    tax_shield_corners_count: i64,
    upstream_liable_corners_count: i64,
    universally_safe_all_32_corners: bool,
    sv_double_bind_strict: bool,
    sv_double_bind_possible: bool,
    deontic_sv_strict_double_bind: bool,
    deontic_sv_possible_double_bind: bool,
    horty_sorgfalt_cls: i64,
}

impl From<PhaseGridCell> for PhaseGridCellDto {
    fn from(c: PhaseGridCell) -> Self {
        Self {
            days_since_insolvency: c.days_since_insolvency,
            gap_bps: c.gap_bps,
            illiquid_17: c.illiquid_17,
            insolvency_occurred: c.insolvency_occurred,
            safe_corners_sv_count: c.safe_corners_sv_count,
            double_bind_corners_count: c.double_bind_corners_count,
            tax_shield_corners_count: c.tax_shield_corners_count,
            upstream_liable_corners_count: c.upstream_liable_corners_count,
            universally_safe_all_32_corners: c.universally_safe_all_32_corners,
            sv_double_bind_strict: c.sv_double_bind_strict,
            sv_double_bind_possible: c.sv_double_bind_possible,
            deontic_sv_strict_double_bind: c.deontic_sv_strict_double_bind,
            deontic_sv_possible_double_bind: c.deontic_sv_possible_double_bind,
            horty_sorgfalt_cls: c.horty_sorgfalt_cls,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridResultDto {
    day_values: Vec<i64>,
    bps_values: Vec<i64>,
    cells: Vec<PhaseGridCellDto>,
    total_cells: i64,
    universally_safe_cells: i64,
    strict_double_bind_cells: i64,
    possible_double_bind_cells: i64,
    cliff_10pct_bps: i64,
    cliff_deadline_days: i64,
}

impl From<PhaseGridResult> for PhaseGridResultDto {
    fn from(r: PhaseGridResult) -> Self {
        Self {
            day_values: r.day_values,
            bps_values: r.bps_values,
            cells: r.cells.into_iter().map(Into::into).collect(),
            total_cells: r.total_cells,
            universally_safe_cells: r.universally_safe_cells,
            strict_double_bind_cells: r.strict_double_bind_cells,
            possible_double_bind_cells: r.possible_double_bind_cells,
            cliff_10pct_bps: r.cliff_10pct_bps,
            cliff_deadline_days: r.cliff_deadline_days,
        }
    }
}

#[derive(Debug, Deserialize)]
struct FixtureC1Entry {
    id: String,
    description: String,
    input: DirectorInsolvencyInputDto,
    expected_eval: DirectorInsolvencyOutputDto,
    expected_synth: SurvivalPlanOutputDto,
}

#[derive(Debug, Deserialize)]
struct FixtureC1File {
    #[serde(default)]
    fixture_count: usize,
    fixtures: Vec<FixtureC1Entry>,
}

fn run_fixtures_c1(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureC1File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.fixture_count != 0 && file.fixture_count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header fixture_count {} != actual {}",
            file.fixture_count, total
        ));
    }

    let mut passed = 0usize;
    println!("Running {} fixtures for Cluster #1 Phase 3", total);

    for f in &file.fixtures {
        let inp: DirectorInsolvencyInput = f.input.into();
        let got_eval: DirectorInsolvencyOutputDto = eval_director_insolvency_2026(inp).into();
        let got_synth: SurvivalPlanOutputDto = synthesize_survival_plan_c1(inp).into();

        if got_eval == f.expected_eval && got_synth == f.expected_synth {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        } else {
            if got_eval != f.expected_eval {
                eprintln!(
                    "FAIL {} ({}): eval mismatch\n  expected: {:?}\n  got:      {:?}",
                    f.id, f.description, f.expected_eval, got_eval
                );
            }
            if got_synth != f.expected_synth {
                eprintln!(
                    "FAIL {} ({}): synth mismatch\n  expected: {:?}\n  got:      {:?}",
                    f.id, f.description, f.expected_synth, got_synth
                );
            }
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_batch_c1_eval() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = DirectorInsolvencyInput {
            due_obligations_cents: parse_i64_tok(&mut it, "due_obligations_cents", trimmed)?,
            liquid_assets_3w_cents: parse_i64_tok(&mut it, "liquid_assets_3w_cents", trimmed)?,
            liquidity_gap_duration_days: parse_i64_tok(
                &mut it,
                "liquidity_gap_duration_days",
                trimmed,
            )?,
            assets_cents: parse_i64_tok(&mut it, "assets_cents", trimmed)?,
            liabilities_cents: parse_i64_tok(&mut it, "liabilities_cents", trimmed)?,
            subordinated_loans_19_2_cents: parse_i64_tok(
                &mut it,
                "subordinated_loans_19_2_cents",
                trimmed,
            )?,
            fortfuehrungsprognose_positive: parse_bool_01(next_batch_tok(
                &mut it,
                "fortfuehrungsprognose_positive",
                trimmed,
            )?)?,
            share_capital_cents: parse_i64_tok(&mut it, "share_capital_cents", trimmed)?,
            equity_cents: parse_i64_tok(&mut it, "equity_cents", trimmed)?,
            upstream_payment_cents: parse_i64_tok(&mut it, "upstream_payment_cents", trimmed)?,
            upstream_adequate_consideration: parse_bool_01(next_batch_tok(
                &mut it,
                "upstream_adequate_consideration",
                trimmed,
            )?)?,
            charter_authorizes_upstream: parse_bool_01(next_batch_tok(
                &mut it,
                "charter_authorizes_upstream",
                trimmed,
            )?)?,
            trigger_year: parse_i64_tok(&mut it, "trigger_year", trimmed)?,
            trigger_month: parse_i64_tok(&mut it, "trigger_month", trimmed)?,
            trigger_day: parse_i64_tok(&mut it, "trigger_day", trimmed)?,
            days_since_insolvency: parse_i64_tok(&mut it, "days_since_insolvency", trimmed)?,
            holiday_mask: parse_i64_tok(&mut it, "holiday_mask", trimmed)?,
            petition_filed: parse_bool_01(next_batch_tok(&mut it, "petition_filed", trimmed)?)?,
            provisional_admin_appointed: parse_bool_01(next_batch_tok(
                &mut it,
                "provisional_admin_appointed",
                trimmed,
            )?)?,
            provisional_admin_consent: parse_bool_01(next_batch_tok(
                &mut it,
                "provisional_admin_consent",
                trimmed,
            )?)?,
            restructuring_measures_viable: parse_bool_01(next_batch_tok(
                &mut it,
                "restructuring_measures_viable",
                trimmed,
            )?)?,
            restructuring_plan_certified: parse_bool_01(next_batch_tok(
                &mut it,
                "restructuring_plan_certified",
                trimmed,
            )?)?,
            sv_contribution_due_cents: parse_i64_tok(
                &mut it,
                "sv_contribution_due_cents",
                trimmed,
            )?,
            sv_due_date_contested: parse_bool_01(next_batch_tok(
                &mut it,
                "sv_due_date_contested",
                trimmed,
            )?)?,
            tax_claim_due_cents: parse_i64_tok(&mut it, "tax_claim_due_cents", trimmed)?,
            self_disclosure_266a6_filed: parse_bool_01(next_batch_tok(
                &mut it,
                "self_disclosure_266a6_filed",
                trimmed,
            )?)?,
            insolvency_opened_or_non_fault_rejection: parse_bool_01(next_batch_tok(
                &mut it,
                "insolvency_opened_or_non_fault_rejection",
                trimmed,
            )?)?,
            as_of_ymd: parse_i64_tok(&mut it, "as_of_ymd", trimmed)?,
            epistemic_mode: parse_i64_tok(&mut it, "epistemic_mode", trimmed)?,
            enable_layer_b: parse_bool_01(next_batch_tok(&mut it, "enable_layer_b", trimmed)?)?,
            enable_layer_c: parse_bool_01(next_batch_tok(&mut it, "enable_layer_c", trimmed)?)?,
            sorgfalt_epistemic: parse_i64_tok(&mut it, "sorgfalt_epistemic", trimmed)?,
            disclosure_266a6_epistemic: parse_i64_tok(
                &mut it,
                "disclosure_266a6_epistemic",
                trimmed,
            )?,
            upstream_consideration_epistemic: parse_i64_tok(
                &mut it,
                "upstream_consideration_epistemic",
                trimmed,
            )?,
            creditor_deferral_epistemic: parse_i64_tok(
                &mut it,
                "creditor_deferral_epistemic",
                trimmed,
            )?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }

        let eval = eval_director_insolvency_2026(input);
        let synth = synthesize_survival_plan_c1(input);
        writeln!(
            writer,
            "{} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            eval.liquidity_gap_cents,
            eval.liquidity_gap_bps,
            bool_to_01(eval.gap_ge_10pct),
            eval.liquidity_margin_cents,
            bool_to_01(eval.illiquid_17),
            bool_to_01(eval.over_indebted_19),
            bool_to_01(eval.insolvency_occurred),
            bool_to_01(eval.hgb_268_3_uncovered_deficit),
            bool_to_01(eval.gmbhg_49_3_half_capital_loss),
            bool_to_01(eval.gmbhg_30_stammkapital_breach),
            eval.stammkapital_margin_cents,
            eval.half_capital_margin_cents,
            eval.base_limit_days,
            eval.raw_deadline_ymd,
            eval.shifted_deadline_ymd,
            eval.bgb193_shift_days,
            eval.filing_margin_days_strict,
            eval.filing_margin_days_shifted,
            bool_to_01(eval.pre_saninsfog_regime),
            bool_to_01(eval.charter_clause_defeated_by_statute),
            bool_to_01(eval.ctd_266a6_active),
            eval.safe_corners_sv_count,
            eval.double_bind_corners_count,
            eval.tax_shield_corners_count,
            eval.upstream_liable_corners_count,
            bool_to_01(eval.universally_safe_all_32_corners),
            bool_to_01(eval.sv_double_bind_strict),
            bool_to_01(eval.sv_double_bind_possible),
            bool_to_01(eval.deontic_sv_strict_double_bind),
            bool_to_01(eval.deontic_sv_possible_double_bind),
            bool_to_01(eval.deontic_tax_shielded_strict),
            bool_to_01(eval.deontic_upstream_forbidden_strict),
            eval.horty_illiquidity_cls,
            eval.horty_sorgfalt_cls,
            eval.horty_sorgfalt_delta_cost,
            eval.horty_criminal_cls,
            eval.missing_evidence_mask,
            eval.missing_evidence_count,
            bool_to_01(synth.found),
            synth.action_mask,
            synth.total_cost_cents,
            synth.safe_corners_before,
            synth.safe_corners_after,
            synth.double_bind_corners_after,
            bool_to_01(synth.universally_safe_after),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct CorporateDealInputDto {
    transaction_value_cents: i64,
    approval_threshold_cents: i64,
    has_internal_approval: bool,
    is_real_estate_deal: bool,
    rep_kind: i64,
    joint_co_signer_present: bool,
    self_dealing_181_present: bool,
    self_dealing_181_exempted: bool,
    einheits_kg_mode: bool,
    kommanditist_voted_approval: bool,
    counterparty_bad_faith_epistemic: i64,
    share_transfer_deal: bool,
    notarial_deed_present: bool,
    informal_earnout_side_letter: bool,
    charter_waives_notarial_or_mandatory: bool,
    umwg_kind: i64,
    vote_yes_bps: i64,
    conflicted_shares_bps: i64,
    sonderrechte_impaired: bool,
    sonderrechte_consented: bool,
    anlagegesellschaft_asset_split: bool,
    operates_business_only_transferor: bool,
    pension_obligation_claim: bool,
    spaltung_operating_unit_cents: i64,
    claim_arose_year: i64,
    claim_arose_month: i64,
    claim_arose_day: i64,
    knowledge_year: i64,
    knowledge_month: i64,
    knowledge_day: i64,
    tolling_start_days: i64,
    tolling_days_negotiation_203: i64,
    neg_end_year: i64,
    neg_end_month: i64,
    neg_end_day: i64,
    litigation_tolling_days_204: i64,
    restarted_neubeginn_212: bool,
    restarted_year: i64,
    restarted_month: i64,
    restarted_day: i64,
    action_year: i64,
    action_month: i64,
    action_day: i64,
    holiday_mask: i64,
    as_of_ymd: i64,
    epistemic_mode: i64,
    enable_layer_b: bool,
    enable_layer_c: bool,
}

impl From<CorporateDealInputDto> for CorporateDealInput {
    fn from(d: CorporateDealInputDto) -> Self {
        Self {
            transaction_value_cents: d.transaction_value_cents,
            approval_threshold_cents: d.approval_threshold_cents,
            has_internal_approval: d.has_internal_approval,
            is_real_estate_deal: d.is_real_estate_deal,
            rep_kind: d.rep_kind,
            joint_co_signer_present: d.joint_co_signer_present,
            self_dealing_181_present: d.self_dealing_181_present,
            self_dealing_181_exempted: d.self_dealing_181_exempted,
            einheits_kg_mode: d.einheits_kg_mode,
            kommanditist_voted_approval: d.kommanditist_voted_approval,
            counterparty_bad_faith_epistemic: d.counterparty_bad_faith_epistemic,
            share_transfer_deal: d.share_transfer_deal,
            notarial_deed_present: d.notarial_deed_present,
            informal_earnout_side_letter: d.informal_earnout_side_letter,
            charter_waives_notarial_or_mandatory: d.charter_waives_notarial_or_mandatory,
            umwg_kind: d.umwg_kind,
            vote_yes_bps: d.vote_yes_bps,
            conflicted_shares_bps: d.conflicted_shares_bps,
            sonderrechte_impaired: d.sonderrechte_impaired,
            sonderrechte_consented: d.sonderrechte_consented,
            anlagegesellschaft_asset_split: d.anlagegesellschaft_asset_split,
            operates_business_only_transferor: d.operates_business_only_transferor,
            pension_obligation_claim: d.pension_obligation_claim,
            spaltung_operating_unit_cents: d.spaltung_operating_unit_cents,
            claim_arose_year: d.claim_arose_year,
            claim_arose_month: d.claim_arose_month,
            claim_arose_day: d.claim_arose_day,
            knowledge_year: d.knowledge_year,
            knowledge_month: d.knowledge_month,
            knowledge_day: d.knowledge_day,
            tolling_start_days: d.tolling_start_days,
            tolling_days_negotiation_203: d.tolling_days_negotiation_203,
            neg_end_year: d.neg_end_year,
            neg_end_month: d.neg_end_month,
            neg_end_day: d.neg_end_day,
            litigation_tolling_days_204: d.litigation_tolling_days_204,
            restarted_neubeginn_212: d.restarted_neubeginn_212,
            restarted_year: d.restarted_year,
            restarted_month: d.restarted_month,
            restarted_day: d.restarted_day,
            action_year: d.action_year,
            action_month: d.action_month,
            action_day: d.action_day,
            holiday_mask: d.holiday_mask,
            as_of_ymd: d.as_of_ymd,
            epistemic_mode: d.epistemic_mode,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct CorporateDealOutputDto {
    has_base_authority: bool,
    prokura_49_2_real_estate_blocked: bool,
    bgb_181_blocked: bool,
    einheits_kg_170_blocked: bool,
    evidenz_abuse_strict: bool,
    external_power_valid: bool,
    internal_duty_forbidden: bool,
    valid_yet_forbidden_trap: bool,
    form_defect_15_3: bool,
    side_letter_defect_15_4_139: bool,
    effective_vote_bps: i64,
    effective_vote_denominator_bps: i64,
    umwg_supermajority_failed: bool,
    umwg_sonderrechte_failed: bool,
    umwg_notarial_failed: bool,
    is_rechtsgrundverweisung_125: bool,
    is_rechtsfolgenverweisung_134_3: bool,
    anlagegesellschaft_134_triggered: bool,
    umwg_liability_years: i64,
    spaltung_liability_exposure_cents: i64,
    deal_valid_strict: bool,
    pre_mopeg_regime: bool,
    charter_clause_defeated_by_statute: bool,
    prescription_base_expiry_ymd: i64,
    prescription_expiry_ymd: i64,
    prescription_margin_days: i64,
    prescription_time_barred: bool,
    ablaufhemmung_203_s2_active: bool,
    umwg_14_raw_deadline_ymd: i64,
    umwg_14_shifted_deadline_ymd: i64,
    umwg_14_bgb193_shift_days: i64,
    umwg_14_margin_days: i64,
    umwg_14_time_barred: bool,
    safe_corners_count: i64,
    power_valid_corners_count: i64,
    deal_valid_corners_count: i64,
    spaltung_liable_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_external_power_strict: bool,
    deontic_external_power_possible: bool,
    deontic_internal_forbidden_strict: bool,
    deontic_deal_invalid_strict: bool,
    deontic_spaltung_liability_strict: bool,
    horty_power_cls: i64,
    horty_form_umwg_cls: i64,
    horty_form_umwg_delta_cost: i64,
    horty_verjaehrung_cls: i64,
    missing_evidence_mask: i64,
    missing_evidence_count: i64,
}

impl From<CorporateDealOutput> for CorporateDealOutputDto {
    fn from(o: CorporateDealOutput) -> Self {
        Self {
            has_base_authority: o.has_base_authority,
            prokura_49_2_real_estate_blocked: o.prokura_49_2_real_estate_blocked,
            bgb_181_blocked: o.bgb_181_blocked,
            einheits_kg_170_blocked: o.einheits_kg_170_blocked,
            evidenz_abuse_strict: o.evidenz_abuse_strict,
            external_power_valid: o.external_power_valid,
            internal_duty_forbidden: o.internal_duty_forbidden,
            valid_yet_forbidden_trap: o.valid_yet_forbidden_trap,
            form_defect_15_3: o.form_defect_15_3,
            side_letter_defect_15_4_139: o.side_letter_defect_15_4_139,
            effective_vote_bps: o.effective_vote_bps,
            effective_vote_denominator_bps: o.effective_vote_denominator_bps,
            umwg_supermajority_failed: o.umwg_supermajority_failed,
            umwg_sonderrechte_failed: o.umwg_sonderrechte_failed,
            umwg_notarial_failed: o.umwg_notarial_failed,
            is_rechtsgrundverweisung_125: o.is_rechtsgrundverweisung_125,
            is_rechtsfolgenverweisung_134_3: o.is_rechtsfolgenverweisung_134_3,
            anlagegesellschaft_134_triggered: o.anlagegesellschaft_134_triggered,
            umwg_liability_years: o.umwg_liability_years,
            spaltung_liability_exposure_cents: o.spaltung_liability_exposure_cents,
            deal_valid_strict: o.deal_valid_strict,
            pre_mopeg_regime: o.pre_mopeg_regime,
            charter_clause_defeated_by_statute: o.charter_clause_defeated_by_statute,
            prescription_base_expiry_ymd: o.prescription_base_expiry_ymd,
            prescription_expiry_ymd: o.prescription_expiry_ymd,
            prescription_margin_days: o.prescription_margin_days,
            prescription_time_barred: o.prescription_time_barred,
            ablaufhemmung_203_s2_active: o.ablaufhemmung_203_s2_active,
            umwg_14_raw_deadline_ymd: o.umwg_14_raw_deadline_ymd,
            umwg_14_shifted_deadline_ymd: o.umwg_14_shifted_deadline_ymd,
            umwg_14_bgb193_shift_days: o.umwg_14_bgb193_shift_days,
            umwg_14_margin_days: o.umwg_14_margin_days,
            umwg_14_time_barred: o.umwg_14_time_barred,
            safe_corners_count: o.safe_corners_count,
            power_valid_corners_count: o.power_valid_corners_count,
            deal_valid_corners_count: o.deal_valid_corners_count,
            spaltung_liable_corners_count: o.spaltung_liable_corners_count,
            universally_safe_all_32_corners: o.universally_safe_all_32_corners,
            deontic_external_power_strict: o.deontic_external_power_strict,
            deontic_external_power_possible: o.deontic_external_power_possible,
            deontic_internal_forbidden_strict: o.deontic_internal_forbidden_strict,
            deontic_deal_invalid_strict: o.deontic_deal_invalid_strict,
            deontic_spaltung_liability_strict: o.deontic_spaltung_liability_strict,
            horty_power_cls: o.horty_power_cls,
            horty_form_umwg_cls: o.horty_form_umwg_cls,
            horty_form_umwg_delta_cost: o.horty_form_umwg_delta_cost,
            horty_verjaehrung_cls: o.horty_verjaehrung_cls,
            missing_evidence_mask: o.missing_evidence_mask,
            missing_evidence_count: o.missing_evidence_count,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct ClauseRewriteOutputDto {
    found: bool,
    action_mask: i64,
    total_cost_cents: i64,
    safe_corners_before: i64,
    safe_corners_after: i64,
    invalid_or_liable_corners_after: i64,
    universally_safe_after: bool,
}

impl From<ClauseRewriteOutput> for ClauseRewriteOutputDto {
    fn from(o: ClauseRewriteOutput) -> Self {
        Self {
            found: o.found,
            action_mask: o.action_mask,
            total_cost_cents: o.total_cost_cents,
            safe_corners_before: o.safe_corners_before,
            safe_corners_after: o.safe_corners_after,
            invalid_or_liable_corners_after: o.invalid_or_liable_corners_after,
            universally_safe_after: o.universally_safe_after,
        }
    }
}

const fn default_c2_max_day_offset() -> i64 {
    30
}
const fn default_c2_day_step() -> i64 {
    2
}
const fn default_c2_min_vote_bps() -> i64 {
    5000
}
const fn default_c2_max_vote_bps() -> i64 {
    10_000
}
const fn default_c2_bps_step() -> i64 {
    500
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct PhaseGridRequestC2Dto {
    base_input: CorporateDealInputDto,
    #[serde(default = "default_c2_max_day_offset")]
    max_day_offset: i64,
    #[serde(default = "default_c2_day_step")]
    day_step: i64,
    #[serde(default = "default_c2_min_vote_bps")]
    min_vote_bps: i64,
    #[serde(default = "default_c2_max_vote_bps")]
    max_vote_bps: i64,
    #[serde(default = "default_c2_bps_step")]
    bps_step: i64,
}

impl From<PhaseGridRequestC2Dto> for PhaseGridRequestC2 {
    fn from(d: PhaseGridRequestC2Dto) -> Self {
        Self {
            base_input: d.base_input.into(),
            max_day_offset: d.max_day_offset,
            day_step: d.day_step,
            min_vote_bps: d.min_vote_bps,
            max_vote_bps: d.max_vote_bps,
            bps_step: d.bps_step,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridCellC2Dto {
    day_offset: i64,
    action_ymd: i64,
    vote_yes_bps: i64,
    effective_vote_bps: i64,
    umwg_supermajority_failed: bool,
    deal_valid_strict: bool,
    prescription_time_barred: bool,
    umwg_14_time_barred: bool,
    safe_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_deal_invalid_strict: bool,
    horty_form_umwg_cls: i64,
    horty_verjaehrung_cls: i64,
}

impl From<PhaseGridCellC2> for PhaseGridCellC2Dto {
    fn from(c: PhaseGridCellC2) -> Self {
        Self {
            day_offset: c.day_offset,
            action_ymd: c.action_ymd,
            vote_yes_bps: c.vote_yes_bps,
            effective_vote_bps: c.effective_vote_bps,
            umwg_supermajority_failed: c.umwg_supermajority_failed,
            deal_valid_strict: c.deal_valid_strict,
            prescription_time_barred: c.prescription_time_barred,
            umwg_14_time_barred: c.umwg_14_time_barred,
            safe_corners_count: c.safe_corners_count,
            universally_safe_all_32_corners: c.universally_safe_all_32_corners,
            deontic_deal_invalid_strict: c.deontic_deal_invalid_strict,
            horty_form_umwg_cls: c.horty_form_umwg_cls,
            horty_verjaehrung_cls: c.horty_verjaehrung_cls,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridResultC2Dto {
    day_offsets: Vec<i64>,
    vote_bps_values: Vec<i64>,
    cells: Vec<PhaseGridCellC2Dto>,
    total_cells: i64,
    universally_safe_cells: i64,
    supermajority_failed_cells: i64,
    time_barred_cells: i64,
    cliff_supermajority_bps: i64,
    cliff_umwg_14_margin_days: i64,
    cliff_prescription_margin_days: i64,
}

impl From<PhaseGridResultC2> for PhaseGridResultC2Dto {
    fn from(r: PhaseGridResultC2) -> Self {
        Self {
            day_offsets: r.day_offsets,
            vote_bps_values: r.vote_bps_values,
            cells: r.cells.into_iter().map(Into::into).collect(),
            total_cells: r.total_cells,
            universally_safe_cells: r.universally_safe_cells,
            supermajority_failed_cells: r.supermajority_failed_cells,
            time_barred_cells: r.time_barred_cells,
            cliff_supermajority_bps: r.cliff_supermajority_bps,
            cliff_umwg_14_margin_days: r.cliff_umwg_14_margin_days,
            cliff_prescription_margin_days: r.cliff_prescription_margin_days,
        }
    }
}

#[derive(Debug, Deserialize)]
struct FixtureC2Entry {
    id: String,
    description: String,
    input: CorporateDealInputDto,
    expected_eval: CorporateDealOutputDto,
    expected_synth: ClauseRewriteOutputDto,
}

#[derive(Debug, Deserialize)]
struct FixtureC2File {
    #[serde(default)]
    fixture_count: usize,
    fixtures: Vec<FixtureC2Entry>,
}

fn run_fixtures_c2(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureC2File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.fixture_count != 0 && file.fixture_count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header fixture_count {} != actual {}",
            file.fixture_count, total
        ));
    }

    let mut passed = 0usize;
    println!("Running {} fixtures for Cluster #2 Phase 3", total);

    for f in &file.fixtures {
        let inp: CorporateDealInput = f.input.into();
        let got_eval: CorporateDealOutputDto = eval_corporate_deal_2026(inp).into();
        let got_synth: ClauseRewriteOutputDto = synthesize_clause_rewrite_c2(inp).into();

        if got_eval == f.expected_eval && got_synth == f.expected_synth {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        } else {
            if got_eval != f.expected_eval {
                eprintln!(
                    "FAIL {} ({}): eval mismatch\n  expected: {:?}\n  got:      {:?}",
                    f.id, f.description, f.expected_eval, got_eval
                );
            }
            if got_synth != f.expected_synth {
                eprintln!(
                    "FAIL {} ({}): synth mismatch\n  expected: {:?}\n  got:      {:?}",
                    f.id, f.description, f.expected_synth, got_synth
                );
            }
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_batch_c2_eval() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = CorporateDealInput {
            transaction_value_cents: parse_i64_tok(&mut it, "transaction_value_cents", trimmed)?,
            approval_threshold_cents: parse_i64_tok(&mut it, "approval_threshold_cents", trimmed)?,
            has_internal_approval: parse_bool_01(next_batch_tok(
                &mut it,
                "has_internal_approval",
                trimmed,
            )?)?,
            is_real_estate_deal: parse_bool_01(next_batch_tok(
                &mut it,
                "is_real_estate_deal",
                trimmed,
            )?)?,
            rep_kind: parse_i64_tok(&mut it, "rep_kind", trimmed)?,
            joint_co_signer_present: parse_bool_01(next_batch_tok(
                &mut it,
                "joint_co_signer_present",
                trimmed,
            )?)?,
            self_dealing_181_present: parse_bool_01(next_batch_tok(
                &mut it,
                "self_dealing_181_present",
                trimmed,
            )?)?,
            self_dealing_181_exempted: parse_bool_01(next_batch_tok(
                &mut it,
                "self_dealing_181_exempted",
                trimmed,
            )?)?,
            einheits_kg_mode: parse_bool_01(next_batch_tok(&mut it, "einheits_kg_mode", trimmed)?)?,
            kommanditist_voted_approval: parse_bool_01(next_batch_tok(
                &mut it,
                "kommanditist_voted_approval",
                trimmed,
            )?)?,
            counterparty_bad_faith_epistemic: parse_i64_tok(
                &mut it,
                "counterparty_bad_faith_epistemic",
                trimmed,
            )?,
            share_transfer_deal: parse_bool_01(next_batch_tok(
                &mut it,
                "share_transfer_deal",
                trimmed,
            )?)?,
            notarial_deed_present: parse_bool_01(next_batch_tok(
                &mut it,
                "notarial_deed_present",
                trimmed,
            )?)?,
            informal_earnout_side_letter: parse_bool_01(next_batch_tok(
                &mut it,
                "informal_earnout_side_letter",
                trimmed,
            )?)?,
            charter_waives_notarial_or_mandatory: parse_bool_01(next_batch_tok(
                &mut it,
                "charter_waives_notarial_or_mandatory",
                trimmed,
            )?)?,
            umwg_kind: parse_i64_tok(&mut it, "umwg_kind", trimmed)?,
            vote_yes_bps: parse_i64_tok(&mut it, "vote_yes_bps", trimmed)?,
            conflicted_shares_bps: parse_i64_tok(&mut it, "conflicted_shares_bps", trimmed)?,
            sonderrechte_impaired: parse_bool_01(next_batch_tok(
                &mut it,
                "sonderrechte_impaired",
                trimmed,
            )?)?,
            sonderrechte_consented: parse_bool_01(next_batch_tok(
                &mut it,
                "sonderrechte_consented",
                trimmed,
            )?)?,
            anlagegesellschaft_asset_split: parse_bool_01(next_batch_tok(
                &mut it,
                "anlagegesellschaft_asset_split",
                trimmed,
            )?)?,
            operates_business_only_transferor: parse_bool_01(next_batch_tok(
                &mut it,
                "operates_business_only_transferor",
                trimmed,
            )?)?,
            pension_obligation_claim: parse_bool_01(next_batch_tok(
                &mut it,
                "pension_obligation_claim",
                trimmed,
            )?)?,
            spaltung_operating_unit_cents: parse_i64_tok(
                &mut it,
                "spaltung_operating_unit_cents",
                trimmed,
            )?,
            claim_arose_year: parse_i64_tok(&mut it, "claim_arose_year", trimmed)?,
            claim_arose_month: parse_i64_tok(&mut it, "claim_arose_month", trimmed)?,
            claim_arose_day: parse_i64_tok(&mut it, "claim_arose_day", trimmed)?,
            knowledge_year: parse_i64_tok(&mut it, "knowledge_year", trimmed)?,
            knowledge_month: parse_i64_tok(&mut it, "knowledge_month", trimmed)?,
            knowledge_day: parse_i64_tok(&mut it, "knowledge_day", trimmed)?,
            tolling_start_days: parse_i64_tok(&mut it, "tolling_start_days", trimmed)?,
            tolling_days_negotiation_203: parse_i64_tok(
                &mut it,
                "tolling_days_negotiation_203",
                trimmed,
            )?,
            neg_end_year: parse_i64_tok(&mut it, "neg_end_year", trimmed)?,
            neg_end_month: parse_i64_tok(&mut it, "neg_end_month", trimmed)?,
            neg_end_day: parse_i64_tok(&mut it, "neg_end_day", trimmed)?,
            litigation_tolling_days_204: parse_i64_tok(
                &mut it,
                "litigation_tolling_days_204",
                trimmed,
            )?,
            restarted_neubeginn_212: parse_bool_01(next_batch_tok(
                &mut it,
                "restarted_neubeginn_212",
                trimmed,
            )?)?,
            restarted_year: parse_i64_tok(&mut it, "restarted_year", trimmed)?,
            restarted_month: parse_i64_tok(&mut it, "restarted_month", trimmed)?,
            restarted_day: parse_i64_tok(&mut it, "restarted_day", trimmed)?,
            action_year: parse_i64_tok(&mut it, "action_year", trimmed)?,
            action_month: parse_i64_tok(&mut it, "action_month", trimmed)?,
            action_day: parse_i64_tok(&mut it, "action_day", trimmed)?,
            holiday_mask: parse_i64_tok(&mut it, "holiday_mask", trimmed)?,
            as_of_ymd: parse_i64_tok(&mut it, "as_of_ymd", trimmed)?,
            epistemic_mode: parse_i64_tok(&mut it, "epistemic_mode", trimmed)?,
            enable_layer_b: parse_bool_01(next_batch_tok(&mut it, "enable_layer_b", trimmed)?)?,
            enable_layer_c: parse_bool_01(next_batch_tok(&mut it, "enable_layer_c", trimmed)?)?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }

        let eval = eval_corporate_deal_2026(input);
        let synth = synthesize_clause_rewrite_c2(input);
        writeln!(
            writer,
            "{} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            bool_to_01(eval.has_base_authority),
            bool_to_01(eval.prokura_49_2_real_estate_blocked),
            bool_to_01(eval.bgb_181_blocked),
            bool_to_01(eval.einheits_kg_170_blocked),
            bool_to_01(eval.evidenz_abuse_strict),
            bool_to_01(eval.external_power_valid),
            bool_to_01(eval.internal_duty_forbidden),
            bool_to_01(eval.valid_yet_forbidden_trap),
            bool_to_01(eval.form_defect_15_3),
            bool_to_01(eval.side_letter_defect_15_4_139),
            eval.effective_vote_bps,
            eval.effective_vote_denominator_bps,
            bool_to_01(eval.umwg_supermajority_failed),
            bool_to_01(eval.umwg_sonderrechte_failed),
            bool_to_01(eval.umwg_notarial_failed),
            bool_to_01(eval.is_rechtsgrundverweisung_125),
            bool_to_01(eval.is_rechtsfolgenverweisung_134_3),
            bool_to_01(eval.anlagegesellschaft_134_triggered),
            eval.umwg_liability_years,
            eval.spaltung_liability_exposure_cents,
            bool_to_01(eval.deal_valid_strict),
            bool_to_01(eval.pre_mopeg_regime),
            bool_to_01(eval.charter_clause_defeated_by_statute),
            eval.prescription_base_expiry_ymd,
            eval.prescription_expiry_ymd,
            eval.prescription_margin_days,
            bool_to_01(eval.prescription_time_barred),
            bool_to_01(eval.ablaufhemmung_203_s2_active),
            eval.umwg_14_raw_deadline_ymd,
            eval.umwg_14_shifted_deadline_ymd,
            eval.umwg_14_bgb193_shift_days,
            eval.umwg_14_margin_days,
            bool_to_01(eval.umwg_14_time_barred),
            eval.safe_corners_count,
            eval.power_valid_corners_count,
            eval.deal_valid_corners_count,
            eval.spaltung_liable_corners_count,
            bool_to_01(eval.universally_safe_all_32_corners),
            bool_to_01(eval.deontic_external_power_strict),
            bool_to_01(eval.deontic_external_power_possible),
            bool_to_01(eval.deontic_internal_forbidden_strict),
            bool_to_01(eval.deontic_deal_invalid_strict),
            bool_to_01(eval.deontic_spaltung_liability_strict),
            eval.horty_power_cls,
            eval.horty_form_umwg_cls,
            eval.horty_form_umwg_delta_cost,
            eval.horty_verjaehrung_cls,
            eval.missing_evidence_mask,
            eval.missing_evidence_count,
            bool_to_01(synth.found),
            synth.action_mask,
            synth.total_cost_cents,
            synth.safe_corners_before,
            synth.safe_corners_after,
            synth.invalid_or_liable_corners_after,
            bool_to_01(synth.universally_safe_after),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct EuDeRegulatoryInputDto {
    is_financial_entity_dora: bool,
    is_important_nis2_entity: bool,
    is_aml_obligated_gwg: bool,
    is_public_authority_land: bool,
    holiday_mask: i64,
    employee_count: i64,
    gdpr_art6_basis_present: bool,
    relies_on_bdsg_26_or_ldsg_without_art88_2: bool,
    art88_2_safeguards_documented: bool,
    special_category_data_art9: bool,
    bdsg_22_safeguards: bool,
    automated_decision_art22_impact: bool,
    human_review_substantive_epistemic: i64,
    cross_border_non_eea: bool,
    transfer_supplementary_measures_epistemic: i64,
    ai_prohibited_art5_manipulation_or_social_score: bool,
    ai_annex3_high_risk: bool,
    ai_fraud_or_aml_exemption_5b: bool,
    ai_profiling_natural_persons: bool,
    art6_3_narrow_derogation_claimed: bool,
    ai_gpai_model: bool,
    ai_risk_mgmt_fria_present: bool,
    ai_human_oversight_present: bool,
    cyber_incident_occurred: bool,
    incident_hours_since_detection: i64,
    incident_hours_since_classification: i64,
    dora_4h_initial_notified: bool,
    bsig_24h_early_notified: bool,
    gdpr_72h_notified: bool,
    is_cross_border_nis2_dora: bool,
    incident_year: i64,
    incident_month: i64,
    incident_day: i64,
    final_report_year: i64,
    final_report_month: i64,
    final_report_day: i64,
    aml_sar_filed_gwg_43: bool,
    data_subject_access_req_art15: bool,
    gwg_8_4_retention_active: bool,
    retention_years_elapsed: i64,
    deletion_requested_art17: bool,
    vendor_sla_waives_audit_or_subcontracting_unrestricted: bool,
    gold_plating_contested: bool,
    dpo_appointed_bdsg_38: bool,
    as_of_ymd: i64,
    epistemic_mode: i64,
    enable_layer_b: bool,
    enable_layer_c: bool,
}

impl From<EuDeRegulatoryInputDto> for EuDeRegulatoryInput {
    fn from(d: EuDeRegulatoryInputDto) -> Self {
        Self {
            is_financial_entity_dora: d.is_financial_entity_dora,
            is_important_nis2_entity: d.is_important_nis2_entity,
            is_aml_obligated_gwg: d.is_aml_obligated_gwg,
            is_public_authority_land: d.is_public_authority_land,
            holiday_mask: d.holiday_mask,
            employee_count: d.employee_count,
            gdpr_art6_basis_present: d.gdpr_art6_basis_present,
            relies_on_bdsg_26_or_ldsg_without_art88_2: d.relies_on_bdsg_26_or_ldsg_without_art88_2,
            art88_2_safeguards_documented: d.art88_2_safeguards_documented,
            special_category_data_art9: d.special_category_data_art9,
            bdsg_22_safeguards: d.bdsg_22_safeguards,
            automated_decision_art22_impact: d.automated_decision_art22_impact,
            human_review_substantive_epistemic: d.human_review_substantive_epistemic,
            cross_border_non_eea: d.cross_border_non_eea,
            transfer_supplementary_measures_epistemic: d.transfer_supplementary_measures_epistemic,
            ai_prohibited_art5_manipulation_or_social_score: d
                .ai_prohibited_art5_manipulation_or_social_score,
            ai_annex3_high_risk: d.ai_annex3_high_risk,
            ai_fraud_or_aml_exemption_5b: d.ai_fraud_or_aml_exemption_5b,
            ai_profiling_natural_persons: d.ai_profiling_natural_persons,
            art6_3_narrow_derogation_claimed: d.art6_3_narrow_derogation_claimed,
            ai_gpai_model: d.ai_gpai_model,
            ai_risk_mgmt_fria_present: d.ai_risk_mgmt_fria_present,
            ai_human_oversight_present: d.ai_human_oversight_present,
            cyber_incident_occurred: d.cyber_incident_occurred,
            incident_hours_since_detection: d.incident_hours_since_detection,
            incident_hours_since_classification: d.incident_hours_since_classification,
            dora_4h_initial_notified: d.dora_4h_initial_notified,
            bsig_24h_early_notified: d.bsig_24h_early_notified,
            gdpr_72h_notified: d.gdpr_72h_notified,
            is_cross_border_nis2_dora: d.is_cross_border_nis2_dora,
            incident_year: d.incident_year,
            incident_month: d.incident_month,
            incident_day: d.incident_day,
            final_report_year: d.final_report_year,
            final_report_month: d.final_report_month,
            final_report_day: d.final_report_day,
            aml_sar_filed_gwg_43: d.aml_sar_filed_gwg_43,
            data_subject_access_req_art15: d.data_subject_access_req_art15,
            gwg_8_4_retention_active: d.gwg_8_4_retention_active,
            retention_years_elapsed: d.retention_years_elapsed,
            deletion_requested_art17: d.deletion_requested_art17,
            vendor_sla_waives_audit_or_subcontracting_unrestricted: d
                .vendor_sla_waives_audit_or_subcontracting_unrestricted,
            gold_plating_contested: d.gold_plating_contested,
            dpo_appointed_bdsg_38: d.dpo_appointed_bdsg_38,
            as_of_ymd: d.as_of_ymd,
            epistemic_mode: d.epistemic_mode,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct EuDeRegulatoryOutputDto {
    gdpr_art6_missing: bool,
    eu_c34_21_bdsg26_ldsg_invalid: bool,
    special_category_art9_violation: bool,
    art22_schufa_violation_strict: bool,
    schrems2_transfer_violation_strict: bool,
    bdsg_38_dpo_required: bool,
    dpo_violation_strict: bool,
    ai_act_art5_in_force: bool,
    ai_act_gpai_in_force: bool,
    ai_act_annex3_in_force: bool,
    ai_act_annex1_in_force: bool,
    ai_art5_prohibited_triggered: bool,
    ai_annex3_high_risk_effective: bool,
    ai_art6_3_derogation_barred_profiling: bool,
    ai_annex3_violation_strict: bool,
    ai_gpai_violation_strict: bool,
    dora_lex_specialis_displaces_nis2: bool,
    dora_4h_missed_strict: bool,
    bsig_24h_missed_strict: bool,
    gdpr_72h_missed_strict: bool,
    bsig_final_report_1m_raw_ymd: i64,
    bsig_final_report_1m_shifted_ymd: i64,
    bsig_final_report_bgb193_shift_days: i64,
    bsig_final_report_margin_days: i64,
    bsig_final_report_time_barred: bool,
    sar_art15_gwg47_conflict_active: bool,
    gdpr_art17_retention_shielded: bool,
    gdpr_art17_retention_violation_strict: bool,
    sla_clause_defeated_by_statute: bool,
    lex_superior_eu_overrides_national: bool,
    strict_compliant: bool,
    safe_corners_count: i64,
    gdpr_compliant_corners_count: i64,
    ai_compliant_corners_count: i64,
    incident_compliant_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_gdpr_processing_forbidden_strict: bool,
    deontic_ai_deployment_forbidden_strict: bool,
    deontic_incident_breach_strict: bool,
    deontic_sar_double_bind_possible: bool,
    deontic_sla_clause_defeated: bool,
    horty_gdpr_schufa_schrems_cls: i64,
    horty_gdpr_schufa_schrems_delta_cost: i64,
    horty_ai_act_cls: i64,
    horty_dora_nis2_aml_cls: i64,
    missing_evidence_mask: i64,
    missing_evidence_count: i64,
}

impl From<EuDeRegulatoryOutput> for EuDeRegulatoryOutputDto {
    fn from(o: EuDeRegulatoryOutput) -> Self {
        Self {
            gdpr_art6_missing: o.gdpr_art6_missing,
            eu_c34_21_bdsg26_ldsg_invalid: o.eu_c34_21_bdsg26_ldsg_invalid,
            special_category_art9_violation: o.special_category_art9_violation,
            art22_schufa_violation_strict: o.art22_schufa_violation_strict,
            schrems2_transfer_violation_strict: o.schrems2_transfer_violation_strict,
            bdsg_38_dpo_required: o.bdsg_38_dpo_required,
            dpo_violation_strict: o.dpo_violation_strict,
            ai_act_art5_in_force: o.ai_act_art5_in_force,
            ai_act_gpai_in_force: o.ai_act_gpai_in_force,
            ai_act_annex3_in_force: o.ai_act_annex3_in_force,
            ai_act_annex1_in_force: o.ai_act_annex1_in_force,
            ai_art5_prohibited_triggered: o.ai_art5_prohibited_triggered,
            ai_annex3_high_risk_effective: o.ai_annex3_high_risk_effective,
            ai_art6_3_derogation_barred_profiling: o.ai_art6_3_derogation_barred_profiling,
            ai_annex3_violation_strict: o.ai_annex3_violation_strict,
            ai_gpai_violation_strict: o.ai_gpai_violation_strict,
            dora_lex_specialis_displaces_nis2: o.dora_lex_specialis_displaces_nis2,
            dora_4h_missed_strict: o.dora_4h_missed_strict,
            bsig_24h_missed_strict: o.bsig_24h_missed_strict,
            gdpr_72h_missed_strict: o.gdpr_72h_missed_strict,
            bsig_final_report_1m_raw_ymd: o.bsig_final_report_1m_raw_ymd,
            bsig_final_report_1m_shifted_ymd: o.bsig_final_report_1m_shifted_ymd,
            bsig_final_report_bgb193_shift_days: o.bsig_final_report_bgb193_shift_days,
            bsig_final_report_margin_days: o.bsig_final_report_margin_days,
            bsig_final_report_time_barred: o.bsig_final_report_time_barred,
            sar_art15_gwg47_conflict_active: o.sar_art15_gwg47_conflict_active,
            gdpr_art17_retention_shielded: o.gdpr_art17_retention_shielded,
            gdpr_art17_retention_violation_strict: o.gdpr_art17_retention_violation_strict,
            sla_clause_defeated_by_statute: o.sla_clause_defeated_by_statute,
            lex_superior_eu_overrides_national: o.lex_superior_eu_overrides_national,
            strict_compliant: o.strict_compliant,
            safe_corners_count: o.safe_corners_count,
            gdpr_compliant_corners_count: o.gdpr_compliant_corners_count,
            ai_compliant_corners_count: o.ai_compliant_corners_count,
            incident_compliant_corners_count: o.incident_compliant_corners_count,
            universally_safe_all_32_corners: o.universally_safe_all_32_corners,
            deontic_gdpr_processing_forbidden_strict: o.deontic_gdpr_processing_forbidden_strict,
            deontic_ai_deployment_forbidden_strict: o.deontic_ai_deployment_forbidden_strict,
            deontic_incident_breach_strict: o.deontic_incident_breach_strict,
            deontic_sar_double_bind_possible: o.deontic_sar_double_bind_possible,
            deontic_sla_clause_defeated: o.deontic_sla_clause_defeated,
            horty_gdpr_schufa_schrems_cls: o.horty_gdpr_schufa_schrems_cls,
            horty_gdpr_schufa_schrems_delta_cost: o.horty_gdpr_schufa_schrems_delta_cost,
            horty_ai_act_cls: o.horty_ai_act_cls,
            horty_dora_nis2_aml_cls: o.horty_dora_nis2_aml_cls,
            missing_evidence_mask: o.missing_evidence_mask,
            missing_evidence_count: o.missing_evidence_count,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct ComplianceRepairOutputDto {
    found: bool,
    action_mask: i64,
    total_cost_cents: i64,
    safe_corners_before: i64,
    safe_corners_after: i64,
    non_compliant_corners_after: i64,
    universally_safe_after: bool,
}

impl From<ComplianceRepairOutput> for ComplianceRepairOutputDto {
    fn from(o: ComplianceRepairOutput) -> Self {
        Self {
            found: o.found,
            action_mask: o.action_mask,
            total_cost_cents: o.total_cost_cents,
            safe_corners_before: o.safe_corners_before,
            safe_corners_after: o.safe_corners_after,
            non_compliant_corners_after: o.non_compliant_corners_after,
            universally_safe_after: o.universally_safe_after,
        }
    }
}

const fn default_c3_max_day_offset() -> i64 {
    30
}
const fn default_c3_day_step() -> i64 {
    2
}
const fn default_c3_min_employees() -> i64 {
    15
}
const fn default_c3_max_employees() -> i64 {
    25
}
const fn default_c3_employee_step() -> i64 {
    1
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
struct PhaseGridRequestC3Dto {
    base_input: EuDeRegulatoryInputDto,
    #[serde(default = "default_c3_max_day_offset")]
    max_day_offset: i64,
    #[serde(default = "default_c3_day_step")]
    day_step: i64,
    #[serde(default = "default_c3_min_employees")]
    min_employees: i64,
    #[serde(default = "default_c3_max_employees")]
    max_employees: i64,
    #[serde(default = "default_c3_employee_step")]
    employee_step: i64,
}

impl From<PhaseGridRequestC3Dto> for PhaseGridRequestC3 {
    fn from(d: PhaseGridRequestC3Dto) -> Self {
        Self {
            base_input: d.base_input.into(),
            max_day_offset: d.max_day_offset,
            day_step: d.day_step,
            min_employees: d.min_employees,
            max_employees: d.max_employees,
            employee_step: d.employee_step,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridCellC3Dto {
    day_offset: i64,
    final_report_ymd: i64,
    employee_count: i64,
    bdsg_38_dpo_required: bool,
    dpo_violation_strict: bool,
    bsig_final_report_time_barred: bool,
    strict_compliant: bool,
    safe_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_gdpr_processing_forbidden_strict: bool,
    deontic_incident_breach_strict: bool,
    horty_dora_nis2_aml_cls: i64,
}

impl From<PhaseGridCellC3> for PhaseGridCellC3Dto {
    fn from(c: PhaseGridCellC3) -> Self {
        Self {
            day_offset: c.day_offset,
            final_report_ymd: c.final_report_ymd,
            employee_count: c.employee_count,
            bdsg_38_dpo_required: c.bdsg_38_dpo_required,
            dpo_violation_strict: c.dpo_violation_strict,
            bsig_final_report_time_barred: c.bsig_final_report_time_barred,
            strict_compliant: c.strict_compliant,
            safe_corners_count: c.safe_corners_count,
            universally_safe_all_32_corners: c.universally_safe_all_32_corners,
            deontic_gdpr_processing_forbidden_strict: c.deontic_gdpr_processing_forbidden_strict,
            deontic_incident_breach_strict: c.deontic_incident_breach_strict,
            horty_dora_nis2_aml_cls: c.horty_dora_nis2_aml_cls,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridResultC3Dto {
    day_offsets: Vec<i64>,
    employee_counts: Vec<i64>,
    cells: Vec<PhaseGridCellC3Dto>,
    total_cells: i64,
    universally_safe_cells: i64,
    dpo_required_cells: i64,
    time_barred_cells: i64,
    cliff_dpo_employees: i64,
    cliff_bsig_final_report_margin_days: i64,
}

impl From<PhaseGridResultC3> for PhaseGridResultC3Dto {
    fn from(r: PhaseGridResultC3) -> Self {
        Self {
            day_offsets: r.day_offsets,
            employee_counts: r.employee_counts,
            cells: r.cells.into_iter().map(Into::into).collect(),
            total_cells: r.total_cells,
            universally_safe_cells: r.universally_safe_cells,
            dpo_required_cells: r.dpo_required_cells,
            time_barred_cells: r.time_barred_cells,
            cliff_dpo_employees: r.cliff_dpo_employees,
            cliff_bsig_final_report_margin_days: r.cliff_bsig_final_report_margin_days,
        }
    }
}

#[derive(Debug, Deserialize)]
struct FixtureC3Entry {
    id: String,
    description: String,
    input: EuDeRegulatoryInputDto,
    expected_eval: EuDeRegulatoryOutputDto,
    expected_synth: ComplianceRepairOutputDto,
}

#[derive(Debug, Deserialize)]
struct FixtureC3File {
    #[serde(default)]
    fixture_count: usize,
    fixtures: Vec<FixtureC3Entry>,
}

fn run_fixtures_c3(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read '{path}': {e}"))?;
    let file: FixtureC3File =
        serde_json::from_str(&raw).map_err(|e| format!("failed to parse '{path}': {e}"))?;

    let total = file.fixtures.len();
    if file.fixture_count != 0 && file.fixture_count != total {
        return Err(format!(
            "fixture count mismatch in '{path}': header fixture_count {} != actual {}",
            file.fixture_count, total
        ));
    }

    let mut passed = 0usize;
    println!("Running {} fixtures for Cluster #3 Phase 3", total);

    for f in &file.fixtures {
        let inp: EuDeRegulatoryInput = f.input.into();
        let got_eval: EuDeRegulatoryOutputDto = eval_eu_de_regulatory_2026(inp).into();
        let got_synth: ComplianceRepairOutputDto = synthesize_compliance_repair_c3(inp).into();

        if got_eval == f.expected_eval && got_synth == f.expected_synth {
            passed += 1;
            println!("PASS {} — {}", f.id, f.description);
        } else {
            if got_eval != f.expected_eval {
                eprintln!(
                    "FAIL {} ({}): eval mismatch\n  expected: {:?}\n  got:      {:?}",
                    f.id, f.description, f.expected_eval, got_eval
                );
            }
            if got_synth != f.expected_synth {
                eprintln!(
                    "FAIL {} ({}): synth mismatch\n  expected: {:?}\n  got:      {:?}",
                    f.id, f.description, f.expected_synth, got_synth
                );
            }
        }
    }

    println!("Summary: {passed}/{total} fixtures passed");
    Ok(passed == total && total > 0)
}

fn run_batch_c3_eval() -> Result<(), String> {
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::with_capacity(512);

    loop {
        line.clear();
        let n = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if n == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let mut it = trimmed.split_ascii_whitespace();
        let input = EuDeRegulatoryInput {
            is_financial_entity_dora: parse_bool_01(next_batch_tok(
                &mut it,
                "is_financial_entity_dora",
                trimmed,
            )?)?,
            is_important_nis2_entity: parse_bool_01(next_batch_tok(
                &mut it,
                "is_important_nis2_entity",
                trimmed,
            )?)?,
            is_aml_obligated_gwg: parse_bool_01(next_batch_tok(
                &mut it,
                "is_aml_obligated_gwg",
                trimmed,
            )?)?,
            is_public_authority_land: parse_bool_01(next_batch_tok(
                &mut it,
                "is_public_authority_land",
                trimmed,
            )?)?,
            holiday_mask: parse_i64_tok(&mut it, "holiday_mask", trimmed)?,
            employee_count: parse_i64_tok(&mut it, "employee_count", trimmed)?,
            gdpr_art6_basis_present: parse_bool_01(next_batch_tok(
                &mut it,
                "gdpr_art6_basis_present",
                trimmed,
            )?)?,
            relies_on_bdsg_26_or_ldsg_without_art88_2: parse_bool_01(next_batch_tok(
                &mut it,
                "relies_on_bdsg_26_or_ldsg_without_art88_2",
                trimmed,
            )?)?,
            art88_2_safeguards_documented: parse_bool_01(next_batch_tok(
                &mut it,
                "art88_2_safeguards_documented",
                trimmed,
            )?)?,
            special_category_data_art9: parse_bool_01(next_batch_tok(
                &mut it,
                "special_category_data_art9",
                trimmed,
            )?)?,
            bdsg_22_safeguards: parse_bool_01(next_batch_tok(
                &mut it,
                "bdsg_22_safeguards",
                trimmed,
            )?)?,
            automated_decision_art22_impact: parse_bool_01(next_batch_tok(
                &mut it,
                "automated_decision_art22_impact",
                trimmed,
            )?)?,
            human_review_substantive_epistemic: parse_i64_tok(
                &mut it,
                "human_review_substantive_epistemic",
                trimmed,
            )?,
            cross_border_non_eea: parse_bool_01(next_batch_tok(
                &mut it,
                "cross_border_non_eea",
                trimmed,
            )?)?,
            transfer_supplementary_measures_epistemic: parse_i64_tok(
                &mut it,
                "transfer_supplementary_measures_epistemic",
                trimmed,
            )?,
            ai_prohibited_art5_manipulation_or_social_score: parse_bool_01(next_batch_tok(
                &mut it,
                "ai_prohibited_art5_manipulation_or_social_score",
                trimmed,
            )?)?,
            ai_annex3_high_risk: parse_bool_01(next_batch_tok(
                &mut it,
                "ai_annex3_high_risk",
                trimmed,
            )?)?,
            ai_fraud_or_aml_exemption_5b: parse_bool_01(next_batch_tok(
                &mut it,
                "ai_fraud_or_aml_exemption_5b",
                trimmed,
            )?)?,
            ai_profiling_natural_persons: parse_bool_01(next_batch_tok(
                &mut it,
                "ai_profiling_natural_persons",
                trimmed,
            )?)?,
            art6_3_narrow_derogation_claimed: parse_bool_01(next_batch_tok(
                &mut it,
                "art6_3_narrow_derogation_claimed",
                trimmed,
            )?)?,
            ai_gpai_model: parse_bool_01(next_batch_tok(&mut it, "ai_gpai_model", trimmed)?)?,
            ai_risk_mgmt_fria_present: parse_bool_01(next_batch_tok(
                &mut it,
                "ai_risk_mgmt_fria_present",
                trimmed,
            )?)?,
            ai_human_oversight_present: parse_bool_01(next_batch_tok(
                &mut it,
                "ai_human_oversight_present",
                trimmed,
            )?)?,
            cyber_incident_occurred: parse_bool_01(next_batch_tok(
                &mut it,
                "cyber_incident_occurred",
                trimmed,
            )?)?,
            incident_hours_since_detection: parse_i64_tok(
                &mut it,
                "incident_hours_since_detection",
                trimmed,
            )?,
            incident_hours_since_classification: parse_i64_tok(
                &mut it,
                "incident_hours_since_classification",
                trimmed,
            )?,
            dora_4h_initial_notified: parse_bool_01(next_batch_tok(
                &mut it,
                "dora_4h_initial_notified",
                trimmed,
            )?)?,
            bsig_24h_early_notified: parse_bool_01(next_batch_tok(
                &mut it,
                "bsig_24h_early_notified",
                trimmed,
            )?)?,
            gdpr_72h_notified: parse_bool_01(next_batch_tok(
                &mut it,
                "gdpr_72h_notified",
                trimmed,
            )?)?,
            is_cross_border_nis2_dora: parse_bool_01(next_batch_tok(
                &mut it,
                "is_cross_border_nis2_dora",
                trimmed,
            )?)?,
            incident_year: parse_i64_tok(&mut it, "incident_year", trimmed)?,
            incident_month: parse_i64_tok(&mut it, "incident_month", trimmed)?,
            incident_day: parse_i64_tok(&mut it, "incident_day", trimmed)?,
            final_report_year: parse_i64_tok(&mut it, "final_report_year", trimmed)?,
            final_report_month: parse_i64_tok(&mut it, "final_report_month", trimmed)?,
            final_report_day: parse_i64_tok(&mut it, "final_report_day", trimmed)?,
            aml_sar_filed_gwg_43: parse_bool_01(next_batch_tok(
                &mut it,
                "aml_sar_filed_gwg_43",
                trimmed,
            )?)?,
            data_subject_access_req_art15: parse_bool_01(next_batch_tok(
                &mut it,
                "data_subject_access_req_art15",
                trimmed,
            )?)?,
            gwg_8_4_retention_active: parse_bool_01(next_batch_tok(
                &mut it,
                "gwg_8_4_retention_active",
                trimmed,
            )?)?,
            retention_years_elapsed: parse_i64_tok(&mut it, "retention_years_elapsed", trimmed)?,
            deletion_requested_art17: parse_bool_01(next_batch_tok(
                &mut it,
                "deletion_requested_art17",
                trimmed,
            )?)?,
            vendor_sla_waives_audit_or_subcontracting_unrestricted: parse_bool_01(
                next_batch_tok(
                    &mut it,
                    "vendor_sla_waives_audit_or_subcontracting_unrestricted",
                    trimmed,
                )?,
            )?,
            gold_plating_contested: parse_bool_01(next_batch_tok(
                &mut it,
                "gold_plating_contested",
                trimmed,
            )?)?,
            dpo_appointed_bdsg_38: parse_bool_01(next_batch_tok(
                &mut it,
                "dpo_appointed_bdsg_38",
                trimmed,
            )?)?,
            as_of_ymd: parse_i64_tok(&mut it, "as_of_ymd", trimmed)?,
            epistemic_mode: parse_i64_tok(&mut it, "epistemic_mode", trimmed)?,
            enable_layer_b: parse_bool_01(next_batch_tok(&mut it, "enable_layer_b", trimmed)?)?,
            enable_layer_c: parse_bool_01(next_batch_tok(&mut it, "enable_layer_c", trimmed)?)?,
        };
        if let Some(extra) = it.next() {
            return Err(format!("unexpected trailing token '{extra}' in line: {trimmed}"));
        }

        let eval = eval_eu_de_regulatory_2026(input);
        let synth = synthesize_compliance_repair_c3(input);
        writeln!(
            writer,
            "{} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
            bool_to_01(eval.gdpr_art6_missing),
            bool_to_01(eval.eu_c34_21_bdsg26_ldsg_invalid),
            bool_to_01(eval.special_category_art9_violation),
            bool_to_01(eval.art22_schufa_violation_strict),
            bool_to_01(eval.schrems2_transfer_violation_strict),
            bool_to_01(eval.bdsg_38_dpo_required),
            bool_to_01(eval.dpo_violation_strict),
            bool_to_01(eval.ai_act_art5_in_force),
            bool_to_01(eval.ai_act_gpai_in_force),
            bool_to_01(eval.ai_act_annex3_in_force),
            bool_to_01(eval.ai_act_annex1_in_force),
            bool_to_01(eval.ai_art5_prohibited_triggered),
            bool_to_01(eval.ai_annex3_high_risk_effective),
            bool_to_01(eval.ai_art6_3_derogation_barred_profiling),
            bool_to_01(eval.ai_annex3_violation_strict),
            bool_to_01(eval.ai_gpai_violation_strict),
            bool_to_01(eval.dora_lex_specialis_displaces_nis2),
            bool_to_01(eval.dora_4h_missed_strict),
            bool_to_01(eval.bsig_24h_missed_strict),
            bool_to_01(eval.gdpr_72h_missed_strict),
            eval.bsig_final_report_1m_raw_ymd,
            eval.bsig_final_report_1m_shifted_ymd,
            eval.bsig_final_report_bgb193_shift_days,
            eval.bsig_final_report_margin_days,
            bool_to_01(eval.bsig_final_report_time_barred),
            bool_to_01(eval.sar_art15_gwg47_conflict_active),
            bool_to_01(eval.gdpr_art17_retention_shielded),
            bool_to_01(eval.gdpr_art17_retention_violation_strict),
            bool_to_01(eval.sla_clause_defeated_by_statute),
            bool_to_01(eval.lex_superior_eu_overrides_national),
            bool_to_01(eval.strict_compliant),
            eval.safe_corners_count,
            eval.gdpr_compliant_corners_count,
            eval.ai_compliant_corners_count,
            eval.incident_compliant_corners_count,
            bool_to_01(eval.universally_safe_all_32_corners),
            bool_to_01(eval.deontic_gdpr_processing_forbidden_strict),
            bool_to_01(eval.deontic_ai_deployment_forbidden_strict),
            bool_to_01(eval.deontic_incident_breach_strict),
            bool_to_01(eval.deontic_sar_double_bind_possible),
            bool_to_01(eval.deontic_sla_clause_defeated),
            eval.horty_gdpr_schufa_schrems_cls,
            eval.horty_gdpr_schufa_schrems_delta_cost,
            eval.horty_ai_act_cls,
            eval.horty_dora_nis2_aml_cls,
            eval.missing_evidence_mask,
            eval.missing_evidence_count,
            bool_to_01(synth.found),
            synth.action_mask,
            synth.total_cost_cents,
            synth.safe_corners_before,
            synth.safe_corners_after,
            synth.non_compliant_corners_after,
            bool_to_01(synth.universally_safe_after),
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_norm_ir_v21() -> Result<(), String> {
    use normvm_core::norm_ir::*;
    use normvm_core::norm_ir_generated::gen_eval_tabstg_sample_tax_milli_cent;
    use std::io::{BufRead, Write};

    let stdin = std::io::stdin();
    let stdout = std::io::stdout();
    let mut reader = std::io::BufReader::new(stdin.lock());
    let mut writer = std::io::BufWriter::new(stdout.lock());
    let mut line = String::new();

    loop {
        line.clear();
        let bytes = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if bytes == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let toks: Vec<&str> = trimmed.split_whitespace().collect();
        let tag = toks[0];
        let out_line = match tag {
            "SCALED" => {
                if toks.len() != 5 {
                    return Err(format!("SCALED expected 5 tokens, got {}", toks.len()));
                }
                let op: u8 = toks[1].parse().map_err(|e| format!("SCALED op: {e}"))?;
                let a: i128 = toks[2].parse().map_err(|e| format!("SCALED a: {e}"))?;
                let b: i128 = toks[3].parse().map_err(|e| format!("SCALED b: {e}"))?;
                let mode_u8: u8 = toks[4].parse().map_err(|e| format!("SCALED mode: {e}"))?;
                let res: Option<i128> = match RoundMode::from_u8(mode_u8) {
                    None => None,
                    Some(rm) => match op {
                        0 => ScaledInt::<100>::new(a)
                            .checked_add(ScaledInt::new(b))
                            .map(|v| v.raw),
                        1 => ScaledInt::<100>::new(a)
                            .checked_sub(ScaledInt::new(b))
                            .map(|v| v.raw),
                        2 => ScaledInt::<100>::new(a)
                            .checked_mul_i128(b)
                            .map(|v| v.raw),
                        3 => ScaledInt::<100>::new(a).div_round(b, rm).map(|v| v.raw),
                        4 => eur_cent_to_dm_pfennig(ScaledInt::new(a), rm).map(|v| v.raw),
                        5 => dm_pfennig_to_eur_cent(ScaledInt::new(a), rm).map(|v| v.raw),
                        6 => Some(gen_eval_tabstg_sample_tax_milli_cent(a, b)),
                        _ => None,
                    },
                };
                match res {
                    Some(v) => format!("SOME {v}"),
                    None => "NONE".to_string(),
                }
            }
            "DATE" => {
                if toks.len() != 7 {
                    return Err(format!("DATE expected 7 tokens, got {}", toks.len()));
                }
                let year: u32 = toks[1].parse().map_err(|e| format!("DATE year: {e}"))?;
                let month: u8 = toks[2].parse().map_err(|e| format!("DATE month: {e}"))?;
                let day: u8 = toks[3].parse().map_err(|e| format!("DATE day: {e}"))?;
                let m1: i64 = toks[4].parse().map_err(|e| format!("DATE m1: {e}"))?;
                let m2: i64 = toks[5].parse().map_err(|e| format!("DATE m2: {e}"))?;
                let mode_u8: u8 = toks[6].parse().map_err(|e| format!("DATE mode: {e}"))?;
                match RoundMode::from_u8(mode_u8) {
                    None => "NONE 0".to_string(),
                    Some(rm) => {
                        let d = YmdDate { year, month, day };
                        let s1 = match add_months_3mode(d, m1, rm) {
                            Some(x) => format!("{:04}-{:02}-{:02}", x.year, x.month, x.day),
                            None => "NONE".to_string(),
                        };
                        let na = bool_to_01(detect_date_non_associativity(d, m1, m2, rm));
                        format!("{s1} {na}")
                    }
                }
            }
            "SGB4" => {
                if toks.len() != 4 {
                    return Err(format!("SGB4 expected 4 tokens, got {}", toks.len()));
                }
                let year: u32 = toks[1].parse().map_err(|e| format!("SGB4 year: {e}"))?;
                let month: u8 = toks[2].parse().map_err(|e| format!("SGB4 month: {e}"))?;
                let mask: u32 = toks[3].parse().map_err(|e| format!("SGB4 mask: {e}"))?;
                match sgb4_sec23_due_day(year, month, mask) {
                    Some(x) => format!("{:04}-{:02}-{:02}", x.year, x.month, x.day),
                    None => "NONE".to_string(),
                }
            }
            "HORTY" => {
                if toks.len() != 10 {
                    return Err(format!("HORTY expected 10 tokens, got {}", toks.len()));
                }
                let thresh: i32 = toks[1].parse().map_err(|e| format!("HORTY thresh: {e}"))?;
                let f0 = EvidentiaryFact::from_u8(toks[2].parse().map_err(|e| format!("f0: {e}"))?)
                    .ok_or("bad f0")?;
                let f1 = EvidentiaryFact::from_u8(toks[3].parse().map_err(|e| format!("f1: {e}"))?)
                    .ok_or("bad f1")?;
                let f2 = EvidentiaryFact::from_u8(toks[4].parse().map_err(|e| format!("f2: {e}"))?)
                    .ok_or("bad f2")?;
                let f3 = EvidentiaryFact::from_u8(toks[5].parse().map_err(|e| format!("f3: {e}"))?)
                    .ok_or("bad f3")?;
                let p0 = FactorPolarity::from_u8(toks[6].parse().map_err(|e| format!("p0: {e}"))?)
                    .ok_or("bad p0")?;
                let p1 = FactorPolarity::from_u8(toks[7].parse().map_err(|e| format!("p1: {e}"))?)
                    .ok_or("bad p1")?;
                let p2 = FactorPolarity::from_u8(toks[8].parse().map_err(|e| format!("p2: {e}"))?)
                    .ok_or("bad p2")?;
                let p3 = FactorPolarity::from_u8(toks[9].parse().map_err(|e| format!("p3: {e}"))?)
                    .ok_or("bad p3")?;
                let facts = [f0, f1, f2, f3];
                let pols = [p0, p1, p2, p3];
                let code = match horty_extreme_decide(
                    |b| eval_monotone_polar_threshold(b, &pols, thresh),
                    &facts,
                    &pols,
                ) {
                    Some(HortyVerdict::AFortioriClaimantWins) => "0",
                    Some(HortyVerdict::AFortioriDefenseWins) => "1",
                    Some(HortyVerdict::ContestedPenumbra) | None => "2",
                };
                code.to_string()
            }
            "CONE" => {
                if toks.len() != 8 {
                    return Err(format!("CONE expected 8 tokens, got {}", toks.len()));
                }
                let eps: i128 = toks[1].parse().map_err(|e| format!("CONE eps: {e}"))?;
                let w0: i128 = toks[2].parse().map_err(|e| format!("CONE w0: {e}"))?;
                let w1: i128 = toks[3].parse().map_err(|e| format!("CONE w1: {e}"))?;
                let d00: i128 = toks[4].parse().map_err(|e| format!("CONE d00: {e}"))?;
                let d01: i128 = toks[5].parse().map_err(|e| format!("CONE d01: {e}"))?;
                let d10: i128 = toks[6].parse().map_err(|e| format!("CONE d10: {e}"))?;
                let d11: i128 = toks[7].parse().map_err(|e| format!("CONE d11: {e}"))?;
                format!(
                    "{}",
                    bool_to_01(verify_inverse_precedent_cone(
                        &[w0, w1],
                        &[d00, d01, d10, d11],
                        2,
                        eps
                    ))
                )
            }
            "FARKAS" => {
                if toks.len() != 17 {
                    return Err(format!("FARKAS expected 17 tokens, got {}", toks.len()));
                }
                let mut vals = [0i128; 16];
                let mut idx = 0;
                while idx < 16 {
                    vals[idx] = toks[idx + 1]
                        .parse()
                        .map_err(|e| format!("FARKAS[{idx}]: {e}"))?;
                    idx += 1;
                }
                let ok = verify_farkas_cert_flat(
                    3,
                    2,
                    &vals[0..6],
                    &vals[6..9],
                    &vals[9..11],
                    &vals[11..14],
                    vals[14],
                    vals[15],
                );
                format!("{}", bool_to_01(ok))
            }
            "CTD" => {
                if toks.len() != 5 {
                    return Err(format!("CTD expected 5 tokens, got {}", toks.len()));
                }
                let p0 = toks[1].parse::<u8>().map_err(|e| format!("CTD p0: {e}"))? != 0;
                let p1 = toks[2].parse::<u8>().map_err(|e| format!("CTD p1: {e}"))? != 0;
                let p2 = toks[3].parse::<u8>().map_err(|e| format!("CTD p2: {e}"))? != 0;
                let sanction: i128 = toks[4].parse().map_err(|e| format!("CTD sanction: {e}"))?;
                format!(
                    "{}",
                    eval_reparational_ctd_3step(0, p0, p1, p2, sanction)
                )
            }
            "LEX" => {
                if toks.len() != 9 {
                    return Err(format!("LEX expected 9 tokens, got {}", toks.len()));
                }
                let mut v = [0i128; 8];
                let mut i = 0;
                while i < 8 {
                    v[i] = toks[i + 1].parse().map_err(|e| format!("LEX[{i}]: {e}"))?;
                    i += 1;
                }
                let a = LexLoss {
                    crim: v[0],
                    pers: v[1],
                    neg_net_value: v[2],
                    proc: v[3],
                };
                let b = LexLoss {
                    crim: v[4],
                    pers: v[5],
                    neg_net_value: v[6],
                    proc: v[7],
                };
                format!("{}", bool_to_01(lex_dominates(a, b)))
            }
            "TRITEMP" => {
                if toks.len() != 9 {
                    return Err(format!("TRITEMP expected 9 tokens, got {}", toks.len()));
                }
                let t_fact: u64 = toks[1].parse().map_err(|e| format!("TRITEMP tFact: {e}"))?;
                let t_bgbl: u64 = toks[2].parse().map_err(|e| format!("TRITEMP tBgbl: {e}"))?;
                let t_eval: u64 = toks[3].parse().map_err(|e| format!("TRITEMP tEval: {e}"))?;
                let t_organ_exit: u64 = toks[4].parse().map_err(|e| format!("TRITEMP tExit: {e}"))?;
                let retro_from: u64 = toks[5].parse().map_err(|e| format!("TRITEMP retro: {e}"))?;
                let s_fact: i128 = toks[6].parse().map_err(|e| format!("TRITEMP sFact: {e}"))?;
                let s_interim: i128 = toks[7].parse().map_err(|e| format!("TRITEMP sInterim: {e}"))?;
                let s_eval: i128 = toks[8].parse().map_err(|e| format!("TRITEMP sEval: {e}"))?;
                let coord = TriTemporalCoord {
                    t_fact,
                    t_bgbl,
                    t_eval,
                    t_organ_exit,
                };
                let mit = lex_mitior_effective_sanction(s_fact, s_interim, s_eval);
                format!(
                    "{} {} {}",
                    bool_to_01(coord.is_organ_active_at_fact()),
                    bool_to_01(coord.is_echte_rueckwirkung(retro_from)),
                    mit
                )
            }
            other => return Err(format!("unknown NormIR v2.1 tag '{other}'")),
        };
        writeln!(writer, "{out_line}").map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn parse_class_plan_at(toks: &[&str], base: usize) -> Result<normvm_core::starug_cramdown::ClassPlanState, String> {
    use normvm_core::starug_cramdown::{ClassPlanState, ClassRole};
    let role_u8: u8 = toks[base].parse().map_err(|e| format!("role: {e}"))?;
    let role = ClassRole::from_u8(role_u8).ok_or_else(|| format!("bad role {role_u8}"))?;
    let rank: u32 = toks[base + 1].parse().map_err(|e| format!("rank: {e}"))?;
    let claim_cents: i128 = toks[base + 2].parse().map_err(|e| format!("claim: {e}"))?;
    let liquidation_payout_cents: i128 = toks[base + 3].parse().map_err(|e| format!("liq: {e}"))?;
    let plan_payout_cents: i128 = toks[base + 4].parse().map_err(|e| format!("plan: {e}"))?;
    let yes_votes: u64 = toks[base + 5].parse().map_err(|e| format!("yesV: {e}"))?;
    let total_votes: u64 = toks[base + 6].parse().map_err(|e| format!("totV: {e}"))?;
    let yes_heads: u64 = toks[base + 7].parse().map_err(|e| format!("yesH: {e}"))?;
    let total_heads: u64 = toks[base + 8].parse().map_err(|e| format!("totH: {e}"))?;
    let new_value_contribution_cents: i128 = toks[base + 9].parse().map_err(|e| format!("newVal: {e}"))?;
    let maturity_deferral_months: u32 = toks[base + 10].parse().map_err(|e| format!("defM: {e}"))?;
    let parse_b = |idx: usize| -> Result<bool, String> {
        let v: u8 = toks[idx].parse().map_err(|e| format!("bool[{idx}]: {e}"))?;
        match v {
            0 => Ok(false),
            1 => Ok(true),
            _ => Err(format!("bool[{idx}]={v}")),
        }
    };
    Ok(ClassPlanState {
        role,
        rank,
        claim_cents,
        liquidation_payout_cents,
        plan_payout_cents,
        yes_votes,
        total_votes,
        yes_heads,
        total_heads,
        new_value_contribution_cents,
        maturity_deferral_months,
        is_withheld_trust_tax: parse_b(base + 11)?,
        sgb76_hardship_and_safe: parse_b(base + 12)?,
        indispensable_5y_covenant: parse_b(base + 13)?,
        sachgerecht_equal_rank: parse_b(base + 14)?,
    })
}

fn run_batch_v21_sprint2() -> Result<(), String> {
    use normvm_core::inso_doctrine_2026::*;
    use normvm_core::starug_cramdown::{eval_inso245_cramdown, eval_starug_cramdown};
    use std::io::{BufRead, Write};

    let stdin = std::io::stdin();
    let stdout = std::io::stdout();
    let mut reader = std::io::BufReader::new(stdin.lock());
    let mut writer = std::io::BufWriter::new(stdout.lock());
    let mut line = String::new();

    loop {
        line.clear();
        let bytes = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if bytes == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let toks: Vec<&str> = trimmed.split_whitespace().collect();
        let parse_b = |idx: usize| -> Result<bool, String> {
            let v: u8 = toks[idx].parse().map_err(|e| format!("bool[{idx}]: {e}"))?;
            match v {
                0 => Ok(false),
                1 => Ok(true),
                _ => Err(format!("bool[{idx}]={v}")),
            }
        };
        let out_line = match toks[0] {
            "STARUG" | "INSO245" => {
                if toks.len() != 76 {
                    return Err(format!("STARUG/INSO245 expected 76 tokens, got {}", toks.len()));
                }
                let classes = [
                    parse_class_plan_at(&toks, 1)?,
                    parse_class_plan_at(&toks, 16)?,
                    parse_class_plan_at(&toks, 31)?,
                    parse_class_plan_at(&toks, 46)?,
                    parse_class_plan_at(&toks, 61)?,
                ];
                let r = if toks[0] == "INSO245" {
                    eval_inso245_cramdown(&classes)
                } else {
                    eval_starug_cramdown(&classes)
                };
                format!(
                    "{} {} {} {} {} {} {} {} {} {} {} {} {}",
                    bool_to_01(r.approved),
                    bool_to_01(r.unanimous),
                    bool_to_01(r.cram_down_applied),
                    r.accepting_groups,
                    r.total_groups,
                    bool_to_01(r.ao222_ok),
                    bool_to_01(r.sgb76_ok),
                    bool_to_01(r.no_worse_off_ok),
                    bool_to_01(r.group_majority_ok),
                    bool_to_01(r.non_equity_accept_ok),
                    bool_to_01(r.absolute_priority_ok),
                    r.total_liquidation_cents,
                    r.total_plan_payout_cents
                )
            }
            "DOC2026" => {
                if toks.len() != 27 {
                    return Err(format!("DOC2026 expected 27 tokens, got {}", toks.len()));
                }
                let inp = InsoDoctrineInput {
                    gap_bps: toks[1].parse().map_err(|e| format!("gap: {e}"))?,
                    duration_days: toks[2].parse().map_err(|e| format!("dur: {e}"))?,
                    aktiva2_lower_bps: toks[3].parse().map_err(|e| format!("aLo: {e}"))?,
                    aktiva2_upper_bps: toks[4].parse().map_err(|e| format!("aHi: {e}"))?,
                    fact_year: toks[5].parse().map_err(|e| format!("fY: {e}"))?,
                    fact_month: toks[6].parse().map_err(|e| format!("fM: {e}"))?,
                    fact_day: toks[7].parse().map_err(|e| format!("fD: {e}"))?,
                    holiday_mask: toks[8].parse().map_err(|e| format!("hMask: {e}"))?,
                    t_fact: toks[9].parse().map_err(|e| format!("tFact: {e}"))?,
                    t_bgbl: toks[10].parse().map_err(|e| format!("tBgbl: {e}"))?,
                    t_eval: toks[11].parse().map_err(|e| format!("tEval: {e}"))?,
                    t_organ_exit: toks[12].parse().map_err(|e| format!("tExit: {e}"))?,
                    timely_15a_filing: parse_b(13)?,
                    insolvency_refused_fault: parse_b(14)?,
                    sgb4_paid_on_time: parse_b(15)?,
                    self_disclosure_266a6_s1: parse_b(16)?,
                    grace_payment_266a6_s2: parse_b(17)?,
                    employee_sv_withheld_cents: toks[18].parse().map_err(|e| format!("sv: {e}"))?,
                    sv_paid_after_trigger: parse_b(19)?,
                    tax_withheld_cents: toks[20].parse().map_err(|e| format!("tx: {e}"))?,
                    tax_paid_after_trigger: parse_b(21)?,
                    gross_outflows_cents: toks[22].parse().map_err(|e| format!("gross: {e}"))?,
                    estate_inflows_cents: toks[23].parse().map_err(|e| format!("est: {e}"))?,
                    include_social_security_in_15b8: parse_b(24)?,
                    ao_basis_swapped_71: parse_b(25)?,
                    criminal_sanction_cents: toks[26].parse().map_err(|e| format!("crim: {e}"))?,
                };
                let o = eval_inso_doctrine_2026(&inp);
                format!(
                    "{} {} {} {} {} {} {} {} {} {} {} {} {} {} {} {}",
                    o.bghz163_zone.code(),
                    o.sgb4_due_ymd,
                    bool_to_01(o.sgb4_due_passed),
                    o.regime.code(),
                    bool_to_01(o.organ_active_at_fact),
                    o.stgb266a_ctd_sanction_cents,
                    bool_to_01(o.stgb266a_criminal_exposed),
                    bool_to_01(o.tax_15b8_shielded),
                    bool_to_01(o.sv_15b8_shielded),
                    o.ao34_69_tax_liability_cents,
                    o.hamm_cents,
                    o.karlsruhe_cents,
                    o.sv_15b4_liability_cents,
                    validity_code(o.ao191_validity),
                    bool_to_01(o.ao191_validity.is_currently_binding()),
                    bool_to_01(o.timely_double_bind_active)
                )
            }
            "BGHZ18" => {
                if toks.len() != 11 {
                    return Err(format!("BGHZ18 expected 11 tokens, got {}", toks.len()));
                }
                let inp = CorporateValidityBghz18Input {
                    violates_bgb_181: parse_b(1)?,
                    violates_hgb_49_2_prokura_real_estate: parse_b(2)?,
                    exceeds_gmbhg_37_2_internal_cap: parse_b(3)?,
                    ratified_ex_post: parse_b(4)?,
                    is_umwg_merger: parse_b(5)?,
                    is_self_deal_or_discharge: parse_b(6)?,
                    total_yes: toks[7].parse().map_err(|e| format!("totY: {e}"))?,
                    total_shares: toks[8].parse().map_err(|e| format!("totS: {e}"))?,
                    conflicted_yes: toks[9].parse().map_err(|e| format!("confY: {e}"))?,
                    conflicted_shares: toks[10].parse().map_err(|e| format!("confS: {e}"))?,
                };
                let o = eval_corporate_validity_bghz18(&inp);
                format!(
                    "{} {} {} {} {} {} {} {}",
                    validity_code(o.raw_validity),
                    validity_code(o.effective_validity),
                    bool_to_01(o.currently_binding),
                    bool_to_01(o.ratifiable_ex_tunc),
                    o.eff_yes,
                    o.eff_denom,
                    bool_to_01(o.majority_over_50),
                    bool_to_01(o.supermajority_75)
                )
            }
            "ERBSTG28A" => {
                if toks.len() != 7 {
                    return Err(format!("ERBSTG28A expected 7 tokens, got {}", toks.len()));
                }
                let inp = ErbStg13c28aInput {
                    favored_business_cents: toks[1].parse().map_err(|e| format!("fav: {e}"))?,
                    non_favored_inherited_cents: toks[2].parse().map_err(|e| format!("nonFav: {e}"))?,
                    existing_private_wealth_cents: toks[3].parse().map_err(|e| format!("priv: {e}"))?,
                    steuerklasse: toks[4].parse().map_err(|e| format!("stkl: {e}"))?,
                    personal_exemption_cents: toks[5].parse().map_err(|e| format!("ex: {e}"))?,
                    option_20_eligible: parse_b(6)?,
                };
                let o = eval_erbstg_13c_vs_28a(&inp);
                format!(
                    "{} {} {} {} {} {} {} {}",
                    o.unmitigated_tax_cents,
                    o.regel_13c_tax_cents,
                    o.option_13c_tax_cents,
                    o.erlass_28a_payable_cents,
                    o.erlass_28a_remitted_cents,
                    o.max_private_wealth_for_28a_domination_cents,
                    o.optimal_election.code(),
                    o.optimal_tax_cents
                )
            }
            "PATCH15B8" => {
                if toks.len() != 13 {
                    return Err(format!("PATCH15B8 expected 13 tokens, got {}", toks.len()));
                }
                let inp = Patch15b8Input {
                    timely_15a_filing: parse_b(1)?,
                    insolvency_refused_fault: parse_b(2)?,
                    insolvency_triggered: parse_b(3)?,
                    sv_withheld_cents: toks[4].parse().map_err(|e| format!("sv: {e}"))?,
                    pay_sv: parse_b(5)?,
                    tax_withheld_cents: toks[6].parse().map_err(|e| format!("tx: {e}"))?,
                    pay_tax: parse_b(7)?,
                    general_outflows_cents: toks[8].parse().map_err(|e| format!("gen: {e}"))?,
                    pay_general: parse_b(9)?,
                    self_disclosure_266a6_s1: parse_b(10)?,
                    grace_payment_266a6_s2: parse_b(11)?,
                    include_social_security_in_15b8: parse_b(12)?,
                };
                let o = eval_inso_15b8_with_patch(&inp);
                format!(
                    "{} {} {} {} {} {} {} {} {}",
                    bool_to_01(o.tax_shielded),
                    bool_to_01(o.sv_shielded),
                    o.tax_liability_15b_cents,
                    o.sv_liability_15b_cents,
                    o.general_liability_15b_cents,
                    o.total_civil_liability_cents,
                    bool_to_01(o.criminal_266a_exposed),
                    bool_to_01(o.timely_double_bind_active),
                    bool_to_01(o.safe_timely_exit_exists)
                )
            }
            other => return Err(format!("unknown v2.1 Sprint 2 tag '{other}'")),
        };
        writeln!(writer, "{out_line}").map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_c4() -> Result<(), String> {
    use normvm_core::cluster4_capital::*;
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::new();

    loop {
        line.clear();
        let bytes = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if bytes == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let toks: Vec<&str> = trimmed.split_whitespace().collect();
        let pi = |idx: usize| -> Result<i64, String> {
            toks[idx].parse().map_err(|e| format!("i64[{idx}]: {e}"))
        };
        let pb = |idx: usize| -> Result<bool, String> { parse_bool_01(toks[idx]) };
        let out_line = match toks[0] {
            "CRR3" => {
                if toks.len() != 15 {
                    return Err(format!("CRR3 expected 15 tokens, got {}", toks.len()));
                }
                let o = eval_crr3_2026(Crr3Input {
                    reporting_year: pi(1)?,
                    cet1_cents: pi(2)?,
                    at1_cents: pi(3)?,
                    tier2_cents: pi(4)?,
                    modelled_rwa_non_sme_cents: pi(5)?,
                    standardized_rwa_non_sme_cents: pi(6)?,
                    sme_qualifying_exposure_cents: pi(7)?,
                    sme_risk_weight_bps: pi(8)?,
                    sme_eligible_art501: pb(9)?,
                    extra_buffer_bps: pi(10)?,
                    max_single_exposure_cents: pi(11)?,
                    is_gsii_to_gsii_exposure: pb(12)?,
                    kwg_national_waiver_claimed: pb(13)?,
                    epistemic_mode: pi(14)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {} {} {} {} {} {} {}",
                    o.output_floor_bps,
                    o.sme_adj_rwa_cents,
                    o.sme_rwa_relief_cents,
                    o.floor_trea_cents,
                    o.effective_trea_cents,
                    bool_to_01(o.output_floor_binding),
                    o.cet1_ratio_bps,
                    o.tier1_ratio_bps,
                    o.total_cap_ratio_bps,
                    bool_to_01(o.pillar1_compliant),
                    bool_to_01(o.mda_restriction_triggered),
                    bool_to_01(o.large_exposure_breach),
                    bool_to_01(o.eu_primacy_preempted_kwg),
                    bool_to_01(o.deontic_strict_forbidden)
                )
            }
            "WPHG" => {
                if toks.len() != 18 {
                    return Err(format!("WPHG expected 18 tokens, got {}", toks.len()));
                }
                let o = eval_wphg_2026(WphgInput {
                    prev_voting_bps: pi(1)?,
                    curr_voting_bps: pi(2)?,
                    reported_voting_bps: pi(3)?,
                    is_initial_admission_33_2: pb(4)?,
                    notice_filed: pb(5)?,
                    notice_trading_days_since_knowledge: pi(6)?,
                    issuer_publish_trading_days: pi(7)?,
                    fault_tier: pi(8)?,
                    cured_late: pb(9)?,
                    is_investment_advice_64: pb(10)?,
                    is_retail_client: pb(11)?,
                    conflict_disclosed_63_2: pb(12)?,
                    product_governance_ok_63_4: pb(13)?,
                    suitability_assessed_64_3: pb(14)?,
                    suitability_report_given_64_4: pb(15)?,
                    org_and_dora_ict_ok_80_1: pb(16)?,
                    annual_turnover_cents: pi(17)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {} {} {}",
                    o.prev_band,
                    o.curr_band,
                    bool_to_01(o.threshold_crossed_33),
                    bool_to_01(o.notice_timely_33),
                    bool_to_01(o.issuer_publish_timely_40),
                    bool_to_01(o.voting_rights_suspended_44),
                    bool_to_01(o.extended_6m_suspension_44),
                    bool_to_01(o.dividend_claims_preserved_44_1_s2),
                    bool_to_01(o.mifid_conduct_breach),
                    o.max_corporate_fine_120_cents
                )
            }
            "KAGB" => {
                if toks.len() != 15 {
                    return Err(format!("KAGB expected 15 tokens, got {}", toks.len()));
                }
                let o = eval_kagb_2026(KagbInput {
                    is_collective_investment_1_1: pb(1)?,
                    is_ogaw_1_2: pb(2)?,
                    is_spezial_aif_only: pb(3)?,
                    is_open_ended_publikums_aif: pb(4)?,
                    uses_leverage: pb(5)?,
                    redemption_lockup_years: pi(6)?,
                    aum_incl_leverage_cents: pi(7)?,
                    opted_into_full_kagb: pb(8)?,
                    has_kagb20_license: pb(9)?,
                    has_kagb44_registration: pb(10)?,
                    risk_diversified_214: pb(11)?,
                    fair_value_determinable_285: pb(12)?,
                    leverage_bps: pi(13)?,
                    max_permitted_leverage_bps: pi(14)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {}",
                    o.kagb_regime_code,
                    o.active_threshold_cents,
                    bool_to_01(o.full_license_20_required),
                    bool_to_01(o.registration_44_only),
                    bool_to_01(o.authorization_breach),
                    bool_to_01(o.risk_diversification_breach_214),
                    bool_to_01(o.asset_valuation_breach_285),
                    bool_to_01(o.leverage_limit_breach)
                )
            }
            "VAG" => {
                if toks.len() != 12 {
                    return Err(format!("VAG expected 12 tokens, got {}", toks.len()));
                }
                let o = eval_vag_2026(VagInput {
                    basic_own_funds_cents: pi(1)?,
                    ancillary_own_funds_approved_cents: pi(2)?,
                    scr_cents: pi(3)?,
                    mcr_cents: pi(4)?,
                    threatened_breach_3m: pb(5)?,
                    eiopa_adverse_situation_134_4: pb(6)?,
                    detect_year: pi(7)?,
                    detect_month: pi(8)?,
                    detect_day: pi(9)?,
                    holiday_mask: pi(10)?,
                    bafin_notified_immediately: pb(11)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {} {} {}",
                    o.total_own_funds_cents,
                    o.scr_ratio_bps,
                    o.mcr_ratio_bps,
                    bool_to_01(o.scr_covered),
                    bool_to_01(o.mcr_covered),
                    o.intervention_level,
                    o.plan_submission_months,
                    o.restore_deadline_months,
                    o.plan_due_ymd,
                    bool_to_01(o.immediate_notify_breach)
                )
            }
            "VVG" => {
                if toks.len() != 31 {
                    return Err(format!("VVG expected 31 tokens, got {}", toks.len()));
                }
                let o = eval_vvg_2026(VvgInput {
                    claim_cents: pi(1)?,
                    disclosure_breach_19: pb(2)?,
                    disclosure_fault_tier: pi(3)?,
                    textform_warning_19_5: pb(4)?,
                    insurer_knew_fact_19_5: pb(5)?,
                    would_contract_other_terms_19_4: pb(6)?,
                    disclosure_breach_causal_21_2: pb(7)?,
                    years_since_contract_21_3: pi(8)?,
                    obligation_breach_28: pb(9)?,
                    obligation_fault_tier: pi(10)?,
                    obligation_causal_28_3: pb(11)?,
                    post_claim_info_warning_28_4: pb(12)?,
                    insured_event_fault_tier_81: pi(13)?,
                    gross_negligence_cut_bps: pi(14)?,
                    first_premium_unpaid_37: pb(15)?,
                    first_premium_fault_37: pb(16)?,
                    first_premium_warning_37_2: pb(17)?,
                    subseq_dunning_valid_38_1: pb(18)?,
                    subseq_grace_days_specified: pi(19)?,
                    dunning_year: pi(20)?,
                    dunning_month: pi(21)?,
                    dunning_day: pi(22)?,
                    claim_year: pi(23)?,
                    claim_month: pi(24)?,
                    claim_day: pi(25)?,
                    subseq_unpaid_at_claim: pb(26)?,
                    holiday_mask_grace: pi(27)?,
                    holiday_mask_cure: pi(28)?,
                    horty_pro_mask: pi(29)?,
                    horty_con_mask: pi(30)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {} {} {} {} {}",
                    o.remedy_19_code,
                    o.expiry_years_21_3,
                    bool_to_01(o.disclosure_bars_payout),
                    bool_to_01(o.first_premium_bars_payout),
                    bool_to_01(o.subseq_premium_bars_payout),
                    o.grace_due_ymd,
                    o.cancel_cure_due_ymd,
                    o.cut_28_bps,
                    o.cut_81_bps,
                    o.total_reduction_bps,
                    o.payout_cents,
                    o.horty_classification_code
                )
            }
            other => return Err(format!("unknown Cluster 4 tag '{other}'")),
        };
        writeln!(writer, "{out_line}").map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_fixtures_c4(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read {path}: {e}"))?;
    let doc: Value = serde_json::from_str(&raw).map_err(|e| format!("invalid JSON: {e}"))?;
    let fixtures = doc
        .get("fixtures")
        .and_then(|v| v.as_array())
        .ok_or_else(|| "missing fixtures array".to_string())?;
    let mut passed = 0usize;
    let total = fixtures.len();
    for fx in fixtures {
        let id = fx.get("id").and_then(|v| v.as_str()).unwrap_or("?");
        let kind = fx
            .get("kind")
            .and_then(|v| v.as_str())
            .ok_or_else(|| format!("{id}: missing kind"))?;
        let input = fx
            .get("input")
            .ok_or_else(|| format!("{id}: missing input"))?;
        let expected = fx
            .get("expected")
            .ok_or_else(|| format!("{id}: missing expected"))?;
        let got = match kind {
            "CRR3" => {
                let dto: Crr3InputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid Crr3Input: {e}"))?;
                eval_crr3_dto_json(&dto)
            }
            "WPHG" => {
                let dto: WphgInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid WphgInput: {e}"))?;
                eval_wphg_dto_json(&dto)
            }
            "KAGB" => {
                let dto: KagbInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid KagbInput: {e}"))?;
                eval_kagb_dto_json(&dto)
            }
            "VAG" => {
                let dto: VagInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid VagInput: {e}"))?;
                eval_vag_dto_json(&dto).map_err(|e| format!("{id}: {e}"))?
            }
            "VVG" => {
                let dto: VvgInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid VvgInput: {e}"))?;
                eval_vvg_dto_json(&dto).map_err(|e| format!("{id}: {e}"))?
            }
            other => return Err(format!("{id}: unknown kind '{other}'")),
        };
        if &got == expected {
            passed += 1;
        } else {
            eprintln!("FAIL {id} ({kind}):\n  got:      {got}\n  expected: {expected}");
        }
    }
    println!("CLUSTER4_FIXTURES_RESULT {passed}/{total}");
    Ok(passed == total)
}

fn run_batch_c5_proc() -> Result<(), String> {
    use normvm_core::cluster5_proc::*;
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::new();

    loop {
        line.clear();
        let bytes = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if bytes == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let toks: Vec<&str> = trimmed.split_whitespace().collect();
        let pi = |idx: usize| -> Result<i64, String> {
            toks[idx].parse().map_err(|e| format!("i64[{idx}]: {e}"))
        };
        let pb = |idx: usize| -> Result<bool, String> { parse_bool_01(toks[idx]) };
        let out_line = match toks[0] {
            "ZPO" => {
                if toks.len() != 17 {
                    return Err(format!("ZPO expected 17 tokens, got {}", toks.len()));
                }
                let o = eval_zpo_2026(ZpoInput {
                    venue_general_or_29_ok: pb(1)?,
                    grievance_cents: pi(2)?,
                    leave_granted_511_2_2: pb(3)?,
                    is_default_judgment_339: pb(4)?,
                    service_abroad_339_2: pb(5)?,
                    judgment_served_517: pb(6)?,
                    event_year: pi(7)?,
                    event_month: pi(8)?,
                    event_day: pi(9)?,
                    filing_year: pi(10)?,
                    filing_month: pi(11)?,
                    filing_day: pi(12)?,
                    holiday_mask: pi(13)?,
                    claimant_fact_proven: pb(14)?,
                    respondent_defense_proven: pb(15)?,
                    epistemic_mode: pi(16)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {} {}",
                    bool_to_01(o.venue_ok),
                    bool_to_01(o.appeal_admissible_511),
                    o.deadline_ymd,
                    o.brief_deadline_ymd,
                    bool_to_01(o.filing_timely),
                    bool_to_01(o.default_judgment_risk_331),
                    bool_to_01(o.claimant_claim_strict),
                    bool_to_01(o.respondent_defense_strict),
                    bool_to_01(o.non_liquet_claim_defeated)
                )
            }
            "VWVFG" => {
                if toks.len() != 17 {
                    return Err(format!("VWVFG expected 17 tokens, got {}", toks.len()));
                }
                let o = eval_vwvfg_2026(VwvfgInput {
                    is_administrative_act_35: pb(1)?,
                    dispatch_mode_41: pi(2)?,
                    dispatch_year: pi(3)?,
                    dispatch_month: pi(4)?,
                    dispatch_day: pi(5)?,
                    actual_receipt_days_after_dispatch: pi(6)?,
                    holiday_mask: pi(7)?,
                    is_lawful: pb(8)?,
                    nullity_catalogue_44_2: pb(9)?,
                    grave_manifest_defect_44_1: pb(10)?,
                    is_beneficial_money_va_48_2: pb(11)?,
                    trust_worthy_48_2: pb(12)?,
                    trust_excluded_48_2_s3: pb(13)?,
                    fraud_or_coercion_48_2_s3_1: pb(14)?,
                    years_since_knowledge_48_4: pi(15)?,
                    revocation_ground_49_2: pb(16)?,
                });
                format!(
                    "{} {} {} {} {} {}",
                    o.service_effective_ymd,
                    o.va_validity_code,
                    bool_to_01(o.va_legally_effective_43),
                    bool_to_01(o.withdrawal_48_permitted),
                    bool_to_01(o.revocation_49_permitted),
                    bool_to_01(o.limitation_tolled_53)
                )
            }
            "VWGO" => {
                if toks.len() != 19 {
                    return Err(format!("VWGO expected 19 tokens, got {}", toks.len()));
                }
                let o = eval_vwgo_2026(VwgoInput {
                    public_law_non_const_40: pb(1)?,
                    special_court_assigned_40: pb(2)?,
                    standing_42_2: pb(3)?,
                    remedy_instruction_valid_58: pb(4)?,
                    vorverfahren_completed_68: pb(5)?,
                    vorverfahren_waived_68_1: pb(6)?,
                    months_without_decision_75: pi(7)?,
                    sufficient_cause_75: pb(8)?,
                    service_year: pi(9)?,
                    service_month: pi(10)?,
                    service_day: pi(11)?,
                    filing_year: pi(12)?,
                    filing_month: pi(13)?,
                    filing_day: pi(14)?,
                    holiday_mask: pi(15)?,
                    immediate_exec_kind_80_2: pi(16)?,
                    written_reason_80_3: pb(17)?,
                    prior_agency_stay_denied_80_6: pb(18)?,
                });
                format!(
                    "{} {} {} {} {} {} {} {}",
                    bool_to_01(o.recourse_40_ok),
                    bool_to_01(o.vorverfahren_satisfied),
                    o.deadline_months_58,
                    o.action_deadline_ymd,
                    bool_to_01(o.filing_timely),
                    bool_to_01(o.action_admissible),
                    bool_to_01(o.suspensive_effect_80_1),
                    bool_to_01(o.interim_80_5_admissible)
                )
            }
            "FAMFG" => {
                if toks.len() != 16 {
                    return Err(format!("FAMFG expected 16 tokens, got {}", toks.len()));
                }
                let o = eval_famfg_2026(FamfgInput {
                    is_family_dispute_113: pb(1)?,
                    is_pecuniary_matter_61: pb(2)?,
                    grievance_cents: pi(3)?,
                    leave_granted_61_2: pb(4)?,
                    is_expedited_2w_63_2: pb(5)?,
                    remedy_instruction_valid_17_2: pb(6)?,
                    notice_year: pi(7)?,
                    notice_month: pi(8)?,
                    notice_day: pi(9)?,
                    filing_year: pi(10)?,
                    filing_month: pi(11)?,
                    filing_day: pi(12)?,
                    holiday_mask: pi(13)?,
                    horty_pro_mask: pi(14)?,
                    horty_con_mask: pi(15)?,
                });
                format!(
                    "{} {} {} {} {} {} {}",
                    bool_to_01(o.ex_officio_investigation_26),
                    bool_to_01(o.zpo_regime_113),
                    bool_to_01(o.complaint_admissible_61),
                    o.deadline_ymd,
                    bool_to_01(o.filing_timely_63),
                    bool_to_01(o.reinstatement_no_fault_presumed_17_2),
                    o.horty_reinstatement_code
                )
            }
            other => return Err(format!("unknown Cluster 5-PROC tag '{other}'")),
        };
        writeln!(writer, "{out_line}").map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_batch_sgb2_reform() -> Result<(), String> {
    use normvm_core::deontic::EpistemicVal;
    use normvm_core::sgb2_reform_2026::{
        eval_sgb2_reform_2026, eval_sgb2_reform_2026_patched, Sgb2ElternzeitInput,
    };
    let stdin = io::stdin();
    let stdout = io::stdout();
    let mut reader = BufReader::with_capacity(64 * 1024, stdin.lock());
    let mut writer = BufWriter::with_capacity(64 * 1024, stdout.lock());
    let mut line = String::new();

    loop {
        line.clear();
        let bytes = reader
            .read_line(&mut line)
            .map_err(|e| format!("stdin read error: {e}"))?;
        if bytes == 0 {
            break;
        }
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let toks: Vec<&str> = trimmed.split_whitespace().collect();
        if toks.len() != 12 {
            return Err(format!("SGB2 expected 12 tokens, got {}", toks.len()));
        }
        let pi = |idx: usize| -> Result<i64, String> {
            toks[idx].parse().map_err(|e| format!("i64[{idx}]: {e}"))
        };
        let pu64 = |idx: usize| -> Result<u64, String> {
            toks[idx].parse().map_err(|e| format!("u64[{idx}]: {e}"))
        };
        let pb = |idx: usize| -> Result<bool, String> { parse_bool_01(toks[idx]) };
        let breach_val = pu64(7)?;
        let inp = Sgb2ElternzeitInput {
            child_age_months: pu64(1)?,
            beeg_15_elternzeit_active: pb(2)?,
            childcare_secured_ep: EpistemicVal::from_i64(pi(3)?),
            wichtiger_grund_ep: EpistemicVal::from_i64(pi(4)?),
            exceptional_hardship_31a3_ep: EpistemicVal::from_i64(pi(5)?),
            employer_part_time_available_ep: EpistemicVal::from_i64(pi(6)?),
            duty_breach_type: breach_val.min(255) as u8,
            cured_or_committed_31a1_s2: pb(8)?,
            personal_hearing_requested_31a2: pb(9)?,
            regelsatz_cents: pi(10)?,
            kdu_cents: pi(11)?,
        };
        let o = match toks[0] {
            "SGB2" => eval_sgb2_reform_2026(inp),
            "SGB2_PATCHED" => eval_sgb2_reform_2026_patched(inp),
            other => return Err(format!("unknown SGB2 tag '{other}'")),
        };
        writeln!(
            writer,
            "{} {} {} {} {} {} {} {} {} {} {}",
            o.zumutbarkeit_verdict.to_i64(),
            bool_to_01(o.elternzeit_collision),
            o.sanction_pct,
            o.sanction_cents,
            o.payable_regelsatz_cents,
            o.bridge_grant_euro_100_cents,
            o.kdu_payable_cents,
            bool_to_01(o.kdu_direct_to_landlord),
            bool_to_01(o.vwvfg_35a_automation_allowed),
            bool_to_01(o.vwvfg_24_fact_elicitation_required),
            o.missing_facts_mask
        )
        .map_err(|e| format!("stdout write error: {e}"))?;
        if reader.buffer().is_empty() {
            writer
                .flush()
                .map_err(|e| format!("stdout flush error: {e}"))?;
        }
    }
    writer
        .flush()
        .map_err(|e| format!("stdout flush error: {e}"))?;
    Ok(())
}

fn run_fixtures_c5_proc(path: &str) -> Result<bool, String> {
    let raw = fs::read_to_string(path).map_err(|e| format!("failed to read {path}: {e}"))?;
    let doc: Value = serde_json::from_str(&raw).map_err(|e| format!("invalid JSON: {e}"))?;
    let fixtures = doc
        .get("fixtures")
        .and_then(|v| v.as_array())
        .ok_or_else(|| "missing fixtures array".to_string())?;
    let mut passed = 0usize;
    let total = fixtures.len();
    for fx in fixtures {
        let id = fx.get("id").and_then(|v| v.as_str()).unwrap_or("?");
        let kind = fx
            .get("kind")
            .and_then(|v| v.as_str())
            .ok_or_else(|| format!("{id}: missing kind"))?;
        let input = fx
            .get("input")
            .ok_or_else(|| format!("{id}: missing input"))?;
        let expected = fx
            .get("expected")
            .ok_or_else(|| format!("{id}: missing expected"))?;
        let got = match kind {
            "ZPO" => {
                let dto: ZpoInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid ZpoInput: {e}"))?;
                eval_zpo_dto_json(&dto).map_err(|e| format!("{id}: {e}"))?
            }
            "VWVFG" => {
                let dto: VwvfgInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid VwvfgInput: {e}"))?;
                eval_vwvfg_dto_json(&dto).map_err(|e| format!("{id}: {e}"))?
            }
            "VWGO" => {
                let dto: VwgoInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid VwgoInput: {e}"))?;
                eval_vwgo_dto_json(&dto).map_err(|e| format!("{id}: {e}"))?
            }
            "FAMFG" => {
                let dto: FamfgInputDto = serde_json::from_value(input.clone())
                    .map_err(|e| format!("{id}: invalid FamfgInput: {e}"))?;
                eval_famfg_dto_json(&dto).map_err(|e| format!("{id}: {e}"))?
            }
            other => return Err(format!("{id}: unknown kind '{other}'")),
        };
        if &got == expected {
            passed += 1;
        } else {
            eprintln!("FAIL {id} ({kind}):\n  got:      {got}\n  expected: {expected}");
        }
    }
    println!("CLUSTER5_PROC_FIXTURES_RESULT {passed}/{total}");
    Ok(passed == total)
}

fn print_usage() {
    eprintln!(
        "Usage:
  normvm-cli --batch
  normvm-cli --batch-b1-bgb
  normvm-cli --batch-b1-tax
  normvm-cli --batch-b2-erbstg
  normvm-cli --batch-b2-cliffmap
  normvm-cli --batch-b3-ebilanz
  normvm-cli --batch-b3-xjustiz
  normvm-cli --batch-b4-waterfall
  normvm-cli --batch-b4-gov
  normvm-cli --batch-core-deontic
  normvm-cli --batch-core-horty
  normvm-cli --batch-c1-eval
  normvm-cli --batch-c2-eval
  normvm-cli --batch-c3-eval
  normvm-cli --batch-c4
  normvm-cli --batch-c5-proc
  normvm-cli --batch-sgb2-reform
  normvm-cli --batch-norm-ir-v21
  normvm-cli --batch-v21-sprint2
  normvm-cli --json
  normvm-cli --fixtures <path>
  normvm-cli --fixtures-b1 <path>
  normvm-cli --fixtures-b2 <path>
  normvm-cli --fixtures-b3 <path>
  normvm-cli --fixtures-b4 <path>
  normvm-cli --fixtures-c1 <path>
  normvm-cli --fixtures-c2 <path>
  normvm-cli --fixtures-c3 <path>
  normvm-cli --fixtures-c4 <path>
  normvm-cli --fixtures-c5-proc <path>
  normvm-cli --eval-erbstg-json [<json-or-stdin>]
  normvm-cli --eval-verbund-json [<json-or-stdin>]
  normvm-cli --eval-cliffmap-json [<json-or-stdin>]
  normvm-cli --scan-erbstg-json [<json-or-stdin>]
  normvm-cli --eval-ebilanz-json [<json-or-stdin>]
  normvm-cli --parse-xjustiz-json [<json-or-stdin>]
  normvm-cli --eval-waterfall-json [<json-or-stdin>]
  normvm-cli --eval-gmbhg-gov-json [<json-or-stdin>]
  normvm-cli --scan-waterfall-json [<json-or-stdin>]
  normvm-cli --eval-deontic-json [<json-or-path-or-stdin>]
  normvm-cli --eval-horty-json [<json-or-path-or-stdin>]
  normvm-cli --cure <state_json> [--max-depth <n>]"
    );
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 2 {
        print_usage();
        process::exit(2);
    }

    match args[1].as_str() {
        "--batch" => {
            if let Err(e) = run_batch() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b1-bgb" => {
            if let Err(e) = run_batch_b1_bgb() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b1-tax" => {
            if let Err(e) = run_batch_b1_tax() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b2-erbstg" => {
            if let Err(e) = run_batch_b2_erbstg() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b2-cliffmap" => {
            if let Err(e) = run_batch_b2_cliffmap() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b3-ebilanz" => {
            if let Err(e) = run_batch_b3_ebilanz() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b3-xjustiz" => {
            if let Err(e) = run_batch_b3_xjustiz() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b4-waterfall" => {
            if let Err(e) = run_batch_b4_waterfall() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-b4-gov" => {
            if let Err(e) = run_batch_b4_gov() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-core-deontic" => {
            if let Err(e) = run_batch_core_deontic() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-core-horty" => {
            if let Err(e) = run_batch_core_horty() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-c1-eval" => {
            if let Err(e) = run_batch_c1_eval() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-c2-eval" => {
            if let Err(e) = run_batch_c2_eval() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-c3-eval" => {
            if let Err(e) = run_batch_c3_eval() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-norm-ir-v21" => {
            if let Err(e) = run_batch_norm_ir_v21() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-v21-sprint2" => {
            if let Err(e) = run_batch_v21_sprint2() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-c4" => {
            if let Err(e) = run_batch_c4() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-c5-proc" => {
            if let Err(e) = run_batch_c5_proc() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--batch-sgb2-reform" => {
            if let Err(e) = run_batch_sgb2_reform() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--json" => {
            if let Err(e) = run_json() {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--fixtures" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures requires <path>");
                process::exit(2);
            };
            match run_fixtures(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-b1" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-b1 requires <path>");
                process::exit(2);
            };
            match run_fixtures_b1(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-b2" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-b2 requires <path>");
                process::exit(2);
            };
            match run_fixtures_b2(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-b3" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-b3 requires <path>");
                process::exit(2);
            };
            match run_fixtures_b3(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-b4" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-b4 requires <path>");
                process::exit(2);
            };
            match run_fixtures_b4(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-c1" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-c1 requires <path>");
                process::exit(2);
            };
            match run_fixtures_c1(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-c2" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-c2 requires <path>");
                process::exit(2);
            };
            match run_fixtures_c2(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-c3" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-c3 requires <path>");
                process::exit(2);
            };
            match run_fixtures_c3(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-c4" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-c4 requires <path>");
                process::exit(2);
            };
            match run_fixtures_c4(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--fixtures-c5-proc" => {
            let Some(path) = args.get(2) else {
                eprintln!("Error: --fixtures-c5-proc requires <path>");
                process::exit(2);
            };
            match run_fixtures_c5_proc(path) {
                Ok(true) => process::exit(0),
                Ok(false) => process::exit(1),
                Err(e) => {
                    eprintln!("Error: {e}");
                    process::exit(1);
                }
            }
        }
        "--eval-erbstg-json" => {
            if let Err(e) = run_eval_erbstg_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-verbund-json" => {
            if let Err(e) = run_eval_verbund_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-cliffmap-json" => {
            if let Err(e) = run_eval_cliffmap_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--scan-erbstg-json" => {
            if let Err(e) = run_scan_erbstg_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-ebilanz-json" => {
            if let Err(e) = run_eval_ebilanz_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--parse-xjustiz-json" => {
            if let Err(e) = run_parse_xjustiz_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-waterfall-json" => {
            if let Err(e) = run_eval_waterfall_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-gmbhg-gov-json" => {
            if let Err(e) = run_eval_gmbhg_gov_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--scan-waterfall-json" => {
            if let Err(e) = run_scan_waterfall_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-deontic-json" => {
            if let Err(e) = run_eval_deontic_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--eval-horty-json" => {
            if let Err(e) = run_eval_horty_json(args.get(2)) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--cure" => {
            let Some(state_json) = args.get(2) else {
                eprintln!("Error: --cure requires <state_json>");
                process::exit(2);
            };
            let mut max_depth = MAX_CURE_DEPTH;
            if args.get(3).map(String::as_str) == Some("--max-depth") {
                let Some(d_str) = args.get(4) else {
                    eprintln!("Error: --max-depth requires <n>");
                    process::exit(2);
                };
                max_depth = d_str.parse().unwrap_or_else(|_| {
                    eprintln!("Error: invalid max_depth '{d_str}'");
                    process::exit(2);
                });
            }
            if let Err(e) = run_cure(state_json, max_depth) {
                eprintln!("Error: {e}");
                process::exit(1);
            }
        }
        "--provenance" => {
            use normvm_core::provenance::{
                normvm_domain_commitment, NORMVM_AUTHOR, NORMVM_DATA_LICENSE_SPDX,
                NORMVM_LICENSE_SPDX, NORMVM_PROVENANCE_TAG, NORMVM_REPOSITORY,
            };
            let out = json!({
                "author": NORMVM_AUTHOR,
                "license": NORMVM_LICENSE_SPDX,
                "data_license": NORMVM_DATA_LICENSE_SPDX,
                "provenance_tag": NORMVM_PROVENANCE_TAG,
                "repository": NORMVM_REPOSITORY,
                "domain_commitment_hex": format!("{:016x}", normvm_domain_commitment(b"normvm-cli", 20261210)),
            });
            println!("{}", serde_json::to_string_pretty(&out).unwrap());
        }
        _ => {
            print_usage();
            process::exit(2);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn mk_deontic_rule_json(rule_id: i64, defeats: Vec<i64>) -> Value {
        json!({
            "rule_id": rule_id,
            "modality": 3,
            "target_action": 1,
            "priority_rank": 1,
            "defeats": defeats,
            "is_contested_bridge": false,
            "premise_kind": 3,
            "premise_env_id": 99
        })
    }

    #[test]
    fn test_handle_json_deontic_bounds() {
        let rules_ok: Vec<Value> = (0..MAX_DEONTIC_RULES)
            .map(|i| mk_deontic_rule_json(i as i64 + 1, vec![]))
            .collect();
        let ok_req = JsonToolRequest {
            tool: "eval_deontic_ruleset_v2".to_string(),
            arguments: json!({
                "input": {
                    "rules": rules_ok,
                    "do_action": 1,
                    "omit_action": 2,
                    "contested_dim_k": 8
                }
            }),
        };
        let ok_resp = handle_json_request(ok_req).expect("boundary rule count should succeed");
        assert_eq!(ok_resp["total_corners_count"], 256);

        let rules_over: Vec<Value> = (0..=MAX_DEONTIC_RULES)
            .map(|i| mk_deontic_rule_json(i as i64 + 1, vec![]))
            .collect();
        let over_req = JsonToolRequest {
            tool: "eval_deontic_ruleset_v2".to_string(),
            arguments: json!({
                "input": {
                    "rules": rules_over,
                    "do_action": 1,
                    "omit_action": 2,
                    "contested_dim_k": 8
                }
            }),
        };
        let err = handle_json_request(over_req).expect_err("over-limit rule count must fail");
        assert!(err.contains("exceeds limit"));

        let defeats_over: Vec<i64> = (0..=MAX_DEFEATS_PER_RULE).map(|i| i as i64 + 100).collect();
        let defeats_req = JsonToolRequest {
            tool: "eval_deontic_ruleset_v2".to_string(),
            arguments: json!({
                "input": {
                    "rules": [mk_deontic_rule_json(1, defeats_over)],
                    "do_action": 1,
                    "omit_action": 2,
                    "contested_dim_k": 0
                }
            }),
        };
        let err = handle_json_request(defeats_req).expect_err("over-limit defeats must fail");
        assert!(err.contains("exceeds limit"));
    }

    #[test]
    fn test_handle_json_horty_bounds() {
        let cases_ok: Vec<Value> = (0..MAX_HORTY_CASES)
            .map(|i| {
                json!({
                    "case_id": i as i64 + 1,
                    "pro_mask": 1,
                    "con_mask": 0,
                    "verdict": 0
                })
            })
            .collect();
        let ok_req = JsonToolRequest {
            tool: "eval_horty_precedent_v2".to_string(),
            arguments: json!({
                "input": {
                    "cases": cases_ok,
                    "query_pro_mask": 1,
                    "query_con_mask": 0
                }
            }),
        };
        let ok_resp = handle_json_request(ok_req).expect("boundary case count should succeed");
        assert_eq!(ok_resp["supporting_safe_count"], MAX_HORTY_CASES as i64);

        let cases_over: Vec<Value> = (0..=MAX_HORTY_CASES)
            .map(|i| {
                json!({
                    "case_id": i as i64 + 1,
                    "pro_mask": 1,
                    "con_mask": 0,
                    "verdict": 0
                })
            })
            .collect();
        let over_req = JsonToolRequest {
            tool: "eval_horty_precedent_v2".to_string(),
            arguments: json!({
                "input": {
                    "cases": cases_over,
                    "query_pro_mask": 1,
                    "query_con_mask": 0
                }
            }),
        };
        let err = handle_json_request(over_req).expect_err("over-limit case count must fail");
        assert!(err.contains("exceeds limit"));
    }

    use std::sync::atomic::{AtomicU64, Ordering};

    struct TempDirGuard {
        path: PathBuf,
    }

    impl TempDirGuard {
        fn new(label: &str) -> Self {
            static COUNTER: AtomicU64 = AtomicU64::new(0);
            let id = COUNTER.fetch_add(1, Ordering::Relaxed);
            let path = env::temp_dir().join(format!(
                "normvm-cli-test-{}-{}-{}",
                label,
                process::id(),
                id
            ));
            fs::create_dir_all(&path).expect("create temp test dir");
            Self { path }
        }
    }

    impl Drop for TempDirGuard {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.path);
        }
    }

    fn repo_fixtures_dir() -> PathBuf {
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../fixtures")
    }

    #[test]
    fn test_eval_fixtures_json_accepts_valid_golden_fixture() {
        let base = repo_fixtures_dir();
        let res_prefixed =
            eval_fixtures_json_in(&base, "fixtures/week_01.json").expect("prefixed path works");
        assert_eq!(res_prefixed["all_passed"], json!(true));
        assert!(res_prefixed["total"].as_u64().unwrap_or(0) > 0);

        let res_relative =
            eval_fixtures_json_in(&base, "week_01.json").expect("relative path works");
        assert_eq!(res_relative["all_passed"], json!(true));
        assert_eq!(res_relative["total"], res_prefixed["total"]);
    }

    #[test]
    fn test_eval_fixtures_json_rejects_traversal_and_absolute_paths() {
        let base = repo_fixtures_dir();
        let abs_valid = fs::canonicalize(base.join("week_01.json"))
            .expect("canonicalize week_01.json")
            .to_string_lossy()
            .into_owned();

        let bad_paths = [
            "",
            "../Cargo.toml",
            "../run/mcp-verify-fixtures-path-traversal/canary_fixture.json",
            "fixtures/../fixtures/week_01.json",
            "sub/../../week_01.json",
            "/etc/passwd",
            "/dev/zero",
            &abs_valid,
            "week_01.txt",
            "fixtures",
            "fixtures/",
            "week_01.json\0.json",
            "fixtures\\week_01.json",
        ];

        for bad in bad_paths {
            let err = eval_fixtures_json_in(&base, bad)
                .expect_err(&format!("expected rejection for '{bad}'"));
            assert_eq!(err, INVALID_FIXTURE_PATH_MSG);
        }
    }

    #[test]
    fn test_eval_fixtures_json_missing_base_dir_does_not_panic() {
        let tmp = TempDirGuard::new("missing-base");
        let missing_base = tmp.path.join("nonexistent_fixtures");
        let err = eval_fixtures_json_in(&missing_base, "fixtures/week_01.json")
            .expect_err("missing base dir must error cleanly");
        assert_eq!(err, INVALID_FIXTURE_PATH_MSG);
    }

    #[test]
    #[cfg(unix)]
    fn test_eval_fixtures_json_rejects_symlink_escape() {
        use std::os::unix::fs::symlink;

        let tmp = TempDirGuard::new("symlink-escape");
        let fixtures_dir = tmp.path.join("fixtures");
        fs::create_dir_all(&fixtures_dir).expect("create fixtures dir");

        let outside_file = tmp.path.join("canary_fixture.json");
        let golden = fs::read_to_string(repo_fixtures_dir().join("week_01.json"))
            .expect("read golden fixture");
        fs::write(&outside_file, golden).expect("write outside fixture");

        let escape_link = fixtures_dir.join("escape.json");
        symlink(&outside_file, &escape_link).expect("create escape symlink");

        let err = eval_fixtures_json_in(&fixtures_dir, "fixtures/escape.json")
            .expect_err("symlink escape must be rejected");
        assert_eq!(err, INVALID_FIXTURE_PATH_MSG);
    }

    #[test]
    fn test_eval_fixtures_json_rejects_directory_as_non_regular_file() {
        let tmp = TempDirGuard::new("dir-file");
        let fixtures_dir = tmp.path.join("fixtures");
        let fake_json_dir = fixtures_dir.join("not_a_file.json");
        fs::create_dir_all(&fake_json_dir).expect("create directory with .json suffix");

        let err = eval_fixtures_json_in(&fixtures_dir, "fixtures/not_a_file.json")
            .expect_err("directory must be rejected");
        assert_eq!(err, INVALID_FIXTURE_PATH_MSG);
    }

    #[test]
    #[cfg(unix)]
    fn test_eval_fixtures_json_rejects_fifo_without_blocking() {
        let tmp = TempDirGuard::new("fifo");
        let fixtures_dir = tmp.path.join("fixtures");
        fs::create_dir_all(&fixtures_dir).expect("create fixtures dir");

        let fifo_path = fixtures_dir.join("pipe.json");
        let status = process::Command::new("mkfifo")
            .arg(&fifo_path)
            .status()
            .expect("run mkfifo");
        assert!(status.success(), "mkfifo failed");

        let err = eval_fixtures_json_in(&fixtures_dir, "fixtures/pipe.json")
            .expect_err("FIFO must be rejected");
        assert_eq!(err, INVALID_FIXTURE_PATH_MSG);
    }

    #[test]
    fn test_eval_fixtures_json_rejects_oversized_file() {
        let tmp = TempDirGuard::new("oversized");
        let fixtures_dir = tmp.path.join("fixtures");
        fs::create_dir_all(&fixtures_dir).expect("create fixtures dir");

        let big_file = fixtures_dir.join("huge.json");
        let payload = vec![b' '; (MAX_FIXTURE_FILE_BYTES as usize) + 1];
        fs::write(&big_file, payload).expect("write oversized file");

        let err = eval_fixtures_json_in(&fixtures_dir, "fixtures/huge.json")
            .expect_err("oversized file must be rejected");
        assert_eq!(err, OVERSIZED_FIXTURE_MSG);
    }

    #[test]
    fn test_eval_fixtures_json_sanitizes_parse_errors() {
        let tmp = TempDirGuard::new("bad-json");
        let fixtures_dir = tmp.path.join("fixtures");
        fs::create_dir_all(&fixtures_dir).expect("create fixtures dir");

        let bad_json = fixtures_dir.join("broken.json");
        fs::write(&bad_json, "{ not valid json").expect("write invalid json");

        let err = eval_fixtures_json_in(&fixtures_dir, "fixtures/broken.json")
            .expect_err("invalid JSON must be rejected");
        assert_eq!(err, INVALID_FIXTURE_JSON_MSG);
    }

    fn load_mcp_tools_schema() -> Value {
        let schema_path =
            PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../schemas/mcp_tools.json");
        let raw = fs::read_to_string(&schema_path)
            .unwrap_or_else(|e| panic!("failed to read {}: {e}", schema_path.display()));
        serde_json::from_str(&raw)
            .unwrap_or_else(|e| panic!("failed to parse {}: {e}", schema_path.display()))
    }

    fn extract_dispatched_tool_names() -> Vec<String> {
        let src = include_str!("main.rs");
        let fn_start = src
            .find("fn handle_json_request(")
            .expect("handle_json_request must exist in main.rs");
        let after_fn = &src[fn_start..];
        let match_start = after_fn
            .find("match req.tool.as_str() {")
            .expect("match req.tool.as_str() must exist in handle_json_request");
        let body = &after_fn[match_start + "match req.tool.as_str() {".len()..];

        let mut tools = Vec::new();
        let mut depth: i32 = 1;
        for line in body.lines() {
            let trimmed = line.trim();
            if depth == 1 && trimmed.starts_with('"') {
                if let Some(end_quote) = trimmed[1..].find('"') {
                    let after_quote = trimmed[end_quote + 2..].trim_start();
                    if after_quote.starts_with("=>") {
                        tools.push(trimmed[1..=end_quote].to_string());
                    }
                }
            }
            for ch in line.chars() {
                match ch {
                    '{' => depth += 1,
                    '}' => depth -= 1,
                    _ => {}
                }
            }
            if depth <= 0 {
                break;
            }
        }
        tools
    }

    fn collect_schema_refs(val: &Value, path: &str, out: &mut Vec<(String, String)>) {
        match val {
            Value::Object(map) => {
                if let Some(r) = map.get("$ref") {
                    let ref_str = r
                        .as_str()
                        .unwrap_or_else(|| panic!("non-string $ref at {path}: {r}"))
                        .to_string();
                    out.push((path.to_string(), ref_str));
                }
                for (k, v) in map {
                    collect_schema_refs(v, &format!("{path}.{k}"), out);
                }
            }
            Value::Array(arr) => {
                for (i, v) in arr.iter().enumerate() {
                    collect_schema_refs(v, &format!("{path}[{i}]"), out);
                }
            }
            _ => {}
        }
    }

    fn resolve_schema<'a>(
        schema: &'a Value,
        defs: &'a serde_json::Map<String, Value>,
    ) -> &'a Value {
        if let Some(ref_str) = schema.get("$ref").and_then(|v| v.as_str()) {
            let name = ref_str
                .strip_prefix("#/definitions/")
                .unwrap_or_else(|| panic!("unsupported $ref '{ref_str}'"));
            let target = defs
                .get(name)
                .unwrap_or_else(|| panic!("unresolved $ref '{ref_str}'"));
            resolve_schema(target, defs)
        } else {
            schema
        }
    }

    fn synthesize_value(
        schema: &Value,
        defs: &serde_json::Map<String, Value>,
        required_only: bool,
    ) -> Value {
        let s = resolve_schema(schema, defs);
        if let Some(c) = s.get("const") {
            return c.clone();
        }
        if let Some(d) = s.get("default") {
            return d.clone();
        }
        if let Some(en) = s.get("enum").and_then(|v| v.as_array()) {
            if let Some(first) = en.first() {
                return first.clone();
            }
        }

        let ty = match s.get("type") {
            Some(Value::String(t)) => t.as_str(),
            Some(Value::Array(arr)) => arr
                .iter()
                .filter_map(|v| v.as_str())
                .find(|&t| t != "null")
                .unwrap_or("null"),
            _ => {
                if s.get("properties").is_some() {
                    "object"
                } else {
                    "null"
                }
            }
        };

        match ty {
            "boolean" => json!(false),
            "integer" => {
                let min = s.get("minimum").and_then(|v| v.as_i64());
                let max = s.get("maximum").and_then(|v| v.as_i64());
                let v = match (min, max) {
                    (Some(lo), Some(hi)) => lo.min(hi),
                    (Some(lo), None) => lo,
                    (None, Some(hi)) => 0.min(hi),
                    (None, None) => 0,
                };
                json!(v)
            }
            "number" => json!(0),
            "string" => {
                let min_len = s.get("minLength").and_then(|v| v.as_u64()).unwrap_or(0) as usize;
                json!("a".repeat(min_len))
            }
            "array" => {
                let min_items = s.get("minItems").and_then(|v| v.as_u64()).unwrap_or(0) as usize;
                let mut items = Vec::with_capacity(min_items);
                if let Some(item_schema) = s.get("items") {
                    for _ in 0..min_items {
                        items.push(synthesize_value(item_schema, defs, required_only));
                    }
                }
                Value::Array(items)
            }
            "object" => {
                let mut obj = serde_json::Map::new();
                if let Some(props) = s.get("properties").and_then(|v| v.as_object()) {
                    let req_keys: Option<Vec<&str>> = if required_only {
                        Some(
                            s.get("required")
                                .and_then(|v| v.as_array())
                                .map(|arr| arr.iter().filter_map(|v| v.as_str()).collect())
                                .unwrap_or_default(),
                        )
                    } else {
                        None
                    };
                    for (k, prop_schema) in props {
                        if let Some(ref reqs) = req_keys {
                            if !reqs.contains(&k.as_str()) {
                                continue;
                            }
                        }
                        obj.insert(
                            k.clone(),
                            synthesize_value(prop_schema, defs, required_only),
                        );
                    }
                }
                Value::Object(obj)
            }
            "null" => Value::Null,
            other => panic!("unsupported JSON Schema type '{other}'"),
        }
    }

    fn assert_conforms_to_schema(
        val: &Value,
        schema: &Value,
        defs: &serde_json::Map<String, Value>,
        path: &str,
    ) {
        let s = resolve_schema(schema, defs);
        if let Some(c) = s.get("const") {
            assert_eq!(val, c, "{path}: value does not match const");
        }
        if let Some(en) = s.get("enum").and_then(|v| v.as_array()) {
            assert!(en.contains(val), "{path}: value {val} not in enum {en:?}");
        }

        if let Some(ty_val) = s.get("type") {
            let allowed: Vec<&str> = match ty_val {
                Value::String(t) => vec![t.as_str()],
                Value::Array(arr) => arr.iter().filter_map(|v| v.as_str()).collect(),
                _ => vec![],
            };
            let matches = allowed.iter().any(|&t| match t {
                "object" => val.is_object(),
                "array" => val.is_array(),
                "string" => val.is_string(),
                "boolean" => val.is_boolean(),
                "integer" => val.as_i64().is_some() || val.as_u64().is_some(),
                "number" => val.is_number(),
                "null" => val.is_null(),
                _ => false,
            });
            assert!(
                matches,
                "{path}: value {val} does not match expected type(s) {allowed:?}"
            );
        }

        if let Some(n) = val.as_i64() {
            if let Some(min) = s.get("minimum").and_then(|v| v.as_i64()) {
                assert!(n >= min, "{path}: {n} < minimum {min}");
            }
            if let Some(max) = s.get("maximum").and_then(|v| v.as_i64()) {
                assert!(n <= max, "{path}: {n} > maximum {max}");
            }
        }

        if let Some(arr) = val.as_array() {
            if let Some(min_items) = s.get("minItems").and_then(|v| v.as_u64()) {
                assert!(
                    arr.len() as u64 >= min_items,
                    "{path}: array len {} < minItems {min_items}",
                    arr.len()
                );
            }
            if let Some(max_items) = s.get("maxItems").and_then(|v| v.as_u64()) {
                assert!(
                    arr.len() as u64 <= max_items,
                    "{path}: array len {} > maxItems {max_items}",
                    arr.len()
                );
            }
            if let Some(item_schema) = s.get("items") {
                for (i, elem) in arr.iter().enumerate() {
                    assert_conforms_to_schema(elem, item_schema, defs, &format!("{path}[{i}]"));
                }
            }
        }

        if let Some(obj) = val.as_object() {
            if let Some(req) = s.get("required").and_then(|v| v.as_array()) {
                for r in req {
                    let key = r.as_str().expect("required entry must be string");
                    assert!(
                        obj.contains_key(key),
                        "{path}: missing required key '{key}'"
                    );
                }
            }
            let props = s.get("properties").and_then(|v| v.as_object());
            if s.get("additionalProperties").and_then(|v| v.as_bool()) == Some(false) {
                for k in obj.keys() {
                    assert!(
                        props.map_or(false, |p| p.contains_key(k)),
                        "{path}: unexpected additional property '{k}'"
                    );
                }
            }
            if let Some(props_map) = props {
                for (k, v) in obj {
                    if let Some(prop_schema) = props_map.get(k) {
                        assert_conforms_to_schema(v, prop_schema, defs, &format!("{path}.{k}"));
                    }
                }
            }
        }
    }

    #[test]
    fn test_mcp_tools_schema_exact_parity_with_dispatch() {
        use std::collections::BTreeSet;

        let schema = load_mcp_tools_schema();
        let tools_arr = schema["tools"]
            .as_array()
            .expect("schemas/mcp_tools.json must contain a 'tools' array");

        let dispatched_vec = extract_dispatched_tool_names();
        let mut dispatched_set = BTreeSet::new();
        for name in &dispatched_vec {
            assert!(
                dispatched_set.insert(name.clone()),
                "duplicate tool arm '{name}' in handle_json_request"
            );
        }

        let mut schema_set = BTreeSet::new();
        for tool in tools_arr {
            let name = tool["name"]
                .as_str()
                .expect("each tool in schemas/mcp_tools.json must have a string 'name'")
                .to_string();
            assert!(
                schema_set.insert(name.clone()),
                "duplicate tool '{name}' in schemas/mcp_tools.json"
            );
        }

        let missing_from_schema: Vec<_> = dispatched_set.difference(&schema_set).collect();
        let extra_in_schema: Vec<_> = schema_set.difference(&dispatched_set).collect();
        assert!(
            missing_from_schema.is_empty() && extra_in_schema.is_empty(),
            "MCP tool parity mismatch! missing_from_schema={missing_from_schema:?}, extra_in_schema={extra_in_schema:?}"
        );
        assert_eq!(dispatched_set.len(), 53, "expected 53 dispatched CLI tools");
        assert!(schema_set.contains("normvm_bgb_192_month_marker"));
        assert!(schema_set.contains("normvm_bgb_is_valid_date"));

        let err = handle_json_request(JsonToolRequest {
            tool: "nonexistent_tool_parity_check".to_string(),
            arguments: json!({}),
        })
        .expect_err("unknown tool must be rejected");
        assert!(err.contains("unknown tool"));
    }

    #[test]
    fn test_mcp_tools_schema_all_refs_resolve() {
        let schema = load_mcp_tools_schema();
        let defs = schema["definitions"]
            .as_object()
            .expect("schemas/mcp_tools.json must contain a 'definitions' object");

        let mut refs = Vec::new();
        collect_schema_refs(&schema, "$", &mut refs);
        assert!(!refs.is_empty(), "expected $ref entries in schemas/mcp_tools.json");

        for (path, ref_str) in refs {
            let def_name = ref_str.strip_prefix("#/definitions/").unwrap_or_else(|| {
                panic!("$ref at {path} must start with '#/definitions/', got '{ref_str}'")
            });
            assert!(
                defs.contains_key(def_name),
                "unresolved $ref '{ref_str}' at {path}: '{def_name}' missing from definitions"
            );
        }
    }

    fn synthesize_domain_valid_args(
        name: &str,
        input_schema: &Value,
        defs: &serde_json::Map<String, Value>,
        required_only: bool,
    ) -> Value {
        let mut args = synthesize_value(input_schema, defs, required_only);
        // Minimal domain-valid adjustments for tools with cross-field or path preconditions
        if name == "normvm_einheits_kg_verify_fixtures" {
            args["fixtures_path"] = json!("fixtures/week_01.json");
        }
        if name == "eval_tatbestand_v1" {
            args.as_object_mut().unwrap().remove("inputs");
            args["spec"] = json!({
                "protocol": "normvm.tatbestand.v1",
                "elements": [{"id": "a", "kind": "BOOL"}, {"id": "n", "kind": "DAYS", "min": 0, "max": 30}],
                "trigger": {"var": "a"},
                "holds": {"ge": [{"var": "n"}, {"int": 14}]}
            });
            args["input"] = json!({"a": true, "n": 14});
        }
        if name == "eval_tatbestand_v2" {
            args.as_object_mut().unwrap().remove("inputs");
            args["spec"] = json!({
                "protocol": "normvm.tatbestand.v2",
                "elements": [{"id": "a", "kind": "BOOL"}, {"id": "o", "kind": "BOOL"}, {"id": "n", "kind": "DAYS", "min": 0, "max": 30}],
                "trigger": {"var": "a"},
                "holds": {"all": [{"var": "o"}, {"ge": [{"var": "n"}, {"int": 14}]}]}
            });
            args["input"] = json!({"a": true, "o": "penumbra", "n": 14});
        }
        if name == "eval_norm_graph_v2" {
            args["spec"] = json!({
                "protocol": "normvm.tatbestand.v2",
                "elements": [{"id": "a", "kind": "BOOL"}, {"id": "dep", "kind": "BOOL"}],
                "trigger": {"var": "a"},
                "holds": {"all": [{"var": "a"}, {"var": "dep"}]}
            });
            args["input"] = json!({"a": true, "dep": false});
            args["bindings"] = json!([{
                "bind_elem_id": "dep",
                "relation": "requires",
                "target_spec": {
                    "protocol": "normvm.tatbestand.v2",
                    "elements": [{"id": "x", "kind": "BOOL"}],
                    "trigger": null,
                    "holds": {"var": "x"}
                },
                "target_input": {"x": true}
            }]);
        }
        args
    }

    #[test]
    fn test_mcp_tools_all_accept_schema_compliant_payload() {
        let schema = load_mcp_tools_schema();
        let defs = schema["definitions"]
            .as_object()
            .expect("schemas/mcp_tools.json must contain a 'definitions' object");
        let tools_arr = schema["tools"]
            .as_array()
            .expect("schemas/mcp_tools.json must contain a 'tools' array");
        assert_eq!(tools_arr.len(), 53);

        for tool in tools_arr {
            let name = tool["name"].as_str().expect("tool name");
            let input_schema = &tool["inputSchema"];
            let args = synthesize_domain_valid_args(name, input_schema, defs, false);
            if name == "eval_tatbestand_v1" {
                let batch_args = json!({
                    "spec": args["spec"],
                    "inputs": [{"a": true, "n": 14}, {"a": false, "n": 0}]
                });
                assert_conforms_to_schema(&batch_args, input_schema, defs, &format!("{name}[batch]"));
                let batch_res = handle_json_request(JsonToolRequest {
                    tool: name.to_string(),
                    arguments: batch_args,
                });
                assert!(
                    batch_res.is_ok(),
                    "tool '{name}' rejected schema-compliant batch payload: {:?}",
                    batch_res.err()
                );
            }
            if name == "eval_tatbestand_v2" {
                let batch_args = json!({
                    "spec": args["spec"],
                    "inputs": [{"a": true, "o": "penumbra", "n": 14}, {"a": false, "o": false, "n": 0}]
                });
                assert_conforms_to_schema(&batch_args, input_schema, defs, &format!("{name}[batch]"));
                let batch_res = handle_json_request(JsonToolRequest {
                    tool: name.to_string(),
                    arguments: batch_args,
                });
                assert!(
                    batch_res.is_ok(),
                    "tool '{name}' rejected schema-compliant batch payload: {:?}",
                    batch_res.err()
                );
            }

            assert_conforms_to_schema(&args, input_schema, defs, name);

            if name == "normvm_einheits_kg_verify_fixtures" {
                let fixtures_path = args["fixtures_path"]
                    .as_str()
                    .expect("fixtures_path string");
                let res = eval_fixtures_json_in(&repo_fixtures_dir(), fixtures_path)
                    .unwrap_or_else(|e| panic!("tool '{name}' failed fixture verification: {e}"));
                assert_eq!(res["all_passed"], json!(true));
                // Also confirm handle_json_request recognizes the tool and parses 'fixtures_path'
                match handle_json_request(JsonToolRequest {
                    tool: name.to_string(),
                    arguments: args,
                }) {
                    Ok(v) => assert_eq!(v["all_passed"], json!(true)),
                    Err(e) => assert_eq!(
                        e, INVALID_FIXTURE_PATH_MSG,
                        "unexpected argument/dispatch error for '{name}': {e}"
                    ),
                }
                continue;
            }

            let res = handle_json_request(JsonToolRequest {
                tool: name.to_string(),
                arguments: args.clone(),
            });
            assert!(
                res.is_ok(),
                "tool '{name}' rejected schema-compliant payload {args}: {:?}",
                res.err()
            );
        }
    }

    #[test]
    fn test_cluster4_5_json_rejects_extreme_dates_and_offsets() {
        let cases = [
            (
                "eval_zpo_2026",
                "event_year",
                serde_json::json!({
                    "input": {
                        "venue_general_or_29_ok": true,
                        "grievance_cents": 100001,
                        "leave_granted_511_2_2": false,
                        "is_default_judgment_339": false,
                        "service_abroad_339_2": false,
                        "judgment_served_517": true,
                        "event_year": 1_000_000_000_000_000_i64,
                        "event_month": 5,
                        "event_day": 4,
                        "filing_year": 2026,
                        "filing_month": 6,
                        "filing_day": 5,
                        "holiday_mask": 0,
                        "claimant_fact_proven": true,
                        "respondent_defense_proven": false,
                        "epistemic_mode": 1
                    }
                }),
            ),
            (
                "eval_vwvfg_2026",
                "actual_receipt_days_after_dispatch",
                serde_json::json!({
                    "input": {
                        "is_administrative_act_35": true,
                        "dispatch_mode_41": 0,
                        "dispatch_year": 2026,
                        "dispatch_month": 5,
                        "dispatch_day": 31,
                        "actual_receipt_days_after_dispatch": i64::MAX,
                        "holiday_mask": 0,
                        "is_lawful": true,
                        "nullity_catalogue_44_2": false,
                        "grave_manifest_defect_44_1": false,
                        "is_beneficial_money_va_48_2": false,
                        "trust_worthy_48_2": false,
                        "trust_excluded_48_2_s3": false,
                        "fraud_or_coercion_48_2_s3_1": false,
                        "years_since_knowledge_48_4": 0,
                        "revocation_ground_49_2": false
                    }
                }),
            ),
            (
                "eval_vwgo_2026",
                "service_year",
                serde_json::json!({
                    "input": {
                        "public_law_non_const_40": true,
                        "special_court_assigned_40": false,
                        "standing_42_2": true,
                        "remedy_instruction_valid_58": false,
                        "vorverfahren_completed_68": true,
                        "vorverfahren_waived_68_1": false,
                        "months_without_decision_75": 0,
                        "sufficient_cause_75": false,
                        "service_year": i64::MIN,
                        "service_month": 5,
                        "service_day": 4,
                        "filing_year": 2027,
                        "filing_month": 5,
                        "filing_day": 4,
                        "holiday_mask": 0,
                        "immediate_exec_kind_80_2": 0,
                        "written_reason_80_3": false,
                        "prior_agency_stay_denied_80_6": false
                    }
                }),
            ),
            (
                "eval_famfg_2026",
                "notice_year",
                serde_json::json!({
                    "input": {
                        "is_family_dispute_113": false,
                        "is_pecuniary_matter_61": true,
                        "grievance_cents": 100001,
                        "leave_granted_61_2": false,
                        "is_expedited_2w_63_2": true,
                        "remedy_instruction_valid_17_2": false,
                        "notice_year": i64::MAX,
                        "notice_month": 5,
                        "notice_day": 21,
                        "filing_year": 2026,
                        "filing_month": 6,
                        "filing_day": 5,
                        "holiday_mask": 0,
                        "horty_pro_mask": 7,
                        "horty_con_mask": 1
                    }
                }),
            ),
            (
                "eval_vag_solvency2_2026",
                "detect_year",
                serde_json::json!({
                    "input": {
                        "basic_own_funds_cents": 1000000,
                        "ancillary_own_funds_approved_cents": 0,
                        "scr_cents": 1000000,
                        "mcr_cents": 500000,
                        "threatened_breach_3m": false,
                        "eiopa_adverse_situation_134_4": false,
                        "detect_year": 1_000_000_000_000_000_i64,
                        "detect_month": 5,
                        "detect_day": 4,
                        "holiday_mask": 0,
                        "bafin_notified_immediately": true
                    }
                }),
            ),
            (
                "eval_vvg_insurance_2026",
                "subseq_grace_days_specified",
                serde_json::json!({
                    "input": {
                        "claim_cents": 10000000,
                        "disclosure_breach_19": false,
                        "disclosure_fault_tier": 0,
                        "textform_warning_19_5": true,
                        "insurer_knew_fact_19_5": false,
                        "would_contract_other_terms_19_4": false,
                        "disclosure_breach_causal_21_2": false,
                        "years_since_contract_21_3": 1,
                        "obligation_breach_28": false,
                        "obligation_fault_tier": 0,
                        "obligation_causal_28_3": false,
                        "post_claim_info_warning_28_4": true,
                        "insured_event_fault_tier_81": 0,
                        "gross_negligence_cut_bps": 0,
                        "first_premium_unpaid_37": false,
                        "first_premium_fault_37": false,
                        "first_premium_warning_37_2": false,
                        "subseq_dunning_valid_38_1": true,
                        "subseq_grace_days_specified": i64::MAX,
                        "dunning_year": 2026,
                        "dunning_month": 5,
                        "dunning_day": 21,
                        "claim_year": 2026,
                        "claim_month": 6,
                        "claim_day": 5,
                        "subseq_unpaid_at_claim": true,
                        "holiday_mask_grace": 0,
                        "holiday_mask_cure": 0,
                        "horty_pro_mask": 7,
                        "horty_con_mask": 1
                    }
                }),
            ),
        ];

        for (tool, field, arguments) in cases {
            let err = handle_json_request(JsonToolRequest {
                tool: tool.to_string(),
                arguments,
            })
            .expect_err(&format!("{tool} must reject out-of-range {field}"));
            assert!(
                err.contains("domain error:") && err.contains(field),
                "{tool} returned unexpected error: {err}"
            );
        }
    }

    #[test]
    fn test_mcp_tools_optional_omission_accepted() {
        let schema = load_mcp_tools_schema();
        let defs = schema["definitions"]
            .as_object()
            .expect("schemas/mcp_tools.json must contain a 'definitions' object");
        let tools_arr = schema["tools"]
            .as_array()
            .expect("schemas/mcp_tools.json must contain a 'tools' array");

        let find_tool = |target: &str| -> &Value {
            tools_arr
                .iter()
                .find(|t| t["name"].as_str() == Some(target))
                .unwrap_or_else(|| panic!("tool '{target}' missing from schema"))
        };

        // 1. normvm_einheits_kg_find_cure: omit optional `max_depth`
        let cure_schema = &find_tool("normvm_einheits_kg_find_cure")["inputSchema"];
        let cure_args = synthesize_value(cure_schema, defs, true);
        assert!(cure_args.get("max_depth").is_none());
        assert_conforms_to_schema(&cure_args, cure_schema, defs, "normvm_einheits_kg_find_cure");
        handle_json_request(JsonToolRequest {
            tool: "normvm_einheits_kg_find_cure".to_string(),
            arguments: cure_args,
        })
        .expect("normvm_einheits_kg_find_cure must accept omitted optional max_depth");

        // 2. normvm_estg_32a_2026: omit optional `splitting` and `adults`
        let estg_schema = &find_tool("normvm_estg_32a_2026")["inputSchema"];
        let estg_args = synthesize_value(estg_schema, defs, true);
        assert!(estg_args.get("splitting").is_none());
        assert!(estg_args.get("adults").is_none());
        assert_conforms_to_schema(&estg_args, estg_schema, defs, "normvm_estg_32a_2026");
        handle_json_request(JsonToolRequest {
            tool: "normvm_estg_32a_2026".to_string(),
            arguments: estg_args,
        })
        .expect("normvm_estg_32a_2026 must accept omitted optional splitting/adults");

        // 3. normvm_bgb_deadline: optional `input` wrapper (flat payload fallback)
        let bgb_schema = &find_tool("normvm_bgb_deadline")["inputSchema"];
        let bgb_flat = synthesize_value(&bgb_schema["properties"]["input"], defs, true);
        assert!(bgb_flat.get("input").is_none());
        assert_conforms_to_schema(&bgb_flat, bgb_schema, defs, "normvm_bgb_deadline.flat");
        handle_json_request(JsonToolRequest {
            tool: "normvm_bgb_deadline".to_string(),
            arguments: bgb_flat,
        })
        .expect("normvm_bgb_deadline must accept flat payload without 'input' wrapper");

        // 4. normvm_household_2026: optional `input` wrapper (flat payload fallback)
        let hh_schema = &find_tool("normvm_household_2026")["inputSchema"];
        let hh_flat = synthesize_value(&hh_schema["properties"]["input"], defs, true);
        assert!(hh_flat.get("input").is_none());
        assert_conforms_to_schema(&hh_flat, hh_schema, defs, "normvm_household_2026.flat");
        handle_json_request(JsonToolRequest {
            tool: "normvm_household_2026".to_string(),
            arguments: hh_flat,
        })
        .expect("normvm_household_2026 must accept flat payload without 'input' wrapper");

        // 5. All tools with required keys must also succeed when optional nested properties are omitted
        for tool in tools_arr {
            let name = tool["name"].as_str().expect("tool name");
            if matches!(
                name,
                "normvm_bgb_deadline"
                    | "normvm_household_2026"
                    | "normvm_einheits_kg_verify_fixtures"
            ) {
                continue;
            }
            let input_schema = &tool["inputSchema"];
            let args = synthesize_domain_valid_args(name, input_schema, defs, true);
            assert_conforms_to_schema(&args, input_schema, defs, name);
            let res = handle_json_request(JsonToolRequest {
                tool: name.to_string(),
                arguments: args.clone(),
            });
            assert!(
                res.is_ok(),
                "tool '{name}' rejected required-only payload {args}: {:?}",
                res.err()
            );
        }
    }

    #[test]
    fn test_mcp_tools_missing_required_fields_rejected() {
        let schema = load_mcp_tools_schema();
        let defs = schema["definitions"]
            .as_object()
            .expect("schemas/mcp_tools.json must contain a 'definitions' object");
        let tools_arr = schema["tools"]
            .as_array()
            .expect("schemas/mcp_tools.json must contain a 'tools' array");

        let mut tools_with_required = 0usize;
        for tool in tools_arr {
            let name = tool["name"].as_str().expect("tool name");
            let input_schema = &tool["inputSchema"];
            let Some(req_arr) = input_schema.get("required").and_then(|v| v.as_array()) else {
                continue;
            };
            if req_arr.is_empty() {
                continue;
            }
            tools_with_required += 1;

            let valid_args = synthesize_domain_valid_args(name, input_schema, defs, false);
            for req_key_val in req_arr {
                let req_key = req_key_val.as_str().expect("required key string");
                let mut mutated = valid_args.clone();
                mutated
                    .as_object_mut()
                    .expect("top-level args must be object")
                    .remove(req_key);

                let err = handle_json_request(JsonToolRequest {
                    tool: name.to_string(),
                    arguments: mutated.clone(),
                })
                .expect_err(&format!(
                    "tool '{name}' must reject payload missing required key '{req_key}': {mutated}"
                ));

                if name == "normvm_einheits_kg_verify_fixtures" {
                    assert_ne!(
                        err, INVALID_FIXTURE_PATH_MSG,
                        "tool '{name}' must fail argument validation when '{req_key}' is missing"
                    );
                }
                if name == "eval_tatbestand_v1"
                    || name == "eval_tatbestand_v2"
                    || name == "eval_norm_graph_v2"
                {
                    assert!(
                        err.contains(req_key),
                        "tool '{name}' error should reference missing '{req_key}', got: {err}"
                    );
                }
            }
        }
        assert_eq!(
            tools_with_required, 51,
            "expected 51 tools with top-level required fields"
        );
    }

    fn collect_nested_strict_object_paths(
        schema: &Value,
        defs: &serde_json::Map<String, Value>,
        prefix: &mut Vec<String>,
        out: &mut Vec<Vec<String>>,
    ) {
        let s = resolve_schema(schema, defs);
        if let Some(props) = s.get("properties").and_then(|v| v.as_object()) {
            for (k, prop_schema) in props {
                let resolved = resolve_schema(prop_schema, defs);
                let is_strict_obj = resolved.get("additionalProperties").and_then(|v| v.as_bool())
                    == Some(false)
                    && resolved.get("properties").is_some();
                prefix.push(k.clone());
                if is_strict_obj {
                    out.push(prefix.clone());
                    collect_nested_strict_object_paths(resolved, defs, prefix, out);
                } else if resolved.get("type").and_then(|v| v.as_str()) == Some("array") {
                    if let Some(items_schema) = resolved.get("items") {
                        let resolved_item = resolve_schema(items_schema, defs);
                        if resolved_item
                            .get("additionalProperties")
                            .and_then(|v| v.as_bool())
                            == Some(false)
                            && resolved_item.get("properties").is_some()
                        {
                            prefix.push("[0]".to_string());
                            out.push(prefix.clone());
                            collect_nested_strict_object_paths(resolved_item, defs, prefix, out);
                            prefix.pop();
                        }
                    }
                }
                prefix.pop();
            }
        }
    }

    fn inject_unknown_at_path(
        root: &mut Value,
        schema: &Value,
        defs: &serde_json::Map<String, Value>,
        path: &[String],
    ) {
        let mut cur_val = root;
        let mut cur_schema = resolve_schema(schema, defs);
        for seg in path {
            if seg == "[0]" {
                let item_schema = resolve_schema(&cur_schema["items"], defs);
                let arr = cur_val.as_array_mut().expect("expected array at [0]");
                if arr.is_empty() {
                    arr.push(synthesize_value(item_schema, defs, false));
                }
                cur_val = &mut arr[0];
                cur_schema = item_schema;
            } else {
                let next_schema = resolve_schema(&cur_schema["properties"][seg], defs);
                let obj = cur_val.as_object_mut().expect("expected object at property");
                if !obj.contains_key(seg) || obj.get(seg).map_or(false, |v| v.is_null()) {
                    obj.insert(seg.clone(), synthesize_value(next_schema, defs, false));
                }
                cur_val = obj.get_mut(seg).expect("property inserted");
                cur_schema = next_schema;
            }
        }
        cur_val
            .as_object_mut()
            .expect("target nested path must be object")
            .insert("__unexpected_unknown_field__".to_string(), json!(1));
    }

    #[test]
    fn test_mcp_tools_unknown_fields_rejected_top_and_nested() {
        let schema = load_mcp_tools_schema();
        let defs = schema["definitions"]
            .as_object()
            .expect("schemas/mcp_tools.json must contain a 'definitions' object");
        let tools_arr = schema["tools"]
            .as_array()
            .expect("schemas/mcp_tools.json must contain a 'tools' array");

        let mut top_level_tested = 0usize;
        let mut nested_tested = 0usize;

        for tool in tools_arr {
            let name = tool["name"].as_str().expect("tool name");
            let input_schema = &tool["inputSchema"];
            let valid_args = synthesize_domain_valid_args(name, input_schema, defs, false);

            // Top-level unknown key injection on all 50 tools with additionalProperties: false
            if input_schema
                .get("additionalProperties")
                .and_then(|v| v.as_bool())
                == Some(false)
            {
                top_level_tested += 1;
                let mut top_mutated = valid_args.clone();
                top_mutated
                    .as_object_mut()
                    .expect("top-level args must be object")
                    .insert("__unexpected_unknown_field__".to_string(), json!(1));
                let err = handle_json_request(JsonToolRequest {
                    tool: name.to_string(),
                    arguments: top_mutated.clone(),
                })
                .expect_err(&format!(
                    "tool '{name}' must reject top-level unknown field: {top_mutated}"
                ));
                if name == "normvm_einheits_kg_verify_fixtures" {
                    assert_ne!(
                        err, INVALID_FIXTURE_PATH_MSG,
                        "tool '{name}' must fail unknown-key guard before fixture path check"
                    );
                }
            }

            // Nested unknown key injection across every nested object with additionalProperties: false
            let mut paths = Vec::new();
            let mut prefix = Vec::new();
            collect_nested_strict_object_paths(input_schema, defs, &mut prefix, &mut paths);
            for path in paths {
                nested_tested += 1;
                let mut nested_mutated = valid_args.clone();
                inject_unknown_at_path(&mut nested_mutated, input_schema, defs, &path);
                let err = handle_json_request(JsonToolRequest {
                    tool: name.to_string(),
                    arguments: nested_mutated.clone(),
                })
                .expect_err(&format!(
                    "tool '{name}' must reject nested unknown field at {}: {nested_mutated}",
                    path.join(".")
                ));
                assert!(
                    err.contains("unknown field") || err.contains("unexpected"),
                    "tool '{name}' nested unknown field at {} should fail with unknown-field error, got: {err}",
                    path.join(".")
                );
            }
        }

        assert_eq!(
            top_level_tested, 50,
            "expected 50 tools with additionalProperties: false at top level"
        );
        assert!(
            nested_tested >= 40,
            "expected at least 40 nested strict object paths tested, got {nested_tested}"
        );
    }
}

// ---------------------------------------------------------------------------
// NormVM Tatbestand Protocol v1 (`eval_tatbestand_v1`): law-agnostic 3-valued evaluator.
// arguments = { "spec": <manifest.tatbestand>, "input": { "<element_id>": bool|int, ... } }
// ---------------------------------------------------------------------------

mod tatbestand_cli {
    use normvm_core::deontic::StatutoryVerdict;
    use normvm_core::horty::PrecedentCase;
    use normvm_core::tatbestand::{
        eval_norm_graph_v2, eval_tatbestand, eval_tatbestand_v2, validate_spec, validate_spec_v2,
        BoolExpr, BoolExprV2, CmpOp, FactValue, FactValueV2, FarkasConeV2, HortyHookV2, IntExpr,
        IntExprV2, IntInterval, KleeneBool, NormRefBindingV2, NormRefRelation, RemedySpecV2,
        TatbestandSpec, TatbestandSpecV2, TatbestandV2Outcome, Tier3HookV2, VERDICT_BIT_HOLDS,
        VERDICT_BIT_NEGATED, VERDICT_BIT_SILENT,
    };
    use serde_json::{json, Map, Value};

    pub const PROTOCOL: &str = "normvm.tatbestand.v1";
    pub const PROTOCOL_V2: &str = "normvm.tatbestand.v2";
    pub const PROTOCOL_GRAPH_V2: &str = "normvm.norm_graph.v2";
    const BOOL_KIND: &str = "BOOL";
    const INT_KINDS: [&str; 8] = ["EUR_CENTS", "BPS", "DAYS", "MONTHS", "YEARS", "COUNT", "ISO_DATE", "ENUM"];

    pub struct Element {
        pub id: String,
        pub is_bool: bool,
        pub is_iso_date: bool,
        pub min: Option<i64>,
        pub max: Option<i64>,
    }

    fn is_valid_iso_date(v: i64) -> bool {
        let y = v / 10000;
        let m = (v / 100) % 100;
        let d = v % 100;
        if !(1800..=2999).contains(&y) || !(1..=12).contains(&m) {
            return false;
        }
        let max_d = match m {
            1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
            4 | 6 | 9 | 11 => 30,
            2 => {
                if (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0) {
                    29
                } else {
                    28
                }
            }
            _ => return false,
        };
        (1..=max_d).contains(&d)
    }

    fn single_key(obj: &Map<String, Value>) -> Result<(&String, &Value), String> {
        if obj.len() != 1 {
            return Err(format!("expression object must have exactly one key, got {:?}", obj.keys().collect::<Vec<_>>()));
        }
        Ok(obj.iter().next().expect("len checked"))
    }

    fn elem_index(elems: &[Element], id: &str) -> Result<usize, String> {
        elems.iter().position(|e| e.id == id).ok_or_else(|| format!("unknown element '{id}'"))
    }

    fn pair<'a>(v: &'a Value, op: &str) -> Result<(&'a Value, &'a Value), String> {
        match v.as_array() {
            Some(a) if a.len() == 2 => Ok((&a[0], &a[1])),
            _ => Err(format!("'{op}' expects an array of exactly 2 operands")),
        }
    }

    pub fn parse_int(v: &Value, elems: &[Element]) -> Result<IntExpr, String> {
        let obj = v.as_object().ok_or("integer expression must be an object")?;
        let (k, arg) = single_key(obj)?;
        match k.as_str() {
            "var" => {
                let id = arg.as_str().ok_or("'var' expects an element id string")?;
                let i = elem_index(elems, id)?;
                if elems[i].is_bool {
                    return Err(format!("element '{id}' is BOOL but used as integer"));
                }
                Ok(IntExpr::Var(i))
            }
            "int" => arg.as_i64().map(IntExpr::Const).ok_or_else(|| "'int' expects an integer literal (no floats)".to_string()),
            "add" | "sub" | "mul" => {
                let (a, b) = pair(arg, k)?;
                let (a, b) = (Box::new(parse_int(a, elems)?), Box::new(parse_int(b, elems)?));
                Ok(match k.as_str() {
                    "add" => IntExpr::Add(a, b),
                    "sub" => IntExpr::Sub(a, b),
                    _ => IntExpr::Mul(a, b),
                })
            }
            other => Err(format!("unknown integer operator '{other}' (allowed: var, int, add, sub, mul)")),
        }
    }

    pub fn parse_bool(v: &Value, elems: &[Element]) -> Result<BoolExpr, String> {
        if let Some(b) = v.as_bool() {
            return Ok(BoolExpr::Const(b));
        }
        let obj = v.as_object().ok_or("boolean expression must be an object or true/false")?;
        let (k, arg) = single_key(obj)?;
        match k.as_str() {
            "var" => {
                let id = arg.as_str().ok_or("'var' expects an element id string")?;
                let i = elem_index(elems, id)?;
                if !elems[i].is_bool {
                    return Err(format!("element '{id}' is an integer but used as BOOL (compare it with ge/gt/...)"));
                }
                Ok(BoolExpr::Var(i))
            }
            "not" => Ok(BoolExpr::Not(Box::new(parse_bool(arg, elems)?))),
            "all" | "any" => {
                let xs = arg.as_array().ok_or_else(|| format!("'{k}' expects an array"))?;
                let parsed = xs.iter().map(|x| parse_bool(x, elems)).collect::<Result<Vec<_>, _>>()?;
                Ok(if k == "all" { BoolExpr::All(parsed) } else { BoolExpr::Any(parsed) })
            }
            "lt" | "le" | "eq" | "ne" | "ge" | "gt" => {
                let (a, b) = pair(arg, k)?;
                let op = match k.as_str() {
                    "lt" => CmpOp::Lt,
                    "le" => CmpOp::Le,
                    "eq" => CmpOp::Eq,
                    "ne" => CmpOp::Ne,
                    "ge" => CmpOp::Ge,
                    _ => CmpOp::Gt,
                };
                Ok(BoolExpr::Cmp(op, parse_int(a, elems)?, parse_int(b, elems)?))
            }
            other => Err(format!(
                "unknown boolean operator '{other}' (allowed: var, not, all, any, lt, le, eq, ne, ge, gt)"
            )),
        }
    }

    fn parse_elements(obj: &Map<String, Value>) -> Result<Vec<Element>, String> {
        let raw = obj.get("elements").and_then(|e| e.as_array()).ok_or("spec.elements must be an array")?;
        let mut elems: Vec<Element> = Vec::with_capacity(raw.len());
        for e in raw {
            let id = e.get("id").and_then(|x| x.as_str()).ok_or("element.id must be a string")?;
            if !id.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_') || id.is_empty() {
                return Err(format!("element id '{id}' must match ^[a-z0-9_]+$"));
            }
            if elems.iter().any(|x| x.id == id) {
                return Err(format!("duplicate element id '{id}'"));
            }
            let kind = e.get("kind").and_then(|x| x.as_str()).ok_or("element.kind must be a string")?;
            let is_iso_date = kind == "ISO_DATE";
            let is_bool = if kind == BOOL_KIND {
                true
            } else if INT_KINDS.contains(&kind) {
                false
            } else {
                return Err(format!("element '{id}': unknown kind '{kind}'"));
            };
            let (min, max) = (e.get("min").and_then(|x| x.as_i64()), e.get("max").and_then(|x| x.as_i64()));
            if !is_bool && (min.is_none() || max.is_none()) {
                return Err(format!("integer element '{id}' requires integer 'min' and 'max'"));
            }
            if let (Some(lo), Some(hi)) = (min, max) {
                if lo > hi {
                    return Err(format!("element '{id}': min > max"));
                }
                if is_iso_date && (!is_valid_iso_date(lo) || !is_valid_iso_date(hi)) {
                    return Err(format!("element '{id}': ISO_DATE bounds [{lo}, {hi}] must be valid YYYYMMDD dates"));
                }
            }
            elems.push(Element { id: id.to_string(), is_bool, is_iso_date, min, max });
        }
        Ok(elems)
    }

    pub fn parse_spec(spec: &Value) -> Result<(Vec<Element>, TatbestandSpec), String> {
        let obj = spec.as_object().ok_or("'spec' must be the manifest 'tatbestand' object")?;
        match obj.get("protocol").and_then(|p| p.as_str()) {
            Some(PROTOCOL) => {}
            other => return Err(format!("spec.protocol must be '{PROTOCOL}', got {other:?}")),
        }
        let elems = parse_elements(obj)?;
        let trigger = match obj.get("trigger") {
            None | Some(Value::Null) => None,
            Some(t) => Some(parse_bool(t, &elems)?),
        };
        let holds = parse_bool(obj.get("holds").ok_or("spec.holds is required")?, &elems)?;
        let spec = TatbestandSpec { element_is_bool: elems.iter().map(|e| e.is_bool).collect(), trigger, holds };
        validate_spec(&spec).map_err(|e| format!("invalid tatbestand spec: {e:?}"))?;
        Ok((elems, spec))
    }

    fn eval_single_v1(elems: &[Element], spec: &TatbestandSpec, input_v: &Value) -> Result<Value, String> {
        let input = input_v.as_object().ok_or("missing object 'input'")?;
        if input.len() != elems.len() {
            return Err(format!("input has {} keys, spec declares {} elements", input.len(), elems.len()));
        }
        let mut facts = Vec::with_capacity(elems.len());
        for e in elems {
            let val = input.get(&e.id).ok_or_else(|| format!("input missing element '{}'", e.id))?;
            if e.is_bool {
                facts.push(FactValue::Bool(val.as_bool().ok_or_else(|| format!("element '{}' must be a boolean", e.id))?));
            } else {
                let iv = val.as_i64().ok_or_else(|| format!("element '{}' must be an integer (no floats)", e.id))?;
                if e.is_iso_date && !is_valid_iso_date(iv) {
                    return Err(format!("element '{}' invalid ISO_DATE {iv} (expected valid Gregorian YYYYMMDD)", e.id));
                }
                if e.min.map_or(false, |lo| iv < lo) || e.max.map_or(false, |hi| iv > hi) {
                    return Err(format!("element '{}' value {iv} outside [{:?}, {:?}]", e.id, e.min, e.max));
                }
                facts.push(FactValue::Int(iv));
            }
        }
        let out = eval_tatbestand(spec, &facts).map_err(|e| format!("evaluation error: {e:?}"))?;
        let verdict = match out.verdict {
            StatutoryVerdict::Holds => "Holds",
            StatutoryVerdict::Negated => "Negated",
            StatutoryVerdict::Silent => "Silent",
        };
        Ok(json!({
            "protocol": PROTOCOL,
            "statutory_verdict": verdict,
            "engaged": out.engaged,
            "requirements_met": out.holds,
        }))
    }

    pub fn eval_json(arguments: &Value) -> Result<Value, String> {
        let spec_v = arguments.get("spec").ok_or("missing 'spec' (the cluster manifest 'tatbestand' object)")?;
        match (arguments.get("input"), arguments.get("inputs")) {
            (Some(_), Some(_)) => Err("specify either 'input' or 'inputs', not both".to_string()),
            (None, None) => Err("missing 'input' or 'inputs'".to_string()),
            (Some(input_v), None) => {
                let (elems, spec) = parse_spec(spec_v)?;
                eval_single_v1(&elems, &spec, input_v)
            }
            (None, Some(inputs_v)) => {
                let inputs_arr = inputs_v.as_array().ok_or("'inputs' must be an array of input objects")?;
                let (elems, spec) = parse_spec(spec_v)?;
                let mut results = Vec::with_capacity(inputs_arr.len());
                for input_v in inputs_arr {
                    results.push(eval_single_v1(&elems, &spec, input_v)?);
                }
                Ok(json!({
                    "protocol": PROTOCOL,
                    "results": results,
                }))
            }
        }
    }

    fn parse_int_v2(v: &Value, elems: &[Element]) -> Result<IntExprV2, String> {
        let obj = v.as_object().ok_or("integer v2 expression must be an object")?;
        let (k, arg) = single_key(obj)?;
        match k.as_str() {
            "var" => {
                let id = arg.as_str().ok_or("'var' expects an element id string")?;
                let i = elem_index(elems, id)?;
                if elems[i].is_bool {
                    return Err(format!("element '{id}' is BOOL but used as integer"));
                }
                Ok(IntExprV2::Var(i))
            }
            "int" => arg.as_i64().map(|x| IntExprV2::Const(x as i128)).ok_or_else(|| "'int' expects an integer literal (no floats)".to_string()),
            "add" | "sub" | "mul" | "div_floor" | "div_half_up" | "min" | "max" => {
                let (a, b) = pair(arg, k)?;
                let (a, b) = (Box::new(parse_int_v2(a, elems)?), Box::new(parse_int_v2(b, elems)?));
                Ok(match k.as_str() {
                    "add" => IntExprV2::Add(a, b),
                    "sub" => IntExprV2::Sub(a, b),
                    "mul" => IntExprV2::Mul(a, b),
                    "div_floor" => IntExprV2::DivFloor(a, b),
                    "div_half_up" => IntExprV2::DivHalfUp(a, b),
                    "min" => IntExprV2::Min(a, b),
                    _ => IntExprV2::Max(a, b),
                })
            }
            other => Err(format!("unknown v2 integer operator '{other}'")),
        }
    }

    fn parse_bool_v2(v: &Value, elems: &[Element]) -> Result<BoolExprV2, String> {
        if let Some(b) = v.as_bool() {
            return Ok(BoolExprV2::Const(b));
        }
        let obj = v.as_object().ok_or("boolean v2 expression must be an object or true/false")?;
        let (k, arg) = single_key(obj)?;
        match k.as_str() {
            "var" => {
                let id = arg.as_str().ok_or("'var' expects an element id string")?;
                let i = elem_index(elems, id)?;
                if !elems[i].is_bool {
                    return Err(format!("element '{id}' is an integer but used as BOOL"));
                }
                Ok(BoolExprV2::Var(i))
            }
            "not" => Ok(BoolExprV2::Not(Box::new(parse_bool_v2(arg, elems)?))),
            "all" | "any" => {
                let xs = arg.as_array().ok_or_else(|| format!("'{k}' expects an array"))?;
                let parsed = xs.iter().map(|x| parse_bool_v2(x, elems)).collect::<Result<Vec<_>, _>>()?;
                Ok(if k == "all" { BoolExprV2::All(parsed) } else { BoolExprV2::Any(parsed) })
            }
            "lt" | "le" | "eq" | "ne" | "ge" | "gt" => {
                let (a, b) = pair(arg, k)?;
                let op = match k.as_str() {
                    "lt" => CmpOp::Lt,
                    "le" => CmpOp::Le,
                    "eq" => CmpOp::Eq,
                    "ne" => CmpOp::Ne,
                    "ge" => CmpOp::Ge,
                    _ => CmpOp::Gt,
                };
                Ok(BoolExprV2::Cmp(op, parse_int_v2(a, elems)?, parse_int_v2(b, elems)?))
            }
            other => Err(format!("unknown v2 boolean operator '{other}'")),
        }
    }

    fn parse_tier3_hook(v: &Value, elems: &[Element]) -> Result<Tier3HookV2, String> {
        let obj = v.as_object().ok_or("tier3_hook must be an object")?;
        let atypik_ventil_idx = match obj.get("atypik_ventil_id").and_then(|x| x.as_str()) {
            Some(id) => Some(elem_index(elems, id)?),
            None => obj.get("atypik_ventil_idx").and_then(|x| x.as_u64()).map(|i| i as usize),
        };
        let rosenberg = if let Some(rb) = obj.get("rosenberg").and_then(|x| x.as_object()) {
            let c = elem_index(elems, rb.get("claim").and_then(|x| x.as_str()).ok_or("rosenberg.claim missing")?)?;
            let p = elem_index(elems, rb.get("presumption").and_then(|x| x.as_str()).ok_or("rosenberg.presumption missing")?)?;
            let r = elem_index(elems, rb.get("rebuttal").and_then(|x| x.as_str()).ok_or("rosenberg.rebuttal missing")?)?;
            Some((c, p, r))
        } else {
            None
        };
        let horty = if let Some(hk) = obj.get("horty").and_then(|x| x.as_object()) {
            let mut cases = Vec::new();
            for c in hk.get("cases").and_then(|x| x.as_array()).ok_or("horty.cases array missing")? {
                cases.push(PrecedentCase {
                    case_id: c.get("case_id").and_then(|x| x.as_i64()).ok_or("case_id missing")?,
                    pro_mask: c.get("pro_mask").and_then(|x| x.as_i64()).ok_or("pro_mask missing")?,
                    con_mask: c.get("con_mask").and_then(|x| x.as_i64()).ok_or("con_mask missing")?,
                    verdict: c.get("verdict").and_then(|x| x.as_i64()).ok_or("verdict missing")?,
                });
            }
            let parse_idx_bits = |arr: Option<&Value>| -> Result<Vec<(usize, u32)>, String> {
                let mut out = Vec::new();
                if let Some(xs) = arr.and_then(|x| x.as_array()) {
                    for p in xs {
                        let id = p.get("element_id").and_then(|x| x.as_str()).ok_or("horty index missing element_id")?;
                        let bit = p.get("bit").and_then(|x| x.as_u64()).ok_or("horty index missing bit")? as u32;
                        out.push((elem_index(elems, id)?, bit));
                    }
                }
                Ok(out)
            };
            Some(HortyHookV2 {
                cases,
                pro_indices: parse_idx_bits(hk.get("pro_factors"))?,
                con_indices: parse_idx_bits(hk.get("con_factors"))?,
            })
        } else {
            None
        };
        let farkas_cone = if let Some(fk) = obj.get("farkas_cone").and_then(|x| x.as_object()) {
            let to_i128_vec = |key: &str| -> Result<Vec<i128>, String> {
                let arr = fk.get(key).and_then(|x| x.as_array()).ok_or_else(|| format!("farkas_cone.{key} missing"))?;
                arr.iter().map(|x| x.as_i64().map(|n| n as i128).ok_or_else(|| format!("farkas_cone.{key} expects integers"))).collect()
            };
            let rows_arr = fk.get("a_rows").and_then(|x| x.as_array()).ok_or("farkas_cone.a_rows missing")?;
            let mut a_rows = Vec::with_capacity(rows_arr.len());
            for row in rows_arr {
                let r = row.as_array().ok_or("farkas_cone.a_rows must be arrays")?;
                a_rows.push(r.iter().map(|x| x.as_i64().map(|n| n as i128).ok_or_else(|| "a_rows expects ints".to_string())).collect::<Result<Vec<_>, _>>()?);
            }
            Some(FarkasConeV2 {
                a_rows,
                b: to_i128_vec("b")?,
                c: to_i128_vec("c")?,
                lam: to_i128_vec("lam")?,
                k: fk.get("k").and_then(|x| x.as_i64()).ok_or("farkas_cone.k missing")? as i128,
                tau: fk.get("tau").and_then(|x| x.as_i64()).ok_or("farkas_cone.tau missing")? as i128,
            })
        } else {
            None
        };
        Ok(Tier3HookV2 { atypik_ventil_idx, rosenberg, horty, farkas_cone })
    }

    pub fn parse_spec_v2(spec: &Value) -> Result<(Vec<Element>, TatbestandSpecV2), String> {
        let obj = spec.as_object().ok_or("'spec' must be an object")?;
        if let Some(p) = obj.get("protocol").and_then(|p| p.as_str()) {
            if !matches!(p, PROTOCOL | PROTOCOL_V2 | "normvm.pack.v1" | "normvm.pack.v2") {
                return Err(format!("unsupported protocol '{p}' for eval_tatbestand_v2"));
            }
        }
        let elems = parse_elements(obj)?;
        let trigger = match obj.get("trigger") {
            None | Some(Value::Null) => None,
            Some(t) => Some(parse_bool_v2(t, &elems)?),
        };
        let holds = parse_bool_v2(obj.get("holds").ok_or("spec.holds is required")?, &elems)?;
        let mut remedies = Vec::new();
        if let Some(rem_arr) = obj.get("remedies").and_then(|x| x.as_array()) {
            for r in rem_arr {
                let wh = r.get("when_holds").ok_or("remedy.when_holds is required")?;
                let wn = match r.get("when_negated") {
                    None | Some(Value::Null) => None,
                    Some(x) => Some(parse_int_v2(x, &elems)?),
                };
                remedies.push(RemedySpecV2 {
                    when_holds: parse_int_v2(wh, &elems)?,
                    when_negated: wn,
                });
            }
        }
        let tier3_hook = match obj.get("tier3_hook") {
            None | Some(Value::Null) => None,
            Some(t3) => Some(parse_tier3_hook(t3, &elems)?),
        };
        let parsed = TatbestandSpecV2 {
            element_is_bool: elems.iter().map(|e| e.is_bool).collect(),
            trigger,
            holds,
            remedies,
            tier3_hook,
        };
        validate_spec_v2(&parsed).map_err(|e| format!("invalid tatbestand v2 spec: {e:?}"))?;
        Ok((elems, parsed))
    }

    fn mask_to_verdicts(mask: u8) -> Vec<&'static str> {
        let mut out = Vec::new();
        if (mask & VERDICT_BIT_HOLDS) != 0 {
            out.push("Holds");
        }
        if (mask & VERDICT_BIT_NEGATED) != 0 {
            out.push("Negated");
        }
        if (mask & VERDICT_BIT_SILENT) != 0 {
            out.push("Silent");
        }
        out
    }

    fn mask_to_elem_ids(mask: u64, elems: &[Element]) -> Vec<String> {
        elems
            .iter()
            .enumerate()
            .filter_map(|(i, e)| if i < 64 && ((mask >> i) & 1) != 0 { Some(e.id.clone()) } else { None })
            .collect()
    }

    fn parse_facts_v2(input_val: &Value, elems: &[Element]) -> Result<Vec<FactValueV2>, String> {
        let input = input_val.as_object().ok_or("missing object 'input'")?;
        if input.len() != elems.len() {
            return Err(format!("input has {} keys, spec declares {} elements", input.len(), elems.len()));
        }
        let mut facts = Vec::with_capacity(elems.len());
        for e in elems {
            let val = input.get(&e.id).ok_or_else(|| format!("input missing element '{}'", e.id))?;
            if e.is_bool {
                if let Some(b) = val.as_bool() {
                    facts.push(FactValueV2::Bool(if b { KleeneBool::CoreTrue } else { KleeneBool::CoreFalse }));
                } else if let Some(s) = val.as_str() {
                    match s {
                        "penumbra" => facts.push(FactValueV2::Bool(KleeneBool::Penumbra)),
                        "missing" => facts.push(FactValueV2::Missing),
                        "true" => facts.push(FactValueV2::Bool(KleeneBool::CoreTrue)),
                        "false" => facts.push(FactValueV2::Bool(KleeneBool::CoreFalse)),
                        other => return Err(format!("element '{}' invalid bool token '{other}'", e.id)),
                    }
                } else {
                    return Err(format!("element '{}' must be bool, 'penumbra', or 'missing'", e.id));
                }
            } else if let Some(iv) = val.as_i64() {
                if e.is_iso_date && !is_valid_iso_date(iv) {
                    return Err(format!("element '{}' invalid ISO_DATE {iv} (expected valid Gregorian YYYYMMDD)", e.id));
                }
                if e.min.map_or(false, |lo| iv < lo) || e.max.map_or(false, |hi| iv > hi) {
                    return Err(format!("element '{}' value {iv} outside [{:?}, {:?}]", e.id, e.min, e.max));
                }
                facts.push(FactValueV2::Int(iv as i128));
            } else if val.as_str() == Some("missing") {
                let lo = e.min.ok_or_else(|| format!("element '{}' missing min for missing interval", e.id))?;
                let hi = e.max.ok_or_else(|| format!("element '{}' missing max for missing interval", e.id))?;
                facts.push(FactValueV2::IntRange(IntInterval { lo: lo as i128, hi: hi as i128 }));
            } else if let Some(robj) = val.as_object() {
                let lo = robj.get("lo").and_then(|x| x.as_i64()).ok_or_else(|| format!("element '{}' range requires integer 'lo'", e.id))?;
                let hi = robj.get("hi").and_then(|x| x.as_i64()).ok_or_else(|| format!("element '{}' range requires integer 'hi'", e.id))?;
                if e.is_iso_date && (!is_valid_iso_date(lo) || !is_valid_iso_date(hi)) {
                    return Err(format!("element '{}' range [{lo}, {hi}] contains invalid ISO_DATE", e.id));
                }
                if lo > hi {
                    return Err(format!("element '{}' range lo ({lo}) > hi ({hi})", e.id));
                }
                if e.min.map_or(false, |m| lo < m) || e.max.map_or(false, |m| hi > m) {
                    return Err(format!("element '{}' range [{lo}, {hi}] outside [{:?}, {:?}]", e.id, e.min, e.max));
                }
                facts.push(FactValueV2::IntRange(IntInterval { lo: lo as i128, hi: hi as i128 }));
            } else {
                return Err(format!("element '{}' must be integer, 'missing', or {{lo, hi}} object", e.id));
            }
        }
        Ok(facts)
    }

    fn outcome_v2_to_json(out: &TatbestandV2Outcome, elems: &[Element]) -> Value {
        let implicants: Vec<Value> = out
            .minimal_holds_implicants
            .iter()
            .map(|&(pos, neg)| {
                json!({
                    "pos": mask_to_elem_ids(pos, elems),
                    "neg": mask_to_elem_ids(neg, elems),
                })
            })
            .collect();
        let rem_envs: Vec<Value> = out
            .remedy_envelopes
            .iter()
            .map(|&(lo, hi)| json!({"lo": i64::try_from(lo).unwrap_or(i64::MAX), "hi": i64::try_from(hi).unwrap_or(i64::MAX)}))
            .collect();
        let tier3_json = out.tier3_result.as_ref().map(|t3| {
            let rv = t3.rosenberg_verdict.map(|v| match v {
                StatutoryVerdict::Holds => "Holds",
                StatutoryVerdict::Negated => "Negated",
                StatutoryVerdict::Silent => "Silent",
            });
            json!({
                "atypik_routed_to_human": t3.atypik_routed_to_human,
                "rosenberg_verdict": rv,
                "horty_classification": t3.horty_classification,
                "horty_supporting_safe": t3.horty_supporting_safe,
                "horty_supporting_liable": t3.horty_supporting_liable,
                "farkas_cone_verified": t3.farkas_cone_verified,
            })
        });

        json!({
            "protocol": PROTOCOL_V2,
            "verdict_envelope": mask_to_verdicts(out.exact_verdict_mask),
            "kleene_verdict_envelope": mask_to_verdicts(out.kleene_verdict_mask),
            "exact_supervaluation": out.exact_supervaluation,
            "causally_irrelevant": out.causally_irrelevant,
            "decisive_elements": mask_to_elem_ids(out.decisive_penumbra_mask, elems),
            "irrelevant_elements": mask_to_elem_ids(out.irrelevant_penumbra_mask, elems),
            "minimal_holds_implicants": implicants,
            "remedy_envelopes": rem_envs,
            "atypik_routed_to_human": out.atypik_routed_to_human,
            "tier3_result": tier3_json,
        })
    }

    pub fn eval_v2_json(arguments: &Value) -> Result<Value, String> {
        let spec_v = arguments.get("spec").ok_or("missing 'spec'")?;
        match (arguments.get("input"), arguments.get("inputs")) {
            (Some(_), Some(_)) => Err("specify either 'input' or 'inputs', not both".to_string()),
            (None, None) => Err("missing 'input' or 'inputs'".to_string()),
            (Some(input_v), None) => {
                let (elems, spec) = parse_spec_v2(spec_v)?;
                let facts = parse_facts_v2(input_v, &elems)?;
                let out = eval_tatbestand_v2(&spec, &facts).map_err(|e| format!("v2 evaluation error: {e:?}"))?;
                Ok(outcome_v2_to_json(&out, &elems))
            }
            (None, Some(inputs_v)) => {
                let inputs_arr = inputs_v.as_array().ok_or("'inputs' must be an array of input objects")?;
                let (elems, spec) = parse_spec_v2(spec_v)?;
                let mut results = Vec::with_capacity(inputs_arr.len());
                for input_v in inputs_arr {
                    let facts = parse_facts_v2(input_v, &elems)?;
                    let out = eval_tatbestand_v2(&spec, &facts).map_err(|e| format!("v2 evaluation error: {e:?}"))?;
                    results.push(outcome_v2_to_json(&out, &elems));
                }
                Ok(json!({
                    "protocol": PROTOCOL_V2,
                    "results": results,
                }))
            }
        }
    }

    fn parse_relation(rel: &str) -> Result<NormRefRelation, String> {
        match rel {
            "requires" => Ok(NormRefRelation::Requires),
            "excludes" => Ok(NormRefRelation::Excludes),
            "modifies" => Ok(NormRefRelation::Modifies),
            "quantifies" => Ok(NormRefRelation::Quantifies),
            "analogous" => Ok(NormRefRelation::Analogous),
            other => Err(format!("invalid norm_ref relation '{other}'")),
        }
    }

    fn parse_bindings_v2(bindings_v: &Value, parent_elems: &[Element], depth: usize) -> Result<Vec<NormRefBindingV2>, String> {
        if depth > 8 {
            return Err("nested bindings exceed parser depth limit".to_string());
        }
        let arr = bindings_v.as_array().ok_or("'bindings' must be an array")?;
        let mut out = Vec::with_capacity(arr.len());
        for b in arr {
            let bind_id = b.get("bind_elem_id").and_then(|x| x.as_str()).ok_or("binding missing string 'bind_elem_id'")?;
            let bind_elem_idx = elem_index(parent_elems, bind_id)?;
            let rel_s = b.get("relation").and_then(|x| x.as_str()).ok_or("binding missing string 'relation'")?;
            let relation = parse_relation(rel_s)?;
            let t_spec_v = b.get("target_spec").ok_or("binding missing 'target_spec'")?;
            let t_input_v = b.get("target_input").ok_or("binding missing 'target_input'")?;
            let (t_elems, target_spec) = parse_spec_v2(t_spec_v)?;
            let target_facts = parse_facts_v2(t_input_v, &t_elems)?;
            let nested_refs = match b.get("nested_refs") {
                None | Some(Value::Null) => Vec::new(),
                Some(nv) => parse_bindings_v2(nv, &t_elems, depth + 1)?,
            };
            out.push(NormRefBindingV2 {
                bind_elem_idx,
                relation,
                target_spec,
                target_facts,
                nested_refs,
            });
        }
        Ok(out)
    }

    pub fn eval_graph_v2_json(arguments: &Value) -> Result<Value, String> {
        let spec_v = arguments.get("spec").ok_or("missing 'spec'")?;
        let input_v = arguments.get("input").ok_or("missing object 'input'")?;
        let bindings_v = arguments.get("bindings").ok_or("missing array 'bindings'")?;
        let (elems, spec) = parse_spec_v2(spec_v)?;
        let facts = parse_facts_v2(input_v, &elems)?;
        let bindings = parse_bindings_v2(bindings_v, &elems, 0)?;
        let out = eval_norm_graph_v2(&spec, &bindings, &facts).map_err(|e| format!("norm_graph v2 error: {e:?}"))?;
        let resolved_json: Vec<Value> = out
            .resolved_ref_envelopes
            .iter()
            .zip(out.resolved_ref_remedy_bounds.iter())
            .map(|(&(idx, mask, kb), &(_, rem_opt))| {
                let kb_str = match kb {
                    KleeneBool::CoreTrue => "true",
                    KleeneBool::CoreFalse => "false",
                    KleeneBool::Penumbra => "penumbra",
                };
                if let Some((lo, hi)) = rem_opt {
                    json!({
                        "elem_id": elems[idx].id,
                        "verdict_envelope": mask_to_verdicts(mask),
                        "injected_kleene": kb_str,
                        "injected_int_range": {
                            "lo": i64::try_from(lo).unwrap_or(i64::MAX),
                            "hi": i64::try_from(hi).unwrap_or(i64::MAX),
                        },
                    })
                } else {
                    json!({
                        "elem_id": elems[idx].id,
                        "verdict_envelope": mask_to_verdicts(mask),
                        "injected_kleene": kb_str,
                    })
                }
            })
            .collect();
        Ok(json!({
            "protocol": PROTOCOL_GRAPH_V2,
            "root": outcome_v2_to_json(&out.root, &elems),
            "resolved_ref_envelopes": resolved_json,
        }))
    }

    #[cfg(test)]
    mod batch_tests {
        use super::*;

        fn sample_spec_v1() -> Value {
            json!({
                "protocol": "normvm.tatbestand.v1",
                "elements": [
                    {"id": "a", "kind": "BOOL"},
                    {"id": "n", "kind": "DAYS", "min": 0, "max": 30}
                ],
                "trigger": {"var": "a"},
                "holds": {"ge": [{"var": "n"}, {"int": 14}]}
            })
        }

        fn sample_spec_v2() -> Value {
            json!({
                "protocol": "normvm.tatbestand.v2",
                "elements": [
                    {"id": "a", "kind": "BOOL"},
                    {"id": "o", "kind": "BOOL"},
                    {"id": "n", "kind": "DAYS", "min": 0, "max": 30}
                ],
                "trigger": {"var": "a"},
                "holds": {"all": [{"var": "o"}, {"ge": [{"var": "n"}, {"int": 14}]}]},
                "remedies": [
                    {"when_holds": {"mul": [{"var": "n"}, {"int": 100}]}}
                ]
            })
        }

        #[test]
        fn test_eval_v1_single_and_batch_inputs() {
            let spec = sample_spec_v1();
            let v_holds = json!({"a": true, "n": 14});
            let v_neg = json!({"a": true, "n": 5});
            let v_silent = json!({"a": false, "n": 20});

            let s1 = eval_json(&json!({"spec": spec, "input": v_holds})).expect("single holds");
            let s2 = eval_json(&json!({"spec": spec, "input": v_neg})).expect("single neg");
            let s3 = eval_json(&json!({"spec": spec, "input": v_silent})).expect("single silent");

            assert_eq!(s1["protocol"], json!(PROTOCOL));
            assert_eq!(s1["statutory_verdict"], json!("Holds"));
            assert_eq!(s2["statutory_verdict"], json!("Negated"));
            assert_eq!(s3["statutory_verdict"], json!("Silent"));

            let batch = eval_json(&json!({
                "spec": spec,
                "inputs": [v_holds, v_neg, v_silent]
            }))
            .expect("batch v1");
            assert_eq!(batch["protocol"], json!(PROTOCOL));
            assert_eq!(batch["results"], json!([s1, s2, s3]));
        }

        #[test]
        fn test_eval_v1_empty_inputs_and_errors() {
            let spec = sample_spec_v1();

            let empty = eval_json(&json!({"spec": spec, "inputs": []})).expect("empty inputs");
            assert_eq!(empty, json!({"protocol": PROTOCOL, "results": []}));

            // Mutual exclusion: both provided
            let both = eval_json(&json!({
                "spec": spec,
                "input": {"a": true, "n": 14},
                "inputs": [{"a": true, "n": 14}]
            }))
            .expect_err("both input and inputs must error");
            assert!(both.contains("not both"), "unexpected err: {both}");

            // Mutual exclusion: neither provided
            let neither = eval_json(&json!({"spec": spec}))
                .expect_err("neither input nor inputs must error");
            assert!(neither.contains("missing"), "unexpected err: {neither}");

            // Non-array inputs
            let non_arr = eval_json(&json!({"spec": spec, "inputs": {"a": true, "n": 14}}))
                .expect_err("non-array inputs must error");
            assert!(non_arr.contains("array"), "unexpected err: {non_arr}");

            // Invalid vector inside batch
            let invalid = eval_json(&json!({
                "spec": spec,
                "inputs": [{"a": true, "n": 14}, {"a": true, "n": 999}]
            }))
            .expect_err("out-of-bounds vector in batch must error");
            assert!(invalid.contains("outside"), "unexpected err: {invalid}");
        }

        #[test]
        fn test_eval_v2_single_and_batch_inputs() {
            let spec = sample_spec_v2();
            let v_holds = json!({"a": true, "o": true, "n": 14});
            let v_pen = json!({"a": true, "o": "penumbra", "n": 20});
            let v_silent = json!({"a": false, "o": false, "n": 0});

            let s1 = eval_v2_json(&json!({"spec": spec, "input": v_holds})).expect("single v2 holds");
            let s2 = eval_v2_json(&json!({"spec": spec, "input": v_pen})).expect("single v2 penumbra");
            let s3 = eval_v2_json(&json!({"spec": spec, "input": v_silent})).expect("single v2 silent");

            assert_eq!(s1["protocol"], json!(PROTOCOL_V2));
            assert_eq!(s1["verdict_envelope"], json!(["Holds"]));
            assert_eq!(s1["remedy_envelopes"], json!([{"lo": 1400, "hi": 1400}]));
            assert_eq!(s2["verdict_envelope"], json!(["Holds", "Negated"]));
            assert_eq!(s3["verdict_envelope"], json!(["Silent"]));

            let batch = eval_v2_json(&json!({
                "spec": spec,
                "inputs": [v_holds, v_pen, v_silent]
            }))
            .expect("batch v2");
            assert_eq!(batch["protocol"], json!(PROTOCOL_V2));
            assert_eq!(batch["results"], json!([s1, s2, s3]));
        }

        #[test]
        fn test_eval_v2_empty_inputs_and_errors() {
            let spec = sample_spec_v2();

            let empty = eval_v2_json(&json!({"spec": spec, "inputs": []})).expect("empty v2 inputs");
            assert_eq!(empty, json!({"protocol": PROTOCOL_V2, "results": []}));

            // Mutual exclusion: both provided
            let both = eval_v2_json(&json!({
                "spec": spec,
                "input": {"a": true, "o": true, "n": 14},
                "inputs": [{"a": true, "o": true, "n": 14}]
            }))
            .expect_err("both input and inputs must error");
            assert!(both.contains("not both"), "unexpected err: {both}");

            // Mutual exclusion: neither provided
            let neither = eval_v2_json(&json!({"spec": spec}))
                .expect_err("neither input nor inputs must error");
            assert!(neither.contains("missing"), "unexpected err: {neither}");

            // Non-array inputs
            let non_arr = eval_v2_json(&json!({"spec": spec, "inputs": "bad"}))
                .expect_err("non-array inputs must error");
            assert!(non_arr.contains("array"), "unexpected err: {non_arr}");

            // Invalid vector inside batch
            let invalid = eval_v2_json(&json!({
                "spec": spec,
                "inputs": [{"a": true, "o": true, "n": 14}, {"a": true, "o": "bogus", "n": 14}]
            }))
            .expect_err("invalid bool token in batch must error");
            assert!(invalid.contains("invalid bool token"), "unexpected err: {invalid}");
        }
    }
}
