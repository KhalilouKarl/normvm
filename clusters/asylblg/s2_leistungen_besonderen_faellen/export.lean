import NormVM.DeonticCore

-- Public verified interface for the AsylbLG § 2 Absatz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AsylblgS2.Export

open NormVM.DeonticCore

def clusterId : String := "asylblg_s2_leistungen_besonderen_faellen"
def statutoryCitation : String := "AsylbLG § 2 Absatz 1"

/-- Verdict from the four elements, in the same order as the manifest. -/
def evalVerdict (leistungsberechtigt aufenthalt36Monate ohneWesentlicheUnterbrechung
    aufenthaltRechtsmissbraeuchlichBeeinflusst : Bool) : StatutoryVerdict :=
  if aufenthalt36Monate then
    (if leistungsberechtigt && aufenthalt36Monate && ohneWesentlicheUnterbrechung
        && !aufenthaltRechtsmissbraeuchlichBeeinflusst
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AsylblgS2.Export
