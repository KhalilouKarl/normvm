import NormVM.DeonticCore

-- Public verified interface for the FGO § 69 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS69.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s69"
def statutoryCitation : String := "FGO § 69 Abs. 1 Satz 1"

/-- Verdict from the three elements, in the same order as core.lean.
    Silent when no action has been filed; Holds when the action is directed against the
    contested act and is not a prohibition under Abs. 5; otherwise Negated. -/
def evalVerdict (klageErhoben klageGegenVerwaltungsakt untersagungNachAbs5 : Bool) :
    StatutoryVerdict :=
  if klageErhoben then
    (if klageGegenVerwaltungsakt && !untersagungNachAbs5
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

end NormVM.Clusters.FgoS69.Export
