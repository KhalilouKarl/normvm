-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.TaxTransfer2026

structure HouseholdInput2026 where
  monthlyGrossCents : Int
  adults : Int
  children05 : Int
  children613 : Int
  children1417 : Int
  mietenstufe : Int
  actualColdRentCents : Int
  heatingCents : Int
  socialSecBps : Int
  kizMaxPerChildCents : Int
  parentHousingShareBps : Int
  paysKv : Bool
  paysRv : Bool
  wogg213AbusePenumbra : Int
  deriving Repr, DecidableEq, BEq

structure HouseholdOutput2026 where
  zveEur : Int
  annualEstEur : Int
  monthlyEstCents : Int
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

instance : Repr HouseholdOutput2026 where
  reprPrec o _ :=
    Std.Format.text
      s!"HouseholdOutput2026(zve={o.zveEur}, wogg={o.woggCents}, kiz={o.kizCents}, sgb2={o.sgb2Cents}, net={o.netDisposableCents})"

def estg32a2026 (x : Int) : Int :=
  if x ≤ 12348 then
    0
  else if x ≤ 17799 then
    let d := x - 12348
    Int.tdiv (91451 * d * d + 1400000000 * d) 10000000000
  else if x ≤ 69878 then
    let d := x - 17799
    Int.tdiv (17310 * d * d + 2397000000 * d + 10348700000000) 10000000000
  else if x ≤ 277825 then
    Int.tdiv (42 * x - 1113563) 100
  else
    Int.tdiv (45 * x - 1947038) 100

def sgb211bFreibetrag (grossCents : Int) (hasMinorChild : Bool) : Int :=
  let g := max 0 grossCents
  let b1 := min g 10000
  let b2 := Int.tdiv (max 0 (min g 52000 - 10000) * 20) 100
  let b3 := Int.tdiv (max 0 (min g 100000 - 52000) * 30) 100
  let cap4 := if hasMinorChild then 150000 else 120000
  let b4 := Int.tdiv (max 0 (min g cap4 - 100000) * 10) 100
  b1 + b2 + b3 + b4

private def pickMietenstufe (ms : Int) (v1 v2 v3 v4 v5 v6 v7 : Int) : Int :=
  let m := max 1 (min 7 ms)
  if m == 1 then v1
  else if m == 2 then v2
  else if m == 3 then v3
  else if m == 4 then v4
  else if m == 5 then v5
  else if m == 6 then v6
  else v7

private def anlage1Eur (hh ms : Int) : Int :=
  let h := max 1 hh
  if h == 1 then pickMietenstufe ms 361 408 456 511 562 615 677
  else if h == 2 then pickMietenstufe ms 437 493 551 619 680 745 820
  else if h == 3 then pickMietenstufe ms 521 587 657 737 809 887 975
  else if h == 4 then pickMietenstufe ms 608 686 766 858 946 1035 1139
  else
    let base5 := pickMietenstufe ms 694 782 875 982 1080 1183 1302
    let extra := pickMietenstufe ms 82 94 106 119 129 149 163
    base5 + (h - 5) * extra

private def heiz126Cents (hh : Int) : Int :=
  let h := max 1 hh
  if h == 1 then 11040
  else if h == 2 then 14260
  else if h == 3 then 17020
  else if h == 4 then 19780
  else 22540 + (h - 5) * 2760

private def klima127Cents (hh : Int) : Int :=
  let h := max 1 hh
  if h == 1 then 1920
  else if h == 2 then 2480
  else if h == 3 then 2960
  else if h == 4 then 3440
  else 3920 + (h - 5) * 480

def woggEligibleRent (hh mietenstufe actualColdRentCents : Int) : Int :=
  min (max 0 actualColdRentCents) (anlage1Eur hh mietenstufe * 100 + klima127Cents hh) +
    heiz126Cents hh

private def anlage3MMinEur (hh : Int) : Int :=
  let h := max 1 (min 12 hh)
  if h == 1 then 54
  else if h == 2 then 67
  else if h == 3 then 79
  else if h == 4 then 92
  else if h == 5 then 103
  else if h == 6 then 103
  else if h == 7 then 115
  else if h == 8 then 128
  else if h == 9 then 140
  else if h == 10 then 152
  else if h == 11 then 187
  else 298

private def anlage3YMinEur (hh : Int) : Int :=
  let h := max 1 (min 12 hh)
  if h == 1 then 396
  else if h == 2 then 679
  else if h == 3 then 906
  else if h == 4 then 1132
  else if h == 5 then 1358
  else if h == 6 then 1585
  else if h == 7 then 1811
  else if h == 8 then 2037
  else if h == 9 then 2264
  else if h == 10 then 2490
  else if h == 11 then 2717
  else 2943

private def anlage2Scaled1e10 (hh : Int) : Int × Int × Int :=
  let h := max 1 (min 12 hh)
  if h == 1 then (400000000, 4797000, 408000)
  else if h == 2 then (300000000, 3571000, 304000)
  else if h == 3 then (200000000, 2917000, 245000)
  else if h == 4 then (100000000, 2163000, 176000)
  else if h == 5 then (0, 1907000, 172000)
  else if h == 6 then (-100000000, 1722000, 166000)
  else if h == 7 then (-200000000, 1592000, 165000)
  else if h == 8 then (-300000000, 1583000, 165000)
  else if h == 9 then (-400000000, 1376000, 166000)
  else if h == 10 then (-600000000, 1249000, 166000)
  else if h == 11 then (-900000000, 1141000, 196000)
  else (-1200000000, 1107000, 221000)

