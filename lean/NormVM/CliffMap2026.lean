-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.TaxTransfer2026

namespace NormVM.CliffMap2026

open NormVM.TaxTransfer2026

structure CliffMap2026Input where
  household : HouseholdInput2026
  singleParent24b : Bool
  deriving Repr, DecidableEq, BEq

structure CliffMap2026Output where
  entlastung24bAnnualCents : Int
  zveEur : Int
  annualEstEur : Int
  monthlyEstCents : Int
  solzThresholdCents : Int
  annualSolzCents : Int
  monthlySolzCents : Int
  solzInMilderungszone : Bool
  monthlySocialSecCents : Int
  kindergeldCents : Int
  sgb2FreibetragCents : Int
  sgb2CountableCents : Int
  woggEligibleRentCents : Int
  woggCountableCents : Int
  woggLowCents : Int
  woggHighCents : Int
  woggCents : Int
  kizCents : Int
  sgb2Cents : Int
  netDisposableCents : Int
  kizEligible : Bool
  kizLowCents : Int
  kizHighCents : Int
  sgb2LowCents : Int
  sgb2HighCents : Int
  netLowCents : Int
  netHighCents : Int
  kizEligibleLow : Bool
  kizEligibleHigh : Bool
  deriving DecidableEq, BEq

instance : Repr CliffMap2026Output where
  reprPrec o _ :=
    Std.Format.text
      s!"CliffMap2026Output(zve={o.zveEur}, est={o.annualEstEur}, solz={o.annualSolzCents}, wogg={o.woggCents}, kiz={o.kizCents}, sgb2={o.sgb2Cents}, net={o.netDisposableCents})"

def entlastung24b2026 (singleParent : Bool) (ad ch : Int) : Int :=
  if singleParent && ad == 1 && ch ≥ 1 then 426000 + (ch - 1) * 24000 else 0

def solzThreshold2026 (ad : Int) : Int :=
  if ad ≥ 2 then 4070000 else 2035000

def solz2026 (estCents ad : Int) : Int × Bool :=
  let thresh := solzThreshold2026 ad
  if estCents ≤ thresh then
    (0, false)
  else
    let full := (estCents * 55) / 1000
    let mild := ((estCents - thresh) * 119) / 1000
    if mild < full then (mild, true) else (full, false)

private structure CliffRegimeResult where
  wogg : Int
  kiz : Int
  sgb2 : Int
  net : Int
  kizElig : Bool

private def evalCliffRegime (gross mEst mSolz soc kg fb sgb2Cnt tNeed ch rawKiz : Int)
    (gate : Bool) (wVal : Int) : CliffRegimeResult :=
  let sf := tNeed - (sgb2Cnt + kg + wVal + rawKiz)
  let ke := gate && (sf ≤ 0 || (sf ≤ 10000 && fb ≥ 10000))
  let useWoggKiz := (ch > 0 && ke) || (ch == 0 && sgb2Cnt + wVal ≥ tNeed)
  let sgb2Val := if useWoggKiz then 0 else max 0 (tNeed - sgb2Cnt - kg)
  let woggVal := if useWoggKiz then wVal else 0
  let kizVal := if useWoggKiz then (if ch > 0 then rawKiz else 0) else 0
  let netVal := gross - mEst - mSolz - soc + kg + sgb2Val + woggVal + kizVal
  { wogg := woggVal, kiz := kizVal, sgb2 := sgb2Val, net := netVal, kizElig := ke }

