-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.ErbStG2026

def nonnegDiv (val d : Int) : Int :=
  if val ≤ 0 || d ≤ 0 then 0 else val / d

def erbstgRoundDown100 (x : Int) : Int :=
  if x ≤ 0 then 0 else (x / 10000) * 10000

structure VerbundEntityInput where
  shareBps : Int
  gemeinerWertCents : Int
  vw1To4NonYoungCents : Int
  jungesVwCents : Int
  finanzmittelNonYoungCents : Int
  jungeFmCents : Int
  altersvorsorgeCents : Int
  altersvorsorgeSchuldenCents : Int
  schuldenCents : Int
  schulden3yAvgCents : Int
  deriving DecidableEq, BEq

structure Verbund13b9Input where
  entities : List VerbundEntityInput
  intercompanyLoanCents : Int
  intercompanyCommonShareBps : Int
  deriving DecidableEq, BEq

structure Verbund13b9Output where
  gemeinerWertCents : Int
  vw1To4NonYoungCents : Int
  jungesVwCents : Int
  finanzmittelNonYoungCents : Int
  jungeFmCents : Int
  altersvorsorgeCents : Int
  altersvorsorgeSchuldenCents : Int
  schuldenCents : Int
  schulden3yAvgCents : Int
  eliminatedLoanCents : Int
  deriving DecidableEq, BEq

structure ErbStGInput where
  gemeinerWertCents : Int
  vw1To4NonYoungCents : Int
  jungesVwCents : Int
  finanzmittelNonYoungCents : Int
  jungeFmCents : Int
  altersvorsorgeCents : Int
  altersvorsorgeSchuldenCents : Int
  schuldenCents : Int
  schulden3yAvgCents : Int
  ninetyPctMode : Int
  hauptzweckKleene : Int
  optionsverschonung : Bool
  vorwegPctBps : Int
  vorwegPracticeKleene : Int
  use28aErlass : Bool
  steuerklasse : Int
  personalExemptionKind : Int
  nonBusinessNetCents : Int
  acquirerExistingNonBegCents : Int
  prior10yBegCents : Int
  prior10yTotalCents : Int
  prior10yActualTaxCents : Int
  reformScenario : Int
  deriving DecidableEq, BEq

structure ErbStGOutput where
  beguenstigtesVermoegenCents : Int
  begAfterVorwegCents : Int
  harmfulVwCents : Int
  verschonungBps : Int
  abzugsbetragCents : Int
  taxableBegCents : Int
  taxableErwerbCents : Int
  tarifTaxCents : Int
  entlastung19aCents : Int
  erlass28aCents : Int
  finalTaxCents : Int
  taxLowCents : Int
  taxHighCents : Int
  begLowCents : Int
  begHighCents : Int
  effectiveTaxRateBps : Int
  privateBenchmarkTaxCents : Int
  taxPrivilegeDeltaCents : Int
  fails90Test : Bool
  option20Ok : Bool
  penumbraActive : Bool
  art3GgPrivilegeWitness : Bool
  isPolicyScenarioModel : Bool
  deriving DecidableEq, BEq

instance : Repr ErbStGInput where
  reprPrec i _ :=
    Std.Format.text s!"ErbStGInput(gw={i.gemeinerWertCents}, stkl={i.steuerklasse}, scen={i.reformScenario})"

instance : Repr Verbund13b9Output where
  reprPrec o _ :=
    Std.Format.text s!"Verbund13b9Output(gw={o.gemeinerWertCents}, elim={o.eliminatedLoanCents})"

instance : Repr ErbStGOutput where
  reprPrec o _ :=
    Std.Format.text
      s!"ErbStGOutput(beg={o.beguenstigtesVermoegenCents}, finalTax={o.finalTaxCents}, low={o.taxLowCents}, high={o.taxHighCents})"

