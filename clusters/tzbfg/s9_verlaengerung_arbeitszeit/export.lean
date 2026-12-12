import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 9 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS9.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s9_verlaengerung_arbeitszeit"
def statutoryCitation : String := "TzBfG § 9 Satz 1"

/-- Verdict from the six TzBfG § 9 Satz 1 elements, in the element order of manifest.json. -/
def evalVerdict (verlaengerungswunschTextform arbeitsplatzWirdBesetzt entsprechenderFreierArbeitsplatz
    mindestensGleichGeeignet keineArbeitszeitwuenscheAnderer keineDringendenBetrieblichenGruende : Bool) :
    StatutoryVerdict :=
  if verlaengerungswunschTextform then
    (if arbeitsplatzWirdBesetzt && entsprechenderFreierArbeitsplatz && mindestensGleichGeeignet
        && keineArbeitszeitwuenscheAnderer && keineDringendenBetrieblichenGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TzbfgS9.Export
