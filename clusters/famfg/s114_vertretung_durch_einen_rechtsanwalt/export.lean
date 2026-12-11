import NormVM.DeonticCore

-- Public verified interface for the FamFG § 114 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS114.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s114_vertretung_durch_einen_rechtsanwalt"
def statutoryCitation : String := "FamFG § 114 Abs. 1"

/-- Verdict from the three § 114 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (vorFamiliengerichtOderOlg ehesacheOderFolgesache
    selbstaendigeFamilienstreitsache : Bool) : StatutoryVerdict :=
  if vorFamiliengerichtOderOlg then
    (if ehesacheOderFolgesache || selbstaendigeFamilienstreitsache
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS114.Export