def evalVerbund13b9 (inp : Verbund13b9Input) : Verbund13b9Output :=
  let init : Verbund13b9Output :=
    { gemeinerWertCents := 0
      vw1To4NonYoungCents := 0
      jungesVwCents := 0
      finanzmittelNonYoungCents := 0
      jungeFmCents := 0
      altersvorsorgeCents := 0
      altersvorsorgeSchuldenCents := 0
      schuldenCents := 0
      schulden3yAvgCents := 0
      eliminatedLoanCents := 0 }
  let agg := (inp.entities.take 4).foldl (fun acc e =>
    let w := max 0 (min 10000 e.shareBps)
    { acc with
      gemeinerWertCents := acc.gemeinerWertCents + nonnegDiv (max 0 e.gemeinerWertCents * w) 10000
      vw1To4NonYoungCents := acc.vw1To4NonYoungCents + nonnegDiv (max 0 e.vw1To4NonYoungCents * w) 10000
      jungesVwCents := acc.jungesVwCents + nonnegDiv (max 0 e.jungesVwCents * w) 10000
      finanzmittelNonYoungCents := acc.finanzmittelNonYoungCents + nonnegDiv (max 0 e.finanzmittelNonYoungCents * w) 10000
      jungeFmCents := acc.jungeFmCents + nonnegDiv (max 0 e.jungeFmCents * w) 10000
      altersvorsorgeCents := acc.altersvorsorgeCents + nonnegDiv (max 0 e.altersvorsorgeCents * w) 10000
      altersvorsorgeSchuldenCents := acc.altersvorsorgeSchuldenCents + nonnegDiv (max 0 e.altersvorsorgeSchuldenCents * w) 10000
      schuldenCents := acc.schuldenCents + nonnegDiv (max 0 e.schuldenCents * w) 10000
      schulden3yAvgCents := acc.schulden3yAvgCents + nonnegDiv (max 0 e.schulden3yAvgCents * w) 10000 }) init
  let commonW := max 0 (min 10000 inp.intercompanyCommonShareBps)
  let rawElim := nonnegDiv (max 0 inp.intercompanyLoanCents * commonW) 10000
  let elim := min rawElim (min agg.finanzmittelNonYoungCents agg.schuldenCents)
  { agg with
    finanzmittelNonYoungCents := agg.finanzmittelNonYoungCents - elim
    schuldenCents := agg.schuldenCents - elim
    eliminatedLoanCents := elim }

private def tarifBracket (net stkl : Int) : Int × Int × Int × Int :=
  let (r0, r1, r2, r3, r4, r5, r6) :=
    if stkl ≤ 1 then (7, 11, 15, 19, 23, 27, 30)
    else if stkl == 2 then (15, 20, 25, 30, 35, 40, 43)
    else (30, 30, 30, 30, 50, 50, 50)
  if net ≤ 7500000 then (r0, 0, 0, 0)
  else if net ≤ 30000000 then (r1, 7500000, r0, 1)
  else if net ≤ 60000000 then (r2, 30000000, r1, 1)
  else if net ≤ 600000000 then (r3, 60000000, r2, 1)
  else if net ≤ 1300000000 then (r4, 600000000, r3, 1)
  else if net ≤ 2600000000 then (r5, 1300000000, r4, 1)
  else (r6, 2600000000, r5, 1)

def erbstgTarifRaw (net stkl : Int) : Int :=
  if net ≤ 0 then 0
  else
    let (rate, _, _, _) := tarifBracket net stkl
    nonnegDiv (net * rate) 100

def erbstgTarifTax (net stkl : Int) : Int :=
  if net ≤ 0 then 0
  else
    let (rate, bPrev, rPrev, hasPrev) := tarifBracket net stkl
    let tRaw := nonnegDiv (net * rate) 100
    if hasPrev == 0 then tRaw
    else
      let tPrev := nonnegDiv (bPrev * rPrev) 100
      let capPct := if rate ≤ 30 then 50 else 75
      let tCapped := tPrev + nonnegDiv ((net - bPrev) * capPct) 100
      min tRaw tCapped

def erbstgPersonalExemption (stkl kind : Int) : Int :=
  if stkl ≥ 2 then 2000000
  else if kind == 0 then 50000000
  else if kind == 1 then 40000000
  else if kind == 2 then 20000000
  else if kind == 3 then 10000000
  else 2000000

private def sec14Tariff (currEnrich priorTotal priorActualTax exemption tariffStkl : Int) : Int × Int :=
  let standaloneTaxable := erbstgRoundDown100 (max 0 (currEnrich - exemption))
  let taxStandalone := erbstgTarifTax standaloneTaxable tariffStkl
  if priorTotal ≤ 0 then
    (standaloneTaxable, taxStandalone)
  else
    let combinedTaxable := erbstgRoundDown100 (max 0 (currEnrich + priorTotal - exemption))
    let priorTaxable := erbstgRoundDown100 (max 0 (priorTotal - exemption))
    let deductPrior := max (erbstgTarifTax priorTaxable tariffStkl) (max 0 priorActualTax)
    let taxAgg := max 0 (erbstgTarifTax combinedTaxable tariffStkl - deductPrior)
    let cap50 := nonnegDiv (currEnrich * 50) 100
    let tarifTax := min (max taxAgg taxStandalone) cap50
    (combinedTaxable, tarifTax)

