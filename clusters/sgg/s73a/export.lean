import NormVM.DeonticCore

-- Public verified interface for the SGG § 73a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS73a.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s73a"
def statutoryCitation : String := "SGG § 73a Abs. 2"

/-- Verdict from the three § 73a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (pkhBewilligungOffen vertretenDurchBevollmaechtigten bevollmaechtigterNr5bis9 : Bool) :
    StatutoryVerdict :=
  if pkhBewilligungOffen then
    (if vertretenDurchBevollmaechtigten && bevollmaechtigterNr5bis9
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

end NormVM.Clusters.SggS73a.Export
