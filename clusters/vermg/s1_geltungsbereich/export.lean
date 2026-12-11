import NormVM.DeonticCore

-- Public verified interface for the VermG § 1 Abs. 6 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VermgS1.Export

open NormVM.DeonticCore

def clusterId : String := "vermg_s1_geltungsbereich"
def statutoryCitation : String := "VermG § 1 Abs. 6 Satz 1"

/-- Verdict from the five elements, in the same order as manifest.json. -/
def evalVerdict (claimantCitizenOrAssociation persecutedOnListedGround persecutionInPeriod
    propertyLost lossCausedByPersecution : Bool) : StatutoryVerdict :=
  if claimantCitizenOrAssociation then
    (if persecutedOnListedGround && persecutionInPeriod && propertyLost && lossCausedByPersecution
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VermgS1.Export
