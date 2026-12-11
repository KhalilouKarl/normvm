import NormVM.DeonticCore

-- Public verified interface for the EStG § 34g Abs. 1 Satz 1 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS34g.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s34g"
def statutoryCitation : String := "EStG § 34g Abs. 1 Satz 1 Nr. 2"

/-- Verdict from the three § 34g Abs. 1 Satz 1 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (zuwendungAnVereinOhneParteicharakter vereinAusschliesslichWahlzweck
    vereinMandatOderWahlanzeige : Bool) : StatutoryVerdict :=
  if zuwendungAnVereinOhneParteicharakter then
    (if vereinAusschliesslichWahlzweck && vereinMandatOderWahlanzeige
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.EstgS34g.Export
