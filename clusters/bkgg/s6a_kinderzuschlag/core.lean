import NormVM.DeonticCore
import NormVM.TaxTransfer2026

namespace NormVM.Clusters.BkggS6a

open NormVM.DeonticCore
open NormVM.TaxTransfer2026

def mkCase (gross adults c613 : Int) : HouseholdInput2026 :=
  { monthlyGrossCents := gross
    adults := adults
    children05 := 0
    children613 := c613
    children1417 := 0
    mietenstufe := 4
    actualColdRentCents := 85000
    heatingCents := 12000
    socialSecBps := 2050
    kizMaxPerChildCents := 29700
    parentHousingShareBps := 7700
    paysKv := true
    paysRv := true
    wogg213AbusePenumbra := 0 }

def evalBkgg6aVerdict (inp : HouseholdInput2026) : StatutoryVerdict :=
  let totalChildren := max 0 inp.children05 + max 0 inp.children613 + max 0 inp.children1417
  if totalChildren == 0 then
    .silent
  else
    let out := evalHousehold2026 inp
    if out.kizEligible && out.kizCents > 0 then .holds else .negated

theorem holds_witness :
    evalBkgg6aVerdict (mkCase 200800 2 1) = .holds := by
  decide

theorem negated_witness :
    evalBkgg6aVerdict (mkCase 200700 2 1) = .negated := by
  decide

theorem silent_witness :
    evalBkgg6aVerdict (mkCase 200000 2 0) = .silent := by
  decide

theorem boundary_witness :
    let pre := evalHousehold2026 (mkCase 200700 2 1)
    let post := evalHousehold2026 (mkCase 200800 2 1)
    evalBkgg6aVerdict (mkCase 200700 2 1) = .negated ∧
    evalBkgg6aVerdict (mkCase 200800 2 1) = .holds ∧
    pre.netDisposableCents - post.netDisposableCents = 9964 := by
  decide

end NormVM.Clusters.BkggS6a
