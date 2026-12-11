import NormVM.DeonticCore

-- ArbGG § 72a Abs. 2 Satz 1 (Nichtzulassungsbeschwerde: Einlegung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS72a

open NormVM.DeonticCore

/-- The trigger and three filing conditions of ArbGG § 72a Abs. 2 Satz 1 as Boolean facts. -/
structure Section72aFacts where
  /-- E1 (trigger): Beschwerde gegen die Nichtzulassung der Revision durch das Landesarbeitsgericht. -/
  nichtzulassungBeschwerde : Bool
  /-- E2: bei dem Bundesarbeitsgericht eingelegt. -/
  beiBag : Bool
  /-- E3: schriftlich eingelegt. -/
  schriftlich : Bool
  /-- E4: innerhalb der Notfrist von einem Monat nach Zustellung des Urteils. -/
  fristgerecht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appeal against non-admission is present;
    Holds only when all four elements hold; otherwise Negated. -/
def section72aVerdict (f : Section72aFacts) : StatutoryVerdict :=
  if f.nichtzulassungBeschwerde then
    (if f.beiBag && f.schriftlich && f.fristgerecht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal against non-admission: § 72a Abs. 2 is not engaged. -/
def factsSilent : Section72aFacts :=
  { nichtzulassungBeschwerde := false, beiBag := false, schriftlich := false,
    fristgerecht := false }

/-- Appeal filed with the Landesarbeitsgericht instead of the Bundesarbeitsgericht (E2 fails). -/
def factsWrongCourt : Section72aFacts :=
  { nichtzulassungBeschwerde := true, beiBag := false, schriftlich := true,
    fristgerecht := true }

/-- Appeal filed with the Bundesarbeitsgericht, in writing, within the one-month period (4 of 4). -/
def factsFiled : Section72aFacts :=
  { nichtzulassungBeschwerde := true, beiBag := true, schriftlich := true,
    fristgerecht := true }

/-- Same filing as factsFiled, but outside the one-month period (only E4 differs). -/
def factsLate : Section72aFacts :=
  { nichtzulassungBeschwerde := true, beiBag := true, schriftlich := true,
    fristgerecht := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section72aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a filing with the wrong court. -/
theorem negated_witness : section72aVerdict factsWrongCourt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a timely written filing with the Bundesarbeitsgericht. -/
theorem holds_witness : section72aVerdict factsFiled = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the one-month period: factsFiled and factsLate differ only in E4,
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    section72aVerdict factsFiled = StatutoryVerdict.holds ∧
    section72aVerdict factsLate = StatutoryVerdict.negated ∧
    factsFiled.beiBag = factsLate.beiBag ∧
    factsFiled.schriftlich = factsLate.schriftlich ∧
    factsFiled.nichtzulassungBeschwerde = factsLate.nichtzulassungBeschwerde ∧
    factsFiled.fristgerecht = true ∧ factsLate.fristgerecht = false := by
  decide

/-- Holds forces every § 72a element, including the trigger. -/
theorem holds_requires_all_elements (f : Section72aFacts)
    (h : section72aVerdict f = StatutoryVerdict.holds) :
    f.nichtzulassungBeschwerde = true ∧ f.beiBag = true ∧
    f.schriftlich = true ∧ f.fristgerecht = true := by
  cases f with
  | mk n b s t =>
    cases n <;> cases b <;> cases s <;> cases t <;> revert h <;> decide

/-- Silent is reached only when no appeal against non-admission is present. -/
theorem silent_requires_no_appeal (f : Section72aFacts)
    (h : section72aVerdict f = StatutoryVerdict.silent) :
    f.nichtzulassungBeschwerde = false := by
  cases f with
  | mk n b s t =>
    cases n <;> cases b <;> cases s <;> cases t <;> revert h <;> decide

end NormVM.Clusters.ArbggS72a
