import NormVM.DeonticCore

-- Public verified interface for the EnWG 2005 § 18 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Enwg2005S18.Export

open NormVM.DeonticCore

def clusterId : String := "enwg_2005_s18_allgemeine_anschlusspflicht"
def statutoryCitation : String := "EnWG 2005 § 18 Abs. 1 Satz 1"

/-- Verdict from the four EnWG 2005 § 18 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (allgemeineVersorgungGemeindegebiet niederspannungOderNiederdruck
    anschlussWirtschaftlichUnzumutbar ausnahmeNr2LGas : Bool) : StatutoryVerdict :=
  if allgemeineVersorgungGemeindegebiet then
    (if niederspannungOderNiederdruck && !anschlussWirtschaftlichUnzumutbar && !ausnahmeNr2LGas
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Enwg2005S18.Export
