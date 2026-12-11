import NormVM.DeonticCore

-- Public verified interface for the EStG § 41a Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS41a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s41a_anmeldung_abfuehrung_lohnsteuer"
def statutoryCitation : String := "EStG § 41a Abs. 2 Satz 2"

/-- Verdict from the two § 41a Abs. 2 Satz 2 elements, in the same order as core.lean.
    The amount is an integer in cents. -/
def evalVerdict (vorjahrLohnsteuerZuBemessen : Bool) (vorjahrLohnsteuerCents : Int) :
    StatutoryVerdict :=
  if vorjahrLohnsteuerZuBemessen then
    (if decide (108000 < vorjahrLohnsteuerCents) && decide (vorjahrLohnsteuerCents ≤ 500000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 300000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 108000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 300000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS41a.Export
