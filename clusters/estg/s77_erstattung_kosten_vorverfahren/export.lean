import NormVM.DeonticCore

-- Public verified interface for the EStG § 77 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS77.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s77_erstattung_kosten_vorverfahren"
def statutoryCitation : String := "EStG § 77 Abs. 1"

/-- Verdict from the three § 77 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (einspruchErfolgOderUnbeachtlicherVerfahrensfehler aufwendungenNotwendig
    durchVerschuldenEntstanden : Bool) : StatutoryVerdict :=
  if einspruchErfolgOderUnbeachtlicherVerfahrensfehler then
    (if aufwendungenNotwendig && !durchVerschuldenEntstanden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS77.Export
