import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 72a Nichtzulassungsbeschwerde cluster (Abs. 2 Satz 1).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS72a.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s72a_nichtzulassungsbeschwerde"
def statutoryCitation : String := "ArbGG § 72a Abs. 2 Satz 1"

/-- Verdict from the four § 72a elements, in the same order as core.lean. -/
def evalVerdict (nichtzulassungBeschwerde beiBag schriftlich fristgerecht : Bool) :
    StatutoryVerdict :=
  if nichtzulassungBeschwerde then
    (if beiBag && schriftlich && fristgerecht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS72a.Export
