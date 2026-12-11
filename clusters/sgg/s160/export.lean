import NormVM.DeonticCore

-- Public verified interface for the SGG § 160 Abs. 2 admission cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS160.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s160"
def statutoryCitation : String := "SGG § 160 Abs. 2"

/-- Verdict from the five § 160 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (lsgDecisionUnderReview grundsaetzlicheBedeutung abweichungBeruht
    verfahrensmangelErheblich beweisrechtRuegeAusgeschlossen : Bool) : StatutoryVerdict :=
  if lsgDecisionUnderReview then
    (if grundsaetzlicheBedeutung || abweichungBeruht
        || (verfahrensmangelErheblich && !beweisrechtRuegeAusgeschlossen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS160.Export
