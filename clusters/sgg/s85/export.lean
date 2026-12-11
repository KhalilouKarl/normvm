import NormVM.DeonticCore

-- Public verified interface for the SGG § 85 Abs. 4 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS85.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s85"
def statutoryCitation : String := "SGG § 85 Abs. 4 Satz 1"

/-- Verdict from the four SGG § 85 Abs. 4 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (widerspruchRuhend bverfgBestaetigt vielzahlGleichzeitig ausschliesslichIdentischerMassstab : Bool) :
    StatutoryVerdict :=
  if widerspruchRuhend then
    (if bverfgBestaetigt && vielzahlGleichzeitig && ausschliesslichIdentischerMassstab
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS85.Export
