import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 18 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS18.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s18"
def statutoryCitation : String := "VwVfG § 18 Abs. 1 Satz 1"

/-- Verdict from the three § 18 Abs. 1 elements, in the same order as the manifest. -/
def evalVerdict (personsInSameInterest : Int) (unrepresented impairedWithoutRepresentative : Bool) :
    StatutoryVerdict :=
  if 50 < personsInSameInterest then
    (if unrepresented && impairedWithoutRepresentative then
      StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict 51 true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict 51 true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict 50 true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS18.Export
