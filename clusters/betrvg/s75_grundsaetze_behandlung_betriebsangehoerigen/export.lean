import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 75 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS75.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s75_grundsaetze_behandlung_betriebsangehoerigen"
def statutoryCitation : String := "BetrVG § 75 Abs. 1"

/-- Verdict from the three § 75 Abs. 1 elements, in the same order as the manifest. -/
def evalVerdict (imBetriebTaetig benachteiligung geschuetzterGrund : Bool) : StatutoryVerdict :=
  if imBetriebTaetig then
    (if benachteiligung && geschuetzterGrund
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

end NormVM.Clusters.BetrvgS75.Export
