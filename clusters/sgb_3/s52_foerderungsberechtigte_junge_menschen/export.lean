import NormVM.DeonticCore

-- Public verified interface for the SGB III § 52 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb3S52.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_3_s52_foerderungsberechtigte_junge_menschen"
def statutoryCitation : String := "SGB III § 52 Abs. 1"

/-- Verdict from the three SGB III § 52 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (berufsvorbereitungErforderlich vollzeitschulpflichtErfuellt zielerreichungErwartet : Bool) :
    StatutoryVerdict :=
  if berufsvorbereitungErforderlich then
    (if vollzeitschulpflichtErfuellt && zielerreichungErwartet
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

end NormVM.Clusters.Sgb3S52.Export
