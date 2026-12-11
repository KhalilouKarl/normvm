import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 37 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS37.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s37_ehrenamtliche_taetigkeit_arbeitsversaeumnis"
def statutoryCitation : String := "BetrVG § 37 Abs. 3 Satz 1 und 2"

/-- Verdict from the three § 37 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (brTaetigkeit ausserhalbArbeitszeit betriebsbedingteGruende : Bool) :
    StatutoryVerdict :=
  if brTaetigkeit then
    (if ausserhalbArbeitszeit && betriebsbedingteGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS37.Export
