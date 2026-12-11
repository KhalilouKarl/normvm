import NormVM.DeonticCore

-- Public verified interface for the RVG § 33 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.RvgS33.Export

open NormVM.DeonticCore

def clusterId : String := "rvg_s33_wertfestsetzung_rechtsanwaltsgebuehren"
def statutoryCitation : String := "RVG § 33 Abs. 1"

/-- Verdict from the three § 33 Abs. 1 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (inCourtProceeding feesNotCourtValueBasedOrMissing onApplication : Bool) :
    StatutoryVerdict :=
  if feesNotCourtValueBasedOrMissing then
    (if inCourtProceeding && onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.RvgS33.Export
