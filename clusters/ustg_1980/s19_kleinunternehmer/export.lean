import NormVM.DeonticCore

-- Public verified interface for the UStG § 19 Abs. 1 Kleinunternehmer cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.UstgS19Kleinunternehmer.Export

open NormVM.DeonticCore

def clusterId : String := "ustg_1980_s19_kleinunternehmer"
def statutoryCitation : String := "UStG § 19 Abs. 1 Satz 1"

/-- Verdict from the in-scope flag and the two Gesamtumsatz values (EUR cents), in the same order as core.lean. -/
def evalVerdict (domesticTurnover : Bool) (prevYearGesamtumsatzCents currentYearGesamtumsatzCents : Int) :
    StatutoryVerdict :=
  if domesticTurnover then
    (if decide (prevYearGesamtumsatzCents ≤ 2500000) && decide (currentYearGesamtumsatzCents ≤ 10000000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 2500000 10000000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 10000001 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.UstgS19Kleinunternehmer.Export
