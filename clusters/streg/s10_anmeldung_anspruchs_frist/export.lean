import NormVM.DeonticCore

-- Public verified interface for the StrEG § 10 Abs. 1 cluster (Anmeldung des Anspruchs, Frist).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StregS10.Export

open NormVM.DeonticCore

def clusterId : String := "streg_s10_anmeldung_anspruchs_frist"
def statutoryCitation : String := "StrEG § 10 Abs. 1"

/-- Verdict from the three StrEG § 10 Abs. 1 elements, in the same order as core.lean.
    Silent when the trigger is absent; Holds when the claim is excluded (not filed within the period
    and culpably so); otherwise Negated. -/
def evalVerdict (entschaedigungspflichtFestgestellt innerhalbFristGeltendGemacht schuldhaftVersaeumt : Bool) :
    StatutoryVerdict :=
  if entschaedigungspflichtFestgestellt then
    (if (!innerhalbFristGeltendGemacht) && schuldhaftVersaeumt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StregS10.Export
