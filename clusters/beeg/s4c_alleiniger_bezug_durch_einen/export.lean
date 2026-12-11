import NormVM.DeonticCore

-- Public verified interface for the BEEG § 4c Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BeegS4c.Export

open NormVM.DeonticCore

def clusterId : String := "beeg_s4c_alleiniger_bezug_durch_einen"
def statutoryCitation : String := "BEEG § 4c Abs. 1 Satz 1"

/-- Verdict from the four § 4c Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (incomeReduced alleinerziehendNr1 kindeswohlGefaehrdungNr2
    betreuungUnmoeglichNr3 : Bool) : StatutoryVerdict :=
  if incomeReduced then
    (if alleinerziehendNr1 || kindeswohlGefaehrdungNr2 || betreuungUnmoeglichNr3
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BeegS4c.Export
