import NormVM.DeonticCore

-- Public verified interface for the GWB § 97 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GwbS97.Export

open NormVM.DeonticCore

def clusterId : String := "gwb_s97_grundsaetze_vergabe"
def statutoryCitation : String := "GWB § 97 Abs. 2"

/-- Verdict from the five condition elements, in the same order as core.lean. -/
def evalVerdict (participantInProcedure unionLawRequired unionLawPermitted
    federalLawRequired federalLawPermitted : Bool) : StatutoryVerdict :=
  if participantInProcedure then
    (if unionLawRequired || unionLawPermitted || federalLawRequired || federalLawPermitted
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GwbS97.Export
