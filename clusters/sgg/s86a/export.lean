import NormVM.DeonticCore

-- Public verified interface for the SGG § 86a Abs. 2 Nr. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS86a.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s86a"
def statutoryCitation : String := "SGG § 86a Abs. 2 Nr. 5"

/-- Verdict from the three SGG § 86a Abs. 2 Nr. 5 elements, in the same order as core.lean. -/
def evalVerdict (sofortvollzugInteresse anordnungZustaendigeStelle schriftlicheBegruendung : Bool) :
    StatutoryVerdict :=
  if sofortvollzugInteresse then
    (if anordnungZustaendigeStelle && schriftlicheBegruendung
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

end NormVM.Clusters.SggS86a.Export
