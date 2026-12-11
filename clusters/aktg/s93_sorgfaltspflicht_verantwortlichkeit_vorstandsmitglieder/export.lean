import NormVM.DeonticCore

-- Public verified interface for the AktG § 93 Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS93.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s93_sorgfaltspflicht_verantwortlichkeit_vorstandsmitglieder"
def statutoryCitation : String := "AktG § 93 Abs. 1 Satz 2"

/-- Verdict from the four § 93 Abs. 1 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (unternehmerischeEntscheidung vernuenftigAngenommen angemesseneInformation
    wohlDerGesellschaft : Bool) : StatutoryVerdict :=
  if unternehmerischeEntscheidung then
    (if vernuenftigAngenommen && angemesseneInformation && wohlDerGesellschaft
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS93.Export
