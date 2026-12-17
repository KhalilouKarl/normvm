import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 10 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS10.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s10"
def statutoryCitation : String := "TierSchG § 10 Abs. 1 Satz 1"

/-- Verdict from the three § 10 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (facilityHoldsOrUsesAnimals animalsDesignatedForExperiments
    organsDesignatedForScientificUse : Bool) : StatutoryVerdict :=
  if facilityHoldsOrUsesAnimals then
    (if animalsDesignatedForExperiments || organsDesignatedForScientificUse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS10.Export
