import NormVM.DeonticCore

-- Public verified interface for the EStG § 21 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS21.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s21"
def statutoryCitation : String := "EStG § 21 Abs. 2 Satz 1"

/-- Verdict from the two § 21 Abs. 2 Satz 1 elements, in the same order as core.lean.
    The second argument is the rent paid as a share of the local market rent, in basis points. -/
def evalVerdict (wohnungZuWohnzwecken : Bool) (entgeltAnteilBps : Int) : StatutoryVerdict :=
  if wohnungZuWohnzwecken then
    (if entgeltAnteilBps < 5000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 4999 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 5000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 4999 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS21.Export
