import NormVM.DeonticCore

-- Public verified interface for the FamFG § 44 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS44.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s44_abhilfe_verletzung_anspruchs_rechtliches"
def statutoryCitation : String := "FamFG § 44 Abs. 1"

/-- Verdict from the four § 44 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (ruegeErhoben keinRechtsmittel gehoerVerletzt challengedNotPreceding : Bool) :
    StatutoryVerdict :=
  if ruegeErhoben then
    (if keinRechtsmittel && gehoerVerletzt && challengedNotPreceding
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS44.Export
