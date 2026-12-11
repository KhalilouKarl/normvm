import NormVM.DeonticCore

-- Public verified interface for the SGB VI § 235 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb6S235.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_6_s235_regelaltersrente"
def statutoryCitation : String := "SGB VI § 235 Abs. 1 Satz 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (geborenVor1964 : Bool) (regelaltersgrenzeErreicht : Bool) (wartezeitErfuellt : Bool) :
    StatutoryVerdict :=
  if geborenVor1964 then
    (if (regelaltersgrenzeErreicht && wartezeitErfuellt) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb6S235.Export
