import NormVM.DeonticCore

-- Public verified interface for the JGG § 27 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS27.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s27_voraussetzungen"
def statutoryCitation : String := "JGG § 27"

/-- Verdict from the three JGG § 27 elements, in the same order as core.lean. -/
def evalVerdict (jugendlicherStraftat ermittlungenErschoepft schaedlicheNeigungenUnsicher : Bool) :
    StatutoryVerdict :=
  if jugendlicherStraftat then
    (if ermittlungenErschoepft && schaedlicheNeigungenUnsicher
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

end NormVM.Clusters.JggS27.Export
