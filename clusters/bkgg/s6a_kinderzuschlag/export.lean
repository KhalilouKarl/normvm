import NormVM.DeonticCore
import NormVM.TaxTransfer2026

-- Public verified interface for BKGG § 6a Kinderzuschlag cluster.
namespace NormVM.Clusters.BkggS6a.Export

def clusterId : String := "bkgg_s6a_kinderzuschlag"
def statutoryCitation : String := "BKGG § 6a Abs. 1, 1a"

def evalVerdict (inp : NormVM.TaxTransfer2026.HouseholdInput2026) :
    NormVM.DeonticCore.StatutoryVerdict :=
  let ch := max 0 inp.children05 + max 0 inp.children613 + max 0 inp.children1417
  if ch == 0 then .silent
  else
    let out := NormVM.TaxTransfer2026.evalHousehold2026 inp
    if out.kizEligible && out.kizCents > 0 then .holds
    else .negated

end NormVM.Clusters.BkggS6a.Export
