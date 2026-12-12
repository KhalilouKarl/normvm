import NormVM.DeonticCore

-- Public verified interface for the EStG § 9a Satz 1 Nr. 1 Buchstabe a cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS9a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s9a_pauschbetraege_werbungskosten"
def statutoryCitation : String := "EStG § 9a Satz 1 Nr. 1 Buchstabe a"

/-- Verdict from the three § 9a elements, in the same order as core.lean. -/
def evalVerdict (employmentIncome versorgungsbezuege higherCostsProven : Bool) : StatutoryVerdict :=
  if employmentIncome then
    (if !versorgungsbezuege && !higherCostsProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS9a.Export
