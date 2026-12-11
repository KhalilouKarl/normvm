import NormVM.DeonticCore

-- Public verified interface for the StPO § 153a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS153a.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s153a_absehen_verfolgung_unter_auflagen"
def statutoryCitation : String := "StPO § 153a Abs. 1 Satz 1"

/-- Verdict from the five elements, in the same order as core.lean. -/
def evalVerdict (isVergehen courtConsent accusedConsent suitablePublicInterest guiltNotOpposed : Bool) :
    StatutoryVerdict :=
  if isVergehen then
    (if courtConsent && accusedConsent && suitablePublicInterest && guiltNotOpposed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS153a.Export
