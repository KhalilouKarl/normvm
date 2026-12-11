import NormVM.DeonticCore

-- Public verified interface for the EStG § 116 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS116.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s116_anrechnung_einkommensteuer"
def statutoryCitation : String := "EStG § 116 Abs. 2"

/-- Verdict from the three § 116 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (eppFestgesetzt : Bool) (eppCents estCents : Int) : StatutoryVerdict :=
  if eppFestgesetzt then
    (if estCents < eppCents then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 30000 10000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 10000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS116.Export