def erbstgCapSchulden (inp : ErbStGInput) : Int :=
  let schulden := max 0 inp.schuldenCents
  let schulden3y := max 0 inp.schulden3yAvgCents
  if schulden3y > 0 then min schulden schulden3y else schulden

def erbstgFmBase (inp : ErbStGInput) : Int :=
  let fmOld := max 0 inp.finanzmittelNonYoungCents
  let av := max 0 inp.altersvorsorgeCents
  let avS := max 0 inp.altersvorsorgeSchuldenCents
  let avOffset := min av avS
  let avExcess := max 0 (av - avOffset)
  fmOld + avExcess

def erbstg90PctNumerator (inp : ErbStGInput) (hzOk : Bool) : Int :=
  let vwOld := max 0 inp.vw1To4NonYoungCents
  let jVw := max 0 inp.jungesVwCents
  let jFm := max 0 inp.jungeFmCents
  let fmBase := erbstgFmBase inp
  let capSchulden := erbstgCapSchulden inp
  let netFm90 :=
    if inp.ninetyPctMode == 1 && hzOk then max 0 (fmBase - capSchulden) else fmBase
  vwOld + jVw + netFm90 + jFm

def erbstg90PctRatio (inp : ErbStGInput) (hzOk : Bool) : Int :=
  let gw := max 0 inp.gemeinerWertCents
  if gw ≤ 0 then 10000
  else nonnegDiv (erbstg90PctNumerator inp hzOk * 10000) gw

def erbstgFails90Test (inp : ErbStGInput) (hzOk : Bool) : Bool :=
  let gw := max 0 inp.gemeinerWertCents
  if gw ≤ 0 then true
  else erbstg90PctNumerator inp hzOk * 100 ≥ gw * 90

private structure ErbStGCorner where
  beguenstigtesVermoegenCents : Int
  begAfterVorwegCents : Int
  harmfulVwCents : Int
  verschonungBps : Int
  abzugsbetragCents : Int
  taxableBegCents : Int
  taxableErwerbCents : Int
  tarifTaxCents : Int
  entlastung19aCents : Int
  erlass28aCents : Int
  finalTaxCents : Int
  fails90Test : Bool
  option20Ok : Bool

private def evalErbStGBiz (inp : ErbStGInput) (hzOk vwOk : Bool) :
    Int × Int × Int × Bool × Bool :=
  let gw := max 0 inp.gemeinerWertCents
  let vwOld := max 0 inp.vw1To4NonYoungCents
  let jVw := max 0 inp.jungesVwCents
  let jFm := max 0 inp.jungeFmCents
  let fmBase := erbstgFmBase inp
  let capSchulden := erbstgCapSchulden inp
  let fails90 := erbstgFails90Test inp hzOk
  let (beg, harmfulVw, option20Ok) :=
    if gw ≤ 0 then (0, 0, false)
    else if fails90 then (0, gw, false)
    else
      let fmAfterDebt := max 0 (fmBase - capSchulden)
      let remSchulden := max 0 (capSchulden - fmBase)
      let fmAllowance := if hzOk then nonnegDiv (gw * 15) 100 else 0
      let excessFm := max 0 (fmAfterDebt - fmAllowance)
      let vwFor20 := vwOld + excessFm + jVw + jFm
      let opt20 := vwFor20 * 100 ≤ gw * 20
      let vwOldGross := vwOld + excessFm
      let denom6 := gw + remSchulden
      let propDebt :=
        if denom6 > 0 && remSchulden > 0 && vwOldGross > 0 then
          nonnegDiv (vwOldGross * remSchulden) denom6
        else 0
      let netOldVw := max 0 (vwOldGross - propDebt)
      let netYoungVw := jVw + jFm
      let netVwTotal := netOldVw + netYoungVw
      let unschaedlichCap := nonnegDiv (max 0 (gw - netVwTotal) * 10) 100
      let unschaedlichVw := min netOldVw unschaedlichCap
      let harm := min gw (max 0 (netVwTotal - unschaedlichVw))
      let b := max 0 (gw - harm)
      (b, harm, opt20)
  let effVorwegBps :=
    if vwOk && beg > 0 then max 0 (min 3000 inp.vorwegPctBps) else 0
  let vorwegDiscount := nonnegDiv (beg * effVorwegBps) 10000
  let begAfterVorweg := beg - vorwegDiscount
  (beg, begAfterVorweg, harmfulVw, fails90, option20Ok)

