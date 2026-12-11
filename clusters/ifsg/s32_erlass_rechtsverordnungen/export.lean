import NormVM.DeonticCore

-- Public verified interface for the IfSG § 32 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS32.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s32_erlass_rechtsverordnungen"
def statutoryCitation : String := "IfSG § 32 Satz 1"

/-- Verdict from the three § 32 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (gebote_verbote landesregierung_erlaesst voraussetzungen_28_bis_31 : Bool) :
    StatutoryVerdict :=
  if gebote_verbote then
    (if landesregierung_erlaesst && voraussetzungen_28_bis_31
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS32.Export