def evalCliffMap2026 (inp : CliffMap2026Input) : CliffMap2026Output :=
  let h := inp.household
  let gross := max 0 h.monthlyGrossCents
  let ad := if h.adults ≤ 1 then 1 else 2
  let c05 := max 0 h.children05
  let c613 := max 0 h.children613
  let c1417 := max 0 h.children1417
  let ch := c05 + c613 + c1417
  let hh := ad + ch
  let ent24b := entlastung24b2026 inp.singleParent24b ad ch
  let soc := Int.tdiv (gross * max 0 h.socialSecBps) 10000
  let zveEur := Int.tdiv (max 0 (gross * 12 - soc * 12 - 123000 - ent24b)) 100
  let annEstEur :=
    if ad ≥ 2 then 2 * estg32a2026 (Int.tdiv zveEur 2) else estg32a2026 zveEur
  let mEst := Int.tdiv (annEstEur * 100) 12
  let estCents := annEstEur * 100
  let solzThresh := solzThreshold2026 ad
  let (annSolz, milderung) := solz2026 estCents ad
  let mSolz := Int.tdiv annSolz 12
  let kg := ch * 25900
  let fb := sgb211bFreibetrag gross (ch > 0)
  let sgb2Cnt := max 0 (gross - mEst - mSolz - soc - fb)
  let cold := max 0 h.actualColdRentCents
  let heat := max 0 h.heatingCents
  let pshare := max 0 (min 10000 h.parentHousingShareBps)
  let baseNeed := if ad == 1 then 56300 else 101200
  let pNeed := baseNeed + Int.tdiv ((cold + heat) * pshare) 10000
  let tNeed := baseNeed + c05 * 35700 + c613 * 39000 + c1417 * 47100 + cold + heat
  let eligRent := woggEligibleRent hh h.mietenstufe cold
  let pctDeduct :=
    (if annEstEur > 0 then 10 else 0) +
    (if h.paysKv then 10 else 0) +
    (if h.paysRv then 10 else 0)
  let woggCnt := Int.tdiv (max 0 (gross - 10250) * (100 - pctDeduct)) 100
  let wRaw := wogg19And21 hh eligRent woggCnt
  let pen := h.wogg213AbusePenumbra
  let wLowRaw := if pen == 0 then wRaw else 0
  let wHighRaw := if pen == 2 then 0 else wRaw
  let gate := (gross ≥ (if ad == 1 then 60000 else 90000)) && (ch > 0)
  let rawKiz :=
    if ch > 0 then
      max 0 (ch * max 0 h.kizMaxPerChildCents - Int.tdiv (max 0 (sgb2Cnt - pNeed) * 45) 100)
    else
      0
  let lo := evalCliffRegime gross mEst mSolz soc kg fb sgb2Cnt tNeed ch rawKiz gate wLowRaw
  let hi := evalCliffRegime gross mEst mSolz soc kg fb sgb2Cnt tNeed ch rawKiz gate wHighRaw
  { entlastung24bAnnualCents := ent24b
    zveEur := zveEur
    annualEstEur := annEstEur
    monthlyEstCents := mEst
    solzThresholdCents := solzThresh
    annualSolzCents := annSolz
    monthlySolzCents := mSolz
    solzInMilderungszone := milderung
    monthlySocialSecCents := soc
    kindergeldCents := kg
    sgb2FreibetragCents := fb
    sgb2CountableCents := sgb2Cnt
    woggEligibleRentCents := eligRent
    woggCountableCents := woggCnt
    woggLowCents := min lo.wogg hi.wogg
    woggHighCents := max lo.wogg hi.wogg
    woggCents := hi.wogg
    kizCents := hi.kiz
    sgb2Cents := hi.sgb2
    netDisposableCents := hi.net
    kizEligible := hi.kizElig
    kizLowCents := min lo.kiz hi.kiz
    kizHighCents := max lo.kiz hi.kiz
    sgb2LowCents := min lo.sgb2 hi.sgb2
    sgb2HighCents := max lo.sgb2 hi.sgb2
    netLowCents := min lo.net hi.net
    netHighCents := max lo.net hi.net
    kizEligibleLow := lo.kizElig && hi.kizElig
    kizEligibleHigh := lo.kizElig || hi.kizElig }

-- =============================================================================
-- Universal Theorems
-- =============================================================================

theorem solz_2026_zero_at_or_below_freigrenze (estCents ad : Int)
    (h : estCents ≤ solzThreshold2026 ad) :
    (solz2026 estCents ad).1 = 0 := by
  simp [solz2026, h]

theorem solz_2026_le_55_permille (estCents ad : Int) (h : 0 ≤ estCents) :
    (solz2026 estCents ad).1 ≤ (estCents * 55) / 1000 := by
  unfold solz2026
  dsimp only
  split
  · omega
  · split <;> omega

theorem cliffmap_kleene_interval_ordered (inp : CliffMap2026Input) :
    (evalCliffMap2026 inp).netLowCents ≤ (evalCliffMap2026 inp).netHighCents := by
  unfold evalCliffMap2026
  dsimp only
  omega

end NormVM.CliffMap2026
