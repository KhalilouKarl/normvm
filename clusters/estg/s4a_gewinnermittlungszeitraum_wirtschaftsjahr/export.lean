import NormVM.DeonticCore

-- Public verified interface for the EStG § 4a Abs. 1 Satz 2 Nr. 2 (zweiter Satz) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS4a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s4a_gewinnermittlungszeitraum_wirtschaftsjahr"
def statutoryCitation : String := "EStG § 4a Abs. 1 Satz 2 Nr. 2"

/-- Verdict from the three § 4a elements, in the same order as core.lean. -/
def evalVerdict (umstellungWirtschaftsjahr firmaImHandelsregister einvernehmenFinanzamt : Bool) :
    StatutoryVerdict :=
  if umstellungWirtschaftsjahr then
    (if firmaImHandelsregister && einvernehmenFinanzamt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS4a.Export
