-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.CorpEBilanz2026

def nonnegDiv (val d : Int) : Int :=
  if val ≤ 0 || d ≤ 0 then 0 else val / d

structure CorpEBilanzInput where
  isUg5a : Bool
  stammkapitalCents : Int
  totalEquityCents : Int
  freeRevenueReservesCents : Int
  retainedEarningsCents : Int
  netIncomeCents : Int
  plannedDividendCents : Int
  selfCreatedIntangiblesCents : Int
  dtlForIntangiblesCents : Int
  dtaTotalCents : Int
  dtlTotalCents : Int
  planAssetsExcess246Cents : Int
  dtlForPlanAssetsCents : Int
  hasBgav291 : Bool
  vollwertigCounterclaimKleene : Int
  totalAssetsInsolvencyCents : Int
  totalLiabilitiesCents : Int
  subordinatedShareholderLoans392Cents : Int
  fortfuehrungsprognose12mKleene : Int
  liquidityGapBps : Int
  liquidityGapDays : Int
  drohendeZu18 : Bool
  umwstg22FmvCents : Int
  umwstg22CostsCents : Int
  umwstg22BookCents : Int
  umwstg22ElapsedYears : Int
  deriving DecidableEq, BEq

structure CorpEBilanzOutput where
  ugMandatoryReserve5aCents : Int
  blocked2688Cents : Int
  availablePool2688Cents : Int
  maxDividend2688Cents : Int
  maxDividend30LowCents : Int
  maxDividend30HighCents : Int
  maxLegalDividendLowCents : Int
  maxLegalDividendHighCents : Int
  plannedDividendLegalLow : Bool
  plannedDividendLegalHigh : Bool
  lossHalfCapital493 : Bool
  ugMeeting5a4 : Bool
  overindebtedBalance19 : Bool
  insolvency17Illiquid : Bool
  insolvency19Low : Bool
  insolvency19High : Bool
  filingDeadlineDaysMin : Int
  filingDeadlineDaysMax : Int
  umwstg22EinbringungsgewinnICents : Int
  penumbraActive : Bool
  deriving DecidableEq, BEq

instance : Repr CorpEBilanzInput where
  reprPrec i _ :=
    Std.Format.text s!"CorpEBilanzInput(sk={i.stammkapitalCents}, eq={i.totalEquityCents}, ug={i.isUg5a})"

instance : Repr CorpEBilanzOutput where
  reprPrec o _ :=
    Std.Format.text
      s!"CorpEBilanzOutput(maxLow={o.maxLegalDividendLowCents}, maxHigh={o.maxLegalDividendHighCents}, days=[{o.filingDeadlineDaysMin},{o.filingDeadlineDaysMax}])"

