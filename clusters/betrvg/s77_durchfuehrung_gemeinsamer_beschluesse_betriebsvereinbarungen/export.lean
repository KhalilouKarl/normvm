import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 77 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS77.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s77_durchfuehrung_gemeinsamer_beschluesse_betriebsvereinbarungen"
def statutoryCitation : String := "BetrVG § 77 Abs. 2 Satz 1"

/-- Verdict from the three elements, in the same order as core.lean. -/
def evalVerdict (betriebsvereinbarung gemeinsamBeschlossen schriftlichNiedergelegt : Bool) :
    StatutoryVerdict :=
  if betriebsvereinbarung then
    (if gemeinsamBeschlossen && schriftlichNiedergelegt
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

end NormVM.Clusters.BetrvgS77.Export
