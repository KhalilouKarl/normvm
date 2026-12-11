import NormVM.DeonticCore

-- Public verified interface for the UmwRG § 4 Absatz 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.UmwrgS4.Export

open NormVM.DeonticCore

def clusterId : String := "umwrg_s4_verfahrensfehler"
def statutoryCitation : String := "UmwRG § 4 Absatz 1 Satz 1"

/-- Verdict from the six elements, in the same order as the manifest. -/
def evalVerdict (decisionOnAdmissibility uvpOrVorpruefungNotDone participationNotDone
    otherDefectNotCured otherDefectComparable publicParticipationDenied : Bool) :
    StatutoryVerdict :=
  if decisionOnAdmissibility then
    (if uvpOrVorpruefungNotDone || participationNotDone
        || (otherDefectNotCured && otherDefectComparable && publicParticipationDenied)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.UmwrgS4.Export
