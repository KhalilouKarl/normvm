import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 20 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS20.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s20_ausgeschlossene_personen"
def statutoryCitation : String := "VwVfG § 20 Abs. 1"

/-- Verdict from the six § 20 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (actsForAuthority isParticipant isRelativeOfParticipant representsParticipant
    isRelativeOfRepresentative priorExpertOrOtherActivity : Bool) : StatutoryVerdict :=
  if actsForAuthority then
    (if isParticipant || isRelativeOfParticipant || representsParticipant
        || isRelativeOfRepresentative || priorExpertOrOtherActivity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS20.Export
