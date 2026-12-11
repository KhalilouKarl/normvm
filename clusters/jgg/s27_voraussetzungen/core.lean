import NormVM.DeonticCore

-- JGG § 27 (Voraussetzungen der Aussetzung der Jugendstrafe-Entscheidung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS27

open NormVM.DeonticCore

/-- The three condition elements of JGG § 27 as Boolean facts about one case. -/
structure Jgg27Facts where
  /-- Trigger: die Straftat ist eine Straftat eines Jugendlichen. -/
  jugendlicherStraftat : Bool
  /-- Nach Erschöpfung der Ermittlungsmöglichkeiten. -/
  ermittlungenErschoepft : Bool
  /-- Nicht mit Sicherheit beurteilbar, ob schädliche Neigungen von einem Umfang hervorgetreten sind,
      daß eine Jugendstrafe erforderlich ist. -/
  schaedlicheNeigungenUnsicher : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def jgg27Verdict (f : Jgg27Facts) : StatutoryVerdict :=
  if f.jugendlicherStraftat then
    (if f.ermittlungenErschoepft && f.schaedlicheNeigungenUnsicher
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a juvenile offence: the rule is not engaged. -/
def factsSilent : Jgg27Facts :=
  { jugendlicherStraftat := false, ermittlungenErschoepft := false,
    schaedlicheNeigungenUnsicher := false }

/-- Juvenile offence, but the investigation possibilities are not exhausted. -/
def factsNotExhausted : Jgg27Facts :=
  { jugendlicherStraftat := true, ermittlungenErschoepft := false,
    schaedlicheNeigungenUnsicher := true }

/-- Juvenile offence, investigations exhausted, uncertainty remains: all conditions met. -/
def factsHolds : Jgg27Facts :=
  { jugendlicherStraftat := true, ermittlungenErschoepft := true,
    schaedlicheNeigungenUnsicher := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg27Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: investigations not exhausted. -/
theorem negated_witness : jgg27Verdict factsNotExhausted = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : jgg27Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the exhaustion element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    jgg27Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg27Verdict { factsHolds with ermittlungenErschoepft := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Jgg27Facts)
    (h : jgg27Verdict f = StatutoryVerdict.holds) :
    f.jugendlicherStraftat = true ∧ f.ermittlungenErschoepft = true ∧
    f.schaedlicheNeigungenUnsicher = true := by
  cases f with
  | mk j e s =>
    cases j <;> cases e <;> cases s <;> revert h <;> decide

end NormVM.Clusters.JggS27
