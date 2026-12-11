import NormVM.DeonticCore

-- FamFG § 84a Abs. 2 Satz 3 (Frist für die Änderung der Kostenentscheidung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS84a

open NormVM.DeonticCore

/-- Conditions of FamFG § 84a Abs. 2 Satz 3 as Boolean facts about one costs decision. -/
structure S84aFacts where
  /-- Trigger: die Kostenentscheidung soll geändert werden. -/
  kostenentscheidungGeaendert : Bool
  /-- Die Änderung der Wertfestsetzung hat Rechtskraft erlangt. -/
  wertfestsetzungRechtskraft : Bool
  /-- Die Änderung der Kostenentscheidung erfolgt innerhalb von sechs Monaten. -/
  innerhalbSechsMonaten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no change of the costs decision is sought;
    Holds only when the change follows Rechtskraft of the value change and falls within six months;
    otherwise Negated. -/
def s84aVerdict (f : S84aFacts) : StatutoryVerdict :=
  if f.kostenentscheidungGeaendert then
    (if f.wertfestsetzungRechtskraft && f.innerhalbSechsMonaten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No change of the costs decision: § 84a Abs. 2 Satz 3 is not engaged. -/
def factsSilent : S84aFacts :=
  { kostenentscheidungGeaendert := false, wertfestsetzungRechtskraft := false,
    innerhalbSechsMonaten := false }

/-- Change of the costs decision within six months after Rechtskraft of the value change. -/
def factsHolds : S84aFacts :=
  { kostenentscheidungGeaendert := true, wertfestsetzungRechtskraft := true,
    innerhalbSechsMonaten := true }

/-- Same as factsHolds, but the change falls outside the six-month period. -/
def factsOutsidePeriod : S84aFacts :=
  { kostenentscheidungGeaendert := true, wertfestsetzungRechtskraft := true,
    innerhalbSechsMonaten := false }

/-- Several conditions failing: no Rechtskraft of the value change and outside the period. -/
def factsMultiFail : S84aFacts :=
  { kostenentscheidungGeaendert := true, wertfestsetzungRechtskraft := false,
    innerhalbSechsMonaten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s84aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s84aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s84aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the six-month condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    s84aVerdict factsHolds = StatutoryVerdict.holds ∧
    s84aVerdict factsOutsidePeriod = StatutoryVerdict.negated := by
  decide

/-- Holds forces the change of the costs decision, Rechtskraft of the value change,
    and the six-month period. -/
theorem holds_requires_all_elements (f : S84aFacts)
    (h : s84aVerdict f = StatutoryVerdict.holds) :
    f.kostenentscheidungGeaendert = true ∧ f.wertfestsetzungRechtskraft = true ∧
    f.innerhalbSechsMonaten = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no change of the costs decision is sought. -/
theorem silent_requires_no_change (f : S84aFacts)
    (h : s84aVerdict f = StatutoryVerdict.silent) :
    f.kostenentscheidungGeaendert = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS84a
