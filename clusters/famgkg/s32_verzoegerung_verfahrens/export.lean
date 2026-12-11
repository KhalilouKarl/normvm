import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 32 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS32.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s32_verzoegerung_verfahrens"
def statutoryCitation : String := "FamGKG § 32"

/-- Verdict from the three FamGKG § 32 elements, in the same order as core.lean. -/
def evalVerdict (verzoegerungDurchVerschulden selbstaendigeFamilienstreitsache nichtFall335Zpo : Bool) :
    StatutoryVerdict :=
  if verzoegerungDurchVerschulden then
    (if selbstaendigeFamilienstreitsache && nichtFall335Zpo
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

end NormVM.Clusters.FamgkgS32.Export
