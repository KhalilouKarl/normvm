import NormVM.DeonticCore

-- Public verified interface for the EStG § 62 Abs. 1a Satz 1 and 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS62.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s62_anspruchsberechtigte"
def statutoryCitation : String := "EStG § 62 Abs. 1a Satz 1 und 2"

/-- Verdict from the three § 62 Abs. 1a elements, in the same order as core.lean. -/
def evalVerdict (euEftaNationalEstablishesResidence withinFirstThreeMonths provesDomesticIncome : Bool) :
    StatutoryVerdict :=
  if euEftaNationalEstablishesResidence then
    (if withinFirstThreeMonths && !provesDomesticIncome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS62.Export
