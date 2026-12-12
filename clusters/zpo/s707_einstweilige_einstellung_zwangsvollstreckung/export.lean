import NormVM.DeonticCore

-- Public verified interface for the ZPO § 707 Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS707.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s707_einstweilige_einstellung_zwangsvollstreckung"
def statutoryCitation : String := "ZPO § 707 Abs. 1 Satz 2"

/-- Verdict from the three § 707 Abs. 1 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (stayWithoutSecurity debtorUnableToProvideSecurity enforcementIrreparableHarm : Bool) :
    StatutoryVerdict :=
  if stayWithoutSecurity then
    (if debtorUnableToProvideSecurity && enforcementIrreparableHarm
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS707.Export
