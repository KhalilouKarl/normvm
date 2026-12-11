import NormVM.DeonticCore

-- StrEG § 2 Abs. 1 (Entschädigung für andere Strafverfolgungsmaßnahmen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StregS2

open NormVM.DeonticCore

/-- The four condition elements of StrEG § 2 Abs. 1 as Boolean facts about one case. -/
structure StregS2Facts where
  /-- Trigger: Wer durch den Vollzug der Untersuchungshaft oder einer anderen Strafverfolgungsmaßnahme
      einen Schaden erlitten hat. -/
  schadenDurchVollzug : Bool
  /-- Alternative 1: die Person wird freigesprochen. -/
  freispruch : Bool
  /-- Alternative 2: das Verfahren gegen die Person wird eingestellt. -/
  verfahrenseinstellung : Bool
  /-- Alternative 3: das Gericht lehnt die Eröffnung des Hauptverfahrens gegen die Person ab. -/
  ablehnungHauptverfahren : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the damage is present and
    at least one of the three outcome alternatives holds; otherwise Negated. -/
def stregS2Verdict (f : StregS2Facts) : StatutoryVerdict :=
  if f.schadenDurchVollzug then
    (if f.freispruch || f.verfahrenseinstellung || f.ablehnungHauptverfahren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No damage through a prosecution measure: the rule is not engaged. -/
def factsSilent : StregS2Facts :=
  { schadenDurchVollzug := false, freispruch := false,
    verfahrenseinstellung := false, ablehnungHauptverfahren := false }

/-- Damage present, but none of the three outcome alternatives holds. -/
def factsNegated : StregS2Facts :=
  { schadenDurchVollzug := true, freispruch := false,
    verfahrenseinstellung := false, ablehnungHauptverfahren := false }

/-- Damage present and acquittal: the requirement holds. -/
def factsHolds : StregS2Facts :=
  { schadenDurchVollzug := true, freispruch := true,
    verfahrenseinstellung := false, ablehnungHauptverfahren := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : stregS2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: damage present, no outcome alternative. -/
theorem negated_witness : stregS2Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: damage present and acquittal. -/
theorem holds_witness : stregS2Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the acquittal element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    stregS2Verdict factsHolds = StatutoryVerdict.holds ∧
    stregS2Verdict { factsHolds with freispruch := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger element and at least one outcome alternative. -/
theorem holds_requires_trigger_and_outcome (f : StregS2Facts)
    (h : stregS2Verdict f = StatutoryVerdict.holds) :
    f.schadenDurchVollzug = true ∧
    (f.freispruch || f.verfahrenseinstellung || f.ablehnungHauptverfahren) = true := by
  cases f with
  | mk s a b c =>
    cases s <;> cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StregS2
