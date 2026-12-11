import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 29 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS29.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s29_akteneinsicht_durch_beteiligte"
def statutoryCitation : String := "VwVfG § 29 Abs. 1"

/-- Verdict from the four § 29 Abs. 1 elements, in the same order as the manifest. -/
def evalVerdict (fileConcernsProceeding isBeteiligter knowledgeNeeded draftException : Bool) :
    StatutoryVerdict :=
  if fileConcernsProceeding then
    (if isBeteiligter && knowledgeNeeded && !draftException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS29.Export
