import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 11b Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS11b.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s11b"
def statutoryCitation : String := "TierSchG § 11b Abs. 1"

/-- Verdict from the four § 11b Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (breedingOrModification nr1BodilyDefect nr2OffspringDefect
    scientificPurposeException : Bool) : StatutoryVerdict :=
  if breedingOrModification then
    (if (nr1BodilyDefect || nr2OffspringDefect) && !scientificPurposeException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS11b.Export
