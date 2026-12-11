import NormVM.DeonticCore

-- Public verified interface for the IfSG § 28 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS28.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s28_schutzmassnahmen"
def statutoryCitation : String := "IfSG § 28 Abs. 1 Satz 1"

/-- Verdict from the three IfSG § 28 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (krankheitsfallFestgestellt zustaendigeBehoerde verhinderungErforderlich : Bool) :
    StatutoryVerdict :=
  if krankheitsfallFestgestellt then
    (if zustaendigeBehoerde && verhinderungErforderlich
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

end NormVM.Clusters.IfsgS28.Export
