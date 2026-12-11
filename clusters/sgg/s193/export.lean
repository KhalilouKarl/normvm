import NormVM.DeonticCore

-- Public verified interface for the SGG § 193 Abs. 2 cost-definition cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS193.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s193"
def statutoryCitation : String := "SGG § 193 Abs. 2"

/-- Verdict from the three § 193 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (expenditureIncurred incurredByParty necessaryForPursuit : Bool) :
    StatutoryVerdict :=
  if expenditureIncurred then
    (if incurredByParty && necessaryForPursuit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.SggS193.Export
