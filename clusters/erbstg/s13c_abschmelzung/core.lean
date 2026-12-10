import NormVM.DeonticCore
import NormVM.ErbStG2026

namespace NormVM.Clusters.ErbStGS13c

open NormVM.DeonticCore
open NormVM.ErbStG2026

def mkErwerb (gw vw : Int) (opt : Bool) : ErbStGInput :=
  { gemeinerWertCents := gw
    vw1To4NonYoungCents := vw
    jungesVwCents := 0
    finanzmittelNonYoungCents := 0
    jungeFmCents := 0
    altersvorsorgeCents := 0
    altersvorsorgeSchuldenCents := 0
    schuldenCents := 0
    schulden3yAvgCents := 0
    ninetyPctMode := 0
    hauptzweckKleene := 0
    optionsverschonung := opt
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

def evalErbStG13cVerdict (inp : ErbStGInput) : StatutoryVerdict :=
  let out := evalErbStG2026 inp
  if out.beguenstigtesVermoegenCents ≤ 0 then
    .silent
  else if out.verschonungBps > 0 then
    .holds
  else
    .negated

theorem holds_witness :
    evalErbStG13cVerdict (mkErwerb 8999999900 0 true) = .holds := by
  decide

theorem negated_witness :
    evalErbStG13cVerdict (mkErwerb 9000000000 0 true) = .negated := by
  decide

theorem silent_witness :
    evalErbStG13cVerdict { mkErwerb 0 0 true with nonBusinessNetCents := 50000000 } = .silent := by
  decide

theorem boundary_witness :
    let pre := evalErbStG2026 (mkErwerb 8999999900 0 true)
    let post := evalErbStG2026 (mkErwerb 9000000000 0 true)
    post.finalTaxCents - pre.finalTaxCents = 405003000 :=
  erbstg_13c_option_90m_cliff_witness

end NormVM.Clusters.ErbStGS13c
