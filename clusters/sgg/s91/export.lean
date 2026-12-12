import NormVM.DeonticCore

-- Public verified interface for the SGG § 91 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS91.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s91"
def statutoryCitation : String := "SGG § 91 Abs. 1"

/-- Verdict from the three SGG § 91 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (klageschriftStattGericht eingangBeiGenannterStelle innerhalbDerFrist : Bool) :
    StatutoryVerdict :=
  if klageschriftStattGericht then
    (if eingangBeiGenannterStelle && innerhalbDerFrist
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS91.Export
