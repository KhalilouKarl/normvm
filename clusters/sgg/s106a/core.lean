import NormVM.DeonticCore

-- SGG § 106a Abs. 3 (Zurückweisung verspäteten Vorbringens): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS106a

open NormVM.DeonticCore

/-- The five condition elements of SGG § 106a Abs. 3 as Boolean facts about one case. -/
structure Sgg106aFacts where
  /-- Trigger: Erklärungen oder Beweismittel werden erst nach Ablauf einer nach Abs. 1 und 2 gesetzten Frist vorgebracht. -/
  verspaetetVorgebracht : Bool
  /-- Nr. 1: Zulassung würde nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern. -/
  verzoegertErledigung : Bool
  /-- Nr. 2: Der Beteiligte entschuldigt die Verspätung nicht genügend. -/
  verspaetungNichtEntschuldigt : Bool
  /-- Nr. 3: Der Beteiligte ist über die Folgen einer Fristversäumung belehrt worden. -/
  belehrtUeberFolgen : Bool
  /-- Ausnahme zu Satz 1: Sachverhalt mit geringem Aufwand auch ohne Mitwirkung des Beteiligten ermittelbar. -/
  geringerAufwandOhneMitwirkung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all Abs. 3 conditions hold
    and the exception does not apply; otherwise Negated. -/
def sgg106aVerdict (f : Sgg106aFacts) : StatutoryVerdict :=
  if f.verspaetetVorgebracht then
    (if f.verzoegertErledigung && f.verspaetungNichtEntschuldigt && f.belehrtUeberFolgen
        && !f.geringerAufwandOhneMitwirkung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late submission: the rule is not engaged. -/
def factsSilent : Sgg106aFacts :=
  { verspaetetVorgebracht := false, verzoegertErledigung := false,
    verspaetungNichtEntschuldigt := false, belehrtUeberFolgen := false,
    geringerAufwandOhneMitwirkung := false }

/-- Late submission, but none of the Abs. 3 conditions is met. -/
def factsNegated : Sgg106aFacts :=
  { verspaetetVorgebracht := true, verzoegertErledigung := false,
    verspaetungNichtEntschuldigt := false, belehrtUeberFolgen := false,
    geringerAufwandOhneMitwirkung := false }

/-- Late submission, all Abs. 3 conditions met, exception not applicable. -/
def factsHolds : Sgg106aFacts :=
  { verspaetetVorgebracht := true, verzoegertErledigung := true,
    verspaetungNichtEntschuldigt := true, belehrtUeberFolgen := true,
    geringerAufwandOhneMitwirkung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg106aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : sgg106aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : sgg106aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting only the exception element to true flips Holds to Negated. -/
theorem boundary_witness :
    sgg106aVerdict factsHolds = StatutoryVerdict.holds ∧
    sgg106aVerdict { factsHolds with geringerAufwandOhneMitwirkung := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every Abs. 3 condition element and the absence of the exception. -/
theorem holds_requires_all_elements (f : Sgg106aFacts)
    (h : sgg106aVerdict f = StatutoryVerdict.holds) :
    f.verspaetetVorgebracht = true ∧ f.verzoegertErledigung = true ∧
    f.verspaetungNichtEntschuldigt = true ∧ f.belehrtUeberFolgen = true ∧
    f.geringerAufwandOhneMitwirkung = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.SggS106a
