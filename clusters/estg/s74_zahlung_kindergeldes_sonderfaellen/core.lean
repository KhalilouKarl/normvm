import NormVM.DeonticCore

-- EStG § 74 Abs. 1 (Auszahlung des festgesetzten Kindergeldes an das Kind): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS74

open NormVM.DeonticCore

/-- Conditions of EStG § 74 Abs. 1 Satz 1 and Satz 2 as Boolean facts. -/
structure Section74Facts where
  /-- Trigger: für das Kind ist Kindergeld nach § 66 Abs. 1 festgesetzt. -/
  kindergeldFestgesetzt : Bool
  /-- Satz 1: der Kindergeldberechtigte kommt seiner Unterhaltspflicht nicht nach. -/
  unterhaltNichtErfuellt : Bool
  /-- Satz 2: mangels Leistungsfähigkeit nicht unterhaltspflichtig, oder nur Unterhalt in geringerer Höhe als das Kindergeld zu leisten. -/
  mangelsLeistungsfaehigkeitOderGeringer : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Kindergeld is fixed for the child;
    Holds when the trigger holds and at least one of the two conditions holds;
    otherwise Negated. -/
def section74Verdict (f : Section74Facts) : StatutoryVerdict :=
  if f.kindergeldFestgesetzt then
    (if f.unterhaltNichtErfuellt || f.mangelsLeistungsfaehigkeitOderGeringer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Kindergeld fixed for the child: § 74 Abs. 1 is not engaged. -/
def factsSilent : Section74Facts :=
  { kindergeldFestgesetzt := false, unterhaltNichtErfuellt := false,
    mangelsLeistungsfaehigkeitOderGeringer := false }

/-- Kindergeld fixed, Satz 1 condition met (maintenance not provided), Satz 2 case absent. -/
def factsHolds : Section74Facts :=
  { kindergeldFestgesetzt := true, unterhaltNichtErfuellt := true,
    mangelsLeistungsfaehigkeitOderGeringer := false }

/-- Kindergeld fixed, Satz 1 condition absent, Satz 2 case present (Holds through Satz 2). -/
def factsHoldsSatz2 : Section74Facts :=
  { kindergeldFestgesetzt := true, unterhaltNichtErfuellt := false,
    mangelsLeistungsfaehigkeitOderGeringer := true }

/-- Kindergeld fixed, neither condition met. -/
def factsNegated : Section74Facts :=
  { kindergeldFestgesetzt := true, unterhaltNichtErfuellt := false,
    mangelsLeistungsfaehigkeitOderGeringer := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section74Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section74Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section74Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Second Holds witness, reached only through the Satz 2 case. -/
theorem holds_satz2_witness : section74Verdict factsHoldsSatz2 = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 1 condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section74Verdict factsHolds = StatutoryVerdict.holds ∧
    section74Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two conditions. -/
theorem holds_requires_trigger_and_condition (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.holds) :
    f.kindergeldFestgesetzt = true ∧
    (f.unterhaltNichtErfuellt = true ∨ f.mangelsLeistungsfaehigkeitOderGeringer = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Kindergeld is fixed for the child. -/
theorem silent_requires_no_trigger (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.silent) :
    f.kindergeldFestgesetzt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS74
