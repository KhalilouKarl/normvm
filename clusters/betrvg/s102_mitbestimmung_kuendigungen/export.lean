import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 102 Abs. 1 Satz 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS102.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s102_mitbestimmung_kuendigungen"
def statutoryCitation : String := "BetrVG § 102 Abs. 1 Satz 3"

/-- Verdict from the three § 102 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (kuendigungAusgesprochen betriebsratBesteht anhoerungVorAusspruch : Bool) :
    StatutoryVerdict :=
  if kuendigungAusgesprochen then
    (if betriebsratBesteht && !anhoerungVorAusspruch
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS102.Export
