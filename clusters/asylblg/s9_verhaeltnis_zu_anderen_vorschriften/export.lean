import NormVM.DeonticCore

-- Public verified interface for the AsylbLG § 9 Abs. 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AsylblgS9.Export

open NormVM.DeonticCore

def clusterId : String := "asylblg_s9_verhaeltnis_zu_anderen_vorschriften"
def statutoryCitation : String := "AsylbLG § 9 Abs. 3 Satz 2"

/-- Verdict from the three AsylbLG § 9 Abs. 3 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (verlangenLeistungsbehoerde leistungsberechtigterKategorie identitaetspruefungErforderlich : Bool) :
    StatutoryVerdict :=
  if verlangenLeistungsbehoerde then
    (if leistungsberechtigterKategorie && identitaetspruefungErforderlich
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

end NormVM.Clusters.AsylblgS9.Export