private def evalErbStGScen0 (inp : ErbStGInput)
    (beg begAfterVorweg harmfulVw : Int) (fails90 option20Ok : Bool) : ErbStGCorner :=
  let priorBeg := max 0 inp.prior10yBegCents
  let priorTotal := max 0 inp.prior10yTotalCents
  let priorTax := max 0 inp.prior10yActualTaxCents
  let nonBiz := max 0 inp.nonBusinessNetCents
  let existingNonBeg := max 0 inp.acquirerExistingNonBegCents
  let stkl := max 1 (min 3 inp.steuerklasse)
  let exemption := erbstgPersonalExemption stkl inp.personalExemptionKind
  let totalBeg10y := begAfterVorweg + priorBeg
  let effectiveOption := inp.optionsverschonung && option20Ok && !fails90
  let baseRateBps := if effectiveOption then 10000 else 8500
  let active28a := totalBeg10y > 2600000000 && inp.use28aErlass && begAfterVorweg > 0
  let (verschBps, abzug, exemptAbs1) :=
    if begAfterVorweg ≤ 0 || active28a then (0, 0, 0)
    else if totalBeg10y ≤ 2600000000 then
      let ex1 := nonnegDiv (begAfterVorweg * baseRateBps) 10000
      let after1 := begAfterVorweg - ex1
      let abz :=
        if after1 ≤ 15000000 then after1
        else max 0 (15000000 - nonnegDiv ((after1 - 15000000) * 50) 100)
      (baseRateBps, abz, ex1)
    else
      let steps := nonnegDiv (totalBeg10y - 2600000000) 75000000
      let vBps :=
        if effectiveOption && totalBeg10y ≥ 9000000000 then 0
        else max 0 (baseRateBps - steps * 100)
      (vBps, 0, nonnegDiv (begAfterVorweg * vBps) 10000)
  let taxableBeg := max 0 (begAfterVorweg - exemptAbs1 - abzug)
  let currEnrich := taxableBeg + harmfulVw + nonBiz
  let (taxableErwerb, tarifTax) := sec14Tariff currEnrich priorTotal priorTax exemption stkl
  let ent19a :=
    if stkl ≥ 2 && taxableBeg > 0 && currEnrich > 0 then
      let (_, taxStkl1) := sec14Tariff currEnrich priorTotal priorTax exemption 1
      let taxBegActual := nonnegDiv (tarifTax * taxableBeg) currEnrich
      let taxBegStkl1 := nonnegDiv (taxStkl1 * taxableBeg) currEnrich
      max 0 (taxBegActual - taxBegStkl1)
    else 0
  let taxAfter19a := max 0 (tarifTax - ent19a)
  let erlass28a :=
    if active28a && currEnrich > 0 then
      let taxOnBeg := nonnegDiv (taxAfter19a * taxableBeg) currEnrich
      let avail50 := nonnegDiv ((harmfulVw + nonBiz + existingNonBeg) * 50) 100
      taxOnBeg - min taxOnBeg avail50
    else 0
  let finalTax := max 0 (taxAfter19a - erlass28a)
  { beguenstigtesVermoegenCents := beg
    begAfterVorwegCents := begAfterVorweg
    harmfulVwCents := harmfulVw
    verschonungBps := verschBps
    abzugsbetragCents := abzug
    taxableBegCents := taxableBeg
    taxableErwerbCents := taxableErwerb
    tarifTaxCents := tarifTax
    entlastung19aCents := ent19a
    erlass28aCents := erlass28a
    finalTaxCents := finalTax
    fails90Test := fails90
    option20Ok := option20Ok }

