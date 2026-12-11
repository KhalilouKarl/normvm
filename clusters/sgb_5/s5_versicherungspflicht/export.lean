import NormVM.DeonticCore

-- Public verified interface for the SGB 5 § 5 Versicherungspflicht cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SgbFiveS5Versicherungspflicht.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_5_s5_versicherungspflicht"
def statutoryCitation : String := "SGB 5 § 5 Abs. 1 Nr. 1 und Nr. 2"

/-- Verdict from the four visible elements, in the same order as core.lean. -/
def evalVerdict (employedWorker paidForRemuneration unemploymentBenefitReceipt
    benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung : Bool) :
    StatutoryVerdict :=
  if unemploymentBenefitReceipt || benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung then
    StatutoryVerdict.holds
  else if employedWorker then
    (if paidForRemuneration then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

theorem export_suspension_holds_witness :
    evalVerdict false false false true = StatutoryVerdict.holds := by
  decide

end NormVM.Clusters.SgbFiveS5Versicherungspflicht.Export
