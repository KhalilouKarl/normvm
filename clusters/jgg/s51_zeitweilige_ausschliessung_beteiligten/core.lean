import NormVM.DeonticCore

-- JGG § 51 Abs. 2 Satz 1 (zeitweilige Ausschließung von Erziehungsberechtigten und gesetzlichen Vertretern):
-- formal condition test for the exclusion rule. Scientific research artifact.
-- Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS51

open NormVM.DeonticCore

/-- The six condition elements of JGG § 51 Abs. 2 Satz 1 as Boolean facts about one case. -/
structure Jgg51Facts where
  /-- Trigger: die Person ist Erziehungsberechtigte oder gesetzliche Vertreterin bzw. gesetzlicher
      Vertreter des Angeklagten. -/
  erziehungsberechtigtOderVertreter : Bool
  /-- Nr. 1: erhebliche erzieherische Nachteile drohen (erschwerte künftige Zusammenarbeit mit der
      Jugendgerichtshilfe). -/
  nr1Nachteile : Bool
  /-- Nr. 2: verdächtig, an der Verfehlung beteiligt zu sein, oder wegen einer Beteiligung verurteilt. -/
  nr2Beteiligung : Bool
  /-- Nr. 3: Gefährdung von Leben, Leib oder Freiheit, oder sonstige erhebliche Beeinträchtigung des Wohls. -/
  nr3Gefaehrdung : Bool
  /-- Nr. 4: Beeinträchtigung der Ermittlung der Wahrheit durch die Anwesenheit zu befürchten. -/
  nr4Wahrheit : Bool
  /-- Nr. 5: Umstände aus dem persönlichen Lebensbereich, deren Erörterung in Anwesenheit schutzwürdige
      Interessen verletzen würde, ohne dass das Interesse der Erziehungsberechtigten am Erörtern überwiegt. -/
  nr5Lebensbereich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the trigger holds and at least
    one of Nr. 1 to 5 holds; otherwise Negated. -/
def jgg51Verdict (f : Jgg51Facts) : StatutoryVerdict :=
  if f.erziehungsberechtigtOderVertreter then
    (if f.nr1Nachteile || f.nr2Beteiligung || f.nr3Gefaehrdung || f.nr4Wahrheit || f.nr5Lebensbereich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No parent or legal guardian affected: the rule is not engaged. -/
def factsSilent : Jgg51Facts :=
  { erziehungsberechtigtOderVertreter := false, nr1Nachteile := false, nr2Beteiligung := false,
    nr3Gefaehrdung := false, nr4Wahrheit := false, nr5Lebensbereich := false }

/-- Parent affected, but none of Nr. 1 to 5 applies. -/
def factsNoGround : Jgg51Facts :=
  { erziehungsberechtigtOderVertreter := true, nr1Nachteile := false, nr2Beteiligung := false,
    nr3Gefaehrdung := false, nr4Wahrheit := false, nr5Lebensbereich := false }

/-- Parent affected, Nr. 1 applies (the only ground). -/
def factsHolds : Jgg51Facts :=
  { erziehungsberechtigtOderVertreter := true, nr1Nachteile := true, nr2Beteiligung := false,
    nr3Gefaehrdung := false, nr4Wahrheit := false, nr5Lebensbereich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg51Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: parent affected, no ground of Nr. 1 to 5. -/
theorem negated_witness : jgg51Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: parent affected and Nr. 1 applies. -/
theorem holds_witness : jgg51Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only Nr. 1 from true to false flips Holds to Negated. -/
theorem boundary_witness :
    jgg51Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg51Verdict { factsHolds with nr1Nachteile := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the grounds Nr. 1 to 5. -/
theorem holds_requires_trigger_and_ground (f : Jgg51Facts)
    (h : jgg51Verdict f = StatutoryVerdict.holds) :
    f.erziehungsberechtigtOderVertreter = true ∧
    (f.nr1Nachteile = true ∨ f.nr2Beteiligung = true ∨ f.nr3Gefaehrdung = true ∨
     f.nr4Wahrheit = true ∨ f.nr5Lebensbereich = true) := by
  cases f with
  | mk t a b c d e =>
    cases t <;> cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.JggS51
