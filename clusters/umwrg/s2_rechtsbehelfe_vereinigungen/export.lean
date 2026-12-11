import NormVM.DeonticCore

-- Public verified interface for the UmwRG § 2 Absatz 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.UmwrgS2.Export

open NormVM.DeonticCore

def clusterId : String := "umwrg_s2_rechtsbehelfe_vereinigungen"
def statutoryCitation : String := "UmwRG § 2 Absatz 1 Satz 1"

/-- Verdict from the five elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (recognizedPar3 decisionOrOmission claimsConflictLaw claimsAffectedTaskArea
    participationRightPar1 : Bool) : StatutoryVerdict :=
  if decisionOrOmission then
    (if recognizedPar3 && decisionOrOmission && claimsConflictLaw && claimsAffectedTaskArea
        && participationRightPar1
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.UmwrgS2.Export
