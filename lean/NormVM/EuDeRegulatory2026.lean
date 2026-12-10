-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore
import NormVM.HortyPrecedent
import NormVM.BgbDeadlines

namespace NormVM.EuDeRegulatory2026

open NormVM.DeonticCore
open NormVM.HortyPrecedent
open NormVM.BgbDeadlines

-- =========================================================================
-- Statutory Constants (Cluster #3: EU-DE Cross-Regulatory Compliance Stack)
-- =========================================================================

def RANK_LEVEL0_EUGH : Nat := 3900
def RANK_LEVEL0_EU_SPECIALIS : Nat := 3600
def RANK_LEVEL0_EU_GENERAL : Nat := 3500
def RANK_LEVEL0_EU_DIRECTIVE : Nat := 3200
def RANK_LEVEL1_BUND : Nat := 2500
def RANK_LEVEL2_LAND : Nat := 1500
def RANK_LAYER_C_SLA : Nat := 500

def AI_ACT_ART5_EFFECTIVE_YMD : Int := 20250202
def AI_ACT_GPAI_EFFECTIVE_YMD : Int := 20250802
def AI_ACT_ANNEX3_EFFECTIVE_YMD : Int := 20260802
def AI_ACT_ANNEX1_EFFECTIVE_YMD : Int := 20270802

def BDSG_38_DPO_EMPLOYEE_THRESHOLD : Int := 20
def DORA_INITIAL_NOTIFY_HOURS : Int := 4
def BSIG_EARLY_NOTIFY_HOURS : Int := 24
def GDPR_NOTIFY_HOURS : Int := 72
def BSIG_FINAL_REPORT_MONTHS : Int := 1
def GWG_8_4_STANDARD_RETENTION_YEARS : Int := 5
def GWG_8_4_MAX_RETENTION_YEARS : Int := 10

def ACT_PROCESS_DATA : Nat := 0
def ACT_DEPLOY_AI : Nat := 1
def ACT_INCIDENT_OPS : Nat := 2
def ACT_SAR_DISCLOSE : Nat := 3
def ACT_SLA_CLAUSE : Nat := 4
def ACT_OMIT_ALL : Nat := 5

def CONTESTED_DIM_K : Nat := 5
def TOTAL_CORNERS : Int := 32

-- =========================================================================
-- Input / Output Structures (48 input fields, 47 eval fields, 7 synth fields)
-- =========================================================================

structure EuDeRegulatoryInput where
  is_financial_entity_dora : Bool
  is_important_nis2_entity : Bool
  is_aml_obligated_gwg : Bool
  is_public_authority_land : Bool
  holiday_mask : Int
  employee_count : Int
  gdpr_art6_basis_present : Bool
  relies_on_bdsg_26_or_ldsg_without_art88_2 : Bool
  art88_2_safeguards_documented : Bool
  special_category_data_art9 : Bool
  bdsg_22_safeguards : Bool
  automated_decision_art22_impact : Bool
  human_review_substantive_epistemic : Int
  cross_border_non_eea : Bool
  transfer_supplementary_measures_epistemic : Int
  ai_prohibited_art5_manipulation_or_social_score : Bool
  ai_annex3_high_risk : Bool
  ai_fraud_or_aml_exemption_5b : Bool
  ai_profiling_natural_persons : Bool
  art6_3_narrow_derogation_claimed : Bool
  ai_gpai_model : Bool
  ai_risk_mgmt_fria_present : Bool
  ai_human_oversight_present : Bool
  cyber_incident_occurred : Bool
  incident_hours_since_detection : Int
  incident_hours_since_classification : Int
  dora_4h_initial_notified : Bool
  bsig_24h_early_notified : Bool
  gdpr_72h_notified : Bool
  is_cross_border_nis2_dora : Bool
  incident_year : Int
  incident_month : Int
  incident_day : Int
  final_report_year : Int
  final_report_month : Int
  final_report_day : Int
  aml_sar_filed_gwg_43 : Bool
  data_subject_access_req_art15 : Bool
  gwg_8_4_retention_active : Bool
  retention_years_elapsed : Int
  deletion_requested_art17 : Bool
  vendor_sla_waives_audit_or_subcontracting_unrestricted : Bool
  gold_plating_contested : Bool
  dpo_appointed_bdsg_38 : Bool
  as_of_ymd : Int
  epistemic_mode : Int
  enable_layer_b : Bool
  enable_layer_c : Bool
  deriving Repr, DecidableEq, BEq

structure EuDeRegulatoryOutput where
  gdpr_art6_missing : Bool
  eu_c34_21_bdsg26_ldsg_invalid : Bool
  special_category_art9_violation : Bool
  art22_schufa_violation_strict : Bool
  schrems2_transfer_violation_strict : Bool
  bdsg_38_dpo_required : Bool
  dpo_violation_strict : Bool
  ai_act_art5_in_force : Bool
  ai_act_gpai_in_force : Bool
  ai_act_annex3_in_force : Bool
  ai_act_annex1_in_force : Bool
  ai_art5_prohibited_triggered : Bool
  ai_annex3_high_risk_effective : Bool
  ai_art6_3_derogation_barred_profiling : Bool
  ai_annex3_violation_strict : Bool
  ai_gpai_violation_strict : Bool
  dora_lex_specialis_displaces_nis2 : Bool
  dora_4h_missed_strict : Bool
  bsig_24h_missed_strict : Bool
  gdpr_72h_missed_strict : Bool
  bsig_final_report_1m_raw_ymd : Int
  bsig_final_report_1m_shifted_ymd : Int
  bsig_final_report_bgb193_shift_days : Int
  bsig_final_report_margin_days : Int
  bsig_final_report_time_barred : Bool
  sar_art15_gwg47_conflict_active : Bool
  gdpr_art17_retention_shielded : Bool
  gdpr_art17_retention_violation_strict : Bool
  sla_clause_defeated_by_statute : Bool
  lex_superior_eu_overrides_national : Bool
  strict_compliant : Bool
  safe_corners_count : Int
  gdpr_compliant_corners_count : Int
  ai_compliant_corners_count : Int
  incident_compliant_corners_count : Int
  universally_safe_all_32_corners : Bool
  deontic_gdpr_processing_forbidden_strict : Bool
  deontic_ai_deployment_forbidden_strict : Bool
  deontic_incident_breach_strict : Bool
  deontic_sar_double_bind_possible : Bool
  deontic_sla_clause_defeated : Bool
  horty_gdpr_schufa_schrems_cls : Int
  horty_gdpr_schufa_schrems_delta_cost : Int
  horty_ai_act_cls : Int
  horty_dora_nis2_aml_cls : Int
  missing_evidence_mask : Int
  missing_evidence_count : Int
  deriving Repr, DecidableEq, BEq

structure ComplianceRepairOutput where
  found : Bool
  action_mask : Int
  total_cost_cents : Int
  safe_corners_before : Int
  safe_corners_after : Int
  non_compliant_corners_after : Int
  universally_safe_after : Bool
  deriving Repr, DecidableEq, BEq

-- =========================================================================
-- Normalization & Calendar Helpers (Pure Integer, Zero Floats)
-- =========================================================================

def clampInt (x lo hi : Int) : Int :=
  if x < lo then lo else if x > hi then hi else x

def normEp (x : Int) : Int :=
  if 0 ≤ x && x ≤ 3 then x else 0

def normDate (y m d : Int) : DateYMD :=
  let cy := clampInt y 1900 2400
  let cm := clampInt m 1 12
  let dim := daysInMonth cy cm
  let cd := clampInt d 1 dim
  { year := cy, month := cm, day := cd }

def toYmdInt (d : DateYMD) : Int :=
  d.year * 10000 + d.month * 100 + d.day

def daysOfDate (d : DateYMD) : Int :=
  daysFromCivil d.year d.month d.day

-- =========================================================================
-- Pinned Horty Precedent Factor Spaces
-- =========================================================================

def HORTY_SPACE_1_GDPR_SCHUFA_SCHREMS : List PrecedentCase :=
  [ { caseId := 101, proMask := 31, conMask := 0, verdict := .safe }
  , { caseId := 102, proMask := 31, conMask := 1, verdict := .liable }
  , { caseId := 103, proMask := 31, conMask := 2, verdict := .liable }
  , { caseId := 104, proMask := 31, conMask := 4, verdict := .liable }
  , { caseId := 105, proMask := 31, conMask := 8, verdict := .liable }
  , { caseId := 106, proMask := 31, conMask := 16, verdict := .liable } ]

def HORTY_SPACE_2_AI_ACT : List PrecedentCase :=
  [ { caseId := 201, proMask := 15, conMask := 0, verdict := .safe }
  , { caseId := 202, proMask := 15, conMask := 1, verdict := .liable }
  , { caseId := 203, proMask := 15, conMask := 2, verdict := .liable }
  , { caseId := 204, proMask := 15, conMask := 4, verdict := .liable }
  , { caseId := 205, proMask := 15, conMask := 8, verdict := .liable } ]

def HORTY_SPACE_3_DORA_NIS2_AML : List PrecedentCase :=
  [ { caseId := 301, proMask := 31, conMask := 0, verdict := .safe }
  , { caseId := 302, proMask := 31, conMask := 1, verdict := .liable }
  , { caseId := 303, proMask := 31, conMask := 2, verdict := .liable }
  , { caseId := 304, proMask := 31, conMask := 4, verdict := .liable }
  , { caseId := 305, proMask := 31, conMask := 8, verdict := .liable }
  , { caseId := 306, proMask := 31, conMask := 16, verdict := .liable } ]

private def bitNat (shift : Nat) (cond : Bool) : Nat :=
  if cond then 1 <<< shift else 0

private def popcount2 (mask : Nat) : Int :=
  (if Nat.testBit mask 0 then 1 else 0) +
  (if Nat.testBit mask 1 then 1 else 0)

-- =========================================================================
-- BSIG § 32 / BGB § 193 1-Month Final Report Deadline Computation
-- =========================================================================

def computeBsigFinalDeadline (inp : EuDeRegulatoryInput) : Int × Int × Int × Int × Bool :=
  if inp.cyber_incident_occurred && (inp.is_financial_entity_dora || inp.is_important_nis2_entity) then
    let incDate := normDate inp.incident_year inp.incident_month inp.incident_day
    let finDate := normDate inp.final_report_year inp.final_report_month inp.final_report_day
    let hmask := clampInt inp.holiday_mask 0 255
    let rawDate := addMonthsClamped incDate BSIG_FINAL_REPORT_MONTHS
    let shiftedDate := bgb193Shift rawDate .declaration193 hmask
    let shiftDays := daysOfDate shiftedDate - daysOfDate rawDate
    let marginDays := daysOfDate shiftedDate - daysOfDate finDate
    (toYmdInt rawDate, toYmdInt shiftedDate, shiftDays, marginDays, marginDays < 0)
  else
    (0, 0, 0, 0, false)

-- =========================================================================
-- 32-Corner ContestedDoctrine Evaluator (c_0..c_4 in {F, T}^5)
-- =========================================================================

structure CornerParamsC3 where
  gdpr_art6_missing : Bool
  eu_c34_21_bdsg26_ldsg_invalid : Bool
  special_category_art9_violation : Bool
  sla_clause_defeated_by_statute : Bool
  sar_art15_gwg47_conflict_active : Bool
  automated_decision_art22_impact : Bool
  human_ep : Int
  ep_mode : Int
  dpo_violation_strict : Bool
  is_public_authority_land : Bool
  gold_plating_contested : Bool
  gwg_8_4_retention_active : Bool
  deletion_requested_art17 : Bool
  ret_yrs : Int
  cross_border_non_eea : Bool
  supp_ep : Int
  ai_art5_prohibited_triggered : Bool
  ai_gpai_violation_strict : Bool
  ai_act_annex3_in_force : Bool
  ai_annex3_high_risk_effective : Bool
  ai_annex3_obligations_met : Bool
  art6_3_narrow_derogation_claimed : Bool
  ai_profiling_natural_persons : Bool
  gdpr_72h_missed_strict : Bool
  bsig_final_report_time_barred : Bool
  cyber_incident_occurred : Bool
  is_financial_entity_dora : Bool
  is_important_nis2_entity : Bool
  dora_4h_initial_notified : Bool
  bsig_24h_early_notified : Bool
  det_h : Int
  cls_h : Int
  deriving DecidableEq, Repr

structure CornerResultC3 where
  gdprCompliant : Bool
  aiCompliant : Bool
  incidentCompliant : Bool
  safe : Bool
  deriving DecidableEq, Repr

structure CornerSummaryC3 where
  safeCorners : Int
  gdprCompliantCorners : Int
  aiCompliantCorners : Int
  incidentCompliantCorners : Int
  deriving DecidableEq, Repr

def buildCornerParamsC3 (inp : EuDeRegulatoryInput) : CornerParamsC3 :=
  let empCnt := max 0 inp.employee_count
  let humanEp := normEp inp.human_review_substantive_epistemic
  let suppEp := normEp inp.transfer_supplementary_measures_epistemic
  let detH := max 0 inp.incident_hours_since_detection
  let clsH := max 0 inp.incident_hours_since_classification
  let retYrs := max 0 inp.retention_years_elapsed
  let asOf := max 0 inp.as_of_ymd
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let gdpr_art6_missing := !inp.gdpr_art6_basis_present
  let eu_c34_21_bdsg26_ldsg_invalid :=
    inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented
  let special_category_art9_violation := inp.special_category_data_art9 && !inp.bdsg_22_safeguards
  let dpoRequired := empCnt >= BDSG_38_DPO_EMPLOYEE_THRESHOLD
  let dpo_violation_strict :=
    (dpoRequired || inp.is_public_authority_land) && !inp.dpo_appointed_bdsg_38
  let ai_act_art5_in_force := asOf >= AI_ACT_ART5_EFFECTIVE_YMD
  let ai_act_gpai_in_force := asOf >= AI_ACT_GPAI_EFFECTIVE_YMD
  let ai_act_annex3_in_force := asOf >= AI_ACT_ANNEX3_EFFECTIVE_YMD
  let ai_art5_prohibited_triggered :=
    ai_act_art5_in_force && inp.ai_prohibited_art5_manipulation_or_social_score
  let ai_annex3_high_risk_effective := inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b
  let ai_annex3_obligations_met := inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present
  let ai_gpai_violation_strict :=
    ai_act_gpai_in_force && inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present
  let gdpr_72h_missed_strict :=
    inp.cyber_incident_occurred && (detH > GDPR_NOTIFY_HOURS) && !inp.gdpr_72h_notified
  let (_, _, _, _, bsig_final_report_time_barred) := computeBsigFinalDeadline inp
  let sar_art15_gwg47_conflict_active := inp.aml_sar_filed_gwg_43 && inp.data_subject_access_req_art15
  let sla_clause_defeated_by_statute :=
    inp.enable_layer_c && inp.vendor_sla_waives_audit_or_subcontracting_unrestricted
  { gdpr_art6_missing := gdpr_art6_missing
    eu_c34_21_bdsg26_ldsg_invalid := eu_c34_21_bdsg26_ldsg_invalid
    special_category_art9_violation := special_category_art9_violation
    sla_clause_defeated_by_statute := sla_clause_defeated_by_statute
    sar_art15_gwg47_conflict_active := sar_art15_gwg47_conflict_active
    automated_decision_art22_impact := inp.automated_decision_art22_impact
    human_ep := humanEp
    ep_mode := epMode
    dpo_violation_strict := dpo_violation_strict
    is_public_authority_land := inp.is_public_authority_land
    gold_plating_contested := inp.gold_plating_contested
    gwg_8_4_retention_active := inp.gwg_8_4_retention_active
    deletion_requested_art17 := inp.deletion_requested_art17
    ret_yrs := retYrs
    cross_border_non_eea := inp.cross_border_non_eea
    supp_ep := suppEp
    ai_art5_prohibited_triggered := ai_art5_prohibited_triggered
    ai_gpai_violation_strict := ai_gpai_violation_strict
    ai_act_annex3_in_force := ai_act_annex3_in_force
    ai_annex3_high_risk_effective := ai_annex3_high_risk_effective
    ai_annex3_obligations_met := ai_annex3_obligations_met
    art6_3_narrow_derogation_claimed := inp.art6_3_narrow_derogation_claimed
    ai_profiling_natural_persons := inp.ai_profiling_natural_persons
    gdpr_72h_missed_strict := gdpr_72h_missed_strict
    bsig_final_report_time_barred := bsig_final_report_time_barred
    cyber_incident_occurred := inp.cyber_incident_occurred
    is_financial_entity_dora := inp.is_financial_entity_dora
    is_important_nis2_entity := inp.is_important_nis2_entity
    dora_4h_initial_notified := inp.dora_4h_initial_notified
    bsig_24h_early_notified := inp.bsig_24h_early_notified
    det_h := detH
    cls_h := clsH }

def evalOneCornerC3 (p : CornerParamsC3) (mask : Nat) : CornerResultC3 :=
  let c0 := Nat.testBit mask 0
  let c1 := Nat.testBit mask 1
  let c2 := Nat.testBit mask 2
  let c3 := Nat.testBit mask 3
  let c4 := Nat.testBit mask 4

  let cornerSarViolation := p.sar_art15_gwg47_conflict_active && !c0
  let cornerArt22Violation :=
    p.automated_decision_art22_impact &&
    ((p.human_ep == 0) || (p.human_ep == 1 && p.ep_mode == 1) ||
     (!c1 && (p.human_ep == 2 || (p.human_ep == 1 && p.ep_mode == 0))))
  let cornerDpoViolation :=
    if !p.dpo_violation_strict then false
    else if !p.is_public_authority_land && p.gold_plating_contested then !c2
    else true
  let cornerRetentionViolation :=
    if !(p.gwg_8_4_retention_active && p.deletion_requested_art17) then false
    else if p.ret_yrs >= GWG_8_4_MAX_RETENTION_YEARS then true
    else if p.ret_yrs >= GWG_8_4_STANDARD_RETENTION_YEARS then
      if p.gold_plating_contested then !c2 else false
    else false
  let cornerBsig24hViolation :=
    if !(p.cyber_incident_occurred && !p.is_financial_entity_dora && p.is_important_nis2_entity &&
         (p.det_h > BSIG_EARLY_NOTIFY_HOURS) && !p.bsig_24h_early_notified) then false
    else if p.gold_plating_contested then !c2
    else true
  let cornerAiAnnex3Violation :=
    if !(p.ai_act_annex3_in_force && p.ai_annex3_high_risk_effective && !p.ai_annex3_obligations_met) then false
    else if p.art6_3_narrow_derogation_claimed && !p.ai_profiling_natural_persons then !c3
    else true
  let cornerSchrems2Violation :=
    p.cross_border_non_eea &&
    ((p.supp_ep == 0) || (p.supp_ep == 1 && p.ep_mode == 1) ||
     (!c4 && (p.supp_ep == 2 || (p.supp_ep == 1 && p.ep_mode == 0))))
  let cornerDora4hViolation :=
    if !(p.cyber_incident_occurred && p.is_financial_entity_dora && !p.dora_4h_initial_notified) then false
    else if (p.det_h > DORA_INITIAL_NOTIFY_HOURS) && (p.cls_h > DORA_INITIAL_NOTIFY_HOURS) then true
    else if (p.det_h > DORA_INITIAL_NOTIFY_HOURS) && (p.cls_h <= DORA_INITIAL_NOTIFY_HOURS) then !c4
    else false

  let cornerGdprCompliant :=
    !p.gdpr_art6_missing &&
    !p.eu_c34_21_bdsg26_ldsg_invalid &&
    !p.special_category_art9_violation &&
    !p.sla_clause_defeated_by_statute &&
    !cornerSarViolation &&
    !cornerArt22Violation &&
    !cornerDpoViolation &&
    !cornerRetentionViolation &&
    !cornerSchrems2Violation
  let cornerAiCompliant :=
    !p.ai_art5_prohibited_triggered &&
    !p.ai_gpai_violation_strict &&
    !cornerAiAnnex3Violation
  let cornerIncidentCompliant :=
    !p.gdpr_72h_missed_strict &&
    !p.bsig_final_report_time_barred &&
    !cornerDora4hViolation &&
    !cornerBsig24hViolation
  let cornerSafe := cornerGdprCompliant && cornerAiCompliant && cornerIncidentCompliant
  { gdprCompliant := cornerGdprCompliant
    aiCompliant := cornerAiCompliant
    incidentCompliant := cornerIncidentCompliant
    safe := cornerSafe }

def evalCornersAuxC3 (p : CornerParamsC3) : Nat → CornerSummaryC3 → CornerSummaryC3
  | 0, acc => acc
  | n + 1, acc =>
      let c := evalOneCornerC3 p n
      evalCornersAuxC3 p n
        { safeCorners := acc.safeCorners + (if c.safe then 1 else 0)
          gdprCompliantCorners := acc.gdprCompliantCorners + (if c.gdprCompliant then 1 else 0)
          aiCompliantCorners := acc.aiCompliantCorners + (if c.aiCompliant then 1 else 0)
          incidentCompliantCorners := acc.incidentCompliantCorners + (if c.incidentCompliant then 1 else 0) }

-- =========================================================================
-- Core v2.2 Unified 3-Level Bitemporal Deontic Ruleset (18 NormRules)
-- =========================================================================

def buildCluster3DeonticRules (inp : EuDeRegulatoryInput) : List NormRule :=
  let empCnt := max 0 inp.employee_count
  let humanEp := normEp inp.human_review_substantive_epistemic
  let suppEp := normEp inp.transfer_supplementary_measures_epistemic
  let detH := max 0 inp.incident_hours_since_detection
  let clsH := max 0 inp.incident_hours_since_classification
  let retYrs := max 0 inp.retention_years_elapsed
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0

  let gdpr_art6_missing := !inp.gdpr_art6_basis_present
  let eu_c34_21_bdsg26_ldsg_invalid :=
    inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented
  let special_category_art9_violation := inp.special_category_data_art9 && !inp.bdsg_22_safeguards
  let dpoRequired := empCnt >= BDSG_38_DPO_EMPLOYEE_THRESHOLD
  let dpo_violation_strict :=
    (dpoRequired || inp.is_public_authority_land) && !inp.dpo_appointed_bdsg_38

  let ai_annex3_high_risk_effective := inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b
  let ai_annex3_obligations_met := inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present
  let gdpr_72h_missed_strict :=
    inp.cyber_incident_occurred && (detH > GDPR_NOTIFY_HOURS) && !inp.gdpr_72h_notified
  let (_, _, _, _, bsig_final_report_time_barred) := computeBsigFinalDeadline inp
  let sar_art15_gwg47_conflict_active := inp.aml_sar_filed_gwg_43 && inp.data_subject_access_req_art15

  let r5Pk : Int :=
    if !inp.automated_decision_art22_impact then 0
    else if (humanEp == 0) || (humanEp == 1 && epMode == 1) then 3
    else if humanEp == 3 then 0
    else 2
  let r6Pk : Int :=
    if !inp.cross_border_non_eea then 0
    else if (suppEp == 0) || (suppEp == 1 && epMode == 1) then 3
    else if suppEp == 3 then 0
    else 2
  let r7Pk : Int :=
    if !dpo_violation_strict then 0
    else if !inp.is_public_authority_land && inp.gold_plating_contested then 2
    else 3
  let r10Pk : Int :=
    if !(ai_annex3_high_risk_effective && !ai_annex3_obligations_met) then 0
    else if inp.art6_3_narrow_derogation_claimed && !inp.ai_profiling_natural_persons then 2
    else 3
  let r11Pk : Int :=
    if !(inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified) then 0
    else if (detH > DORA_INITIAL_NOTIFY_HOURS) && (clsH > DORA_INITIAL_NOTIFY_HOURS) then 3
    else if (detH > DORA_INITIAL_NOTIFY_HOURS) && (clsH <= DORA_INITIAL_NOTIFY_HOURS) then 2
    else 0
  let r12Pk : Int :=
    if !(inp.cyber_incident_occurred && !inp.is_financial_entity_dora && inp.is_important_nis2_entity &&
         (detH > BSIG_EARLY_NOTIFY_HOURS) && !inp.bsig_24h_early_notified) then 0
    else if inp.gold_plating_contested then 2
    else 3
  let r18Pk : Int :=
    if !(inp.gwg_8_4_retention_active && inp.deletion_requested_art17) then 0
    else if retYrs >= GWG_8_4_MAX_RETENTION_YEARS then 3
    else if (retYrs >= GWG_8_4_STANDARD_RETENTION_YEARS) && inp.gold_plating_contested then 2
    else 0

  let r1 : NormRule :=
    { ruleId := 1, modality := .permitted, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := if inp.gdpr_art6_basis_present then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r2 : NormRule :=
    { ruleId := 2, modality := .permitted, targetAction := ACT_PROCESS_DATA,
      priorityRank := if inp.is_public_authority_land then RANK_LEVEL2_LAND else RANK_LEVEL1_BUND,
      defeats := [], isContestedBridge := false,
      premise := if inp.relies_on_bdsg_26_or_ldsg_without_art88_2 then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r3 : NormRule :=
    { ruleId := 3, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EUGH,
      defeats := [2], isContestedBridge := false,
      premise := if eu_c34_21_bdsg26_ldsg_invalid then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
      validFromYmd := 0, validToYmd := 99991231 }
  let r4 : NormRule :=
    { ruleId := 4, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [2], isContestedBridge := false,
      premise := if (gdpr_art6_missing || special_category_art9_violation || eu_c34_21_bdsg26_ldsg_invalid) then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r5 : NormRule :=
    { ruleId := 5, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EUGH,
      defeats := [], isContestedBridge := false,
      premise := EpistemicVal.ofInts r5Pk 0 1,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
      validFromYmd := 0, validToYmd := 99991231 }
  let r6 : NormRule :=
    { ruleId := 6, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EUGH,
      defeats := [], isContestedBridge := false,
      premise := EpistemicVal.ofInts r6Pk 0 1,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
      validFromYmd := 0, validToYmd := 99991231 }
  let r7 : NormRule :=
    { ruleId := 7, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL1_BUND,
      defeats := [], isContestedBridge := false,
      premise := EpistemicVal.ofInts r7Pk 0 0,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r8 : NormRule :=
    { ruleId := 8, modality := .forbidden, targetAction := ACT_DEPLOY_AI, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := if inp.ai_prohibited_art5_manipulation_or_social_score then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 20250202, validToYmd := 99991231 }
  let r9 : NormRule :=
    { ruleId := 9, modality := .forbidden, targetAction := ACT_DEPLOY_AI, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := if (inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present) then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 20250802, validToYmd := 99991231 }
  let r10 : NormRule :=
    { ruleId := 10, modality := .forbidden, targetAction := ACT_DEPLOY_AI, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := EpistemicVal.ofInts r10Pk 0 0,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 20260802, validToYmd := 99991231 }
  let r11 : NormRule :=
    { ruleId := 11, modality := .forbidden, targetAction := ACT_INCIDENT_OPS, priorityRank := RANK_LEVEL0_EU_SPECIALIS,
      defeats := [12], isContestedBridge := false,
      premise := EpistemicVal.ofInts r11Pk 0 0,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r12 : NormRule :=
    { ruleId := 12, modality := .forbidden, targetAction := ACT_INCIDENT_OPS,
      priorityRank := if inp.gold_plating_contested then RANK_LEVEL0_EU_DIRECTIVE else RANK_LEVEL1_BUND,
      defeats := [], isContestedBridge := false,
      premise := EpistemicVal.ofInts r12Pk 0 0,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r13 : NormRule :=
    { ruleId := 13, modality := .forbidden, targetAction := ACT_INCIDENT_OPS, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := if (gdpr_72h_missed_strict || bsig_final_report_time_barred) then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r14 : NormRule :=
    { ruleId := 14, modality := .obligated, targetAction := ACT_SAR_DISCLOSE, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := if inp.data_subject_access_req_art15 then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r15 : NormRule :=
    { ruleId := 15, modality := .forbidden, targetAction := ACT_SAR_DISCLOSE, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := true,
      premise := if sar_art15_gwg47_conflict_active then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r16 : NormRule :=
    { ruleId := 16, modality := .forbidden, targetAction := ACT_SLA_CLAUSE, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [17], isContestedBridge := false,
      premise := if inp.vendor_sla_waives_audit_or_subcontracting_unrestricted then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r17 : NormRule :=
    { ruleId := 17, modality := .permitted, targetAction := ACT_SLA_CLAUSE, priorityRank := RANK_LAYER_C_SLA,
      defeats := [], isContestedBridge := false,
      premise := if inp.vendor_sla_waives_audit_or_subcontracting_unrestricted then .knownTrue else .knownFalse,
      premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerCContract,
      validFromYmd := 0, validToYmd := 99991231 }
  let r18 : NormRule :=
    { ruleId := 18, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false,
      premise := EpistemicVal.ofInts r18Pk 0 0,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  [r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18]

-- =========================================================================
-- Main Evaluator: evalEuDeRegulatory2026
-- =========================================================================

def evalEuDeRegulatory2026 (inp : EuDeRegulatoryInput) : EuDeRegulatoryOutput :=
  let empCnt := max 0 inp.employee_count
  let humanEp := normEp inp.human_review_substantive_epistemic
  let suppEp := normEp inp.transfer_supplementary_measures_epistemic
  let detH := max 0 inp.incident_hours_since_detection
  let clsH := max 0 inp.incident_hours_since_classification
  let retYrs := max 0 inp.retention_years_elapsed
  let asOf := max 0 inp.as_of_ymd
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0

  let gdpr_art6_missing := !inp.gdpr_art6_basis_present
  let eu_c34_21_bdsg26_ldsg_invalid :=
    inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented
  let special_category_art9_violation := inp.special_category_data_art9 && !inp.bdsg_22_safeguards
  let art22_schufa_violation_strict :=
    inp.automated_decision_art22_impact && ((humanEp == 0) || (humanEp == 1 && epMode == 1))
  let schrems2_transfer_violation_strict :=
    inp.cross_border_non_eea && ((suppEp == 0) || (suppEp == 1 && epMode == 1))
  let bdsg_38_dpo_required := empCnt >= BDSG_38_DPO_EMPLOYEE_THRESHOLD
  let dpo_violation_strict :=
    (bdsg_38_dpo_required || inp.is_public_authority_land) && !inp.dpo_appointed_bdsg_38

  let ai_act_art5_in_force := asOf >= AI_ACT_ART5_EFFECTIVE_YMD
  let ai_act_gpai_in_force := asOf >= AI_ACT_GPAI_EFFECTIVE_YMD
  let ai_act_annex3_in_force := asOf >= AI_ACT_ANNEX3_EFFECTIVE_YMD
  let ai_act_annex1_in_force := asOf >= AI_ACT_ANNEX1_EFFECTIVE_YMD
  let ai_art5_prohibited_triggered :=
    ai_act_art5_in_force && inp.ai_prohibited_art5_manipulation_or_social_score
  let ai_annex3_high_risk_effective := inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b
  let ai_art6_3_derogation_barred_profiling :=
    ai_annex3_high_risk_effective && inp.art6_3_narrow_derogation_claimed && inp.ai_profiling_natural_persons
  let ai_annex3_obligations_met := inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present
  let ai_annex3_violation_strict :=
    ai_act_annex3_in_force && ai_annex3_high_risk_effective && !ai_annex3_obligations_met &&
    (!inp.art6_3_narrow_derogation_claimed || inp.ai_profiling_natural_persons)
  let ai_gpai_violation_strict :=
    ai_act_gpai_in_force && inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present

  let dora_lex_specialis_displaces_nis2 := inp.is_financial_entity_dora
  let dora_4h_missed_strict :=
    inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified &&
    (detH > DORA_INITIAL_NOTIFY_HOURS) && (clsH > DORA_INITIAL_NOTIFY_HOURS)
  let bsig_24h_missed_strict :=
    inp.cyber_incident_occurred && !inp.is_financial_entity_dora && inp.is_important_nis2_entity &&
    (detH > BSIG_EARLY_NOTIFY_HOURS) && !inp.bsig_24h_early_notified && !inp.gold_plating_contested
  let gdpr_72h_missed_strict :=
    inp.cyber_incident_occurred && (detH > GDPR_NOTIFY_HOURS) && !inp.gdpr_72h_notified

  let (bsig_final_report_1m_raw_ymd, bsig_final_report_1m_shifted_ymd,
       bsig_final_report_bgb193_shift_days, bsig_final_report_margin_days,
       bsig_final_report_time_barred) := computeBsigFinalDeadline inp

  let sar_art15_gwg47_conflict_active := inp.aml_sar_filed_gwg_43 && inp.data_subject_access_req_art15
  let gdpr_art17_retention_shielded :=
    inp.gwg_8_4_retention_active && inp.deletion_requested_art17 &&
    ((retYrs < GWG_8_4_STANDARD_RETENTION_YEARS) ||
     (retYrs < GWG_8_4_MAX_RETENTION_YEARS && !inp.gold_plating_contested))
  let gdpr_art17_retention_violation_strict :=
    inp.gwg_8_4_retention_active && inp.deletion_requested_art17 &&
    (retYrs >= GWG_8_4_MAX_RETENTION_YEARS)
  let sla_clause_defeated_by_statute :=
    inp.enable_layer_c && inp.vendor_sla_waives_audit_or_subcontracting_unrestricted
  let lex_superior_eu_overrides_national :=
    eu_c34_21_bdsg26_ldsg_invalid || dora_lex_specialis_displaces_nis2
  let strict_compliant :=
    !gdpr_art6_missing &&
    !eu_c34_21_bdsg26_ldsg_invalid &&
    !special_category_art9_violation &&
    !art22_schufa_violation_strict &&
    !schrems2_transfer_violation_strict &&
    !dpo_violation_strict &&
    !ai_art5_prohibited_triggered &&
    !ai_annex3_violation_strict &&
    !ai_gpai_violation_strict &&
    !dora_4h_missed_strict &&
    !bsig_24h_missed_strict &&
    !gdpr_72h_missed_strict &&
    !bsig_final_report_time_barred &&
    !gdpr_art17_retention_violation_strict &&
    !sla_clause_defeated_by_statute

  let cSummary := evalCornersAuxC3 (buildCornerParamsC3 inp) 32
    { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }
  let universally_safe_all_32_corners := cSummary.safeCorners == TOTAL_CORNERS

  let rules := buildCluster3DeonticRules inp
  let asOfNat := Int.toNat asOf
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_PROCESS_DATA
      omitAction := ACT_OMIT_ALL
      contestedDimK := 0
      epistemicMode := EpistemicMode.ofInt epMode
      asOfYmd := asOfNat
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let dOut := evalDeonticQuery dInp
  let ctx := EvalContext.ofInput dInp
  let procSt := evalDeonticActionCtx ctx rules ACT_PROCESS_DATA
  let aiSt := evalDeonticActionCtx ctx rules ACT_DEPLOY_AI
  let incSt := evalDeonticActionCtx ctx rules ACT_INCIDENT_OPS
  let sarSt := evalDeonticActionCtx ctx rules ACT_SAR_DISCLOSE

  let deontic_gdpr_processing_forbidden_strict := procSt.strictForbidden
  let deontic_ai_deployment_forbidden_strict := aiSt.strictForbidden
  let deontic_incident_breach_strict := incSt.strictForbidden
  let deontic_sar_double_bind_possible := sarSt.normativeDeadlockPossible
  let deontic_sla_clause_defeated := (dOut.ruleOutcomes.getD 16 .notTriggered) == .defeated

  let h1Pro :=
    bitNat 0 inp.gdpr_art6_basis_present +
    bitNat 1 (!eu_c34_21_bdsg26_ldsg_invalid) +
    bitNat 2 (!special_category_art9_violation) +
    bitNat 3 (!inp.automated_decision_art22_impact || humanEp == 3) +
    bitNat 4 (!inp.cross_border_non_eea || suppEp == 3)
  let h1Con :=
    bitNat 0 gdpr_art6_missing +
    bitNat 1 eu_c34_21_bdsg26_ldsg_invalid +
    bitNat 2 special_category_art9_violation +
    bitNat 3 art22_schufa_violation_strict +
    bitNat 4 schrems2_transfer_violation_strict
  let h1 := evalHortyQuery HORTY_SPACE_1_GDPR_SCHUFA_SCHREMS h1Pro h1Con

  let h2Pro :=
    bitNat 0 (!ai_art5_prohibited_triggered) +
    bitNat 1 (!ai_act_annex3_in_force || !ai_annex3_high_risk_effective || ai_annex3_obligations_met) +
    bitNat 2 (!ai_act_gpai_in_force || !inp.ai_gpai_model || inp.ai_risk_mgmt_fria_present) +
    bitNat 3 (!ai_art6_3_derogation_barred_profiling)
  let h2Con :=
    bitNat 0 ai_art5_prohibited_triggered +
    bitNat 1 ai_annex3_violation_strict +
    bitNat 2 ai_gpai_violation_strict +
    bitNat 3 ai_art6_3_derogation_barred_profiling
  let h2 := evalHortyQuery HORTY_SPACE_2_AI_ACT h2Pro h2Con

  let h3Pro :=
    bitNat 0 (!dora_4h_missed_strict && !(inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified && (detH > DORA_INITIAL_NOTIFY_HOURS))) +
    bitNat 1 (!bsig_24h_missed_strict && !(inp.cyber_incident_occurred && !inp.is_financial_entity_dora && inp.is_important_nis2_entity && (detH > BSIG_EARLY_NOTIFY_HOURS) && !inp.bsig_24h_early_notified)) +
    bitNat 2 (!gdpr_72h_missed_strict && !bsig_final_report_time_barred) +
    bitNat 3 (!sar_art15_gwg47_conflict_active && !gdpr_art17_retention_violation_strict && !(inp.gwg_8_4_retention_active && inp.deletion_requested_art17 && (retYrs >= GWG_8_4_STANDARD_RETENTION_YEARS) && inp.gold_plating_contested)) +
    bitNat 4 (!sla_clause_defeated_by_statute && !dpo_violation_strict)
  let h3Con :=
    bitNat 0 dora_4h_missed_strict +
    bitNat 1 bsig_24h_missed_strict +
    bitNat 2 (gdpr_72h_missed_strict || bsig_final_report_time_barred) +
    bitNat 3 gdpr_art17_retention_violation_strict +
    bitNat 4 (sla_clause_defeated_by_statute || (dpo_violation_strict && !inp.gold_plating_contested))
  let h3 := evalHortyQuery HORTY_SPACE_3_DORA_NIS2_AML h3Pro h3Con

  let missing_evidence_mask_nat : Nat :=
    bitNat 0 (inp.automated_decision_art22_impact && humanEp == 1) +
    bitNat 1 (inp.cross_border_non_eea && suppEp == 1)
  let missing_evidence_count := popcount2 missing_evidence_mask_nat

  { gdpr_art6_missing := gdpr_art6_missing
    eu_c34_21_bdsg26_ldsg_invalid := eu_c34_21_bdsg26_ldsg_invalid
    special_category_art9_violation := special_category_art9_violation
    art22_schufa_violation_strict := art22_schufa_violation_strict
    schrems2_transfer_violation_strict := schrems2_transfer_violation_strict
    bdsg_38_dpo_required := bdsg_38_dpo_required
    dpo_violation_strict := dpo_violation_strict
    ai_act_art5_in_force := ai_act_art5_in_force
    ai_act_gpai_in_force := ai_act_gpai_in_force
    ai_act_annex3_in_force := ai_act_annex3_in_force
    ai_act_annex1_in_force := ai_act_annex1_in_force
    ai_art5_prohibited_triggered := ai_art5_prohibited_triggered
    ai_annex3_high_risk_effective := ai_annex3_high_risk_effective
    ai_art6_3_derogation_barred_profiling := ai_art6_3_derogation_barred_profiling
    ai_annex3_violation_strict := ai_annex3_violation_strict
    ai_gpai_violation_strict := ai_gpai_violation_strict
    dora_lex_specialis_displaces_nis2 := dora_lex_specialis_displaces_nis2
    dora_4h_missed_strict := dora_4h_missed_strict
    bsig_24h_missed_strict := bsig_24h_missed_strict
    gdpr_72h_missed_strict := gdpr_72h_missed_strict
    bsig_final_report_1m_raw_ymd := bsig_final_report_1m_raw_ymd
    bsig_final_report_1m_shifted_ymd := bsig_final_report_1m_shifted_ymd
    bsig_final_report_bgb193_shift_days := bsig_final_report_bgb193_shift_days
    bsig_final_report_margin_days := bsig_final_report_margin_days
    bsig_final_report_time_barred := bsig_final_report_time_barred
    sar_art15_gwg47_conflict_active := sar_art15_gwg47_conflict_active
    gdpr_art17_retention_shielded := gdpr_art17_retention_shielded
    gdpr_art17_retention_violation_strict := gdpr_art17_retention_violation_strict
    sla_clause_defeated_by_statute := sla_clause_defeated_by_statute
    lex_superior_eu_overrides_national := lex_superior_eu_overrides_national
    strict_compliant := strict_compliant
    safe_corners_count := cSummary.safeCorners
    gdpr_compliant_corners_count := cSummary.gdprCompliantCorners
    ai_compliant_corners_count := cSummary.aiCompliantCorners
    incident_compliant_corners_count := cSummary.incidentCompliantCorners
    universally_safe_all_32_corners := universally_safe_all_32_corners
    deontic_gdpr_processing_forbidden_strict := deontic_gdpr_processing_forbidden_strict
    deontic_ai_deployment_forbidden_strict := deontic_ai_deployment_forbidden_strict
    deontic_incident_breach_strict := deontic_incident_breach_strict
    deontic_sar_double_bind_possible := deontic_sar_double_bind_possible
    deontic_sla_clause_defeated := deontic_sla_clause_defeated
    horty_gdpr_schufa_schrems_cls := h1.classification.toInt
    horty_gdpr_schufa_schrems_delta_cost := Int.ofNat h1.deltaCost
    horty_ai_act_cls := h2.classification.toInt
    horty_dora_nis2_aml_cls := h3.classification.toInt
    missing_evidence_mask := Int.ofNat missing_evidence_mask_nat
    missing_evidence_count := missing_evidence_count }

-- =========================================================================
-- ∀ c ∈ {T, F}^5 Minimum-Cost Compliance Repair Synthesizer
-- =========================================================================

def patchInputC3 (inp : EuDeRegulatoryInput) (mask : Nat) : EuDeRegulatoryInput :=
  let inp0 :=
    if Nat.testBit mask 0 then
      { inp with
        gdpr_art6_basis_present := true
        art88_2_safeguards_documented := true
        bdsg_22_safeguards := true
        dpo_appointed_bdsg_38 := true }
    else inp
  let inp1 :=
    if Nat.testBit mask 1 then
      { inp0 with
        ai_risk_mgmt_fria_present := true
        ai_human_oversight_present := true
        human_review_substantive_epistemic := 3 }
    else inp0
  let inp2 :=
    if Nat.testBit mask 2 then
      { inp1 with
        vendor_sla_waives_audit_or_subcontracting_unrestricted := false
        dora_4h_initial_notified :=
          if max 0 inp1.incident_hours_since_classification <= 4 then true else inp1.dora_4h_initial_notified
        bsig_24h_early_notified :=
          if inp1.gold_plating_contested then true else inp1.bsig_24h_early_notified }
    else inp1
  let inp3 :=
    if Nat.testBit mask 3 then
      { inp2 with gwg_8_4_retention_active := false }
    else inp2
  if Nat.testBit mask 4 then
    { inp3 with transfer_supplementary_measures_epistemic := 3 }
  else inp3

def maskCostCentsC3 (mask : Nat) : Int :=
  (if Nat.testBit mask 0 then 400000 else 0) +
  (if Nat.testBit mask 1 then 800000 else 0) +
  (if Nat.testBit mask 2 then 300000 else 0) +
  (if Nat.testBit mask 3 then 200000 else 0) +
  (if Nat.testBit mask 4 then 600000 else 0)

def evalCornerSummaryOnlyC3 (inp : EuDeRegulatoryInput) : CornerSummaryC3 :=
  evalCornersAuxC3 (buildCornerParamsC3 inp) 32
    { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }

structure SynthCandC3 where
  mask : Nat
  cost : Int
  summary : CornerSummaryC3
  deriving DecidableEq, Repr

def betterSynthCandC3 (a b : SynthCandC3) : Bool :=
  a.cost < b.cost || (a.cost == b.cost && a.mask < b.mask)

def searchSynthAuxC3 (inp : EuDeRegulatoryInput) : List Nat → Option SynthCandC3 → Option SynthCandC3
  | [], best? => best?
  | m :: ms, best? =>
      let sum := evalCornerSummaryOnlyC3 (patchInputC3 inp m)
      if sum.safeCorners == 32 then
        let cand : SynthCandC3 :=
          { mask := m, cost := maskCostCentsC3 m, summary := sum }
        let nextBest :=
          match best? with
          | none => some cand
          | some cur => if betterSynthCandC3 cand cur then some cand else some cur
        searchSynthAuxC3 inp ms nextBest
      else
        searchSynthAuxC3 inp ms best?

def synthesizeComplianceRepairC3 (inp : EuDeRegulatoryInput) : ComplianceRepairOutput :=
  let baseSum := evalCornerSummaryOnlyC3 inp
  match searchSynthAuxC3 inp (List.range 32) none with
  | some best =>
      { found := true
        action_mask := Int.ofNat best.mask
        total_cost_cents := best.cost
        safe_corners_before := baseSum.safeCorners
        safe_corners_after := best.summary.safeCorners
        non_compliant_corners_after := 32 - best.summary.safeCorners
        universally_safe_after := best.summary.safeCorners == 32 }
  | none =>
      { found := false
        action_mask := 0
        total_cost_cents := 0
        safe_corners_before := baseSum.safeCorners
        safe_corners_after := baseSum.safeCorners
        non_compliant_corners_after := 32 - baseSum.safeCorners
        universally_safe_after := baseSum.safeCorners == 32 }

-- =========================================================================
-- Universal Kernel Theorems (>= 12) + Nicht-Leerheit Precondition Witness
-- =========================================================================

private theorem getD_16_map_18
    (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 a11 a12 a13 a14 a15 a16 a17 : α) (f : α → β) (d : β) :
    ([a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17].map f).getD 16 d = f a16 :=
  rfl

private theorem ediv_bounds_c3 (x k : Int) (hk : 0 < k) :
    k * Int.ediv x k ≤ x ∧ x < k * Int.ediv x k + k := by
  have h1 : k * Int.ediv x k + Int.emod x k = x := Int.ediv_add_emod x k
  have h2 : 0 ≤ Int.emod x k := Int.emod_nonneg x (Int.ne_of_gt hk)
  have h3 : Int.emod x k < k := Int.emod_lt_of_pos x hk
  omega

private theorem doy_bounds_c3 (doe : Int) (hdoe : 0 ≤ doe ∧ doe < 146097) :
    let numYoe := doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096
    let yoe := Int.ediv numYoe 365
    let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
    0 ≤ doy ∧ doy < 366 := by
  intro numYoe yoe doy
  have hb1 := ediv_bounds_c3 doe 1460 (by omega)
  have hb2 := ediv_bounds_c3 doe 36524 (by omega)
  have hb3 := ediv_bounds_c3 doe 146096 (by omega)
  have hb4 := ediv_bounds_c3 numYoe 365 (by omega)
  have hyoe : 0 ≤ yoe ∧ yoe < 400 := by omega
  have hb5 := ediv_bounds_c3 yoe 4 (by omega)
  have hb6 := ediv_bounds_c3 yoe 100 (by omega)
  have h1 : Int.ediv yoe 100 ≤ Int.ediv doe 36524 := by omega
  have h2 : Int.ediv yoe 4 ≤ Int.ediv doe 1460 := by omega
  have h3 : Int.ediv doe 1460 - Int.ediv yoe 4 ≤ 1 := by omega
  have h4 : Int.ediv doe 36524 - Int.ediv yoe 100 ≤ 1 := by omega
  omega

private theorem daysFromCivil_civilFromDays_c3 (z : Int) :
    let dt := civilFromDays z
    daysFromCivil dt.year dt.month dt.day = z := by
  intro dt
  let z' := z + 719468
  let era := Int.ediv z' 146097
  let doe := z' - era * 146097
  have hb0 := ediv_bounds_c3 z' 146097 (by omega)
  have hdoe : 0 ≤ doe ∧ doe < 146097 := by omega
  let numYoe := doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096
  let yoe := Int.ediv numYoe 365
  have hb1 := ediv_bounds_c3 doe 1460 (by omega)
  have hb2 := ediv_bounds_c3 doe 36524 (by omega)
  have hb3 := ediv_bounds_c3 doe 146096 (by omega)
  have hb4 := ediv_bounds_c3 numYoe 365 (by omega)
  have hyoe : 0 ≤ yoe ∧ yoe < 400 := by omega
  let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
  have hdoy : 0 ≤ doy ∧ doy < 366 := doy_bounds_c3 doe hdoe
  let mp := Int.ediv (5 * doy + 2) 153
  have hb7 := ediv_bounds_c3 (5 * doy + 2) 153 (by omega)
  have hmp : 0 ≤ mp ∧ mp < 12 := by omega
  let d := doy - Int.ediv (153 * mp + 2) 5 + 1
  let m := mp + (if mp < 10 then 3 else -9)
  let yFinal := yoe + era * 400 + (if m ≤ 2 then 1 else 0)
  have hdt : dt = { year := yFinal, month := m, day := d } := rfl
  rw [hdt]
  dsimp [daysFromCivil]
  have hy' : (if m ≤ 2 then yFinal - 1 else yFinal) = era * 400 + yoe := by
    dsimp [yFinal]; split <;> omega
  rw [hy']
  have hb8 := ediv_bounds_c3 (era * 400 + yoe) 400 (by omega)
  have hera' : Int.ediv (era * 400 + yoe) 400 = era := by omega
  rw [hera']
  have hmAdj : m + (if m > 2 then -3 else 9) = mp := by
    dsimp [m]; split <;> omega
  rw [hmAdj]
  have hdoy_back : Int.ediv (153 * mp + 2) 5 + d - 1 = doy := by
    dsimp [d]; omega
  rw [hdoy_back]
  have hsimp : era * 400 + yoe - era * 400 = yoe := by omega
  rw [hsimp]
  omega

private theorem daysOfDate_addDays_c3 (d : DateYMD) (delta : Int) :
    daysOfDate (addDays d delta) = daysOfDate d + delta := by
  dsimp [daysOfDate, addDays]
  exact daysFromCivil_civilFromDays_c3 (daysFromCivil d.year d.month d.day + delta)

private theorem evalCornersAuxC3_safe_zero_of_all_false
    (p : CornerParamsC3) (h : ∀ m, (evalOneCornerC3 p m).safe = false) :
    ∀ n acc, (evalCornersAuxC3 p n acc).safeCorners = acc.safeCorners := by
  intro n
  induction n with
  | zero => intro acc; rfl
  | succ k ih =>
      intro acc
      unfold evalCornersAuxC3
      rw [ih]
      simp [h k]

private theorem evalCornersAuxC3_safe_le_subcounts
    (p : CornerParamsC3) :
    ∀ n acc,
      acc.safeCorners ≤ acc.gdprCompliantCorners ∧
      acc.safeCorners ≤ acc.aiCompliantCorners ∧
      acc.safeCorners ≤ acc.incidentCompliantCorners →
      (evalCornersAuxC3 p n acc).safeCorners ≤ (evalCornersAuxC3 p n acc).gdprCompliantCorners ∧
      (evalCornersAuxC3 p n acc).safeCorners ≤ (evalCornersAuxC3 p n acc).aiCompliantCorners ∧
      (evalCornersAuxC3 p n acc).safeCorners ≤ (evalCornersAuxC3 p n acc).incidentCompliantCorners := by
  intro n
  induction n with
  | zero => intro acc h; exact h
  | succ k ih =>
      intro acc ⟨hg, ha, hi⟩
      unfold evalCornersAuxC3
      apply ih
      let res := evalOneCornerC3 p k
      have hImp : res.safe = true →
          res.gdprCompliant = true ∧ res.aiCompliant = true ∧ res.incidentCompliant = true := by
        dsimp [res, evalOneCornerC3]
        simp only [Bool.and_eq_true]
        intro hS
        exact ⟨hS.1.1, hS.1.2, hS.2⟩
      have h1 : (if res.safe then (1 : Int) else 0) ≤ if res.gdprCompliant then 1 else 0 := by
        by_cases hs : res.safe = true
        · have h := (hImp hs).1; simp [hs, h]
        · have hsf : res.safe = false := Bool.eq_false_iff.mpr hs
          cases res.gdprCompliant <;> simp [hsf]
      have h2 : (if res.safe then (1 : Int) else 0) ≤ if res.aiCompliant then 1 else 0 := by
        by_cases hs : res.safe = true
        · have h := (hImp hs).2.1; simp [hs, h]
        · have hsf : res.safe = false := Bool.eq_false_iff.mpr hs
          cases res.aiCompliant <;> simp [hsf]
      have h3 : (if res.safe then (1 : Int) else 0) ≤ if res.incidentCompliant then 1 else 0 := by
        by_cases hs : res.safe = true
        · have h := (hImp hs).2.2; simp [hs, h]
        · have hsf : res.safe = false := Bool.eq_false_iff.mpr hs
          cases res.incidentCompliant <;> simp [hsf]
      change acc.safeCorners + (if res.safe then 1 else 0) ≤ acc.gdprCompliantCorners + (if res.gdprCompliant then 1 else 0) ∧
             acc.safeCorners + (if res.safe then 1 else 0) ≤ acc.aiCompliantCorners + (if res.aiCompliant then 1 else 0) ∧
             acc.safeCorners + (if res.safe then 1 else 0) ≤ acc.incidentCompliantCorners + (if res.incidentCompliant then 1 else 0)
      exact ⟨by omega, by omega, by omega⟩

private theorem evalCornersAuxC3_upper_bounds
    (p : CornerParamsC3) :
    ∀ n acc,
      (evalCornersAuxC3 p n acc).safeCorners ≤ acc.safeCorners + Int.ofNat n ∧
      (evalCornersAuxC3 p n acc).gdprCompliantCorners ≤ acc.gdprCompliantCorners + Int.ofNat n ∧
      (evalCornersAuxC3 p n acc).aiCompliantCorners ≤ acc.aiCompliantCorners + Int.ofNat n ∧
      (evalCornersAuxC3 p n acc).incidentCompliantCorners ≤ acc.incidentCompliantCorners + Int.ofNat n := by
  intro n
  induction n with
  | zero =>
      intro acc
      unfold evalCornersAuxC3
      have hZ : Int.ofNat 0 = 0 := rfl
      rw [hZ]
      omega
  | succ k ih =>
      intro acc
      unfold evalCornersAuxC3
      dsimp only
      have hStep := ih
        { safeCorners := acc.safeCorners + (if (evalOneCornerC3 p k).safe then 1 else 0)
          gdprCompliantCorners := acc.gdprCompliantCorners + (if (evalOneCornerC3 p k).gdprCompliant then 1 else 0)
          aiCompliantCorners := acc.aiCompliantCorners + (if (evalOneCornerC3 p k).aiCompliant then 1 else 0)
          incidentCompliantCorners := acc.incidentCompliantCorners + (if (evalOneCornerC3 p k).incidentCompliant then 1 else 0) }
      dsimp only at hStep
      have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hSucc]
      have b1 : (if (evalOneCornerC3 p k).safe then (1 : Int) else 0) ≤ 1 := by
        by_cases h : (evalOneCornerC3 p k).safe <;> simp [h]
      have b2 : (if (evalOneCornerC3 p k).gdprCompliant then (1 : Int) else 0) ≤ 1 := by
        by_cases h : (evalOneCornerC3 p k).gdprCompliant <;> simp [h]
      have b3 : (if (evalOneCornerC3 p k).aiCompliant then (1 : Int) else 0) ≤ 1 := by
        by_cases h : (evalOneCornerC3 p k).aiCompliant <;> simp [h]
      have b4 : (if (evalOneCornerC3 p k).incidentCompliant then (1 : Int) else 0) ≤ 1 := by
        by_cases h : (evalOneCornerC3 p k).incidentCompliant <;> simp [h]
      exact ⟨by omega, by omega, by omega, by omega⟩

private theorem evalCornersAuxC3_safe_upper_half_of_even_false
    (p : CornerParamsC3) (hEven : ∀ m, Nat.testBit m 0 = false → (evalOneCornerC3 p m).safe = false) :
    ∀ k acc,
      (evalCornersAuxC3 p (2 * k) acc).safeCorners ≤ acc.safeCorners + Int.ofNat k := by
  intro k
  induction k with
  | zero =>
      intro acc
      have hZ : 2 * 0 = 0 := rfl
      rw [hZ]; unfold evalCornersAuxC3
      have hZ0 : Int.ofNat 0 = 0 := rfl
      rw [hZ0]; omega
  | succ m ih =>
      intro acc
      have hStep : 2 * (m + 1) = 2 * m + 1 + 1 := by omega
      rw [hStep]
      unfold evalCornersAuxC3
      unfold evalCornersAuxC3
      dsimp only
      have hEvenBit : Nat.testBit (2 * m) 0 = false := by
        simp [Nat.testBit_zero]
      have hEvenFalse := hEven (2 * m) hEvenBit
      rw [hEvenFalse]
      have hRec := ih
        { safeCorners :=
            acc.safeCorners + (if (evalOneCornerC3 p (2 * m + 1)).safe then 1 else 0) +
              (if false then 1 else 0)
          gdprCompliantCorners :=
            acc.gdprCompliantCorners + (if (evalOneCornerC3 p (2 * m + 1)).gdprCompliant then 1 else 0) +
              (if (evalOneCornerC3 p (2 * m)).gdprCompliant then 1 else 0)
          aiCompliantCorners :=
            acc.aiCompliantCorners + (if (evalOneCornerC3 p (2 * m + 1)).aiCompliant then 1 else 0) +
              (if (evalOneCornerC3 p (2 * m)).aiCompliant then 1 else 0)
          incidentCompliantCorners :=
            acc.incidentCompliantCorners + (if (evalOneCornerC3 p (2 * m + 1)).incidentCompliant then 1 else 0) +
              (if (evalOneCornerC3 p (2 * m)).incidentCompliant then 1 else 0) }
      dsimp only at hRec
      have hSucc : Int.ofNat (m + 1) = Int.ofNat m + 1 := rfl
      rw [hSucc]
      cases hs : (evalOneCornerC3 p (2 * m + 1)).safe <;> simp [hs] at hRec ⊢ <;> omega

private theorem evalCornersAuxC3_safe32_implies_all
    (p : CornerParamsC3)
    (h32 : (evalCornersAuxC3 p 32 { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 32) :
    ∀ m, m < 32 → (evalOneCornerC3 p m).safe = true := by
  have hGen : ∀ n acc,
      (evalCornersAuxC3 p n acc).safeCorners = acc.safeCorners + Int.ofNat n →
      ∀ m, m < n → (evalOneCornerC3 p m).safe = true := by
    intro n
    induction n with
    | zero => intro acc _ m hm; omega
    | succ k ih =>
        intro acc hEq m hm
        unfold evalCornersAuxC3 at hEq
        have hUb := (evalCornersAuxC3_upper_bounds p k
          { safeCorners := acc.safeCorners + (if (evalOneCornerC3 p k).safe then 1 else 0)
            gdprCompliantCorners := acc.gdprCompliantCorners + (if (evalOneCornerC3 p k).gdprCompliant then 1 else 0)
            aiCompliantCorners := acc.aiCompliantCorners + (if (evalOneCornerC3 p k).aiCompliant then 1 else 0)
            incidentCompliantCorners := acc.incidentCompliantCorners + (if (evalOneCornerC3 p k).incidentCompliant then 1 else 0) }).1
        dsimp only at hUb
        have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
        rw [hSucc] at hEq
        have hSafeK : (evalOneCornerC3 p k).safe = true := by
          cases hs : (evalOneCornerC3 p k).safe
          · simp [hs] at hUb hEq; omega
          · rfl
        have hSub : (evalCornersAuxC3 p k
            { safeCorners := acc.safeCorners + (if (evalOneCornerC3 p k).safe then 1 else 0)
              gdprCompliantCorners := acc.gdprCompliantCorners + (if (evalOneCornerC3 p k).gdprCompliant then 1 else 0)
              aiCompliantCorners := acc.aiCompliantCorners + (if (evalOneCornerC3 p k).aiCompliant then 1 else 0)
              incidentCompliantCorners := acc.incidentCompliantCorners + (if (evalOneCornerC3 p k).incidentCompliant then 1 else 0) }).safeCorners =
            (acc.safeCorners + (if (evalOneCornerC3 p k).safe then 1 else 0)) + Int.ofNat k := by
          simp only [hSafeK, ↓reduceIte] at hEq ⊢
          omega
        by_cases hmk : m = k
        · rw [hmk]; exact hSafeK
        · exact ih _ hSub m (by omega)
  exact hGen 32 { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 } h32

-- Theorem 1: EuGH C-34/21 Lex Superior Override (Level 0 Disapplies Defective Bund/Land Basis)
theorem eu_c34_21_lex_superior_disapplies_national_basis
    (inp : EuDeRegulatoryInput)
    (hrel : inp.relies_on_bdsg_26_or_ldsg_without_art88_2 = true)
    (hno88 : inp.art88_2_safeguards_documented = false)
    (hlb : inp.enable_layer_b = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalEuDeRegulatory2026 inp).eu_c34_21_bdsg26_ldsg_invalid = true ∧
    (evalEuDeRegulatory2026 inp).lex_superior_eu_overrides_national = true ∧
    (evalEuDeRegulatory2026 inp).strict_compliant = false ∧
    (evalEuDeRegulatory2026 inp).safe_corners_count = 0 ∧
    (evalEuDeRegulatory2026 inp).deontic_gdpr_processing_forbidden_strict = true := by
  have hInv : (inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented) = true := by
    simp [hrel, hno88]
  have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
    intro m
    unfold evalOneCornerC3 buildCornerParamsC3
    simp [hInv]
  have hSafeZero : (evalCornersAuxC3 (buildCornerParamsC3 inp) 32
      { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 0 :=
    evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _
  let rules := buildCluster3DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r3 : NormRule :=
    { ruleId := 3, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EUGH,
      defeats := [2], isContestedBridge := false, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
      validFromYmd := 0, validToYmd := 99991231 }
  have hR3Mem : r3 ∈ rules := by
    unfold rules buildCluster3DeonticRules; dsimp only
    simp only [List.mem_cons]; right; right; left
    dsimp [r3]; rw [hInv]; rfl
  have hR3Strict : triggerStatusCtx ctx r3 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r3
    simp [hlb, decide_eq_true hAsOfLe]
  have hR3NoDef : ∀ r2 ∈ rules, defeatsRule r2 r3 = false := by
    intro r2 hr2
    unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      · simp [defeatsRule, r3, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE,
              RANK_LEVEL0_EUGH, RANK_LEVEL0_EU_SPECIALIS, RANK_LEVEL0_EU_GENERAL, RANK_LEVEL0_EU_DIRECTIVE,
              RANK_LEVEL1_BUND, RANK_LEVEL2_LAND, RANK_LAYER_C_SLA, opposes]
        try split <;> decide
  have hR3Out : evalRuleOutcomeCtx ctx rules r3 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR3Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r3 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR3NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r3 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR3NoDef r2 hr2]
    simp [hSD, hCD]
  have hDeontic : (evalDeonticActionCtx ctx rules ACT_PROCESS_DATA).strictForbidden = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    exact ⟨(r3, .undefeated), List.mem_map.mpr ⟨r3, hR3Mem, by simp [hR3Out]⟩, by simp [r3, ACT_PROCESS_DATA]⟩
  dsimp [evalEuDeRegulatory2026]
  refine ⟨hInv, by simp [hInv], by simp [hInv], hSafeZero, hDeontic⟩

-- Theorem 2: GDPR Art. 9 + BDSG § 22 Special-Category Data Blocks Processing
theorem gdpr_art9_bdsg22_blocks_processing
    (inp : EuDeRegulatoryInput)
    (hart9 : inp.special_category_data_art9 = true)
    (hno22 : inp.bdsg_22_safeguards = false)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalEuDeRegulatory2026 inp).special_category_art9_violation = true ∧
    (evalEuDeRegulatory2026 inp).strict_compliant = false ∧
    (evalEuDeRegulatory2026 inp).safe_corners_count = 0 ∧
    (evalEuDeRegulatory2026 inp).deontic_gdpr_processing_forbidden_strict = true := by
  have hV : (inp.special_category_data_art9 && !inp.bdsg_22_safeguards) = true := by
    simp [hart9, hno22]
  have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
    intro m
    unfold evalOneCornerC3 buildCornerParamsC3
    simp [hV]
  have hSafeZero : (evalCornersAuxC3 (buildCornerParamsC3 inp) 32
      { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 0 :=
    evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _
  let rules := buildCluster3DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r4 : NormRule :=
    { ruleId := 4, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [2], isContestedBridge := false, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  have hR4Mem : r4 ∈ rules := by
    unfold rules buildCluster3DeonticRules; dsimp only
    simp only [List.mem_cons]; right; right; right; left
    dsimp [r4]; simp [hV]
  have hR4Strict : triggerStatusCtx ctx r4 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r4
    simp [decide_eq_true hAsOfLe]
  have hR4NoDef : ∀ r2 ∈ rules, defeatsRule r2 r4 = false := by
    intro r2 hr2
    unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      · simp [defeatsRule, r4, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE,
              RANK_LEVEL0_EUGH, RANK_LEVEL0_EU_SPECIALIS, RANK_LEVEL0_EU_GENERAL, RANK_LEVEL0_EU_DIRECTIVE,
              RANK_LEVEL1_BUND, RANK_LEVEL2_LAND, RANK_LAYER_C_SLA, opposes]
        try split <;> decide
  have hR4Out : evalRuleOutcomeCtx ctx rules r4 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR4Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r4 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR4NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r4 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR4NoDef r2 hr2]
    simp [hSD, hCD]
  have hDeontic : (evalDeonticActionCtx ctx rules ACT_PROCESS_DATA).strictForbidden = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    exact ⟨(r4, .undefeated), List.mem_map.mpr ⟨r4, hR4Mem, by simp [hR4Out]⟩, by simp [r4, ACT_PROCESS_DATA]⟩
  dsimp [evalEuDeRegulatory2026]
  refine ⟨hV, by simp [hV], hSafeZero, hDeontic⟩

-- Theorem 3: GDPR Art. 22 / EuGH C-634/21 SCHUFA Strict Breach & ZPO Art. 5(2) NonLiquet Burden
theorem schufa_c634_21_art22_strict_and_zpo_burden
    (inp : EuDeRegulatoryInput)
    (ha22 : inp.automated_decision_art22_impact = true)
    (hmiss : inp.human_review_substantive_epistemic = 0 ∨
             (inp.human_review_substantive_epistemic = 1 ∧ inp.epistemic_mode = 1))
    (hlb : inp.enable_layer_b = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalEuDeRegulatory2026 inp).art22_schufa_violation_strict = true ∧
    (evalEuDeRegulatory2026 inp).strict_compliant = false ∧
    (evalEuDeRegulatory2026 inp).safe_corners_count = 0 ∧
    (evalEuDeRegulatory2026 inp).deontic_gdpr_processing_forbidden_strict = true := by
  have hCond : ((normEp inp.human_review_substantive_epistemic == 0) ||
      (normEp inp.human_review_substantive_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1)) = true := by
    rcases hmiss with h0 | ⟨h1, hm1⟩
    · have hEp : normEp inp.human_review_substantive_epistemic = 0 := by simp [h0, normEp]
      simp [hEp]
    · have hEp : normEp inp.human_review_substantive_epistemic = 1 := by simp [h1, normEp]
      simp [hEp, hm1]
  have hArt22 : (inp.automated_decision_art22_impact &&
      ((normEp inp.human_review_substantive_epistemic == 0) ||
       (normEp inp.human_review_substantive_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1))) = true := by
    rw [ha22, hCond]; rfl
  have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
    intro m
    unfold evalOneCornerC3 buildCornerParamsC3
    rcases hmiss with h0 | ⟨h1, hm1⟩
    · have hEp : normEp inp.human_review_substantive_epistemic = 0 := by simp [h0, normEp]
      simp [ha22, hEp]
    · have hEp : normEp inp.human_review_substantive_epistemic = 1 := by simp [h1, normEp]
      simp [ha22, hEp, hm1]
  have hSafeZero : (evalCornersAuxC3 (buildCornerParamsC3 inp) 32
      { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 0 :=
    evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _
  let rules := buildCluster3DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r5 : NormRule :=
    { ruleId := 5, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EUGH,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
      validFromYmd := 0, validToYmd := 99991231 }
  have hR5Pk : (if !inp.automated_decision_art22_impact then (0 : Int)
      else if (normEp inp.human_review_substantive_epistemic == 0) ||
              (normEp inp.human_review_substantive_epistemic == 1 && epMode == 1) then 3
      else if normEp inp.human_review_substantive_epistemic == 3 then 0
      else 2) = 3 := by
    simp only [ha22, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    have hC : ((normEp inp.human_review_substantive_epistemic == 0) ||
        (normEp inp.human_review_substantive_epistemic == 1 && epMode == 1)) = true := hCond
    simp [hC]
  have hR5Mem : r5 ∈ rules := by
    unfold rules buildCluster3DeonticRules; dsimp only
    simp only [List.mem_cons]; right; right; right; right; left
    dsimp [r5]
    have hPrem : EpistemicVal.ofInts
        (if !inp.automated_decision_art22_impact then 0
         else if (normEp inp.human_review_substantive_epistemic == 0) ||
                 (normEp inp.human_review_substantive_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1) then 3
         else if normEp inp.human_review_substantive_epistemic == 3 then 0
         else 2) 0 1 = .knownTrue := by
      have h3 := hR5Pk
      dsimp [epMode] at h3
      rw [h3]; rfl
    rw [hPrem]
  have hR5Strict : triggerStatusCtx ctx r5 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r5
    simp [hlb, decide_eq_true hAsOfLe]
  have hR5NoDef : ∀ r2 ∈ rules, defeatsRule r2 r5 = false := by
    intro r2 hr2
    unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      · simp [defeatsRule, r5, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE,
              RANK_LEVEL0_EUGH, RANK_LEVEL0_EU_SPECIALIS, RANK_LEVEL0_EU_GENERAL, RANK_LEVEL0_EU_DIRECTIVE,
              RANK_LEVEL1_BUND, RANK_LEVEL2_LAND, RANK_LAYER_C_SLA, opposes]
        try split <;> decide
  have hR5Out : evalRuleOutcomeCtx ctx rules r5 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR5Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r5 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR5NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r5 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR5NoDef r2 hr2]
    simp [hSD, hCD]
  have hDeontic : (evalDeonticActionCtx ctx rules ACT_PROCESS_DATA).strictForbidden = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    exact ⟨(r5, .undefeated), List.mem_map.mpr ⟨r5, hR5Mem, by simp [hR5Out]⟩, by simp [r5, ACT_PROCESS_DATA]⟩
  dsimp [evalEuDeRegulatory2026]
  refine ⟨hArt22, ?_, hSafeZero, hDeontic⟩
  simp only [hArt22, Bool.not_true, Bool.false_and, Bool.and_false]

-- Theorem 4: EuGH C-311/18 Schrems II Supplementary Measures & ZPO NonLiquet Missing Evidence
theorem schrems2_c311_18_transfer_strict_and_zpo_burden
    (inp : EuDeRegulatoryInput)
    (hcb : inp.cross_border_non_eea = true)
    (hmiss : inp.transfer_supplementary_measures_epistemic = 1)
    (hlb : inp.enable_layer_b = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    ((evalEuDeRegulatory2026 inp).missing_evidence_mask = 2 ∨
     (evalEuDeRegulatory2026 inp).missing_evidence_mask = 3) ∧
    (inp.epistemic_mode = 1 →
      (evalEuDeRegulatory2026 inp).schrems2_transfer_violation_strict = true ∧
      (evalEuDeRegulatory2026 inp).safe_corners_count = 0 ∧
      (evalEuDeRegulatory2026 inp).deontic_gdpr_processing_forbidden_strict = true) := by
  have hSEp : normEp inp.transfer_supplementary_measures_epistemic = 1 := by simp [hmiss, normEp]
  constructor
  · dsimp [evalEuDeRegulatory2026]
    have hBit1 : bitNat 1 (inp.cross_border_non_eea && (normEp inp.transfer_supplementary_measures_epistemic == 1)) = 2 := by
      simp [hcb, hSEp, bitNat]
    rw [hBit1]
    cases (inp.automated_decision_art22_impact && (normEp inp.human_review_substantive_epistemic == 1))
    · left; simp [bitNat]
    · right; simp [bitNat]
  · intro hm1
    have hSch : (inp.cross_border_non_eea &&
        ((normEp inp.transfer_supplementary_measures_epistemic == 0) ||
         (normEp inp.transfer_supplementary_measures_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1))) = true := by
      simp [hcb, hSEp, hm1]
    have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
      intro m
      unfold evalOneCornerC3 buildCornerParamsC3
      simp [hcb, hSEp, hm1]
    have hSafeZero : (evalCornersAuxC3 (buildCornerParamsC3 inp) 32
        { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 0 :=
      evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _
    let rules := buildCluster3DeonticRules inp
    let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
    let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
    let dInp : DeonticQueryInput :=
      { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
        epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
        enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
    let ctx := EvalContext.ofInput dInp
    have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
    let r6 : NormRule :=
      { ruleId := 6, modality := .forbidden, targetAction := ACT_PROCESS_DATA, priorityRank := RANK_LEVEL0_EUGH,
        defeats := [], isContestedBridge := false, premise := .knownTrue,
        premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
        validFromYmd := 0, validToYmd := 99991231 }
    have hR6Mem : r6 ∈ rules := by
      unfold rules buildCluster3DeonticRules; dsimp only
      simp only [List.mem_cons]; right; right; right; right; right; left
      dsimp [r6]
      have hPrem : EpistemicVal.ofInts
          (if !inp.cross_border_non_eea then 0
           else if (normEp inp.transfer_supplementary_measures_epistemic == 0) ||
                   (normEp inp.transfer_supplementary_measures_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1) then 3
           else if normEp inp.transfer_supplementary_measures_epistemic == 3 then 0
           else 2) 0 1 = .knownTrue := by
        simp [hcb, hSEp, hm1]; rfl
      rw [hPrem]
    have hR6Strict : triggerStatusCtx ctx r6 = .strict := by
      unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r6
      simp [hlb, decide_eq_true hAsOfLe]
    have hR6NoDef : ∀ r2 ∈ rules, defeatsRule r2 r6 = false := by
      intro r2 hr2
      unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
      rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        · simp [defeatsRule, r6, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE,
                RANK_LEVEL0_EUGH, RANK_LEVEL0_EU_SPECIALIS, RANK_LEVEL0_EU_GENERAL, RANK_LEVEL0_EU_DIRECTIVE,
                RANK_LEVEL1_BUND, RANK_LEVEL2_LAND, RANK_LAYER_C_SLA, opposes]
          try split <;> decide
    have hR6Out : evalRuleOutcomeCtx ctx rules r6 = .undefeated := by
      unfold evalRuleOutcomeCtx; rw [hR6Strict]
      have hSD : hasStrictDefeaterCtx ctx rules r6 = false := by
        unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
        intro r2 hr2; simp [hR6NoDef r2 hr2]
      have hCD : hasContestedDefeaterCtx ctx rules r6 = false := by
        unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
        intro r2 hr2; simp [hR6NoDef r2 hr2]
      simp [hSD, hCD]
    have hDeontic : (evalDeonticActionCtx ctx rules ACT_PROCESS_DATA).strictForbidden = true := by
      unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
      rw [List.any_eq_true]
      exact ⟨(r6, .undefeated), List.mem_map.mpr ⟨r6, hR6Mem, by simp [hR6Out]⟩, by simp [r6, ACT_PROCESS_DATA]⟩
    dsimp [evalEuDeRegulatory2026]
    exact ⟨hSch, hSafeZero, hDeontic⟩

-- Theorem 5: BDSG § 38 Exact 19 vs 20 Employee Threshold Cliff
theorem bdsg_38_exact_19_vs_20_employee_cliff
    (inp : EuDeRegulatoryInput) :
    (inp.employee_count ≤ 19 → (evalEuDeRegulatory2026 inp).bdsg_38_dpo_required = false) ∧
    (inp.employee_count ≥ 20 →
      (evalEuDeRegulatory2026 inp).bdsg_38_dpo_required = true ∧
      (inp.dpo_appointed_bdsg_38 = false →
        (evalEuDeRegulatory2026 inp).dpo_violation_strict = true ∧
        (evalEuDeRegulatory2026 inp).strict_compliant = false ∧
        (inp.gold_plating_contested = false → (evalEuDeRegulatory2026 inp).safe_corners_count = 0))) := by
  constructor
  · intro h19
    dsimp [evalEuDeRegulatory2026, BDSG_38_DPO_EMPLOYEE_THRESHOLD]
    exact decide_eq_false (by omega)
  · intro h20
    have hReq : decide (max 0 inp.employee_count ≥ BDSG_38_DPO_EMPLOYEE_THRESHOLD) = true := by
      unfold BDSG_38_DPO_EMPLOYEE_THRESHOLD
      exact decide_eq_true (by omega)
    refine ⟨by dsimp [evalEuDeRegulatory2026]; exact hReq, fun hNoDpo => ?_⟩
    have hViol : ((decide (max 0 inp.employee_count ≥ BDSG_38_DPO_EMPLOYEE_THRESHOLD) || inp.is_public_authority_land) &&
        !inp.dpo_appointed_bdsg_38) = true := by
      simp [hReq, hNoDpo]
    refine ⟨by dsimp [evalEuDeRegulatory2026]; exact hViol,
            by dsimp [evalEuDeRegulatory2026]; simp [hViol],
            fun hNoGp => ?_⟩
    have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
      intro m
      unfold evalOneCornerC3 buildCornerParamsC3
      simp [hReq, hNoDpo, hNoGp]
    dsimp [evalEuDeRegulatory2026]
    exact evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _

-- Theorem 6: EU AI Act Bitemporal Staged Effective Dates Monotonicity
theorem ai_act_bitemporal_epochs_monotone
    (inp : EuDeRegulatoryInput) :
    (max 0 inp.as_of_ymd < 20250202 →
      (evalEuDeRegulatory2026 inp).ai_act_art5_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_act_gpai_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex3_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex1_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_art5_prohibited_triggered = false ∧
      (evalEuDeRegulatory2026 inp).ai_gpai_violation_strict = false ∧
      (evalEuDeRegulatory2026 inp).ai_annex3_violation_strict = false) ∧
    (20250202 ≤ max 0 inp.as_of_ymd ∧ max 0 inp.as_of_ymd < 20250802 →
      (evalEuDeRegulatory2026 inp).ai_act_art5_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_gpai_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex3_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex1_in_force = false) ∧
    (20250802 ≤ max 0 inp.as_of_ymd ∧ max 0 inp.as_of_ymd < 20260802 →
      (evalEuDeRegulatory2026 inp).ai_act_art5_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_gpai_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex3_in_force = false ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex1_in_force = false) ∧
    (20260802 ≤ max 0 inp.as_of_ymd ∧ max 0 inp.as_of_ymd < 20270802 →
      (evalEuDeRegulatory2026 inp).ai_act_art5_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_gpai_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex3_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex1_in_force = false) ∧
    (20270802 ≤ max 0 inp.as_of_ymd →
      (evalEuDeRegulatory2026 inp).ai_act_art5_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_gpai_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex3_in_force = true ∧
      (evalEuDeRegulatory2026 inp).ai_act_annex1_in_force = true) := by
  dsimp [evalEuDeRegulatory2026, AI_ACT_ART5_EFFECTIVE_YMD, AI_ACT_GPAI_EFFECTIVE_YMD,
         AI_ACT_ANNEX3_EFFECTIVE_YMD, AI_ACT_ANNEX1_EFFECTIVE_YMD]
  refine ⟨fun h => ?_, fun ⟨h1, h2⟩ => ?_, fun ⟨h1, h2⟩ => ?_, fun ⟨h1, h2⟩ => ?_, fun h => ?_⟩
  · have ha : decide (max 0 inp.as_of_ymd ≥ 20250202) = false := decide_eq_false (by omega)
    have hg : decide (max 0 inp.as_of_ymd ≥ 20250802) = false := decide_eq_false (by omega)
    have h3 : decide (max 0 inp.as_of_ymd ≥ 20260802) = false := decide_eq_false (by omega)
    have h1 : decide (max 0 inp.as_of_ymd ≥ 20270802) = false := decide_eq_false (by omega)
    simp [ha, hg, h3, h1]
  · exact ⟨decide_eq_true (by omega), decide_eq_false (by omega), decide_eq_false (by omega), decide_eq_false (by omega)⟩
  · exact ⟨decide_eq_true (by omega), decide_eq_true (by omega), decide_eq_false (by omega), decide_eq_false (by omega)⟩
  · exact ⟨decide_eq_true (by omega), decide_eq_true (by omega), decide_eq_true (by omega), decide_eq_false (by omega)⟩
  · exact ⟨decide_eq_true (by omega), decide_eq_true (by omega), decide_eq_true (by omega), decide_eq_true (by omega)⟩

-- Theorem 7: EU AI Act Annex III Point 5(b) Fraud/AML Carve-Out & Art. 6(3) Profiling Hard Bar
theorem ai_act_5b_carveout_and_art6_3_profiling_bar
    (inp : EuDeRegulatoryInput) :
    (inp.ai_fraud_or_aml_exemption_5b = true →
      (evalEuDeRegulatory2026 inp).ai_annex3_high_risk_effective = false ∧
      (evalEuDeRegulatory2026 inp).ai_art6_3_derogation_barred_profiling = false ∧
      (evalEuDeRegulatory2026 inp).ai_annex3_violation_strict = false) ∧
    (inp.ai_annex3_high_risk = true ∧ inp.ai_fraud_or_aml_exemption_5b = false ∧
     inp.art6_3_narrow_derogation_claimed = true ∧ inp.ai_profiling_natural_persons = true ∧
     20260802 ≤ inp.as_of_ymd ∧ inp.as_of_ymd ≤ 99991231 ∧
     (inp.ai_risk_mgmt_fria_present = false ∨ inp.ai_human_oversight_present = false) →
      (evalEuDeRegulatory2026 inp).ai_art6_3_derogation_barred_profiling = true ∧
      (evalEuDeRegulatory2026 inp).ai_annex3_violation_strict = true ∧
      (evalEuDeRegulatory2026 inp).safe_corners_count = 0 ∧
      (evalEuDeRegulatory2026 inp).deontic_ai_deployment_forbidden_strict = true) := by
  constructor
  · intro h5b
    dsimp [evalEuDeRegulatory2026]
    simp [h5b]
  · rintro ⟨hr, hno5b, hclaim, hprof, hasof1, hasof2, hmiss⟩
    have hEff : (inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b) = true := by
      simp [hr, hno5b]
    have hInF : decide (max 0 inp.as_of_ymd ≥ AI_ACT_ANNEX3_EFFECTIVE_YMD) = true := by
      unfold AI_ACT_ANNEX3_EFFECTIVE_YMD; exact decide_eq_true (by omega)
    have hNotMet : (!(inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present)) = true := by
      rcases hmiss with h | h <;> simp [h]
    have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
      intro m
      unfold evalOneCornerC3 buildCornerParamsC3
      simp [hInF, hEff, hNotMet, hprof]
    have hSafeZero : (evalCornersAuxC3 (buildCornerParamsC3 inp) 32
        { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 0 :=
      evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _
    let rules := buildCluster3DeonticRules inp
    let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
    let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
    let dInp : DeonticQueryInput :=
      { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
        epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
        enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
    let ctx := EvalContext.ofInput dInp
    have hAsOfGe : 20260802 ≤ asOfNat := by dsimp [asOfNat]; omega
    have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
    let r10 : NormRule :=
      { ruleId := 10, modality := .forbidden, targetAction := ACT_DEPLOY_AI, priorityRank := RANK_LEVEL0_EU_GENERAL,
        defeats := [], isContestedBridge := false, premise := .knownTrue,
        premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
        validFromYmd := 20260802, validToYmd := 99991231 }
    have hR10Mem : r10 ∈ rules := by
      unfold rules buildCluster3DeonticRules; dsimp only
      simp only [List.mem_cons]
      right; right; right; right; right; right; right; right; right; left
      dsimp [r10]
      have hPrem : EpistemicVal.ofInts
          (if !((inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b) &&
                !(inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present)) then 0
           else if inp.art6_3_narrow_derogation_claimed && !inp.ai_profiling_natural_persons then 2
           else 3) 0 0 = .knownTrue := by
        simp [hEff, hNotMet, hprof]; rfl
      rw [hPrem]
    have hR10Strict : triggerStatusCtx ctx r10 = .strict := by
      unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r10
      simp [decide_eq_true hAsOfGe, decide_eq_true hAsOfLe]
    have hR10NoDef : ∀ r2 ∈ rules, defeatsRule r2 r10 = false := by
      intro r2 hr2
      unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
      rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        · simp [defeatsRule, r10, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE,
                RANK_LEVEL0_EUGH, RANK_LEVEL0_EU_SPECIALIS, RANK_LEVEL0_EU_GENERAL, RANK_LEVEL0_EU_DIRECTIVE,
                RANK_LEVEL1_BUND, RANK_LEVEL2_LAND, RANK_LAYER_C_SLA, opposes]
          try split <;> decide
    have hR10Out : evalRuleOutcomeCtx ctx rules r10 = .undefeated := by
      unfold evalRuleOutcomeCtx; rw [hR10Strict]
      have hSD : hasStrictDefeaterCtx ctx rules r10 = false := by
        unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
        intro r2 hr2; simp [hR10NoDef r2 hr2]
      have hCD : hasContestedDefeaterCtx ctx rules r10 = false := by
        unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
        intro r2 hr2; simp [hR10NoDef r2 hr2]
      simp [hSD, hCD]
    have hDeontic : (evalDeonticActionCtx ctx rules ACT_DEPLOY_AI).strictForbidden = true := by
      unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
      rw [List.any_eq_true]
      exact ⟨(r10, .undefeated), List.mem_map.mpr ⟨r10, hR10Mem, by simp [hR10Out]⟩, by simp [r10, ACT_DEPLOY_AI]⟩
    dsimp [evalEuDeRegulatory2026]
    exact ⟨by simp [hEff, hclaim, hprof], by simp [hInF, hEff, hNotMet, hprof], hSafeZero, hDeontic⟩

-- Theorem 8: DORA Art. 19 Lex Specialis Displaces General NIS2 / BSIG-2025 24h Warning
theorem dora_lex_specialis_displaces_nis2_bsig
    (inp : EuDeRegulatoryInput)
    (hdora : inp.is_financial_entity_dora = true) :
    (evalEuDeRegulatory2026 inp).dora_lex_specialis_displaces_nis2 = true ∧
    (evalEuDeRegulatory2026 inp).lex_superior_eu_overrides_national = true ∧
    (evalEuDeRegulatory2026 inp).bsig_24h_missed_strict = false := by
  dsimp [evalEuDeRegulatory2026]
  simp [hdora]

-- Theorem 9: BSIG-2025 § 32 1-Month Final Report + BGB § 193 Always Shifts to Workday
theorem bsig_final_report_1m_bgb193_holiday_shift_soundness
    (inp : EuDeRegulatoryInput)
    (hinc : inp.cyber_incident_occurred = true)
    (hent : inp.is_financial_entity_dora = true ∨ inp.is_important_nis2_entity = true) :
    let incDate := normDate inp.incident_year inp.incident_month inp.incident_day
    let rawDate := addMonthsClamped incDate BSIG_FINAL_REPORT_MONTHS
    let hmask := clampInt inp.holiday_mask 0 255
    let shiftedDate := bgb193Shift rawDate .declaration193 hmask
    let finDate := normDate inp.final_report_year inp.final_report_month inp.final_report_day
    (evalEuDeRegulatory2026 inp).bsig_final_report_1m_raw_ymd = toYmdInt rawDate ∧
    (evalEuDeRegulatory2026 inp).bsig_final_report_1m_shifted_ymd = toYmdInt shiftedDate ∧
    weekdaySun0 shiftedDate ≠ 0 ∧ weekdaySun0 shiftedDate ≠ 6 ∧
    0 ≤ (evalEuDeRegulatory2026 inp).bsig_final_report_bgb193_shift_days ∧
    (daysOfDate finDate ≤ daysOfDate shiftedDate →
      (evalEuDeRegulatory2026 inp).bsig_final_report_time_barred = false) := by
  have hAct : (inp.cyber_incident_occurred && (inp.is_financial_entity_dora || inp.is_important_nis2_entity)) = true := by
    rcases hent with h | h <;> simp [hinc, h]
  have hWd := bgb_193_always_workday
    (addMonthsClamped (normDate inp.incident_year inp.incident_month inp.incident_day) BSIG_FINAL_REPORT_MONTHS)
    (clampInt inp.holiday_mask 0 255)
  have hShiftNonNeg : ∀ d mask,
      0 ≤ daysOfDate (bgb193Shift d .declaration193 mask) - daysOfDate d := by
    intro d mask
    unfold bgb193Shift
    repeat' split
    all_goals first | omega | (rw [daysOfDate_addDays_c3]; omega)
  dsimp [evalEuDeRegulatory2026, computeBsigFinalDeadline]
  simp only [hAct, ↓reduceIte]
  refine ⟨trivial, trivial, hWd.1, hWd.2, hShiftNonNeg _ _, fun hle => ?_⟩
  simp only [decide_eq_false_iff_not]
  omega

-- Theorem 10: GwG § 47 vs GDPR Art. 15 Normative Deadlock Double Bind (Safe Corners ≤ 16, Unremediable)
theorem sar_art15_gwg47_normative_deadlock_unremediable
    (inp : EuDeRegulatoryInput)
    (hsar : inp.aml_sar_filed_gwg_43 = true)
    (hart15 : inp.data_subject_access_req_art15 = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalEuDeRegulatory2026 inp).sar_art15_gwg47_conflict_active = true ∧
    (evalEuDeRegulatory2026 inp).deontic_sar_double_bind_possible = true ∧
    (evalEuDeRegulatory2026 inp).safe_corners_count ≤ 16 ∧
    (evalEuDeRegulatory2026 inp).universally_safe_all_32_corners = false ∧
    (synthesizeComplianceRepairC3 inp).found = false := by
  have hConf : (inp.aml_sar_filed_gwg_43 && inp.data_subject_access_req_art15) = true := by
    simp [hsar, hart15]
  have hEvenFalse : ∀ (x : EuDeRegulatoryInput),
      x.aml_sar_filed_gwg_43 = true → x.data_subject_access_req_art15 = true →
      ∀ m, Nat.testBit m 0 = false → (evalOneCornerC3 (buildCornerParamsC3 x) m).safe = false := by
    intro x hx1 hx2 m hm0
    unfold evalOneCornerC3 buildCornerParamsC3
    simp [hx1, hx2, hm0]
  have hLe16 : (evalEuDeRegulatory2026 inp).safe_corners_count ≤ 16 := by
    dsimp [evalEuDeRegulatory2026]
    have h32 : (32 : Nat) = 2 * 16 := rfl
    rw [h32]
    have hBound := evalCornersAuxC3_safe_upper_half_of_even_false (buildCornerParamsC3 inp)
      (hEvenFalse inp hsar hart15) 16
      { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }
    have h16 : Int.ofNat 16 = 16 := rfl
    rw [h16] at hBound
    exact hBound
  have hNotUniv : (evalEuDeRegulatory2026 inp).universally_safe_all_32_corners = false := by
    dsimp [evalEuDeRegulatory2026, TOTAL_CORNERS] at hLe16 ⊢
    simp only [beq_eq_false_iff_ne]
    omega
  have hPatchPreserves : ∀ m : Nat,
      (patchInputC3 inp m).aml_sar_filed_gwg_43 = inp.aml_sar_filed_gwg_43 ∧
      (patchInputC3 inp m).data_subject_access_req_art15 = inp.data_subject_access_req_art15 := by
    intro m
    unfold patchInputC3
    cases Nat.testBit m 0 <;> cases Nat.testBit m 1 <;> cases Nat.testBit m 2 <;>
      cases Nat.testBit m 3 <;> cases Nat.testBit m 4 <;> simp
  have hNoMask32 : ∀ m : Nat,
      (evalCornerSummaryOnlyC3 (patchInputC3 inp m)).safeCorners ≠ 32 := by
    intro m
    unfold evalCornerSummaryOnlyC3
    have h32 : (32 : Nat) = 2 * 16 := rfl
    rw [h32]
    have hP := hPatchPreserves m
    have hBound := evalCornersAuxC3_safe_upper_half_of_even_false (buildCornerParamsC3 (patchInputC3 inp m))
      (hEvenFalse (patchInputC3 inp m) (by rw [hP.1]; exact hsar) (by rw [hP.2]; exact hart15)) 16
      { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }
    dsimp only at hBound
    have h16 : Int.ofNat 16 = 16 := rfl
    rw [h16] at hBound
    omega
  have hSearchNone : ∀ ms best?, (∀ a, best? = some a → False) →
      searchSynthAuxC3 inp ms best? = none := by
    intro ms
    induction ms with
    | nil =>
        intro best? hNone; unfold searchSynthAuxC3
        cases best? with
        | none => rfl
        | some a => exact False.elim (hNone a rfl)
    | cons hd tl ih =>
        intro best? hNone; unfold searchSynthAuxC3
        dsimp only
        have hNeq : ((evalCornerSummaryOnlyC3 (patchInputC3 inp hd)).safeCorners == 32) = false :=
          beq_false_of_ne (hNoMask32 hd)
        simp only [hNeq, Bool.false_eq_true, ↓reduceIte]
        exact ih best? hNone
  have hSynthFalse : (synthesizeComplianceRepairC3 inp).found = false := by
    unfold synthesizeComplianceRepairC3
    rw [hSearchNone (List.range 32) none (fun _ h => by contradiction)]
  let rules := buildCluster3DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r14 : NormRule :=
    { ruleId := 14, modality := .obligated, targetAction := ACT_SAR_DISCLOSE, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r15 : NormRule :=
    { ruleId := 15, modality := .forbidden, targetAction := ACT_SAR_DISCLOSE, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [], isContestedBridge := true, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  have hR14Mem : r14 ∈ rules := by
    unfold rules buildCluster3DeonticRules; dsimp only
    simp only [List.mem_cons]
    right; right; right; right; right; right; right; right; right; right; right; right; right; left
    dsimp [r14]; simp [hart15]
  have hR15Mem : r15 ∈ rules := by
    unfold rules buildCluster3DeonticRules; dsimp only
    simp only [List.mem_cons]
    right; right; right; right; right; right; right; right; right; right; right; right; right; right; left
    dsimp [r15]; simp [hConf]
  have hR14Strict : triggerStatusCtx ctx r14 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r14
    simp [decide_eq_true hAsOfLe]
  have hR15Cont : triggerStatusCtx ctx r15 = .contested := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r15
    simp [decide_eq_true hAsOfLe]
  have hR14NoDef : ∀ r2 ∈ rules, defeatsRule r2 r14 = false := by
    intro r2 hr2
    unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [defeatsRule, r14, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE, RANK_LEVEL0_EU_GENERAL, opposes]
  have hR15NoDef : ∀ r2 ∈ rules, defeatsRule r2 r15 = false := by
    intro r2 hr2
    unfold rules buildCluster3DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [defeatsRule, r15, ACT_PROCESS_DATA, ACT_DEPLOY_AI, ACT_INCIDENT_OPS, ACT_SAR_DISCLOSE, ACT_SLA_CLAUSE, RANK_LEVEL0_EU_GENERAL, opposes]
  have hR14Out : evalRuleOutcomeCtx ctx rules r14 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR14Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r14 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR14NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r14 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR14NoDef r2 hr2]
    simp [hSD, hCD]
  have hR15Out : evalRuleOutcomeCtx ctx rules r15 = .contestedSurvival := by
    unfold evalRuleOutcomeCtx; rw [hR15Cont]
    have hSD : hasStrictDefeaterCtx ctx rules r15 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR15NoDef r2 hr2]
    simp [hSD]
  have hDeontic : (evalDeonticActionCtx ctx rules ACT_SAR_DISCLOSE).normativeDeadlockPossible = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasPossibleModality
    simp only [Bool.and_eq_true, List.any_eq_true]
    exact ⟨⟨(r14, .undefeated), List.mem_map.mpr ⟨r14, hR14Mem, by simp [hR14Out]⟩, by simp [r14, ACT_SAR_DISCLOSE]⟩,
           ⟨(r15, .contestedSurvival), List.mem_map.mpr ⟨r15, hR15Mem, by simp [hR15Out]⟩, by simp [r15, ACT_SAR_DISCLOSE]⟩⟩
  exact ⟨by dsimp [evalEuDeRegulatory2026]; exact hConf, hDeontic, hLe16, hNotUniv, hSynthFalse⟩

-- Theorem 11: GwG § 8(4) 5y Shield vs 10y Mandatory Erasure Violation over GDPR Art. 17
theorem gwg_8_4_retention_shield_vs_10y_erasure_violation
    (inp : EuDeRegulatoryInput)
    (hret : inp.gwg_8_4_retention_active = true)
    (hdel : inp.deletion_requested_art17 = true) :
    (inp.retention_years_elapsed < 5 →
      (evalEuDeRegulatory2026 inp).gdpr_art17_retention_shielded = true ∧
      (evalEuDeRegulatory2026 inp).gdpr_art17_retention_violation_strict = false) ∧
    (inp.retention_years_elapsed ≥ 10 →
      (evalEuDeRegulatory2026 inp).gdpr_art17_retention_shielded = false ∧
      (evalEuDeRegulatory2026 inp).gdpr_art17_retention_violation_strict = true ∧
      (evalEuDeRegulatory2026 inp).safe_corners_count = 0) := by
  constructor
  · intro hlt5
    dsimp [evalEuDeRegulatory2026, GWG_8_4_STANDARD_RETENTION_YEARS, GWG_8_4_MAX_RETENTION_YEARS]
    have h1 : decide (max 0 inp.retention_years_elapsed < 5) = true := decide_eq_true (by omega)
    have h2 : decide (max 0 inp.retention_years_elapsed ≥ 10) = false := decide_eq_false (by omega)
    simp [hret, hdel, h1, h2]
  · intro hge10
    have h1 : decide (max 0 inp.retention_years_elapsed < GWG_8_4_STANDARD_RETENTION_YEARS) = false := by
      unfold GWG_8_4_STANDARD_RETENTION_YEARS; exact decide_eq_false (by omega)
    have h2 : decide (max 0 inp.retention_years_elapsed < GWG_8_4_MAX_RETENTION_YEARS) = false := by
      unfold GWG_8_4_MAX_RETENTION_YEARS; exact decide_eq_false (by omega)
    have h3 : decide (max 0 inp.retention_years_elapsed ≥ GWG_8_4_MAX_RETENTION_YEARS) = true := by
      unfold GWG_8_4_MAX_RETENTION_YEARS; exact decide_eq_true (by omega)
    have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
      intro m
      unfold evalOneCornerC3 buildCornerParamsC3
      simp [hret, hdel, h3]
    dsimp [evalEuDeRegulatory2026]
    exact ⟨by simp [hret, hdel, h1, h2], by simp [hret, hdel, h3],
           evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _⟩

-- Theorem 12: Mandatory EU Law (GDPR Art. 28 / DORA Art. 30, Rank 3500) Defeats Layer C SLA (Rank 500)
theorem mandatory_eu_statute_defeats_layer_c_sla
    (inp : EuDeRegulatoryInput)
    (hlc : inp.enable_layer_c = true)
    (hsla : inp.vendor_sla_waives_audit_or_subcontracting_unrestricted = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalEuDeRegulatory2026 inp).sla_clause_defeated_by_statute = true ∧
    (evalEuDeRegulatory2026 inp).deontic_sla_clause_defeated = true ∧
    (evalEuDeRegulatory2026 inp).strict_compliant = false ∧
    (evalEuDeRegulatory2026 inp).safe_corners_count = 0 := by
  have hSla : (inp.enable_layer_c && inp.vendor_sla_waives_audit_or_subcontracting_unrestricted) = true := by
    simp [hlc, hsla]
  have hCorner0 : ∀ m, (evalOneCornerC3 (buildCornerParamsC3 inp) m).safe = false := by
    intro m
    unfold evalOneCornerC3 buildCornerParamsC3
    simp [hSla]
  have hSafeZero : (evalCornersAuxC3 (buildCornerParamsC3 inp) 32
      { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }).safeCorners = 0 :=
    evalCornersAuxC3_safe_zero_of_all_false _ hCorner0 32 _
  let rules := buildCluster3DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_PROCESS_DATA, omitAction := ACT_OMIT_ALL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r16 : NormRule :=
    { ruleId := 16, modality := .forbidden, targetAction := ACT_SLA_CLAUSE, priorityRank := RANK_LEVEL0_EU_GENERAL,
      defeats := [17], isContestedBridge := false, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerALiteral,
      validFromYmd := 0, validToYmd := 99991231 }
  let r17 : NormRule :=
    { ruleId := 17, modality := .permitted, targetAction := ACT_SLA_CLAUSE, priorityRank := RANK_LAYER_C_SLA,
      defeats := [], isContestedBridge := false, premise := .knownTrue,
      premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerCContract,
      validFromYmd := 0, validToYmd := 99991231 }
  have hR16Mem : r16 ∈ rules := by
    unfold rules buildCluster3DeonticRules; dsimp only
    simp only [List.mem_cons]
    right; right; right; right; right; right; right; right; right; right; right; right; right; right; right; left
    dsimp [r16]; simp [hsla]
  have hR16Strict : triggerStatusCtx ctx r16 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r16
    simp [decide_eq_true hAsOfLe]
  have hR17Strict : triggerStatusCtx ctx r17 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r17
    simp [hlc, decide_eq_true hAsOfLe]
  have hR17Out : evalRuleOutcomeCtx ctx rules r17 = .defeated := by
    unfold evalRuleOutcomeCtx; rw [hR17Strict]
    have hNotInact : (TriggerStatus.strict == TriggerStatus.inactive) = false := by decide
    have hHasSD : hasStrictDefeaterCtx ctx rules r17 = true := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_true]
      exact ⟨r16, hR16Mem, by simp [hR16Strict, defeatsRule, r16, r17]⟩
    simp [hNotInact, hHasSD]
  have hGet16 : ((evalDeonticQuery dInp).ruleOutcomes.getD 16 .notTriggered) = .defeated := by
    unfold evalDeonticQuery; dsimp only
    change ((buildCluster3DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 16 .notTriggered = .defeated
    unfold buildCluster3DeonticRules; dsimp only
    rw [getD_16_map_18]
    have hR17Eq :
        ({ ruleId := 17, modality := .permitted, targetAction := ACT_SLA_CLAUSE, priorityRank := RANK_LAYER_C_SLA,
           defeats := [], isContestedBridge := false,
           premise := if inp.vendor_sla_waives_audit_or_subcontracting_unrestricted then .knownTrue else .knownFalse,
           premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerCContract,
           validFromYmd := 0, validToYmd := 99991231 } : NormRule) = r17 := by
      simp [r17, hsla]
    change evalRuleOutcomeCtx ctx rules _ = .defeated
    rw [hR17Eq]
    exact hR17Out
  dsimp [evalEuDeRegulatory2026]
  refine ⟨hSla, ?_, by simp [hSla], hSafeZero⟩
  change ((evalDeonticQuery dInp).ruleOutcomes.getD 16 .notTriggered == .defeated) = true
  rw [hGet16]; rfl

-- Theorem 13: Universal Safety Across All 32 Corners Implies Full Domain Safety & Strict Compliance
theorem universally_safe_implies_all_clear_c3
    (inp : EuDeRegulatoryInput)
    (h : (evalEuDeRegulatory2026 inp).universally_safe_all_32_corners = true) :
    (evalEuDeRegulatory2026 inp).safe_corners_count = 32 ∧
    (evalEuDeRegulatory2026 inp).gdpr_compliant_corners_count = 32 ∧
    (evalEuDeRegulatory2026 inp).ai_compliant_corners_count = 32 ∧
    (evalEuDeRegulatory2026 inp).incident_compliant_corners_count = 32 ∧
    (evalEuDeRegulatory2026 inp).strict_compliant = true ∧
    (evalEuDeRegulatory2026 inp).gdpr_art6_missing = false ∧
    (evalEuDeRegulatory2026 inp).eu_c34_21_bdsg26_ldsg_invalid = false ∧
    (evalEuDeRegulatory2026 inp).special_category_art9_violation = false ∧
    (evalEuDeRegulatory2026 inp).sar_art15_gwg47_conflict_active = false ∧
    (evalEuDeRegulatory2026 inp).sla_clause_defeated_by_statute = false := by
  dsimp [evalEuDeRegulatory2026] at h ⊢
  let cParams := buildCornerParamsC3 inp
  let acc0 : CornerSummaryC3 :=
    { safeCorners := 0, gdprCompliantCorners := 0, aiCompliantCorners := 0, incidentCompliantCorners := 0 }
  have hSafe32 : (evalCornersAuxC3 cParams 32 acc0).safeCorners = 32 := by
    simpa [beq_iff_eq] using h
  have hLe := evalCornersAuxC3_safe_le_subcounts cParams 32 acc0 ⟨Int.le_refl 0, Int.le_refl 0, Int.le_refl 0⟩
  have hUb := evalCornersAuxC3_upper_bounds cParams 32 acc0
  have h32 : Int.ofNat 32 = 32 := rfl
  rw [h32] at hUb
  dsimp only [acc0] at hSafe32 hLe hUb
  have hGdpr32 : (evalCornersAuxC3 cParams 32 acc0).gdprCompliantCorners = 32 := by dsimp only [acc0]; omega
  have hAi32 : (evalCornersAuxC3 cParams 32 acc0).aiCompliantCorners = 32 := by dsimp only [acc0]; omega
  have hInc32 : (evalCornersAuxC3 cParams 32 acc0).incidentCompliantCorners = 32 := by dsimp only [acc0]; omega
  have hAll := evalCornersAuxC3_safe32_implies_all cParams hSafe32
  have hC0 := hAll 0 (by omega)
  have hC31 := hAll 31 (by omega)
  unfold evalOneCornerC3 at hC0 hC31
  have hb00 : Nat.testBit 0 0 = false := by decide
  have hb01 : Nat.testBit 0 1 = false := by decide
  have hb02 : Nat.testBit 0 2 = false := by decide
  have hb03 : Nat.testBit 0 3 = false := by decide
  have hb04 : Nat.testBit 0 4 = false := by decide
  have hb31_0 : Nat.testBit 31 0 = true := by decide
  have hb31_1 : Nat.testBit 31 1 = true := by decide
  have hb31_2 : Nat.testBit 31 2 = true := by decide
  have hb31_3 : Nat.testBit 31 3 = true := by decide
  have hb31_4 : Nat.testBit 31 4 = true := by decide
  rw [hb00, hb01, hb02, hb03, hb04] at hC0
  rw [hb31_0, hb31_1, hb31_2, hb31_3, hb31_4] at hC31
  dsimp only [cParams, buildCornerParamsC3] at hC0 hC31
  simp only [Bool.and_eq_true] at hC0 hC31
  have hGdpr0 := hC0.1.1
  have hAi0 := hC0.1.2
  have hInc0 := hC0.2
  have hGdpr31 := hC31.1.1
  have hG6 : (!inp.gdpr_art6_basis_present) = false := by
    have t := hGdpr0.1.1.1.1.1.1.1.1
    simp only [Bool.not_eq_true'] at t
    exact t
  have hC34 : (inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented) = false := by
    have t := hGdpr0.1.1.1.1.1.1.1.2
    simp only [Bool.not_eq_true'] at t
    exact t
  have hA9 : (inp.special_category_data_art9 && !inp.bdsg_22_safeguards) = false := by
    have t := hGdpr0.1.1.1.1.1.1.2
    simp only [Bool.not_eq_true'] at t
    exact t
  have hSla : (inp.enable_layer_c && inp.vendor_sla_waives_audit_or_subcontracting_unrestricted) = false := by
    have t := hGdpr0.1.1.1.1.1.2
    simp only [Bool.not_eq_true'] at t
    exact t
  have hSar : (inp.aml_sar_filed_gwg_43 && inp.data_subject_access_req_art15) = false := by
    have t := hGdpr0.1.1.1.1.2
    simp only [Bool.not_eq_true', Bool.not_false, Bool.and_true] at t
    exact t
  have hA22 : (inp.automated_decision_art22_impact &&
      ((normEp inp.human_review_substantive_epistemic == 0) ||
       (normEp inp.human_review_substantive_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1))) = false := by
    have t := hGdpr31.1.1.1.2
    simp only [Bool.not_eq_true', Bool.not_true, Bool.false_and, Bool.or_false] at t
    exact t
  have hS2 : (inp.cross_border_non_eea &&
      ((normEp inp.transfer_supplementary_measures_epistemic == 0) ||
       (normEp inp.transfer_supplementary_measures_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1))) = false := by
    have t := hGdpr31.2
    simp only [Bool.not_eq_true', Bool.not_true, Bool.false_and, Bool.or_false] at t
    exact t
  have hDpo : ((decide (max 0 inp.employee_count ≥ BDSG_38_DPO_EMPLOYEE_THRESHOLD) || inp.is_public_authority_land) &&
      !inp.dpo_appointed_bdsg_38) = false := by
    have t := hGdpr0.1.1.2
    simp only [Bool.not_eq_true'] at t
    cases hV : ((decide (max 0 inp.employee_count ≥ BDSG_38_DPO_EMPLOYEE_THRESHOLD) || inp.is_public_authority_land) &&
        !inp.dpo_appointed_bdsg_38)
    · rfl
    · simp only [hV, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at t
      by_cases hG : (!inp.is_public_authority_land && inp.gold_plating_contested) = true
      · simp [hG] at t
      · simp [hG] at t
  have hRet : (inp.gwg_8_4_retention_active && inp.deletion_requested_art17 &&
      decide (max 0 inp.retention_years_elapsed ≥ GWG_8_4_MAX_RETENTION_YEARS)) = false := by
    have t := hGdpr0.1.2
    simp only [Bool.not_eq_true'] at t
    cases hGD : (inp.gwg_8_4_retention_active && inp.deletion_requested_art17)
    · simp [hGD]
    · simp only [hGD, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at t
      by_cases h10 : max 0 inp.retention_years_elapsed ≥ GWG_8_4_MAX_RETENTION_YEARS
      · simp [decide_eq_true h10] at t
      · simp [hGD, decide_eq_false h10]
  have hAi5 : (decide (max 0 inp.as_of_ymd ≥ AI_ACT_ART5_EFFECTIVE_YMD) &&
      inp.ai_prohibited_art5_manipulation_or_social_score) = false := by
    have t := hAi0.1.1
    simp only [Bool.not_eq_true'] at t
    exact t
  have hGpai : (decide (max 0 inp.as_of_ymd ≥ AI_ACT_GPAI_EFFECTIVE_YMD) &&
      inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present) = false := by
    have t := hAi0.1.2
    simp only [Bool.not_eq_true'] at t
    exact t
  have hAi3 : (decide (max 0 inp.as_of_ymd ≥ AI_ACT_ANNEX3_EFFECTIVE_YMD) &&
      (inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b) &&
      !(inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present) &&
      (!inp.art6_3_narrow_derogation_claimed || inp.ai_profiling_natural_persons)) = false := by
    have t := hAi0.2
    simp only [Bool.not_eq_true'] at t
    cases hPre : (decide (max 0 inp.as_of_ymd ≥ AI_ACT_ANNEX3_EFFECTIVE_YMD) &&
        (inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b) &&
        !(inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present))
    · simp [hPre]
    · simp only [hPre, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at t
      by_cases hClaim : inp.art6_3_narrow_derogation_claimed = true
      · by_cases hProf : inp.ai_profiling_natural_persons = true
        · simp [hClaim, hProf] at t
        · have hPf : inp.ai_profiling_natural_persons = false := Bool.eq_false_iff.mpr hProf
          simp [hPre, hClaim, hPf]
      · simp [hClaim] at t
  have hG72 : (inp.cyber_incident_occurred && (max 0 inp.incident_hours_since_detection > GDPR_NOTIFY_HOURS) &&
      !inp.gdpr_72h_notified) = false := by
    have t := hInc0.1.1.1
    simp only [Bool.not_eq_true'] at t
    exact t
  have hBarred : (computeBsigFinalDeadline inp).2.2.2.2 = false := by
    have t := hInc0.1.1.2
    simp only [Bool.not_eq_true'] at t
    exact t
  have hD4 : (inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified &&
      decide (max 0 inp.incident_hours_since_detection > DORA_INITIAL_NOTIFY_HOURS) &&
      decide (max 0 inp.incident_hours_since_classification > DORA_INITIAL_NOTIFY_HOURS)) = false := by
    have t := hInc0.1.2
    simp only [Bool.not_eq_true'] at t
    cases hPre : (inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified)
    · simp [hPre]
    · simp only [hPre, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at t
      by_cases hDet : max 0 inp.incident_hours_since_detection > DORA_INITIAL_NOTIFY_HOURS
      · by_cases hCls : max 0 inp.incident_hours_since_classification > DORA_INITIAL_NOTIFY_HOURS
        · simp [decide_eq_true hDet, decide_eq_true hCls] at t
        · simp [hPre, decide_eq_true hDet, decide_eq_false hCls]
      · simp [hPre, decide_eq_false hDet]
  have hB24 : (inp.cyber_incident_occurred && !inp.is_financial_entity_dora && inp.is_important_nis2_entity &&
      decide (max 0 inp.incident_hours_since_detection > BSIG_EARLY_NOTIFY_HOURS) &&
      !inp.bsig_24h_early_notified && !inp.gold_plating_contested) = false := by
    have t := hInc0.2
    simp only [Bool.not_eq_true'] at t
    cases hPre : (inp.cyber_incident_occurred && !inp.is_financial_entity_dora && inp.is_important_nis2_entity &&
        decide (max 0 inp.incident_hours_since_detection > BSIG_EARLY_NOTIFY_HOURS) && !inp.bsig_24h_early_notified)
    · simp [hPre]
    · simp only [hPre, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at t
      by_cases hGp : inp.gold_plating_contested = true
      · simp [hPre, hGp]
      · simp [hGp] at t
  have hStrict : (!(!inp.gdpr_art6_basis_present) &&
      !(inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented) &&
      !(inp.special_category_data_art9 && !inp.bdsg_22_safeguards) &&
      !(inp.automated_decision_art22_impact &&
        (normEp inp.human_review_substantive_epistemic == 0 ||
         normEp inp.human_review_substantive_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1)) &&
      !(inp.cross_border_non_eea &&
        (normEp inp.transfer_supplementary_measures_epistemic == 0 ||
         normEp inp.transfer_supplementary_measures_epistemic == 1 && (if inp.epistemic_mode == 1 then (1 : Int) else 0) == 1)) &&
      !((decide (max 0 inp.employee_count ≥ BDSG_38_DPO_EMPLOYEE_THRESHOLD) || inp.is_public_authority_land) &&
        !inp.dpo_appointed_bdsg_38) &&
      !(decide (max 0 inp.as_of_ymd ≥ AI_ACT_ART5_EFFECTIVE_YMD) && inp.ai_prohibited_art5_manipulation_or_social_score) &&
      !(decide (max 0 inp.as_of_ymd ≥ AI_ACT_ANNEX3_EFFECTIVE_YMD) &&
        (inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b) &&
        !(inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present) &&
        (!inp.art6_3_narrow_derogation_claimed || inp.ai_profiling_natural_persons)) &&
      !(decide (max 0 inp.as_of_ymd ≥ AI_ACT_GPAI_EFFECTIVE_YMD) && inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present) &&
      !(inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified &&
        decide (max 0 inp.incident_hours_since_detection > DORA_INITIAL_NOTIFY_HOURS) &&
        decide (max 0 inp.incident_hours_since_classification > DORA_INITIAL_NOTIFY_HOURS)) &&
      !(inp.cyber_incident_occurred && !inp.is_financial_entity_dora && inp.is_important_nis2_entity &&
        decide (max 0 inp.incident_hours_since_detection > BSIG_EARLY_NOTIFY_HOURS) &&
        !inp.bsig_24h_early_notified && !inp.gold_plating_contested) &&
      !(inp.cyber_incident_occurred && decide (max 0 inp.incident_hours_since_detection > GDPR_NOTIFY_HOURS) && !inp.gdpr_72h_notified) &&
      !(computeBsigFinalDeadline inp).2.2.2.2 &&
      !(inp.gwg_8_4_retention_active && inp.deletion_requested_art17 &&
        decide (max 0 inp.retention_years_elapsed ≥ GWG_8_4_MAX_RETENTION_YEARS)) &&
      !(inp.enable_layer_c && inp.vendor_sla_waives_audit_or_subcontracting_unrestricted)) = true := by
    simp only [hG6, hC34, hA9, hA22, hS2, hDpo, hAi5, hAi3, hGpai, hB24, hBarred, hRet, hSla,
      Bool.not_false, Bool.true_and, Bool.and_true]
    have hD4' : (inp.cyber_incident_occurred && inp.is_financial_entity_dora && !inp.dora_4h_initial_notified &&
        decide (max 0 inp.incident_hours_since_detection > DORA_INITIAL_NOTIFY_HOURS) &&
        decide (max 0 inp.incident_hours_since_classification > DORA_INITIAL_NOTIFY_HOURS)) = false := hD4
    have hG72' : (inp.cyber_incident_occurred && decide (max 0 inp.incident_hours_since_detection > GDPR_NOTIFY_HOURS) && !inp.gdpr_72h_notified) = false := by
      simpa using hG72
    simp [hD4', hG72']
  exact ⟨hSafe32, hGdpr32, hAi32, hInc32, hStrict, hG6, hC34, hA9, hSar, hSla⟩

-- Theorem 14: Compliance Repair Synthesizer Soundness, Completeness, and Cost/Mask Optimality
private def ValidSynthCandC3 (inp : EuDeRegulatoryInput) (c : SynthCandC3) : Prop :=
  c.summary = evalCornerSummaryOnlyC3 (patchInputC3 inp c.mask) ∧
  c.summary.safeCorners = 32 ∧
  c.cost = maskCostCentsC3 c.mask

private theorem searchSynthAuxC3_preserves_valid
    (inp : EuDeRegulatoryInput) (ms : List Nat) (best? : Option SynthCandC3)
    (hInv : ∀ a, best? = some a → ValidSynthCandC3 inp a) :
    ∀ b, searchSynthAuxC3 inp ms best? = some b →
      ValidSynthCandC3 inp b ∧
      (∀ a, best? = some a → b.cost < a.cost ∨ (b.cost = a.cost ∧ b.mask ≤ a.mask)) := by
  induction ms generalizing best? with
  | nil =>
      intro b hb
      unfold searchSynthAuxC3 at hb
      refine ⟨hInv b hb, ?_⟩
      intro a ha
      rw [ha] at hb
      injection hb with hEq
      rw [hEq]
      exact Or.inr ⟨rfl, Nat.le_refl _⟩
  | cons m ms ih =>
      intro b hb
      unfold searchSynthAuxC3 at hb
      dsimp only at hb
      by_cases hSafe : (evalCornerSummaryOnlyC3 (patchInputC3 inp m)).safeCorners == 32
      · simp only [hSafe, ↓reduceIte] at hb
        let cand : SynthCandC3 :=
          { mask := m, cost := maskCostCentsC3 m, summary := evalCornerSummaryOnlyC3 (patchInputC3 inp m) }
        have hCandValid : ValidSynthCandC3 inp cand :=
          ⟨rfl, by simpa [beq_iff_eq] using hSafe, rfl⟩
        cases hBest : best? with
        | none =>
            rw [hBest] at hb
            dsimp only at hb
            have hRec := ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
            exact ⟨hRec.1, fun a ha => by contradiction⟩
        | some cur =>
            rw [hBest] at hb
            dsimp only at hb
            have hCurValid := hInv cur hBest
            by_cases hBet : betterSynthCandC3 cand cur = true
            · simp only [hBet, ↓reduceIte] at hb
              have hRec := ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
              refine ⟨hRec.1, fun a ha => ?_⟩
              injection ha with hEq
              rw [← hEq]
              have hRel := hRec.2 cand rfl
              unfold betterSynthCandC3 at hBet
              simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hBet
              dsimp only [cand] at hRel hBet
              rcases hRel with hLt | ⟨hEqCost, hMaskLe⟩
              · rcases hBet with hCLt | ⟨hCEq, _⟩
                · left; omega
                · left; omega
              · rcases hBet with hCLt | ⟨hCEq, hMLt⟩
                · left; omega
                · right; exact ⟨by omega, by omega⟩
            · simp only [hBet, Bool.false_eq_true, ↓reduceIte] at hb
              have hRec := ih (some cur) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) b hb
              refine ⟨hRec.1, fun a ha => ?_⟩
              injection ha with hEq
              rw [← hEq]
              exact hRec.2 cur rfl
      · simp only [hSafe, Bool.false_eq_true, ↓reduceIte] at hb
        exact ih best? hInv b hb

private theorem searchSynthAuxC3_non_none (inp : EuDeRegulatoryInput) (ms : List Nat) (c : SynthCandC3) :
    ∃ b, searchSynthAuxC3 inp ms (some c) = some b := by
  induction ms generalizing c with
  | nil => exact ⟨c, rfl⟩
  | cons x xs ih =>
      unfold searchSynthAuxC3
      dsimp only
      by_cases h2 : (evalCornerSummaryOnlyC3 (patchInputC3 inp x)).safeCorners == 32
      · simp only [h2, ↓reduceIte]
        by_cases h3 : betterSynthCandC3
            { mask := x, cost := maskCostCentsC3 x, summary := evalCornerSummaryOnlyC3 (patchInputC3 inp x) } c = true
        · simp only [h3, ↓reduceIte]; exact ih _
        · simp only [h3, Bool.false_eq_true, ↓reduceIte]; exact ih _
      · simp only [h2, Bool.false_eq_true, ↓reduceIte]; exact ih _

private theorem searchSynthAuxC3_finds_optimal
    (inp : EuDeRegulatoryInput) (ms : List Nat) (best? : Option SynthCandC3)
    (hInv : ∀ a, best? = some a → ValidSynthCandC3 inp a) :
    ∀ m ∈ ms,
      (evalCornerSummaryOnlyC3 (patchInputC3 inp m)).safeCorners = 32 →
      ∃ b, searchSynthAuxC3 inp ms best? = some b ∧
        (b.cost < maskCostCentsC3 m ∨ (b.cost = maskCostCentsC3 m ∧ b.mask ≤ m)) := by
  induction ms generalizing best? with
  | nil => intro m hm; cases hm
  | cons hd tl ih =>
      intro m hm hSafe
      unfold searchSynthAuxC3
      dsimp only
      rcases List.mem_cons.mp hm with rfl | hmTl
      · have hSafeEq : ((evalCornerSummaryOnlyC3 (patchInputC3 inp m)).safeCorners == 32) = true :=
          beq_iff_eq.mpr hSafe
        simp only [hSafeEq, ↓reduceIte]
        let cand : SynthCandC3 :=
          { mask := m, cost := maskCostCentsC3 m, summary := evalCornerSummaryOnlyC3 (patchInputC3 inp m) }
        have hCandValid : ValidSynthCandC3 inp cand := ⟨rfl, hSafe, rfl⟩
        cases hBest : best? with
        | none =>
            dsimp only
            rcases searchSynthAuxC3_non_none inp tl cand with ⟨b, hb⟩
            have hPres := searchSynthAuxC3_preserves_valid inp tl (some cand)
              (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
            exact ⟨b, hb, hPres.2 cand rfl⟩
        | some cur =>
            dsimp only
            have hCurValid := hInv cur hBest
            by_cases hBet : betterSynthCandC3 cand cur = true
            · simp only [hBet, ↓reduceIte]
              rcases searchSynthAuxC3_non_none inp tl cand with ⟨b, hb⟩
              have hPres := searchSynthAuxC3_preserves_valid inp tl (some cand)
                (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
              exact ⟨b, hb, hPres.2 cand rfl⟩
            · simp only [hBet, Bool.false_eq_true, ↓reduceIte]
              rcases searchSynthAuxC3_non_none inp tl cur with ⟨b, hb⟩
              have hPres := searchSynthAuxC3_preserves_valid inp tl (some cur)
                (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) b hb
              have hBetF : betterSynthCandC3 cand cur = false := Bool.eq_false_iff.mpr hBet
              unfold betterSynthCandC3 at hBetF
              simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not,
                beq_eq_false_iff_ne] at hBetF
              have hSub := hPres.2 cur rfl
              refine ⟨b, hb, ?_⟩
              rcases hSub with hBLt | ⟨hBEq, hBMask⟩
              · left; omega
              · by_cases hCEq : cur.cost = maskCostCentsC3 m
                · right; refine ⟨by omega, ?_⟩
                  rcases hBetF.2 with hNe | hNMask
                  · exact absurd hCEq.symm hNe
                  · omega
                · left; omega
      · by_cases hHdSafe : (evalCornerSummaryOnlyC3 (patchInputC3 inp hd)).safeCorners == 32
        · simp only [hHdSafe, ↓reduceIte]
          let cand : SynthCandC3 :=
            { mask := hd, cost := maskCostCentsC3 hd, summary := evalCornerSummaryOnlyC3 (patchInputC3 inp hd) }
          have hCandValid : ValidSynthCandC3 inp cand :=
            ⟨rfl, by simpa [beq_iff_eq] using hHdSafe, rfl⟩
          cases hBest : best? with
          | none =>
              exact ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) m hmTl hSafe
          | some cur =>
              have hCurValid := hInv cur hBest
              by_cases hBet : betterSynthCandC3 cand cur = true
              · simp only [hBet, ↓reduceIte]
                exact ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) m hmTl hSafe
              · simp only [hBet, Bool.false_eq_true, ↓reduceIte]
                exact ih (some cur) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) m hmTl hSafe
        · simp only [hHdSafe, Bool.false_eq_true, ↓reduceIte]
          exact ih best? hInv m hmTl hSafe

theorem compliance_repair_soundness (inp : EuDeRegulatoryInput) :
    let syn := synthesizeComplianceRepairC3 inp
    (syn.found = true →
      (evalEuDeRegulatory2026 (patchInputC3 inp (Int.toNat syn.action_mask))).universally_safe_all_32_corners = true ∧
      syn.universally_safe_after = true ∧
      syn.safe_corners_after = 32 ∧
      syn.non_compliant_corners_after = 0 ∧
      ∀ m : Nat, m < 32 →
        (evalEuDeRegulatory2026 (patchInputC3 inp m)).universally_safe_all_32_corners = true →
        syn.total_cost_cents ≤ maskCostCentsC3 m ∧
        (syn.total_cost_cents = maskCostCentsC3 m → Int.toNat syn.action_mask ≤ m)) ∧
    (syn.found = false →
      ∀ m : Nat, m < 32 →
        (evalEuDeRegulatory2026 (patchInputC3 inp m)).universally_safe_all_32_corners = false) := by
  dsimp only [synthesizeComplianceRepairC3]
  cases hSearch : searchSynthAuxC3 inp (List.range 32) none with
  | none =>
      dsimp only
      refine ⟨fun h => by contradiction, fun _ m hm => ?_⟩
      by_cases hSafe : (evalEuDeRegulatory2026 (patchInputC3 inp m)).universally_safe_all_32_corners = true
      · exfalso
        have hSum32 : (evalCornerSummaryOnlyC3 (patchInputC3 inp m)).safeCorners = 32 := by
          simpa [evalEuDeRegulatory2026, evalCornerSummaryOnlyC3, beq_iff_eq, TOTAL_CORNERS] using hSafe
        have hOpt := searchSynthAuxC3_finds_optimal inp (List.range 32) none (fun _ h => by contradiction)
          m (List.mem_range.mpr hm) hSum32
        rcases hOpt with ⟨b, hb, _⟩
        rw [hSearch] at hb
        contradiction
      · exact Bool.eq_false_iff.mpr hSafe
  | some best =>
      dsimp only
      have hValid := (searchSynthAuxC3_preserves_valid inp (List.range 32) none
        (fun _ h => by contradiction) best hSearch).1
      rcases hValid with ⟨hSumEq, hSafe32, hCostEq⟩
      have hPatchedUniv :
          (evalEuDeRegulatory2026 (patchInputC3 inp best.mask)).universally_safe_all_32_corners = true := by
        change ((evalCornerSummaryOnlyC3 (patchInputC3 inp best.mask)).safeCorners == TOTAL_CORNERS) = true
        rw [← hSumEq, hSafe32]
        rfl
      refine ⟨fun _ => ?_, fun h => by contradiction⟩
      refine ⟨?_, ?_, hSafe32, by simp [hSafe32], ?_⟩
      · simpa [Int.toNat_ofNat] using hPatchedUniv
      · simp [hSafe32]
      · intro m hm hMSafe
        have hMSum32 : (evalCornerSummaryOnlyC3 (patchInputC3 inp m)).safeCorners = 32 := by
          simpa [evalEuDeRegulatory2026, evalCornerSummaryOnlyC3, beq_iff_eq, TOTAL_CORNERS] using hMSafe
        have hOpt := searchSynthAuxC3_finds_optimal inp (List.range 32) none (fun _ h => by contradiction)
          m (List.mem_range.mpr hm) hMSum32
        rcases hOpt with ⟨b, hb, hRel⟩
        rw [hSearch] at hb
        injection hb with hEq
        rw [← hEq] at hRel
        have hToNat : Int.toNat (Int.ofNat best.mask) = best.mask := Int.toNat_ofNat best.mask
        rw [hToNat]
        rcases hRel with hLt | ⟨hCEq, hMLe⟩
        · exact ⟨by omega, fun hEqC => by omega⟩
        · exact ⟨by omega, fun _ => hMLe⟩

-- =========================================================================
-- Nicht-Leerheit Witness: Joint Satisfiability of All Theorem Preconditions
-- =========================================================================

private def witnessBaseInputC3 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

private theorem witness_univ_safe_c3 :
    (evalEuDeRegulatory2026 witnessBaseInputC3).universally_safe_all_32_corners = true := by
  decide

theorem nicht_leerheit_cluster3_preconditions :
    ∃ (inpC34 inpArt9 inpSchufa inpSchrems inpDpo inpAiProf inpDora inpBsig inpSar inpRet inpSla inpUniv : EuDeRegulatoryInput),
      (inpC34.relies_on_bdsg_26_or_ldsg_without_art88_2 = true ∧ inpC34.art88_2_safeguards_documented = false ∧
       inpC34.enable_layer_b = true ∧ inpC34.as_of_ymd ≤ 99991231) ∧
      (inpArt9.special_category_data_art9 = true ∧ inpArt9.bdsg_22_safeguards = false ∧ inpArt9.as_of_ymd ≤ 99991231) ∧
      (inpSchufa.automated_decision_art22_impact = true ∧ inpSchufa.human_review_substantive_epistemic = 1 ∧
       inpSchufa.epistemic_mode = 1 ∧ inpSchufa.enable_layer_b = true ∧ inpSchufa.as_of_ymd ≤ 99991231) ∧
      (inpSchrems.cross_border_non_eea = true ∧ inpSchrems.transfer_supplementary_measures_epistemic = 1 ∧
       inpSchrems.epistemic_mode = 1 ∧ inpSchrems.enable_layer_b = true ∧ inpSchrems.as_of_ymd ≤ 99991231) ∧
      (inpDpo.employee_count ≥ 20 ∧ inpDpo.dpo_appointed_bdsg_38 = false ∧ inpDpo.gold_plating_contested = false) ∧
      (inpAiProf.ai_annex3_high_risk = true ∧ inpAiProf.ai_fraud_or_aml_exemption_5b = false ∧
       inpAiProf.art6_3_narrow_derogation_claimed = true ∧ inpAiProf.ai_profiling_natural_persons = true ∧
       20260802 ≤ inpAiProf.as_of_ymd ∧ inpAiProf.as_of_ymd ≤ 99991231 ∧ inpAiProf.ai_risk_mgmt_fria_present = false) ∧
      (inpDora.is_financial_entity_dora = true) ∧
      (inpBsig.cyber_incident_occurred = true ∧ inpBsig.is_important_nis2_entity = true) ∧
      (inpSar.aml_sar_filed_gwg_43 = true ∧ inpSar.data_subject_access_req_art15 = true ∧ inpSar.as_of_ymd ≤ 99991231) ∧
      (inpRet.gwg_8_4_retention_active = true ∧ inpRet.deletion_requested_art17 = true ∧ inpRet.retention_years_elapsed ≥ 10) ∧
      (inpSla.enable_layer_c = true ∧ inpSla.vendor_sla_waives_audit_or_subcontracting_unrestricted = true ∧ inpSla.as_of_ymd ≤ 99991231) ∧
      ((evalEuDeRegulatory2026 inpUniv).universally_safe_all_32_corners = true) := by
  refine ⟨
    { witnessBaseInputC3 with is_public_authority_land := true, relies_on_bdsg_26_or_ldsg_without_art88_2 := true, art88_2_safeguards_documented := false, dpo_appointed_bdsg_38 := true },
    { witnessBaseInputC3 with special_category_data_art9 := true, bdsg_22_safeguards := false },
    { witnessBaseInputC3 with automated_decision_art22_impact := true, human_review_substantive_epistemic := 1, epistemic_mode := 1 },
    { witnessBaseInputC3 with cross_border_non_eea := true, transfer_supplementary_measures_epistemic := 1, epistemic_mode := 1 },
    { witnessBaseInputC3 with employee_count := 20, dpo_appointed_bdsg_38 := false },
    { witnessBaseInputC3 with ai_annex3_high_risk := true, ai_profiling_natural_persons := true, art6_3_narrow_derogation_claimed := true, ai_risk_mgmt_fria_present := false, ai_human_oversight_present := false },
    { witnessBaseInputC3 with is_financial_entity_dora := true, cyber_incident_occurred := true },
    { witnessBaseInputC3 with is_important_nis2_entity := true, cyber_incident_occurred := true },
    { witnessBaseInputC3 with is_aml_obligated_gwg := true, aml_sar_filed_gwg_43 := true, data_subject_access_req_art15 := true },
    { witnessBaseInputC3 with is_aml_obligated_gwg := true, gwg_8_4_retention_active := true, retention_years_elapsed := 10, deletion_requested_art17 := true },
    { witnessBaseInputC3 with vendor_sla_waives_audit_or_subcontracting_unrestricted := true, enable_layer_c := true },
    witnessBaseInputC3,
    ?_⟩
  exact ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, witness_univ_safe_c3⟩

end NormVM.EuDeRegulatory2026
