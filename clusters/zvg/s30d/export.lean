import NormVM.DeonticCore

-- Public verified interface for the ZVG § 30d Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZvgS30d.Export

open NormVM.DeonticCore

def clusterId : String := "zvg_s30d"
def statutoryCitation : String := "ZVG § 30d Abs. 1 Satz 1 und 2"

/-- Verdict from the four ZVG § 30d Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (insolvencyOpened applicationByAdministrator stayGround
    stayUnreasonableForCreditor : Bool) : StatutoryVerdict :=
  if insolvencyOpened then
    (if applicationByAdministrator && stayGround && !stayUnreasonableForCreditor
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZvgS30d.Export
