import NormVM.DeonticCore

-- Public verified interface for the BGB § 9 Abs. 1 Satz 2 und Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS9.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s9_wohnsitz_eines_soldaten"
def statutoryCitation : String := "BGB § 9 Abs. 1 Satz 2 und Abs. 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (keinInlandsstandort : Bool) (nurWehrpflicht : Bool) (nichtWohnsitzfaehig : Bool) :
    StatutoryVerdict :=
  if keinInlandsstandort then
    (if !((nurWehrpflicht || nichtWohnsitzfaehig)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS9.Export
