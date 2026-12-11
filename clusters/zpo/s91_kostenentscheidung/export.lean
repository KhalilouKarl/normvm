import NormVM.DeonticCore

-- Public verified interface for the ZPO § 91 Abs. 1 Satz 1 Kostenentscheidung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS91Kostenentscheidung.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s91_kostenentscheidung"
def statutoryCitation : String := "ZPO § 91 Abs. 1 Satz 1"

/-- Verdict from the three § 91 Abs. 1 Satz 1 inputs, in the same order as core.lean. -/
def evalVerdict (rechtsstreitWithOpponentCosts losingParty costsNecessary : Bool) :
    StatutoryVerdict :=
  if rechtsstreitWithOpponentCosts then
    (if losingParty && costsNecessary then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS91Kostenentscheidung.Export
