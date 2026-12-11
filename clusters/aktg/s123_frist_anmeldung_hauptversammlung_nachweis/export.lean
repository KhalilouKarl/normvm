import NormVM.DeonticCore

-- Public verified interface for the AktG § 123 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS123.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s123_frist_anmeldung_hauptversammlung_nachweis"
def statutoryCitation : String := "AktG § 123 Abs. 2"

/-- Verdict from the three § 123 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (satzungRegistrationRequired atNotifiedAddress : Bool)
    (daysBeforeMeeting : Int) : StatutoryVerdict :=
  if satzungRegistrationRequired then
    (if atNotifiedAddress && decide (6 ≤ daysBeforeMeeting)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 6 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 5 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS123.Export
