import NormVM.DeonticCore

-- Public verified interface for the MuSchG § 3 Abs. 1 Schutzfrist vor der Entbindung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.MuschgS3Schutzfristen.Export

open NormVM.DeonticCore

def clusterId : String := "muschg_2018_s3_schutzfristen"
def statutoryCitation : String := "MuSchG § 3 Abs. 1 Satz 1"

/-- Verdict from the scope flag, the calendar days until the expected birth and the consent flag, in the same order as core.lean. -/
def evalVerdict (pregnantEmployee : Bool) (daysUntilExpectedBirth : Int) (consentToWork : Bool) :
    StatutoryVerdict :=
  if pregnantEmployee then
    (if decide (0 ≤ daysUntilExpectedBirth) && decide (daysUntilExpectedBirth ≤ 42) && !consentToWork
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 21 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 21 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 21 false = StatutoryVerdict.silent := by
  decide

theorem export_boundary_holds :
    evalVerdict true 42 false = StatutoryVerdict.holds := by
  decide

theorem export_boundary_negated :
    evalVerdict true 43 false = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.MuschgS3Schutzfristen.Export
