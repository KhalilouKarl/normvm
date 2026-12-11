import NormVM.DeonticCore

-- Public verified interface for the EStG § 86 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS86.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s86_mindesteigenbeitrag"
def statutoryCitation : String := "EStG § 86 Abs. 1"

/-- Verdict from the three § 86 Abs. 1 elements, in the same order as manifest.json. -/
def evalVerdict (zulageberechtigt : Bool) (altersvorsorgebeitraege_cents : Int)
    (mindesteigenbeitrag_cents : Int) : StatutoryVerdict :=
  if zulageberechtigt then
    (if altersvorsorgebeitraege_cents < mindesteigenbeitrag_cents
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 0 6000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 6000 6000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 6000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS86.Export
