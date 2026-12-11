import NormVM.DeonticCore

-- Public verified interface for the FamFG § 84a Abs. 2 Satz 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS84a.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s84a_anderung_kostenentscheidung"
def statutoryCitation : String := "FamFG § 84a Abs. 2 Satz 3"

/-- Verdict from the three § 84a Abs. 2 Satz 3 elements, in the same order as core.lean. -/
def evalVerdict (kostenentscheidungGeaendert wertfestsetzungRechtskraft innerhalbSechsMonaten : Bool) :
    StatutoryVerdict :=
  if kostenentscheidungGeaendert then
    (if wertfestsetzungRechtskraft && innerhalbSechsMonaten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS84a.Export
