import NormVM.DeonticCore

-- Public verified interface for the SGG § 99 Abs. 1 cluster (Klageänderung).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS99.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s99"
def statutoryCitation : String := "SGG § 99 Abs. 1"

/-- Verdict from the three SGG § 99 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (klageaenderungVorliegt einwilligungDerBeteiligten sachdienlichkeitBejaht : Bool) :
    StatutoryVerdict :=
  if klageaenderungVorliegt then
    (if einwilligungDerBeteiligten || sachdienlichkeitBejaht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS99.Export
