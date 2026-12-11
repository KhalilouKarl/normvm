import NormVM.DeonticCore

-- Public verified interface for the JGG § 45 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS45.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s45_absehen_verfolgung"
def statutoryCitation : String := "JGG § 45 Abs. 2"

/-- Verdict from the three JGG § 45 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (erzieherischeMassnahme richterbeteiligungErforderlich anklageErforderlich : Bool) :
    StatutoryVerdict :=
  if erzieherischeMassnahme then
    (if !richterbeteiligungErforderlich && !anklageErforderlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JggS45.Export
