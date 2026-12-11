import NormVM.DeonticCore

-- BGB § 286 Abs. 1 (Verzug des Schuldners durch Mahnung): formal definition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS286

open NormVM.DeonticCore

/-- The three conditions of BGB § 286 Abs. 1 as Boolean facts about one case. -/
structure Abs1Facts where
  /-- E1: Mahnung des Gläubigers (Satz 1) oder gleichgestelltes Ereignis (Satz 2). -/
  mahnungErfolgt : Bool
  /-- E2: die Mahnung erfolgt nach Eintritt der Fälligkeit. -/
  mahnungNachFaelligkeit : Bool
  /-- E3: der Schuldner leistet auf die Mahnung nicht. -/
  leistungUnterbleibt : Bool
  deriving DecidableEq, Repr

/-- Three-valued Abs. 1 verdict. Silent when no reminder (E1) is present;
    Holds only when E1, E2 and E3 all hold; otherwise Negated. -/
def abs1Verdict (f : Abs1Facts) : StatutoryVerdict :=
  if f.mahnungErfolgt then
    (if f.mahnungNachFaelligkeit && f.leistungUnterbleibt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No reminder at all: Abs. 1 is not engaged. -/
def factsSilent : Abs1Facts :=
  { mahnungErfolgt := false, mahnungNachFaelligkeit := false, leistungUnterbleibt := false }

/-- Reminder issued before the due date, debtor does not pay: E1 and E3 hold, E2 fails. -/
def factsEarlyReminder : Abs1Facts :=
  { mahnungErfolgt := true, mahnungNachFaelligkeit := false, leistungUnterbleibt := true }

/-- Reminder after the due date, debtor does not pay: all three elements hold. -/
def factsAct : Abs1Facts :=
  { mahnungErfolgt := true, mahnungNachFaelligkeit := true, leistungUnterbleibt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : abs1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a reminder sent before the due date does not bring the debtor into default. -/
theorem negated_witness : abs1Verdict factsEarlyReminder = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a reminder after the due date, followed by non-performance. -/
theorem holds_witness : abs1Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two cases differ only in E2 (timing of the reminder);
    flipping E2 from false to true flips Negated to Holds. -/
theorem boundary_witness :
    factsEarlyReminder.mahnungErfolgt = factsAct.mahnungErfolgt ∧
    factsEarlyReminder.leistungUnterbleibt = factsAct.leistungUnterbleibt ∧
    factsEarlyReminder.mahnungNachFaelligkeit = false ∧
    factsAct.mahnungNachFaelligkeit = true ∧
    abs1Verdict factsEarlyReminder = StatutoryVerdict.negated ∧
    abs1Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Holds forces every Abs. 1 element. -/
theorem holds_requires_all_elements (f : Abs1Facts)
    (h : abs1Verdict f = StatutoryVerdict.holds) :
    f.mahnungErfolgt = true ∧ f.mahnungNachFaelligkeit = true ∧
    f.leistungUnterbleibt = true := by
  cases f with
  | mk m n l =>
    cases m <;> cases n <;> cases l <;> revert h <;> decide

/-- Silent is reached only when no reminder is present. -/
theorem silent_requires_no_reminder (f : Abs1Facts)
    (h : abs1Verdict f = StatutoryVerdict.silent) :
    f.mahnungErfolgt = false := by
  cases f with
  | mk m n l =>
    cases m <;> cases n <;> cases l <;> revert h <;> decide

end NormVM.Clusters.BgbS286
