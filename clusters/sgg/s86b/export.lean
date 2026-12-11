import NormVM.DeonticCore

-- Public verified interface for the SGG § 86b Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS86b.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s86b"
def statutoryCitation : String := "SGG § 86b Abs. 1 Satz 1 Nr. 1 bis 3"

/-- Verdict from the three elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (caseNr1To3 applicationFiled mainProceedingsCourt : Bool) : StatutoryVerdict :=
  if caseNr1To3 then
    (if applicationFiled && mainProceedingsCourt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS86b.Export
