import NormVM.DeonticCore

-- Public verified interface for the StGB § 56 Abs. 1 Strafaussetzung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS56.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s56_strafaussetzung"
def statutoryCitation : String := "StGB § 56 Abs. 1 Satz 1"

/-- Verdict from the four § 56 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (verurteilungFreiheitsstrafe hoechstensEinJahr prognoseWarnung prognoseKeineStraftaten : Bool) :
    StatutoryVerdict :=
  if verurteilungFreiheitsstrafe then
    (if hoechstensEinJahr && prognoseWarnung && prognoseKeineStraftaten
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

end NormVM.Clusters.StgbS56.Export
