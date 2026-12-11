import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 26 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS26.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s26_mehrere_kostenschuldner"
def statutoryCitation : String := "FamGKG § 26 Abs. 4"

/-- Verdict from the four FamGKG § 26 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (haftungNach24Nr2 kostenImVergleichUebernommen vergleichVomGerichtVorgeschlagen
    kostenregelungEntsprichtKostenentscheidung : Bool) : StatutoryVerdict :=
  if haftungNach24Nr2 then
    (if kostenImVergleichUebernommen && vergleichVomGerichtVorgeschlagen
        && kostenregelungEntsprichtKostenentscheidung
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

end NormVM.Clusters.FamgkgS26.Export
