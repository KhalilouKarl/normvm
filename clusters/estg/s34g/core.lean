import NormVM.DeonticCore

-- EStG § 34g Abs. 1 Satz 1 Nr. 2 (Zuwendungen an Vereine ohne Parteicharakter): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS34g

open NormVM.DeonticCore

/-- Conditions of EStG § 34g Abs. 1 Satz 1 Nr. 2 as Boolean facts about one donation. -/
structure Section34gFacts where
  /-- Trigger: Zuwendungen an einen Verein ohne Parteicharakter werden geleistet. -/
  zuwendungAnVereinOhneParteicharakter : Bool
  /-- Satz 1 Nr. 2 Buchst. a: der Zweck des Vereins ist ausschließlich auf Wahlteilnahme gerichtet. -/
  vereinAusschliesslichWahlzweck : Bool
  /-- Satz 1 Nr. 2 Buchst. b: Mandat errungen oder Teilnahme an der nächsten Wahl angezeigt. -/
  vereinMandatOderWahlanzeige : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no donation to such an association is made;
    Holds only when both alternatives a) and b) of Satz 1 Nr. 2 hold;
    otherwise Negated. -/
def section34gVerdict (f : Section34gFacts) : StatutoryVerdict :=
  if f.zuwendungAnVereinOhneParteicharakter then
    (if f.vereinAusschliesslichWahlzweck && f.vereinMandatOderWahlanzeige
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No donation to an association without party character: § 34g Abs. 1 is not engaged. -/
def factsSilent : Section34gFacts :=
  { zuwendungAnVereinOhneParteicharakter := false, vereinAusschliesslichWahlzweck := false,
    vereinMandatOderWahlanzeige := false }

/-- Donation to such an association, both Buchst. a) and b) met. -/
def factsHolds : Section34gFacts :=
  { zuwendungAnVereinOhneParteicharakter := true, vereinAusschliesslichWahlzweck := true,
    vereinMandatOderWahlanzeige := true }

/-- Same as factsHolds, but the association's purpose is not exclusively electoral (Buchst. a) fails). -/
def factsNoExclusivePurpose : Section34gFacts :=
  { zuwendungAnVereinOhneParteicharakter := true, vereinAusschliesslichWahlzweck := false,
    vereinMandatOderWahlanzeige := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section34gVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section34gVerdict factsNoExclusivePurpose = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section34gVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Buchst. a) from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section34gVerdict factsHolds = StatutoryVerdict.holds ∧
    section34gVerdict factsNoExclusivePurpose = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both alternatives of Satz 1 Nr. 2. -/
theorem holds_requires_all_elements (f : Section34gFacts)
    (h : section34gVerdict f = StatutoryVerdict.holds) :
    f.zuwendungAnVereinOhneParteicharakter = true ∧
    f.vereinAusschliesslichWahlzweck = true ∧
    f.vereinMandatOderWahlanzeige = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no donation to such an association is made. -/
theorem silent_requires_no_donation (f : Section34gFacts)
    (h : section34gVerdict f = StatutoryVerdict.silent) :
    f.zuwendungAnVereinOhneParteicharakter = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS34g
