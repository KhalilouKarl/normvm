import NormVM.DeonticCore

-- Public verified interface for the AktG § 92 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS92.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s92_vorstandspflichten_verlust_uberschuldung_oder"
def statutoryCitation : String := "AktG § 92 Abs. 1"

/-- Verdict from the three § 92 Abs. 1 elements, in the same order as manifest.json. -/
def evalVerdict (lossIndicated : Bool) (lossCents grundkapitalCents : Int) : StatutoryVerdict :=
  if lossIndicated then
    (if grundkapitalCents ≤ 2 * lossCents then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 2500000 5000000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1000000 5000000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS92.Export
