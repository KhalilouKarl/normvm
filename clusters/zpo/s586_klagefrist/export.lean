import NormVM.DeonticCore

-- Public verified interface for the ZPO § 586 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS586.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s586"
def statutoryCitation : String := "ZPO § 586 Abs. 2 Satz 1"

/-- Verdict from the three § 586 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (anfechtungsgrundVorliegend parteiKenntnis rechtskraftEingetreten : Bool) :
    StatutoryVerdict :=
  if anfechtungsgrundVorliegend then
    (if parteiKenntnis && rechtskraftEingetreten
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

end NormVM.Clusters.ZpoS586.Export
