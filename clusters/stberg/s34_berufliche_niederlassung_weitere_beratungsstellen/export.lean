import NormVM.DeonticCore

-- Public verified interface for the StBerG § 34 Abs. 2 cluster (weitere Beratungsstellen).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS34.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s34_berufliche_niederlassung_weitere_beratungsstellen"
def statutoryCitation : String := "StBerG § 34 Abs. 2"

/-- Verdict from the five § 34 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (weitereBeratungsstelle berufspflichtenNichtBeeintraechtigt
    leiterErfuelltAnforderung lageEuEwrOderSchweiz kammerAusnahmeZugelassen : Bool) : StatutoryVerdict :=
  if weitereBeratungsstelle then
    (if berufspflichtenNichtBeeintraechtigt
        && (leiterErfuelltAnforderung || lageEuEwrOderSchweiz || kammerAusnahmeZugelassen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS34.Export
