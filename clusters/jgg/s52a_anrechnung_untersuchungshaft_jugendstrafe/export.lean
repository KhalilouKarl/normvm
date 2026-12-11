import NormVM.DeonticCore

-- Public verified interface for the JGG § 52a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS52a.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s52a_anrechnung_untersuchungshaft_jugendstrafe"
def statutoryCitation : String := "JGG § 52a Abs. 1"

/-- Verdict from the three JGG § 52a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (freiheitsentziehungErlitten ausAnlassVerfahrenstat anrechnungNichtGerechtfertigt : Bool) :
    StatutoryVerdict :=
  if freiheitsentziehungErlitten then
    (if ausAnlassVerfahrenstat && !anrechnungNichtGerechtfertigt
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

end NormVM.Clusters.JggS52a.Export
