import NormVM.DeonticCore

-- Public verified interface for the StPO § 170 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS170.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s170_entscheidung_ueber_eine_anklageerhebung"
def statutoryCitation : String := "StPO § 170 Abs. 2 Satz 2"

/-- Verdict from the three elements, in the same order as core.lean. -/
def evalVerdict (ermittlungenOhneGenuegendenAnlass beschuldigterVernommenOderHaftbefehl
    bescheidErbetenOderInteresse : Bool) : StatutoryVerdict :=
  if ermittlungenOhneGenuegendenAnlass then
    (if beschuldigterVernommenOderHaftbefehl || bescheidErbetenOderInteresse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS170.Export
