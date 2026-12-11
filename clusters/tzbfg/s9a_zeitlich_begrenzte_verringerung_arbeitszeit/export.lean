import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 9a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS9a.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s9a_zeitlich_begrenzte_verringerung_arbeitszeit"
def statutoryCitation : String := "TzBfG § 9a Abs. 1 Satz 1 bis 3"

/-- Verdict from the TzBfG § 9a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (verlangenGestellt arbeitsverhaeltnisLaengerSechsMonate zeitraumEinBisFuenfJahre : Bool)
    (arbeitnehmerzahlUeber45 : Int) : StatutoryVerdict :=
  if verlangenGestellt then
    (if arbeitsverhaeltnisLaengerSechsMonate && zeitraumEinBisFuenfJahre && decide (arbeitnehmerzahlUeber45 > 45)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true 100 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true 100 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true 100 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TzbfgS9a.Export
