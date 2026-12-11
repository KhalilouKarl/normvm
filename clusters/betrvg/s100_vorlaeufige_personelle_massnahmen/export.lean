import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 100 Abs. 2 Satz 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS100.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s100_vorlaeufige_personelle_massnahmen"
def statutoryCitation : String := "BetrVG § 100 Abs. 2 Satz 3"

/-- Verdict from the four elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (bestritten beimArbeitsgericht ersetzungUndFeststellung : Bool) (fristTage : Int) :
    StatutoryVerdict :=
  if bestritten then
    (if beimArbeitsgericht && ersetzungUndFeststellung && decide (fristTage ≤ 3)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true 3 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true 4 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true 3 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS100.Export