private def evalErbStGCorner (inp : ErbStGInput) (hzOk vwOk : Bool) : ErbStGCorner :=
  let (beg, begAfterVorweg, harmfulVw, fails90, option20Ok) := evalErbStGBiz inp hzOk vwOk
  let gw := max 0 inp.gemeinerWertCents
  let priorBeg := max 0 inp.prior10yBegCents
  let priorTotal := max 0 inp.prior10yTotalCents
  let priorTax := max 0 inp.prior10yActualTaxCents
  let nonBiz := max 0 inp.nonBusinessNetCents
  let stkl := max 1 (min 3 inp.steuerklasse)
  let exemption := erbstgPersonalExemption stkl inp.personalExemptionKind
  let totalBeg10y := begAfterVorweg + priorBeg
  let effectiveOption := inp.optionsverschonung && option20Ok && !fails90
  let baseRateBps := if effectiveOption then 10000 else 8500
  let scen := inp.reformScenario
  if scen == 1 then
    let rem5m := max 0 (500000000 - priorBeg)
    let exemptBiz := min beg rem5m
    let excessBiz := beg - exemptBiz
    let verschBps := if beg > 0 then nonnegDiv (exemptBiz * 10000) beg else 0
    let nonBizTotal := harmfulVw + nonBiz
    let taxableNonBiz := erbstgRoundDown100 (max 0 (nonBizTotal - exemption))
    let unusedEx := max 0 (exemption - nonBizTotal)
    let taxableExcessBiz := erbstgRoundDown100 (max 0 (excessBiz - unusedEx))
    let taxableErwerb := taxableNonBiz + taxableExcessBiz
    let tarifTax := erbstgTarifTax taxableNonBiz stkl + nonnegDiv (taxableExcessBiz * 30) 100
    { beguenstigtesVermoegenCents := beg
      begAfterVorwegCents := begAfterVorweg
      harmfulVwCents := harmfulVw
      verschonungBps := verschBps
      abzugsbetragCents := 0
      taxableBegCents := excessBiz
      taxableErwerbCents := taxableErwerb
      tarifTaxCents := tarifTax
      entlastung19aCents := 0
      erlass28aCents := 0
      finalTaxCents := tarifTax
      fails90Test := fails90
      option20Ok := option20Ok }
  else if scen == 2 then
    let totalCurr := gw + nonBiz
    let taxableErwerb :=
      erbstgRoundDown100 (max 0 (totalCurr + priorTotal - exemption) - max 0 (priorTotal - exemption))
    let tarifTax := nonnegDiv (taxableErwerb * 10) 100
    { beguenstigtesVermoegenCents := beg
      begAfterVorwegCents := begAfterVorweg
      harmfulVwCents := harmfulVw
      verschonungBps := 0
      abzugsbetragCents := 0
      taxableBegCents := beg
      taxableErwerbCents := taxableErwerb
      tarifTaxCents := tarifTax
      entlastung19aCents := 0
      erlass28aCents := 0
      finalTaxCents := tarifTax
      fails90Test := fails90
      option20Ok := option20Ok }
  else if scen == 3 then
    let eligibleSlice := min begAfterVorweg (max 0 (2600000000 - priorBeg))
    let exemptAbs1 := nonnegDiv (eligibleSlice * baseRateBps) 10000
    let verschBps := if begAfterVorweg > 0 then nonnegDiv (exemptAbs1 * 10000) begAfterVorweg else 0
    let abzug :=
      if begAfterVorweg > 0 && totalBeg10y ≤ 2600000000 then
        let afterAbs1 := begAfterVorweg - exemptAbs1
        if afterAbs1 ≤ 15000000 then afterAbs1
        else max 0 (15000000 - nonnegDiv ((afterAbs1 - 15000000) * 50) 100)
      else 0
    let taxableBeg := max 0 (begAfterVorweg - exemptAbs1 - abzug)
    let currEnrich := taxableBeg + harmfulVw + nonBiz
    let (taxableErwerb, tarifTax) := sec14Tariff currEnrich priorTotal priorTax exemption stkl
    let ent19a :=
      if stkl ≥ 2 && taxableBeg > 0 && currEnrich > 0 then
        let (_, taxStkl1) := sec14Tariff currEnrich priorTotal priorTax exemption 1
        let taxBegActual := nonnegDiv (tarifTax * taxableBeg) currEnrich
        let taxBegStkl1 := nonnegDiv (taxStkl1 * taxableBeg) currEnrich
        max 0 (taxBegActual - taxBegStkl1)
      else 0
    let finalTax := max 0 (tarifTax - ent19a)
    { beguenstigtesVermoegenCents := beg
      begAfterVorwegCents := begAfterVorweg
      harmfulVwCents := harmfulVw
      verschonungBps := verschBps
      abzugsbetragCents := abzug
      taxableBegCents := taxableBeg
      taxableErwerbCents := taxableErwerb
      tarifTaxCents := tarifTax
      entlastung19aCents := ent19a
      erlass28aCents := 0
      finalTaxCents := finalTax
      fails90Test := fails90
      option20Ok := option20Ok }
  else
    evalErbStGScen0 inp beg begAfterVorweg harmfulVw fails90 option20Ok

private def minMaxFold (xs : List Int) (dflt : Int) : Int × Int :=
  match xs with
  | [] => (dflt, dflt)
  | x :: rest => rest.foldl (fun (lo, hi) v => (min lo v, max hi v)) (x, x)

