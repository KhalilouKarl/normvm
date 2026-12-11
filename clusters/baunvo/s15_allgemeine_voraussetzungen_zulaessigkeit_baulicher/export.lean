import NormVM.DeonticCore

-- Public verified interface for BauNVO § 15 Abs. 1.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS15.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s15_allgemeine_voraussetzungen_zulaessigkeit_baulicher"
def statutoryCitation : String := "BauNVO § 15 Abs. 1"

/-- Verdict from the four § 15 Abs. 1 elements, in the same order as the manifest elements. -/
def evalVerdict (inSections2To14 widerspruchEigenart belaestigungOderStoerungBezug unzumutbarNachEigenart : Bool) :
    StatutoryVerdict :=
  if inSections2To14 then
    (if widerspruchEigenart || (unzumutbarNachEigenart && belaestigungOderStoerungBezug)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS15.Export
