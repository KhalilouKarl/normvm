import NormVM.DeonticCore

-- Public verified interface for the StrEG § 12 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StregS12.Export

open NormVM.DeonticCore

def clusterId : String := "streg_s12_ausschluss_geltendmachung_entschaedigung"
def statutoryCitation : String := "StrEG § 12 Satz 1"

/-- Verdict from the three StrEG § 12 elements, in the same order as core.lean. -/
def evalVerdict (entschaedigungspflichtRechtskraeftig einJahrVerstrichen antragGestellt : Bool) :
    StatutoryVerdict :=
  if entschaedigungspflichtRechtskraeftig then
    (if einJahrVerstrichen && !antragGestellt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StregS12.Export