def wogg21Cutoff (wEur : Int) : Int :=
  if wEur < 10 then 0 else wEur * 100

def wogg19And21 (hh eligRentCents woggCountableCents : Int) : Int :=
  let mC := max (max 0 eligRentCents) (anlage3MMinEur hh * 100)
  let yC := max (max 0 woggCountableCents) (anlage3YMinEur hh * 100)
  let (aS, bS, cS) := anlage2Scaled1e10 hh
  let bC := Int.tdiv bS 100
  let cC := Int.tdiv cS 100
  let z1 := aS + bC * mC + cC * yC
  let z2 := Int.tdiv (z1 * yC) 100
  let z3 := mC * 100000000 - z2
  if z3 ≤ 0 then
    0
  else
    let z4 := Int.tdiv (115 * z3) 100
    let extra := if hh > 12 then (hh - 12) * 65 else 0
    let wEur :=
      min (Int.tdiv (z4 + 5000000000) 10000000000 + extra) (Int.tdiv mC 100)
    wogg21Cutoff wEur

private structure RegimeResult where
  wogg : Int
  kiz : Int
  sgb2 : Int
  net : Int
  kizElig : Bool

private def evalRegime (gross mEst soc kg fb sgb2Cnt tNeed ch rawKiz : Int)
    (gate : Bool) (wVal : Int) : RegimeResult :=
  let sf := tNeed - (sgb2Cnt + kg + wVal + rawKiz)
  let ke := gate && (sf ≤ 0 || (sf ≤ 10000 && fb ≥ 10000))
  let useWoggKiz := (ch > 0 && ke) || (ch == 0 && sgb2Cnt + wVal ≥ tNeed)
  let sgb2Val := if useWoggKiz then 0 else max 0 (tNeed - sgb2Cnt - kg)
  let woggVal := if useWoggKiz then wVal else 0
  let kizVal := if useWoggKiz then (if ch > 0 then rawKiz else 0) else 0
  let netVal := gross - mEst - soc + kg + sgb2Val + woggVal + kizVal
  { wogg := woggVal, kiz := kizVal, sgb2 := sgb2Val, net := netVal, kizElig := ke }

def evalHousehold2026 (inp : HouseholdInput2026) : HouseholdOutput2026 :=
  let gross := max 0 inp.monthlyGrossCents
  let ad := if inp.adults ≤ 1 then 1 else 2
  let c05 := max 0 inp.children05
  let c613 := max 0 inp.children613
  let c1417 := max 0 inp.children1417
  let ch := c05 + c613 + c1417
  let hh := ad + ch
  let soc := Int.tdiv (gross * max 0 inp.socialSecBps) 10000
  let zveEur := Int.tdiv (max 0 (gross * 12 - soc * 12 - 123000)) 100
  let annEstEur :=
    if ad ≥ 2 then 2 * estg32a2026 (Int.tdiv zveEur 2) else estg32a2026 zveEur
  let mEst := Int.tdiv (annEstEur * 100) 12
  let kg := ch * 25900
  let fb := sgb211bFreibetrag gross (ch > 0)
  let sgb2Cnt := max 0 (gross - mEst - soc - fb)
  let cold := max 0 inp.actualColdRentCents
  let heat := max 0 inp.heatingCents
  let pshare := max 0 (min 10000 inp.parentHousingShareBps)
  let baseNeed := if ad == 1 then 56300 else 101200
  let pNeed := baseNeed + Int.tdiv ((cold + heat) * pshare) 10000
  let tNeed := baseNeed + c05 * 35700 + c613 * 39000 + c1417 * 47100 + cold + heat
  let eligRent := woggEligibleRent hh inp.mietenstufe cold
  let pctDeduct :=
    (if annEstEur > 0 then 10 else 0) +
    (if inp.paysKv then 10 else 0) +
    (if inp.paysRv then 10 else 0)
  let woggCnt := Int.tdiv (max 0 (gross - 10250) * (100 - pctDeduct)) 100
  let wRaw := wogg19And21 hh eligRent woggCnt
  let pen := inp.wogg213AbusePenumbra
  let wLowRaw := if pen == 0 then wRaw else 0
  let wHighRaw := if pen == 2 then 0 else wRaw
  let gate := (gross ≥ (if ad == 1 then 60000 else 90000)) && (ch > 0)
  let rawKiz :=
    if ch > 0 then
      max 0 (ch * max 0 inp.kizMaxPerChildCents - Int.tdiv (max 0 (sgb2Cnt - pNeed) * 45) 100)
    else
      0
  let lo := evalRegime gross mEst soc kg fb sgb2Cnt tNeed ch rawKiz gate wLowRaw
  let hi := evalRegime gross mEst soc kg fb sgb2Cnt tNeed ch rawKiz gate wHighRaw
  { zveEur := zveEur
    annualEstEur := annEstEur
    monthlyEstCents := mEst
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

theorem estg_32a_grundfreibetrag_zero :
    ∀ x, x ≤ 12348 → estg32a2026 x = 0 := by
  intro x hx
  simp [estg32a2026, hx]

theorem wogg_21_below_ten_zero :
    ∀ w, w < 10 → wogg21Cutoff w = 0 := by
  intro w hw
  simp [wogg21Cutoff, hw]

end NormVM.TaxTransfer2026
