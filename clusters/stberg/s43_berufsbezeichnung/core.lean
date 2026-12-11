import NormVM.DeonticCore

-- StBerG § 43 Abs. 2 Satz 2 (Zusätze im beruflichen Verkehr): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS43

open NormVM.DeonticCore

/-- Conditions of StBerG § 43 Abs. 2 Satz 2 as Boolean facts about one use of a designation. -/
structure Section43Facts where
  /-- Trigger: die Verwendung erfolgt im beruflichen Verkehr. -/
  professionalDealings : Bool
  /-- Andere Zusätze werden verwendet. -/
  otherAddition : Bool
  /-- Der Hinweis auf eine ehemalige Beamteneigenschaft erfolgt. -/
  formerCivilServantReference : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the use is not in professional dealings;
    Holds when the use is in professional dealings and at least one listed addition
    or reference is present; otherwise Negated. -/
def section43Verdict (f : Section43Facts) : StatutoryVerdict :=
  if f.professionalDealings then
    (if f.otherAddition || f.formerCivilServantReference
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not in professional dealings: Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section43Facts :=
  { professionalDealings := false, otherAddition := false,
    formerCivilServantReference := false }

/-- In professional dealings, with another addition used (one listed item present). -/
def factsHoldsOther : Section43Facts :=
  { professionalDealings := true, otherAddition := true,
    formerCivilServantReference := false }

/-- In professional dealings, with only the former civil servant reference present. -/
def factsHoldsFormer : Section43Facts :=
  { professionalDealings := true, otherAddition := false,
    formerCivilServantReference := true }

/-- In professional dealings, with neither listed item present. -/
def factsNegated : Section43Facts :=
  { professionalDealings := true, otherAddition := false,
    formerCivilServantReference := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43Verdict factsHoldsOther = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the other-addition element from present to absent turns
    Holds into Negated (the former reference is absent in both vectors). -/
theorem boundary_witness :
    section43Verdict factsHoldsOther = StatutoryVerdict.holds ∧
    section43Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two listed items. -/
theorem holds_requires_trigger_and_item (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.holds) :
    f.professionalDealings = true ∧
    (f.otherAddition = true ∨ f.formerCivilServantReference = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the use is not in professional dealings. -/
theorem silent_requires_no_professional_dealings (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.silent) :
    f.professionalDealings = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS43
