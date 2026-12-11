import NormVM.DeonticCore

-- BetrAVG § 9 Abs. 1 Satz 2 und 3 (Anmeldung bei unterbliebener Mitteilung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS9

open NormVM.DeonticCore

/-- Conditions of BetrAVG § 9 Abs. 1 Satz 2 und 3 as Boolean facts about one beneficiary. -/
structure Section9Facts where
  /-- Trigger: die Mitteilung nach Abs. 1 Satz 1 unterbleibt. -/
  mitteilungUnterblieben : Bool
  /-- Satz 2: die Anmeldung erfolgt spätestens ein Jahr nach dem Sicherungsfall. -/
  anmeldungInnerhalbEinesJahres : Bool
  /-- Satz 3: der Berechtigte war an der rechtzeitigen Anmeldung ohne sein Verschulden verhindert. -/
  verhindertOhneVerschulden : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the notification is given (trigger absent); Holds only when
    the trigger holds, the filing was not made within one year, and no excuse applies;
    otherwise Negated. -/
def section9Verdict (f : Section9Facts) : StatutoryVerdict :=
  if f.mitteilungUnterblieben then
    (if !f.anmeldungInnerhalbEinesJahres && !f.verhindertOhneVerschulden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Notification given: § 9 Abs. 1 Satz 2 is not engaged. -/
def factsSilent : Section9Facts :=
  { mitteilungUnterblieben := false, anmeldungInnerhalbEinesJahres := false,
    verhindertOhneVerschulden := false }

/-- Notification omitted, filing later than one year, no excuse: all conditions met. -/
def factsHolds : Section9Facts :=
  { mitteilungUnterblieben := true, anmeldungInnerhalbEinesJahres := false,
    verhindertOhneVerschulden := false }

/-- Same as factsHolds, but the filing was made within one year. -/
def factsTimely : Section9Facts :=
  { mitteilungUnterblieben := true, anmeldungInnerhalbEinesJahres := true,
    verhindertOhneVerschulden := false }

/-- Notification omitted, late filing, but the beneficiary was prevented without fault. -/
def factsExcused : Section9Facts :=
  { mitteilungUnterblieben := true, anmeldungInnerhalbEinesJahres := false,
    verhindertOhneVerschulden := true }

/-- Notification omitted, filing timely and excuse present. -/
def factsTimelyExcused : Section9Facts :=
  { mitteilungUnterblieben := true, anmeldungInnerhalbEinesJahres := true,
    verhindertOhneVerschulden := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section9Verdict factsTimelyExcused = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section9Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-year filing condition from absent to present turns
    Holds into Negated. -/
theorem boundary_witness :
    section9Verdict factsHolds = StatutoryVerdict.holds ∧
    section9Verdict factsTimely = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, a filing later than one year, and the absence of the excuse. -/
theorem holds_requires_all_elements (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.holds) :
    f.mitteilungUnterblieben = true ∧ f.anmeldungInnerhalbEinesJahres = false ∧
    f.verhindertOhneVerschulden = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the notification is given (trigger absent). -/
theorem silent_requires_trigger (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.silent) :
    f.mitteilungUnterblieben = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BetravgS9
