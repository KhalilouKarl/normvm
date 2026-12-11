import NormVM.DeonticCore

-- Public verified interface for the IfSG § 17 Abs. 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS17.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s17_besondere_massnahmen_verhuetung_uebertragbarer"
def statutoryCitation : String := "IfSG § 17 Abs. 3 Satz 2"

/-- Verdict from the three § 17 Abs. 3 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (specialExpertiseRequired necessaryForEffectiveCombat
    obligeeCannotOrWillNotComply : Bool) : StatutoryVerdict :=
  if specialExpertiseRequired then
    (if necessaryForEffectiveCombat && obligeeCannotOrWillNotComply
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS17.Export
