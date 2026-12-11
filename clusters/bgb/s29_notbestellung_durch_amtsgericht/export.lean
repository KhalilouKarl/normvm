import NormVM.DeonticCore

-- Public verified interface for the BGB § 29 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS29.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s29_notbestellung_durch_amtsgericht"
def statutoryCitation : String := "BGB § 29"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (vorstandFehlt : Bool) (dringenderFall : Bool) (antragBeteiligter : Bool) :
    StatutoryVerdict :=
  if vorstandFehlt then
    (if (dringenderFall && antragBeteiligter) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS29.Export
