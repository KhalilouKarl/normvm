import NormVM.DeonticCore

-- Public verified interface for the AÜG § 10 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AGS10.Export

open NormVM.DeonticCore

def clusterId : String := "a_g_s10_rechtsfolgen_unwirksamkeit"
def statutoryCitation : String := "AÜG § 10 Abs. 2"

/-- Verdict from the three § 10 Abs. 2 conditions, in the same order as core.lean. -/
def evalVerdict (contractInvalid relianceDamage knewGround : Bool) : StatutoryVerdict :=
  if contractInvalid then
    (if relianceDamage && !knewGround
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AGS10.Export