def evalErbStG2026 (inp : ErbStGInput) : ErbStGOutput :=
  let hzK := inp.hauptzweckKleene
  let vwK := inp.vorwegPracticeKleene
  let hzVals : List Bool := if hzK == 0 then [true] else if hzK == 2 then [false] else [false, true]
  let vwVals : List Bool := if vwK == 0 then [true] else if vwK == 2 then [false] else [false, true]
  let corners := hzVals.flatMap (fun h => vwVals.map (fun v => evalErbStGCorner inp h v))
  let prim := evalErbStGCorner inp (hzK != 2) (vwK != 2)
  let (taxLo, taxHi) := minMaxFold (corners.map (·.finalTaxCents)) prim.finalTaxCents
  let (begLo, begHi) := minMaxFold (corners.map (·.beguenstigtesVermoegenCents)) prim.beguenstigtesVermoegenCents
  let gw := max 0 inp.gemeinerWertCents
  let nonBiz := max 0 inp.nonBusinessNetCents
  let stkl := max 1 (min 3 inp.steuerklasse)
  let exemption := erbstgPersonalExemption stkl inp.personalExemptionKind
  let (_, privBench) :=
    sec14Tariff (gw + nonBiz) (max 0 inp.prior10yTotalCents) (max 0 inp.prior10yActualTaxCents) exemption stkl
  let delta := privBench - prim.finalTaxCents
  { beguenstigtesVermoegenCents := prim.beguenstigtesVermoegenCents
    begAfterVorwegCents := prim.begAfterVorwegCents
    harmfulVwCents := prim.harmfulVwCents
    verschonungBps := prim.verschonungBps
    abzugsbetragCents := prim.abzugsbetragCents
    taxableBegCents := prim.taxableBegCents
    taxableErwerbCents := prim.taxableErwerbCents
    tarifTaxCents := prim.tarifTaxCents
    entlastung19aCents := prim.entlastung19aCents
    erlass28aCents := prim.erlass28aCents
    finalTaxCents := prim.finalTaxCents
    taxLowCents := taxLo
    taxHighCents := taxHi
    begLowCents := begLo
    begHighCents := begHi
    effectiveTaxRateBps := nonnegDiv (prim.finalTaxCents * 10000) (gw + nonBiz)
    privateBenchmarkTaxCents := privBench
    taxPrivilegeDeltaCents := delta
    fails90Test := prim.fails90Test
    option20Ok := prim.option20Ok
    penumbraActive := (taxLo != taxHi) || (begLo != begHi)
    art3GgPrivilegeWitness := delta > 0
    isPolicyScenarioModel := inp.reformScenario != 0 }

-- =============================================================================
-- Universal Theorems
-- =============================================================================

theorem erbstg_rounding_nonneg_and_mult100 (x : Int) :
    0 ≤ erbstgRoundDown100 x ∧ erbstgRoundDown100 x % 10000 = 0 := by
  unfold erbstgRoundDown100
  split <;> omega

theorem erbstg_19_3_haerteausgleich_le_raw (net stkl : Int) :
    erbstgTarifTax net stkl ≤ erbstgTarifRaw net stkl := by
  unfold erbstgTarifTax erbstgTarifRaw
  by_cases hnet : net ≤ 0
  · simp [hnet]
  · simp only [hnet, ↓reduceIte]
    by_cases hprev : (tarifBracket net stkl).2.2.2 == 0
    · simp [hprev]
    · simp only [hprev, ↓reduceIte]
      exact Int.min_le_left _ _

private theorem nonnegDiv_self_mul (a b : Int) (ha : 0 ≤ a) (hb : 0 < b) :
    nonnegDiv (a * b) b = a := by
  unfold nonnegDiv
  have hab : 0 ≤ a * b := Int.mul_nonneg ha (Int.le_of_lt hb)
  by_cases h0 : a * b ≤ 0
  · have hzero : a * b = 0 := Int.le_antisymm h0 hab
    have htrue : (a * b ≤ 0 || b ≤ 0) = true := by simp [h0]
    rw [if_pos htrue]
    rcases Int.mul_eq_zero.mp hzero with ha0 | hb0
    · exact ha0.symm
    · omega
  · have hfalse : ¬((a * b ≤ 0 || b ≤ 0) = true) := by simp [h0]; omega
    rw [if_neg hfalse]
    exact Int.mul_ediv_cancel a (by omega)

private theorem nonnegDiv_zero_left (d : Int) : nonnegDiv 0 d = 0 := by
  unfold nonnegDiv
  simp

