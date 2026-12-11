import NormVM.DeonticCore

-- Public verified interface for the BRAO § 46 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BraoS46.Export

open NormVM.DeonticCore

def clusterId : String := "brao_s46_angestellte_rechtsanwaelte_syndikusrechtsanwaelte"
def statutoryCitation : String := "BRAO § 46 Abs. 3 Satz 1"

/-- Verdict from the six § 46 Abs. 3 conditions, in the same order as core.lean. -/
def evalVerdict (imArbeitsverhaeltnis pruefungRechtsfragen erteilungRechtsrat
    gestaltungOderRechtsverwirklichung befugnisNachAussen fachlichUnabhaengig : Bool) :
    StatutoryVerdict :=
  if imArbeitsverhaeltnis then
    (if pruefungRechtsfragen && erteilungRechtsrat && gestaltungOderRechtsverwirklichung
        && befugnisNachAussen && fachlichUnabhaengig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BraoS46.Export