def evalCorpEBilanz2026 (inp : CorpEBilanzInput) : CorpEBilanzOutput :=
  let stammkapital := max 0 inp.stammkapitalCents
  -- 1. GmbHG § 5a(3) & § 5a(5)
  let ugActive := inp.isUg5a && (stammkapital < 2500000)
  let ugLossAdjustedBase := max 0 (inp.netIncomeCents + min 0 inp.retainedEarningsCents)
  let ugMandatoryReserve5a :=
    if ugActive then nonnegDiv (ugLossAdjustedBase * 25) 100 else 0
  -- 2. HGB § 268(8)
  let blocked2688 :=
    max 0 (inp.selfCreatedIntangiblesCents - inp.dtlForIntangiblesCents) +
    max 0 (inp.dtaTotalCents - inp.dtlTotalCents) +
    max 0 (inp.planAssetsExcess246Cents - inp.dtlForPlanAssetsCents)
  let availablePool2688 :=
    max 0 (inp.freeRevenueReservesCents + inp.retainedEarningsCents + inp.netIncomeCents - ugMandatoryReserve5a)
  let maxDividend2688 := max 0 (availablePool2688 - blocked2688)
  -- 3. GmbHG § 30(1) S. 1 & S. 2 (BGAV § 291 AktG or Kleene3 vollwertig counterclaim)
  let cap30False := max 0 (inp.totalEquityCents - stammkapital)
  let availableUnrestricted := max 0 inp.totalEquityCents
  let maxDiv30Low :=
    if inp.hasBgav291 || inp.vollwertigCounterclaimKleene == 2 then availableUnrestricted else cap30False
  let maxDiv30High :=
    if inp.hasBgav291 || inp.vollwertigCounterclaimKleene != 0 then availableUnrestricted else cap30False
  let maxLegalDivLow := min maxDiv30Low maxDividend2688
  let maxLegalDivHigh := min maxDiv30High maxDividend2688
  let plannedLegalLow := (inp.plannedDividendCents ≥ 0) && (inp.plannedDividendCents ≤ maxLegalDivLow)
  let plannedLegalHigh := (inp.plannedDividendCents ≥ 0) && (inp.plannedDividendCents ≤ maxLegalDivHigh)
  -- 4. GmbHG § 49(3) & § 5a(4)
  let lossHalfCap493 := inp.totalEquityCents * 2 < stammkapital
  let ugMeeting5a4 := inp.isUg5a && (stammkapital < 2500000) && inp.drohendeZu18
  -- 5. InsO § 19(2) & § 39(2)
  let effectiveLiabilities19 :=
    max 0 (inp.totalLiabilitiesCents - max 0 inp.subordinatedShareholderLoans392Cents)
  let overindebted19 := inp.totalAssetsInsolvencyCents < effectiveLiabilities19
  let inso19Low := overindebted19 && (inp.fortfuehrungsprognose12mKleene == 0)
  let inso19High := overindebted19 && (inp.fortfuehrungsprognose12mKleene != 2)
  -- 6. InsO § 17 × BGH IX ZR 123/04 & § 15a
  let inso17Illiquid := (inp.liquidityGapBps ≥ 1000) && (inp.liquidityGapDays ≥ 21)
  let deadlineMin : Int :=
    if inso17Illiquid then 21 else if inso19Low then 42 else 0
  let deadlineMax : Int :=
    if inso17Illiquid then 21 else if inso19High then 42 else 0
  -- 7. UmwStG § 22(1)
  let gainBase :=
    max 0 (inp.umwstg22FmvCents - max 0 inp.umwstg22CostsCents - max 0 inp.umwstg22BookCents)
  let clampedYears := max 0 (min 7 inp.umwstg22ElapsedYears)
  let remSevenths := 7 - clampedYears
  let einbringungsgewinnI := nonnegDiv (gainBase * remSevenths) 7
  -- Penumbra
  let penumbra :=
    (maxDiv30Low != maxDiv30High) ||
    (maxLegalDivLow != maxLegalDivHigh) ||
    (deadlineMin != deadlineMax)
  { ugMandatoryReserve5aCents := ugMandatoryReserve5a
    blocked2688Cents := blocked2688
    availablePool2688Cents := availablePool2688
    maxDividend2688Cents := maxDividend2688
    maxDividend30LowCents := maxDiv30Low
    maxDividend30HighCents := maxDiv30High
    maxLegalDividendLowCents := maxLegalDivLow
    maxLegalDividendHighCents := maxLegalDivHigh
    plannedDividendLegalLow := plannedLegalLow
    plannedDividendLegalHigh := plannedLegalHigh
    lossHalfCapital493 := lossHalfCap493
    ugMeeting5a4 := ugMeeting5a4
    overindebtedBalance19 := overindebted19
    insolvency17Illiquid := inso17Illiquid
    insolvency19Low := inso19Low
    insolvency19High := inso19High
    filingDeadlineDaysMin := deadlineMin
    filingDeadlineDaysMax := deadlineMax
    umwstg22EinbringungsgewinnICents := einbringungsgewinnI
    penumbraActive := penumbra }

-- =============================================================================
-- Universal Theorems (7)
-- =============================================================================