private theorem erlass28a_zero_cancel (t b : Int) (ht : 0 ≤ t) (hb : 0 < b) :
    max 0 (t - (nonnegDiv (t * b) b - min (nonnegDiv (t * b) b) 0)) = 0 := by
  rw [nonnegDiv_self_mul t b ht hb]
  have : min t 0 = 0 := Int.min_eq_right ht
  rw [this]
  omega

private theorem evalErbStGScen0_28a_zero
    (inp : ErbStGInput) (beg begAfterVorweg : Int) (fails90 option20Ok : Bool)
    (h28a : inp.use28aErlass = true)
    (hnobiz : inp.nonBusinessNetCents ≤ 0)
    (hexist : inp.acquirerExistingNonBegCents ≤ 0)
    (hbeg : begAfterVorweg > 2600000000) :
    (evalErbStGScen0 inp beg begAfterVorweg 0 fails90 option20Ok).finalTaxCents = 0 := by
  unfold evalErbStGScen0
  dsimp only
  have hact :
      (decide (begAfterVorweg + max 0 inp.prior10yBegCents > 2600000000) &&
        inp.use28aErlass && decide (begAfterVorweg > 0)) = true := by
    simp only [Bool.and_eq_true, decide_eq_true_eq, h28a]
    refine ⟨⟨?_, trivial⟩, ?_⟩ <;> omega
  have hnonbiz0 : max 0 inp.nonBusinessNetCents = 0 := by omega
  have hexist0 : max 0 inp.acquirerExistingNonBegCents = 0 := by omega
  simp only [hact, Bool.or_true, Bool.true_and, ↓reduceIte]
  have htaxbeg : max 0 (begAfterVorweg - 0 - 0) = begAfterVorweg := by omega
  rw [htaxbeg, hnonbiz0]
  have hcurrpos : decide (begAfterVorweg + 0 + 0 > 0) = true := by
    simp only [decide_eq_true_eq]; omega
  simp only [hcurrpos, ↓reduceIte, hexist0]
  have hadd0 : (0 : Int) + 0 + 0 = 0 := by omega
  have hmul0 : (0 : Int) * 50 = 0 := by omega
  rw [show begAfterVorweg + 0 + 0 = begAfterVorweg by omega]
  rw [hadd0, hmul0, nonnegDiv_zero_left]
  exact erlass28a_zero_cancel _ begAfterVorweg (Int.le_max_left _ _) (by omega)

theorem erbstg_28a_zero_private_implies_zero_tax
    (inp : ErbStGInput)
    (h28a : inp.use28aErlass = true)
    (href : inp.reformScenario = 0)
    (_hprior : inp.prior10yTotalCents ≤ 0)
    (hnobiz : inp.nonBusinessNetCents ≤ 0)
    (hexist : inp.acquirerExistingNonBegCents ≤ 0)
    (hharm : (evalErbStG2026 inp).harmfulVwCents = 0)
    (hbeg : (evalErbStG2026 inp).begAfterVorwegCents > 2600000000) :
    (evalErbStG2026 inp).finalTaxCents = 0 := by
  have hnot1 : (inp.reformScenario == 1) = false := by simp [href]
  have hnot2 : (inp.reformScenario == 2) = false := by simp [href]
  have hnot3 : (inp.reformScenario == 3) = false := by simp [href]
  unfold evalErbStG2026 at hharm hbeg ⊢
  dsimp only at hharm hbeg ⊢
  unfold evalErbStGCorner at hharm hbeg ⊢
  dsimp only at hharm hbeg ⊢
  rw [if_neg (by simp [hnot1]), if_neg (by simp [hnot2]), if_neg (by simp [hnot3])] at hharm hbeg ⊢
  generalize hbiz : evalErbStGBiz inp (inp.hauptzweckKleene != 2) (inp.vorwegPracticeKleene != 2) = biz
  rcases biz with ⟨beg, begAfterVorweg, harmfulVw, fails90, option20Ok⟩
  rw [hbiz] at hharm hbeg
  dsimp only at hharm hbeg
  unfold evalErbStGScen0 at hharm hbeg
  dsimp only at hharm hbeg
  have hharm0 : harmfulVw = 0 := hharm
  have hbeg0 : begAfterVorweg > 2600000000 := hbeg
  rw [hharm0]
  exact evalErbStGScen0_28a_zero inp beg begAfterVorweg fails90 option20Ok h28a hnobiz hexist hbeg0

