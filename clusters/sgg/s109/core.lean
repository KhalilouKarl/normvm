import NormVM.DeonticCore

-- SGG § 109 Abs. 1 Satz 1: hearing of a specific doctor on application.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS109

open NormVM.DeonticCore

/-- The three elements of SGG § 109 Abs. 1 Satz 1 as Boolean facts about one application. -/
structure Sgg109Facts where
  /-- E1: Auf Antrag. -/
  aufAntrag : Bool
  /-- E2: Antragsteller gehört zu einer der im Satz 1 genannten Personengruppen. -/
  antragstellerKreis : Bool
  /-- E3: Der Antrag bezeichnet einen bestimmten Arzt. -/
  antragBenenntArzt : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 109 Abs. 1 verdict. Silent when there is no application;
    Holds only when all three elements hold; otherwise Negated. -/
def sgg109Verdict (f : Sgg109Facts) : StatutoryVerdict :=
  if f.aufAntrag then
    (if f.antragstellerKreis && f.antragBenenntArzt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application: § 109 Abs. 1 is not engaged. -/
def factsSilent : Sgg109Facts :=
  { aufAntrag := false, antragstellerKreis := false, antragBenenntArzt := false }

/-- Application by a person from the listed group, but without a named doctor (2 of 3). -/
def factsNegated : Sgg109Facts :=
  { aufAntrag := true, antragstellerKreis := true, antragBenenntArzt := false }

/-- Application by a person from the listed group that designates a specific doctor (3 of 3). -/
def factsHolds : Sgg109Facts :=
  { aufAntrag := true, antragstellerKreis := true, antragBenenntArzt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg109Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: flipping only the doctor element turns Holds into Negated. -/
theorem negated_witness : sgg109Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : sgg109Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two witnesses differ in exactly one element (the named doctor),
    and that single difference moves the verdict from Negated to Holds. -/
theorem boundary_witness :
    factsHolds = { factsNegated with antragBenenntArzt := true } ∧
    sgg109Verdict factsNegated = StatutoryVerdict.negated ∧
    sgg109Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 109 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Sgg109Facts)
    (h : sgg109Verdict f = StatutoryVerdict.holds) :
    f.aufAntrag = true ∧ f.antragstellerKreis = true ∧ f.antragBenenntArzt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when there is no application. -/
theorem silent_requires_no_application (f : Sgg109Facts)
    (h : sgg109Verdict f = StatutoryVerdict.silent) :
    f.aufAntrag = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SggS109
