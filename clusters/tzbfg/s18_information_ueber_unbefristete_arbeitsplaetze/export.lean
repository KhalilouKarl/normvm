import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 18 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS18.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s18_information_ueber_unbefristete_arbeitsplaetze"
def statutoryCitation : String := "TzBfG § 18 Abs. 2"

/-- Verdict from the three TzBfG § 18 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (wunschInTextformAngezeigt arbeitsverhaeltnisLaengerSechsMonate vorherigeAnzeigeZwoelfMonate : Bool) :
    StatutoryVerdict :=
  if wunschInTextformAngezeigt then
    (if arbeitsverhaeltnisLaengerSechsMonate && !vorherigeAnzeigeZwoelfMonate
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

end NormVM.Clusters.TzbfgS18.Export
