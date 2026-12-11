import NormVM.DeonticCore

-- Public verified interface for the BetrAVG § 1b Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetravgS1b.Export

open NormVM.DeonticCore

def clusterId : String :=
  "betravg_s1b_unverfallbarkeit_durchfuehrung_betrieblichen_altersversorgung"
def statutoryCitation : String := "BetrAVG § 1b Abs. 1 Satz 1"

/-- Verdict from the three § 1b Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (employmentEndsBeforeBenefitEvent afterCompleting21Years
    commitmentHeldThreeYears : Bool) : StatutoryVerdict :=
  if employmentEndsBeforeBenefitEvent then
    (if afterCompleting21Years && commitmentHeldThreeYears
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetravgS1b.Export
