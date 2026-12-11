import NormVM.DeonticCore

-- Public verified interface for the AktG § 47 Satz 1 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS47.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s47_verantwortlichkeit_anderer_personen_neben"
def statutoryCitation : String := "AktG § 47 Satz 1 Nr. 2"

/-- Verdict from the four AktG § 47 Satz 1 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (beyondFoundersScope damageIntentionalOrGrossNegligence
    damageViaContributionsOrAssetTransfers knowinglyParticipatedInDamage : Bool) : StatutoryVerdict :=
  if beyondFoundersScope then
    (if damageIntentionalOrGrossNegligence && damageViaContributionsOrAssetTransfers
        && knowinglyParticipatedInDamage
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS47.Export
