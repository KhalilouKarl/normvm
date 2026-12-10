import NormVM.DeonticCore
import NormVM.DirectorInsolvency2026

namespace NormVM.Clusters.Inso15bStgb266a

open NormVM.DeonticCore
open NormVM.DirectorInsolvency2026

set_option maxRecDepth 4096

def mkDirectorCase (liqAssets days : Int) (filed consent disc : Bool) (ep : Int) :
    DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := liqAssets
    liquidity_gap_duration_days := if liqAssets < 9500000 then 25 else 5
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := days
    holiday_mask := 0
    petition_filed := filed
    provisional_admin_appointed := filed && consent
    provisional_admin_consent := consent
    restructuring_measures_viable := filed
    restructuring_plan_certified := filed
    sv_contribution_due_cents := if liqAssets < 9500000 then 2000000 else 0
    sv_due_date_contested := false
    tax_claim_due_cents := if liqAssets < 9500000 then 1500000 else 0
    self_disclosure_266a6_filed := disc
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := ep
    disclosure_266a6_epistemic := ep
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def evalInsoStgbVerdict (inp : DirectorInsolvencyInput) : StatutoryVerdict :=
  let out := evalDirectorInsolvency2026 inp
  if !out.insolvency_occurred then
    .silent
  else if out.universally_safe_all_32_corners then
    .holds
  else
    .negated

theorem holds_witness :
    evalInsoStgbVerdict (mkDirectorCase 9000000 22 true true true 3) = .holds := by
  decide

theorem negated_witness :
    evalInsoStgbVerdict (mkDirectorCase 9000000 22 false false false 0) = .negated := by
  decide

theorem silent_witness :
    evalInsoStgbVerdict (mkDirectorCase 9500000 5 false false false 3) = .silent := by
  decide

theorem boundary_witness :
    let d21 := evalDirectorInsolvency2026 (mkDirectorCase 9000000 21 false false false 3)
    let d22 := evalDirectorInsolvency2026 (mkDirectorCase 9000000 22 false false false 3)
    d21.filing_margin_days_strict = 0 ∧ d22.filing_margin_days_strict = -1 ∧
    d22.sv_double_bind_possible = true := by
  decide

end NormVM.Clusters.Inso15bStgb266a
