import NormVM.DeonticCore

-- Public verified interface for the BGB § 31a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS31a.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s31a_haftung_organmitgliedern_besonderen_vertretern"
def statutoryCitation : String := "BGB § 31a Abs. 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (organOderVertreter : Bool) (ersatzpflicht : Bool) (beiPflichtwahrnehmung : Bool) (verguetungCent : Int) (vorsatzGrob : Bool) :
    StatutoryVerdict :=
  if (organOderVertreter && ersatzpflicht) then
    (if (beiPflichtwahrnehmung && decide (verguetungCent ≤ 330000) && !(vorsatzGrob)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true 330000 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false 330000 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false 330000 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS31a.Export
