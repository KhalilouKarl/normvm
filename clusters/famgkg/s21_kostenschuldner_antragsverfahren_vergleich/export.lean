import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 21 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS21.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s21_kostenschuldner_antragsverfahren_vergleich"
def statutoryCitation : String := "FamGKG § 21 Abs. 1 Satz 1 und Satz 2"

/-- Verdict from the three FamGKG § 21 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (nurDurchAntragEingeleitet verfahrenBeantragt ausnahmeNr1Bis4 : Bool) :
    StatutoryVerdict :=
  if nurDurchAntragEingeleitet then
    (if verfahrenBeantragt && !ausnahmeNr1Bis4
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamgkgS21.Export
