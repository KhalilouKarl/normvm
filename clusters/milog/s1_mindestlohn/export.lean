import NormVM.DeonticCore

-- Public verified interface for the MiLoG § 1 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.MilogS1.Export

open NormVM.DeonticCore

def clusterId : String := "milog_s1_mindestlohn"
def statutoryCitation : String := "MiLoG § 1 Abs. 3 Satz 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (entsendeUeberlassungsrecht : Bool) (branchenlohnCents : Int) (mindestlohnCents : Int) :
    StatutoryVerdict :=
  if entsendeUeberlassungsrecht then
    (if decide ((branchenlohnCents - mindestlohnCents) ≥ 0) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 0 0 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 1 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.MilogS1.Export
