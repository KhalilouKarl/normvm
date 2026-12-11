import NormVM.DeonticCore

-- Public verified interface for the BGB § 286 Abs. 1 Verzug cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS286.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s286_verzug_schuldners"
def statutoryCitation : String := "BGB § 286 Abs. 1"

/-- Verdict from the three Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (mahnungErfolgt mahnungNachFaelligkeit leistungUnterbleibt : Bool) :
    StatutoryVerdict :=
  if mahnungErfolgt then
    (if mahnungNachFaelligkeit && leistungUnterbleibt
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

end NormVM.Clusters.BgbS286.Export
