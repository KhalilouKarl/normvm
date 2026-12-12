import NormVM.DeonticCore

-- Public verified interface for the FamFG § 10 Abs. 2 Satz 2 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS10.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s10_bevollmaechtigte"
def statutoryCitation : String := "FamFG § 10 Abs. 2 Satz 2 Nr. 2"

/-- Verdict from the three § 10 Abs. 2 Satz 2 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (representationByLawyerNotRequired representativeIsListedPerson
    representationNotPaidActivity : Bool) : StatutoryVerdict :=
  if representationByLawyerNotRequired then
    (if representativeIsListedPerson && representationNotPaidActivity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS10.Export
