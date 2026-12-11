import NormVM.DeonticCore

-- Public verified interface for the StBerG § 39a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS39a.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s39a_ruecknahme_entscheidungen"
def statutoryCitation : String := "StBerG § 39a Abs. 1 Satz 1"

/-- Verdict from the four § 39a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (admissionOrExemptionGranted obtainedByUnlautereMittel obtainedByUnrichtigeAngaben
    unlawfulnessKnownOrNegligent : Bool) : StatutoryVerdict :=
  if admissionOrExemptionGranted then
    (if obtainedByUnlautereMittel || obtainedByUnrichtigeAngaben || unlawfulnessKnownOrNegligent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS39a.Export
