import NormVM.DeonticCore

-- Public verified interface for the MarkenG § 6a cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.MarkengS6a.Export

open NormVM.DeonticCore

def clusterId : String := "markeng_s6a_verbot_gebrauchs"
def statutoryCitation : String := "MarkenG § 6a"

/-- Verdict from the four § 6a elements, in the same order as core.lean. -/
def evalVerdict (commercialDesignationUse protectedOfficialSign identicalOrImitatedForm
    unlawfulUse : Bool) : StatutoryVerdict :=
  if commercialDesignationUse then
    (if protectedOfficialSign && identicalOrImitatedForm && unlawfulUse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.MarkengS6a.Export