theorem erbstg_13c_option_90m_cliff_witness :
    let pre := evalErbStG2026
      { gemeinerWertCents := 8999999900
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    let post := evalErbStG2026
      { gemeinerWertCents := 9000000000
        vw1To4NonYoungCents := 0
        jungesVwCents := 0
        finanzmittelNonYoungCents := 0
        jungeFmCents := 0
        altersvorsorgeCents := 0
        altersvorsorgeSchuldenCents := 0
        schuldenCents := 0
        schulden3yAvgCents := 0
        ninetyPctMode := 0
        hauptzweckKleene := 0
        optionsverschonung := true
        vorwegPctBps := 0
        vorwegPracticeKleene := 0
        use28aErlass := false
        steuerklasse := 1
        personalExemptionKind := 1
        nonBusinessNetCents := 0
        acquirerExistingNonBegCents := 0
        prior10yBegCents := 0
        prior10yTotalCents := 0
        prior10yActualTaxCents := 0
        reformScenario := 0 }
    post.finalTaxCents - pre.finalTaxCents = 405003000 := by
  decide

private theorem erbstgFmBase_with_mode (inp : ErbStGInput) (m : Int) :
    erbstgFmBase { inp with ninetyPctMode := m } = erbstgFmBase inp := rfl

private theorem erbstgCapSchulden_with_mode (inp : ErbStGInput) (m : Int) :
    erbstgCapSchulden { inp with ninetyPctMode := m } = erbstgCapSchulden inp := rfl

private theorem erbstgFmBase_nonneg (inp : ErbStGInput) : 0 ≤ erbstgFmBase inp := by
  unfold erbstgFmBase
  dsimp only
  omega

private theorem erbstgCapSchulden_nonneg (inp : ErbStGInput) : 0 ≤ erbstgCapSchulden inp := by
  unfold erbstgCapSchulden
  dsimp only
  by_cases h : max 0 inp.schulden3yAvgCents > 0 <;> simp [h] <;> omega

theorem erbstg_bfh_ii_r_49_21_monotone (inp : ErbStGInput) (hzOk : Bool) :
    erbstg90PctNumerator { inp with ninetyPctMode := 1 } hzOk ≤
      erbstg90PctNumerator { inp with ninetyPctMode := 0 } hzOk := by
  have hfm := erbstgFmBase_nonneg inp
  have hcap := erbstgCapSchulden_nonneg inp
  unfold erbstg90PctNumerator
  dsimp only
  simp only [erbstgFmBase_with_mode, erbstgCapSchulden_with_mode]
  have h1 : ((1 : Int) == 1) = true := rfl
  have h0 : ((0 : Int) == 1) = false := rfl
  cases hzOk
  · simp only [h1, h0, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
    exact Int.le_refl _
  · simp only [h1, h0, Bool.and_true, Bool.false_eq_true, ↓reduceIte]
    omega

theorem erbstg_bfh_ii_r_49_21_never_disqualifies (inp : ErbStGInput) (hzOk : Bool)
    (hpass : erbstgFails90Test { inp with ninetyPctMode := 0 } hzOk = false) :
    erbstgFails90Test { inp with ninetyPctMode := 1 } hzOk = false := by
  have hnum := erbstg_bfh_ii_r_49_21_monotone inp hzOk
  unfold erbstgFails90Test at hpass ⊢
  dsimp only at hpass ⊢
  by_cases hg : max 0 inp.gemeinerWertCents ≤ 0
  · simp only [hg, ↓reduceIte] at hpass
    contradiction
  · simp only [hg, ↓reduceIte, decide_eq_false_iff_not, Int.not_le] at hpass ⊢
    omega

private theorem minMaxFold_ordered (xs : List Int) (dflt : Int) :
    (minMaxFold xs dflt).1 ≤ (minMaxFold xs dflt).2 := by
  unfold minMaxFold
  cases xs with
  | nil => exact Int.le_refl _
  | cons x rest =>
    have hfold : ∀ (l : List Int) (lo hi : Int), lo ≤ hi →
        (l.foldl (fun (p : Int × Int) v => (min p.1 v, max p.2 v)) (lo, hi)).1 ≤
        (l.foldl (fun (p : Int × Int) v => (min p.1 v, max p.2 v)) (lo, hi)).2 := by
      intro l
      induction l with
      | nil => intro lo hi h; exact h
      | cons y ys ih =>
        intro lo hi h
        apply ih
        omega
    exact hfold rest x x (Int.le_refl x)

theorem erbstg_kleene_interval_ordered (inp : ErbStGInput) :
    (evalErbStG2026 inp).taxLowCents ≤ (evalErbStG2026 inp).taxHighCents := by
  unfold evalErbStG2026
  dsimp only
  exact minMaxFold_ordered _ _

end NormVM.ErbStG2026
