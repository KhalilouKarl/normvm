import NormVM.DeonticCore

-- Public verified interface for the SGG § 106a Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS106a.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s106a"
def statutoryCitation : String := "SGG § 106a Abs. 3"

/-- Verdict from the five SGG § 106a Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (verspaetetVorgebracht verzoegertErledigung verspaetungNichtEntschuldigt
    belehrtUeberFolgen geringerAufwandOhneMitwirkung : Bool) : StatutoryVerdict :=
  if verspaetetVorgebracht then
    (if verzoegertErledigung && verspaetungNichtEntschuldigt && belehrtUeberFolgen
        && !geringerAufwandOhneMitwirkung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS106a.Export
