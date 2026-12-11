import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 19 Abs. 4 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS19.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s19_grundflaechenzahl_zulaessige_grundflaeche"
def statutoryCitation : String := "BauNVO § 19 Abs. 4 Satz 2"

/-- Verdict from the three BauNVO § 19 Abs. 4 Satz 2 elements, in the same order as core.lean.
    Silent when the trigger is absent; Holds when the overrun is at most 5000 Basispunkte (50 vom Hundert)
    and the resulting Grundflächenzahl is at most 8000 Basispunkte (0,8); otherwise Negated. -/
def evalVerdict (anlagenSatz1Ueberschreitung : Bool) (ueberschreitungBps grzBps : Int) :
    StatutoryVerdict :=
  if anlagenSatz1Ueberschreitung then
    (if decide (ueberschreitungBps ≤ 5000) && decide (grzBps ≤ 8000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 5000 8000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 5001 8000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 5000 8000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS19.Export
