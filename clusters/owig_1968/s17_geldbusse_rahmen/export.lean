import NormVM.DeonticCore

-- Public verified interface for the OWiG § 17 Abs. 1 fine-range cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.OwigS17Geldbusse.Export

open NormVM.DeonticCore

def clusterId : String := "owig_1968_s17_geldbusse_rahmen"
def statutoryCitation : String := "OWiG § 17 Abs. 1"

/-- Verdict from the scope gate, the special-maximum flag and the amount in EUR cents,
    in the same logic as core.lean. -/
def evalVerdict (fineImposed specialLawSetsMaximum : Bool) (amountCents : Int) :
    StatutoryVerdict :=
  if fineImposed then
    (if decide (500 ≤ amountCents) &&
        (specialLawSetsMaximum || decide (amountCents ≤ 100000))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false 50000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 100001 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.OwigS17Geldbusse.Export
