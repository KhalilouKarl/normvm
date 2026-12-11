import NormVM.DeonticCore

-- Public verified interface for the ZPO § 520 Abs. 3 Berufungsbegründung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS520.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s520_berufungsbegruendung"
def statutoryCitation : String := "ZPO § 520 Abs. 3 Satz 1 und 2"

/-- Verdict from the five § 520 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (begruendungForm berufungsantraege rechtsverletzungUmstaende
    zweifelAnhaltspunkte neueMittelBezeichnet : Bool) : StatutoryVerdict :=
  if begruendungForm then
    (if berufungsantraege && rechtsverletzungUmstaende && zweifelAnhaltspunkte
        && neueMittelBezeichnet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS520.Export
