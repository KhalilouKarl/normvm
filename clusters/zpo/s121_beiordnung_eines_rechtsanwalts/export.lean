import NormVM.DeonticCore

-- Public verified interface for the ZPO § 121 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS121.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s121_beiordnung_eines_rechtsanwalts"
def statutoryCitation : String := "ZPO § 121 Abs. 2"

/-- Verdict from the three § 121 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (representationNotMandatory partyApplied lawyerNecessaryOrOpposingRepresented : Bool) :
    StatutoryVerdict :=
  if representationNotMandatory then
    (if partyApplied && lawyerNecessaryOrOpposingRepresented
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS121.Export
