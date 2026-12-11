import NormVM.DeonticCore

-- Public verified interface for the JGG § 16a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS16a.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s16a_jugendarrest_neben_jugendstrafe"
def statutoryCitation : String := "JGG § 16a Abs. 1"

/-- Verdict from the JGG § 16a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (jugendstrafeAusgesetzt nr1Verantwortlichkeit nr2Herausnahme
    nr3ErzieherischeEinwirkung : Bool) : StatutoryVerdict :=
  if jugendstrafeAusgesetzt then
    (if nr1Verantwortlichkeit || nr2Herausnahme || nr3ErzieherischeEinwirkung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JggS16a.Export
