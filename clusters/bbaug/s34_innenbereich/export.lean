import NormVM.DeonticCore

-- Public verified interface for the BBauG § 34 Innenbereich cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BbaugS34Innenbereich.Export

open NormVM.DeonticCore

def clusterId : String := "bbaug_s34_innenbereich"
def statutoryCitation : String := "BBauG § 34 Abs. 1"

/-- Verdict from the locality gate and the five elements, in the same order as core.lean. -/
def evalVerdict (inBuiltUpLocalityArea fitsNatureOfUse fitsMeasureAndLayout developmentSecured
    healthyLivingConditionsKept townscapeKept : Bool) : StatutoryVerdict :=
  if inBuiltUpLocalityArea then
    (if fitsNatureOfUse && fitsMeasureAndLayout && developmentSecured
        && healthyLivingConditionsKept && townscapeKept
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BbaugS34Innenbereich.Export
