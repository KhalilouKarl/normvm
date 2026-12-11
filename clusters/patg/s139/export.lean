import NormVM.DeonticCore

-- Public verified interface for the PatG § 139 Abs. 1 injunction cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PatgS139.Export

open NormVM.DeonticCore

def clusterId : String := "patg_s139"
def statutoryCitation : String := "PatG § 139 Abs. 1 Satz 1 bis 3"

/-- Verdict from the four § 139 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (patentUseInScope claimantIsInjuredParty repetitionOrFirstThreat hardshipDisproportionate : Bool) :
    StatutoryVerdict :=
  if patentUseInScope then
    (if claimantIsInjuredParty && repetitionOrFirstThreat && !hardshipDisproportionate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PatgS139.Export
