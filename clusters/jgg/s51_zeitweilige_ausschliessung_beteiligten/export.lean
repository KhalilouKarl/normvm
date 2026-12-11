import NormVM.DeonticCore

-- Public verified interface for the JGG § 51 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS51.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s51_zeitweilige_ausschliessung_beteiligten"
def statutoryCitation : String := "JGG § 51 Abs. 2 Satz 1"

/-- Verdict from the six JGG § 51 Abs. 2 Satz 1 elements, in the same order as core.lean.
    Silent when the person is not a parent or legal guardian of the accused; Holds when at least one
    of Nr. 1 to 5 applies; otherwise Negated. -/
def evalVerdict (erziehungsberechtigtOderVertreter nr1Nachteile nr2Beteiligung nr3Gefaehrdung
    nr4Wahrheit nr5Lebensbereich : Bool) : StatutoryVerdict :=
  if erziehungsberechtigtOderVertreter then
    (if nr1Nachteile || nr2Beteiligung || nr3Gefaehrdung || nr4Wahrheit || nr5Lebensbereich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JggS51.Export
