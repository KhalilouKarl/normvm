import NormVM.DeonticCore

-- Public verified interface for the JGG § 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS3.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s3_verantwortlichkeit"
def statutoryCitation : String := "JGG § 3 Satz 1"

/-- Verdict from the three JGG § 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (jugendlicherTat einsichtUnrecht handelnNachEinsicht : Bool) :
    StatutoryVerdict :=
  if jugendlicherTat then
    (if einsichtUnrecht && handelnNachEinsicht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JggS3.Export
