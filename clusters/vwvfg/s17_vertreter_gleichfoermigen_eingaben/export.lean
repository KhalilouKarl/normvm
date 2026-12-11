import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 17 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS17.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s17_vertreter_gleichfoermigen_eingaben"
def statutoryCitation : String := "VwVfG § 17 Abs. 1"

/-- Verdict from the five § 17 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (uniformSubmission moreThan50Persons representativeNamed
    representativeNaturalPerson appointedAsBevollmaechtigter : Bool) : StatutoryVerdict :=
  if uniformSubmission then
    (if moreThan50Persons && representativeNamed && representativeNaturalPerson
        && !appointedAsBevollmaechtigter
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS17.Export
