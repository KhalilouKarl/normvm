import NormVM.DeonticCore

-- Public verified interface for the AktG § 148 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS148.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s148_klagezulassungsverfahren"
def statutoryCitation : String := "AktG § 148 Abs. 1"

/-- Verdict from the five § 148 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (applicationByQualifyingShareholders sharesAcquiredBeforeKnowledge
    priorDemandFailed suspicionOfDamage noOverridingCompanyInterests : Bool) : StatutoryVerdict :=
  if applicationByQualifyingShareholders then
    (if sharesAcquiredBeforeKnowledge && priorDemandFailed && suspicionOfDamage
        && noOverridingCompanyInterests
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS148.Export
