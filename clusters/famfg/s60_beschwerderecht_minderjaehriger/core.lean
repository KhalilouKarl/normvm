import NormVM.DeonticCore

-- FamFG § 60 (Beschwerderecht Minderjähriger): formal conditions of the single paragraph.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS60

open NormVM.DeonticCore

/-- Conditions of FamFG § 60 as Boolean facts about one person and one matter. -/
structure Section60Facts where
  /-- Trigger: ein Kind, für das die elterliche Sorge besteht, oder ein unter Vormundschaft stehender Mündel. -/
  minorOrWard : Bool
  /-- Satz 1 und Satz 2: Angelegenheit, die die Person betrifft, oder sonstige Angelegenheit mit Anhörungspflicht vor einer Entscheidung des Gerichts. -/
  matterInScope : Bool
  /-- Satz 3: die Person ist geschäftsunfähig (Ausnahme). -/
  geschaeftsunfaehig : Bool
  /-- Satz 3: bei Erlass der Entscheidung das 14. Lebensjahr vollendet (Ausnahme entfällt, wenn wahr). -/
  completed14Years : Bool
  deriving DecidableEq, Repr

/-- Silent when the trigger fails; Holds only when the matter is in scope and the Satz 3 exception
    is absent; otherwise Negated. -/
def section60Verdict (f : Section60Facts) : StatutoryVerdict :=
  if f.minorOrWard then
    (if f.matterInScope && !f.geschaeftsunfaehig && f.completed14Years
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No child with parental custody and no ward: § 60 is not engaged. -/
def factsSilent : Section60Facts :=
  { minorOrWard := false, matterInScope := false, geschaeftsunfaehig := false,
    completed14Years := false }

/-- Minor in scope, not geschäftsunfähig, over 14: all conditions met. -/
def factsHolds : Section60Facts :=
  { minorOrWard := true, matterInScope := true, geschaeftsunfaehig := false,
    completed14Years := true }

/-- Same as factsHolds, but the person is geschäftsunfähig (exception applies). -/
def factsIncapable : Section60Facts :=
  { minorOrWard := true, matterInScope := true, geschaeftsunfaehig := true,
    completed14Years := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section60Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section60Verdict factsIncapable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section60Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the same minor with the 14th year not completed (exception applies) is Negated,
    while with the 14th year completed it is Holds. Only completed14Years differs. -/
theorem boundary_witness :
    section60Verdict factsHolds = StatutoryVerdict.holds ∧
    section60Verdict
      { minorOrWard := true, matterInScope := true, geschaeftsunfaehig := false,
        completed14Years := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition and the absence of the Satz 3 exception. -/
theorem holds_requires_all_elements (f : Section60Facts)
    (h : section60Verdict f = StatutoryVerdict.holds) :
    f.minorOrWard = true ∧ f.matterInScope = true ∧
    f.geschaeftsunfaehig = false ∧ f.completed14Years = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_minor_or_ward (f : Section60Facts)
    (h : section60Verdict f = StatutoryVerdict.silent) :
    f.minorOrWard = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS60
