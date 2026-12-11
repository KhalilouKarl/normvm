import NormVM.DeonticCore

-- Public verified interface for the FStrG § 17 Abs. 2 cluster (vorläufige Anordnung).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FstrgS17.Export

open NormVM.DeonticCore

def clusterId : String := "fstrg_s17_erfordernis_planfeststellung_vorlaeufige_anordnung"
def statutoryCitation : String := "FStrG § 17 Abs. 2"

/-- Verdict from the four § 17 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (verfahrenEingeleitet gemeindeAngehoert oeffentlichesInteresse interessenGewahrt : Bool) :
    StatutoryVerdict :=
  if verfahrenEingeleitet then
    (if gemeindeAngehoert && oeffentlichesInteresse && interessenGewahrt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FstrgS17.Export
