import NormVM.DeonticCore

-- Public verified interface for the EStG § 37 Abs. 5 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS37.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s37_einkommensteuer_vorauszahlung"
def statutoryCitation : String := "EStG § 37 Abs. 5 Satz 1"

/-- Verdict from the three § 37 Abs. 5 Satz 1 elements, in the same order as core.lean.
    Amounts are integers in cents. -/
def evalVerdict (vorauszahlungFestzusetzen : Bool) (jahresbetragCents zeitpunktbetragCents : Int) :
    StatutoryVerdict :=
  if vorauszahlungFestzusetzen then
    (if decide (40000 ≤ jahresbetragCents) && decide (10000 ≤ zeitpunktbetragCents)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 40000 10000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 39999 10000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS37.Export
