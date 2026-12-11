import NormVM.DeonticCore

-- Public verified interface for the StPO § 467 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS467.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s467_kosten_notwendige_auslagen_freispruch"
def statutoryCitation : String := "StPO § 467 Abs. 3 Satz 1"

/-- Verdict from the three elements, in the same order as the manifest elements. -/
def evalVerdict (selbstanzeige tatVorgetaeuscht klageVeranlasst : Bool) : StatutoryVerdict :=
  if klageVeranlasst then
    (if selbstanzeige && tatVorgetaeuscht then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS467.Export
