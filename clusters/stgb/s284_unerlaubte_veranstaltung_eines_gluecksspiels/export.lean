import NormVM.DeonticCore

-- Public verified interface for the StGB § 284 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS284.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s284_unerlaubte_veranstaltung_eines_gluecksspiels"
def statutoryCitation : String := "StGB § 284 Abs. 1"

/-- Verdict from the three § 284 Abs. 1 conditions, in the same order as core.lean. -/
def evalVerdict (glucksspielHandlung oeffentlich ohneErlaubnis : Bool) : StatutoryVerdict :=
  if glucksspielHandlung then
    (if oeffentlich && ohneErlaubnis then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS284.Export