theorem hgb_268_8_blocked_nonneg (inp : CorpEBilanzInput) :
    0 ≤ (evalCorpEBilanz2026 inp).blocked2688Cents := by
  unfold evalCorpEBilanz2026
  dsimp only
  omega

theorem gmbhg_5a_ug_inactive_at_25k (inp : CorpEBilanzInput)
    (h : inp.stammkapitalCents ≥ 2500000) :
    (evalCorpEBilanz2026 inp).ugMandatoryReserve5aCents = 0 := by
  unfold evalCorpEBilanz2026
  dsimp only
  have hnot : (inp.isUg5a && decide (max 0 inp.stammkapitalCents < 2500000)) = false := by
    have hge : ¬ (max 0 inp.stammkapitalCents < 2500000) := by omega
    simp [hge]
  simp [hnot]

theorem gmbhg_30_bgav_exempts_dividend_cap (inp : CorpEBilanzInput)
    (h : inp.hasBgav291 = true) :
    (evalCorpEBilanz2026 inp).maxDividend30LowCents =
      (evalCorpEBilanz2026 inp).maxDividend30HighCents := by
  unfold evalCorpEBilanz2026
  dsimp only
  simp [h]

theorem inso_15a_illiquid_dominates_overindebted (inp : CorpEBilanzInput)
    (h : (evalCorpEBilanz2026 inp).insolvency17Illiquid = true) :
    (evalCorpEBilanz2026 inp).filingDeadlineDaysMin = 21 ∧
      (evalCorpEBilanz2026 inp).filingDeadlineDaysMax = 21 := by
  unfold evalCorpEBilanz2026 at h ⊢
  dsimp only at h ⊢
  simp [h]

theorem inso_19_subordinated_loans_reduce_deficit (inp : CorpEBilanzInput)
    (s1 s2 : Int) (hs1 : 0 ≤ s1) (hle : s1 ≤ s2) :
    let inp2 := { inp with subordinatedShareholderLoans392Cents := s2 }
    let inp1 := { inp with subordinatedShareholderLoans392Cents := s1 }
    (evalCorpEBilanz2026 inp2).overindebtedBalance19 = true →
      (evalCorpEBilanz2026 inp1).overindebtedBalance19 = true := by
  dsimp only
  intro h2
  unfold evalCorpEBilanz2026 at h2 ⊢
  dsimp only at h2 ⊢
  simp only [decide_eq_true_eq] at h2 ⊢
  omega

theorem umwstg_22_zero_after_7_years (inp : CorpEBilanzInput)
    (h : inp.umwstg22ElapsedYears ≥ 7) :
    (evalCorpEBilanz2026 inp).umwstg22EinbringungsgewinnICents = 0 := by
  unfold evalCorpEBilanz2026
  dsimp only
  have h7 : max 0 (min 7 inp.umwstg22ElapsedYears) = 7 := by omega
  rw [h7]
  simp [nonnegDiv]

