import NormVM.DeonticCore

-- Public verified interface for the GewStG § 11 Abs. 3 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GewstgS11.Export

open NormVM.DeonticCore

def clusterId : String := "gewstg_s11_steuermesszahl_steuermessbetrag"
def statutoryCitation : String := "GewStG § 11 Abs. 3 Satz 1 und 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (hausgewerbetreibende : Bool) (gleichgestelltBuchstabeC : Bool) (entgelteCents : Int) :
    StatutoryVerdict :=
  if (hausgewerbetreibende || gleichgestelltBuchstabeC) then
    (if (hausgewerbetreibende || decide (entgelteCents ≤ 2500000)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 2500000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict false true 2500001 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 2500000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GewstgS11.Export
