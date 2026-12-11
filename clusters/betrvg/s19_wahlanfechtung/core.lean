import NormVM.DeonticCore

-- BetrVG § 19 Abs. 1 (Wahlanfechtung): formal definition of the operative rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS19

open NormVM.DeonticCore

/-- The three conditions of BetrVG § 19 Abs. 1 as Boolean facts about one election. -/
structure Section19Facts where
  /-- E1: Verstoß gegen wesentliche Vorschriften über Wahlrecht, Wählbarkeit oder Wahlverfahren. -/
  wesentlicherVerstoss : Bool
  /-- E2: eine Berichtigung ist nicht erfolgt. -/
  keineBerichtigung : Bool
  /-- E3: der Verstoß konnte das Wahlergebnis ändern oder beeinflussen (Gegenstück zur Ausnahme "es sei denn"). -/
  ergebnisBeeinflussbar : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 19 Abs. 1 conditions that hold (0 to 3). -/
def Section19Facts.satisfiedCount (f : Section19Facts) : Nat :=
  cond f.wesentlicherVerstoss 1 0 + cond f.keineBerichtigung 1 0 + cond f.ergebnisBeeinflussbar 1 0

/-- Three-valued § 19 Abs. 1 verdict. Silent when no material violation is present;
    Holds only when no correction took place and the violation could affect the result;
    otherwise Negated. -/
def section19Verdict (f : Section19Facts) : StatutoryVerdict :=
  if f.wesentlicherVerstoss then
    (if f.keineBerichtigung && f.ergebnisBeeinflussbar
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No material violation: § 19 Abs. 1 is not engaged. -/
def factsSilent : Section19Facts :=
  { wesentlicherVerstoss := false, keineBerichtigung := true, ergebnisBeeinflussbar := true }

/-- Violation present, no correction, result could be affected (3 of 3). -/
def factsAnfechtbar : Section19Facts :=
  { wesentlicherVerstoss := true, keineBerichtigung := true, ergebnisBeeinflussbar := true }

/-- Violation present, correction made, result could be affected (2 of 3). -/
def factsBerichtigt : Section19Facts :=
  { wesentlicherVerstoss := true, keineBerichtigung := false, ergebnisBeeinflussbar := true }

/-- Violation present, no correction, but the result could not have been changed or influenced (2 of 3). -/
def factsUnbeeinflusst : Section19Facts :=
  { wesentlicherVerstoss := true, keineBerichtigung := true, ergebnisBeeinflussbar := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section19Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a correction took place before the contest. -/
theorem negated_witness : section19Verdict factsBerichtigt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: uncorrected material violation that could affect the result. -/
theorem holds_witness : section19Verdict factsAnfechtbar = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the result-affecting element turns Holds into Negated,
    and the count drops by exactly one. -/
theorem boundary_witness :
    factsAnfechtbar.satisfiedCount = 3 ∧ factsUnbeeinflusst.satisfiedCount = 2 ∧
    section19Verdict factsAnfechtbar = StatutoryVerdict.holds ∧
    section19Verdict factsUnbeeinflusst = StatutoryVerdict.negated ∧
    factsUnbeeinflusst.satisfiedCount + 1 = factsAnfechtbar.satisfiedCount := by
  decide

/-- Holds forces every § 19 Abs. 1 condition, including the result-affecting one. -/
theorem holds_requires_all_elements (f : Section19Facts)
    (h : section19Verdict f = StatutoryVerdict.holds) :
    f.wesentlicherVerstoss = true ∧ f.keineBerichtigung = true ∧
    f.ergebnisBeeinflussbar = true := by
  cases f with
  | mk v k e =>
    cases v <;> cases k <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no material violation is present. -/
theorem silent_requires_no_violation (f : Section19Facts)
    (h : section19Verdict f = StatutoryVerdict.silent) :
    f.wesentlicherVerstoss = false := by
  cases f with
  | mk v k e =>
    cases v <;> cases k <;> cases e <;> revert h <;> decide

end NormVM.Clusters.BetrvgS19