theorem corp_ebilanz_kleene_intervals_ordered (inp : CorpEBilanzInput) :
    let o := evalCorpEBilanz2026 inp
    o.maxDividend30LowCents ≤ o.maxDividend30HighCents ∧
      o.maxLegalDividendLowCents ≤ o.maxLegalDividendHighCents ∧
      o.filingDeadlineDaysMin ≤ o.filingDeadlineDaysMax := by
  unfold evalCorpEBilanz2026
  dsimp only
  have hcap : max 0 (inp.totalEquityCents - max 0 inp.stammkapitalCents) ≤ max 0 inp.totalEquityCents := by
    omega
  have hdiv30 :
      (if inp.hasBgav291 || inp.vollwertigCounterclaimKleene == 2 then max 0 inp.totalEquityCents
       else max 0 (inp.totalEquityCents - max 0 inp.stammkapitalCents)) ≤
      (if inp.hasBgav291 || inp.vollwertigCounterclaimKleene != 0 then max 0 inp.totalEquityCents
       else max 0 (inp.totalEquityCents - max 0 inp.stammkapitalCents)) := by
    by_cases hb : inp.hasBgav291 = true
    · simp [hb]
    · by_cases hk0 : inp.vollwertigCounterclaimKleene = 0
      · simp [hb, hk0]
      · by_cases hk2 : inp.vollwertigCounterclaimKleene = 2
        · simp [hb, hk2]
        · simp [hb, hk0, hk2, hcap]
  have hlegal :
      min
        (if inp.hasBgav291 || inp.vollwertigCounterclaimKleene == 2 then max 0 inp.totalEquityCents
         else max 0 (inp.totalEquityCents - max 0 inp.stammkapitalCents))
        (max 0
          (max 0
            (inp.freeRevenueReservesCents + inp.retainedEarningsCents + inp.netIncomeCents -
              if (inp.isUg5a && decide (max 0 inp.stammkapitalCents < 2500000)) = true then
                nonnegDiv (max 0 (inp.netIncomeCents + min 0 inp.retainedEarningsCents) * 25) 100
              else 0) -
            (max 0 (inp.selfCreatedIntangiblesCents - inp.dtlForIntangiblesCents) +
              max 0 (inp.dtaTotalCents - inp.dtlTotalCents) +
              max 0 (inp.planAssetsExcess246Cents - inp.dtlForPlanAssetsCents)))) ≤
      min
        (if inp.hasBgav291 || inp.vollwertigCounterclaimKleene != 0 then max 0 inp.totalEquityCents
         else max 0 (inp.totalEquityCents - max 0 inp.stammkapitalCents))
        (max 0
          (max 0
            (inp.freeRevenueReservesCents + inp.retainedEarningsCents + inp.netIncomeCents -
              if (inp.isUg5a && decide (max 0 inp.stammkapitalCents < 2500000)) = true then
                nonnegDiv (max 0 (inp.netIncomeCents + min 0 inp.retainedEarningsCents) * 25) 100
              else 0) -
            (max 0 (inp.selfCreatedIntangiblesCents - inp.dtlForIntangiblesCents) +
              max 0 (inp.dtaTotalCents - inp.dtlTotalCents) +
              max 0 (inp.planAssetsExcess246Cents - inp.dtlForPlanAssetsCents)))) := by
    omega
  have hdead :
      (if (decide (inp.liquidityGapBps ≥ 1000) && decide (inp.liquidityGapDays ≥ 21)) = true then (21 : Int)
       else if (decide (inp.totalAssetsInsolvencyCents < max 0 (inp.totalLiabilitiesCents - max 0 inp.subordinatedShareholderLoans392Cents)) &&
           (inp.fortfuehrungsprognose12mKleene == 0)) = true then 42 else 0) ≤
      (if (decide (inp.liquidityGapBps ≥ 1000) && decide (inp.liquidityGapDays ≥ 21)) = true then (21 : Int)
       else if (decide (inp.totalAssetsInsolvencyCents < max 0 (inp.totalLiabilitiesCents - max 0 inp.subordinatedShareholderLoans392Cents)) &&
           (inp.fortfuehrungsprognose12mKleene != 2)) = true then 42 else 0) := by
    by_cases hill : (decide (inp.liquidityGapBps ≥ 1000) && decide (inp.liquidityGapDays ≥ 21)) = true
    · simp [hill]
    · simp only [hill, ↓reduceIte]
      by_cases hov : inp.totalAssetsInsolvencyCents <
          max 0 (inp.totalLiabilitiesCents - max 0 inp.subordinatedShareholderLoans392Cents)
      · simp [hov]
        by_cases hfp0 : inp.fortfuehrungsprognose12mKleene = 0
        · simp [hfp0]
        · simp [hfp0]; split <;> omega
      · simp [hov]
  exact ⟨hdiv30, hlegal, hdead⟩

end NormVM.CorpEBilanz2026
