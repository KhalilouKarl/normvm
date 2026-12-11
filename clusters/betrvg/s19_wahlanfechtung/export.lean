import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 19 Abs. 1 Wahlanfechtung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS19.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s19_wahlanfechtung"
def statutoryCitation : String := "BetrVG § 19 Abs. 1"

/-- Verdict from the three elements of BetrVG § 19 Abs. 1, in the same order as core.lean. -/
def evalVerdict (wesentlicherVerstoss keineBerichtigung ergebnisBeeinflussbar : Bool) :
    StatutoryVerdict :=
  if wesentlicherVerstoss then
    (if keineBerichtigung && ergebnisBeeinflussbar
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

end NormVM.Clusters.BetrvgS19.Export
