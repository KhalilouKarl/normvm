import NormVM.DeonticCore

-- Public verified interface for the PBefG § 20 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PbefgS20.Export

open NormVM.DeonticCore

def clusterId : String := "pbefg_s20_einstweilige_erlaubnis"
def statutoryCitation : String := "PBefG § 20 Abs. 1 Satz 1"

/-- Verdict from the three PBefG § 20 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (verkehrsinteresseSofortig genehmigungsbehoerdeImBezirk voraussetzungen13Erfuellt : Bool) :
    StatutoryVerdict :=
  if verkehrsinteresseSofortig then
    (if genehmigungsbehoerdeImBezirk && voraussetzungen13Erfuellt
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

end NormVM.Clusters.PbefgS20.Export
