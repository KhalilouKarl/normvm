import NormVM.DeonticCore

-- Public verified interface for the PatG § 1 Abs. 1 patentability cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PatgS1Patentfaehigkeit.Export

open NormVM.DeonticCore

def clusterId : String := "patg_s1_patentfaehigkeit"
def statutoryCitation : String := "PatG § 1 Abs. 1 Satz 1"

/-- Verdict from the technical-field gate and the three grant criteria, in the same order as core.lean. -/
def evalVerdict (technicalField novel inventiveStep industriallyApplicable : Bool) :
    StatutoryVerdict :=
  if technicalField then
    (if novel && inventiveStep && industriallyApplicable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PatgS1Patentfaehigkeit.Export
