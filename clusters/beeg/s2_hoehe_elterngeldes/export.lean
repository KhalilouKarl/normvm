import NormVM.DeonticCore

-- Public verified interface for the BEEG § 2 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BeegS2.Export

open NormVM.DeonticCore

def clusterId : String := "beeg_s2_hoehe_elterngeldes"
def statutoryCitation : String := "BEEG § 2 Abs. 2 Satz 1"

/-- Verdict from the two § 2 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (preBirthEmploymentIncome : Bool) (preBirthIncomeCents : Int) : StatutoryVerdict :=
  if preBirthEmploymentIncome then
    (if preBirthIncomeCents < 100000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 50000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 100000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 50000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BeegS2.Export
