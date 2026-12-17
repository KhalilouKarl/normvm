import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 4c Abs. 1 and 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS4c.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s4c"
def statutoryCitation : String := "TierSchG § 4c Abs. 1 und 2"

/-- Verdict from the six § 4c elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (chickKillingAct gallusGallusChicks exceptionNr1 exceptionNr2 exceptionNr3
    exceptionNr4 : Bool) : StatutoryVerdict :=
  if chickKillingAct then
    (if gallusGallusChicks && !exceptionNr1 && !exceptionNr2 && !exceptionNr3 && !exceptionNr4
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS4c.Export
