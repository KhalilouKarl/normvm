import NormVM.DeonticCore

-- Public verified interface for the FamFG § 90 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS90.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s90_anwendung_unmittelbaren_zwanges"
def statutoryCitation : String := "FamFG § 90 Abs. 2"

/-- Verdict from the four § 90 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (childCoercion umgangsrechtHerausgabe kindeswohlGerechtfertigt milderMittelUnmoeglich : Bool) :
    StatutoryVerdict :=
  if childCoercion then
    (if !umgangsrechtHerausgabe && kindeswohlGerechtfertigt && milderMittelUnmoeglich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS90.Export
