import NormVM.DeonticCore

-- Public verified interface for the AsylbLG § 5 Abs. 4 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AsylblgS5.Export

open NormVM.DeonticCore

def clusterId : String := "asylblg_s5_arbeitsgelegenheiten"
def statutoryCitation : String := "AsylbLG § 5 Abs. 4 Satz 1"

/-- Verdict from the AsylbLG § 5 Abs. 4 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (arbeitsgelegenheitZurVerfuegungGestellt arbeitsfaehig nichtErwerbstaetig nichtSchulpflichtig : Bool) :
    StatutoryVerdict :=
  if arbeitsgelegenheitZurVerfuegungGestellt then
    (if arbeitsfaehig && nichtErwerbstaetig && nichtSchulpflichtig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AsylblgS5.Export
