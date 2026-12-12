import NormVM.DeonticCore

-- Public verified interface for the FamFG § 237 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS237.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s237_unterhalt_feststellung_vaterschaft"
def statutoryCitation : String := "FamFG § 237 Abs. 1 Satz 1"

/-- Verdict from the three § 237 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (paternityNotEstablished childMinor paternityProceedingPending : Bool) :
    StatutoryVerdict :=
  if paternityNotEstablished then
    (if childMinor && paternityProceedingPending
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

end NormVM.Clusters.FamfgS237.Export
