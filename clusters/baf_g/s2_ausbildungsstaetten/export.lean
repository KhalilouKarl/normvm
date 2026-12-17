import NormVM.DeonticCore

-- Public verified interface for the BAföG § 2 Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BafGS2.Export

open NormVM.DeonticCore

def clusterId : String := "baf_g_s2_ausbildungsstaetten"
def statutoryCitation : String := "BAföG § 2 Abs. 5 Satz 1"

/-- Verdict from the three elements of § 2 Abs. 5 Satz 1, in the same order as core.lean. -/
def evalVerdict (ausbildungsabschnitt mindestensEinHalbjahr vollArbeitskraft : Bool) :
    StatutoryVerdict :=
  if ausbildungsabschnitt then
    (if mindestensEinHalbjahr && vollArbeitskraft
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

end NormVM.Clusters.BafGS2.Export
