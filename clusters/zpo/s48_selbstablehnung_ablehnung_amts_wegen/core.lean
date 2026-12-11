import NormVM.DeonticCore

-- ZPO § 48 (Selbstablehnung; Ablehnung von Amts wegen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS48

open NormVM.DeonticCore

/-- Conditions of ZPO § 48 as Boolean facts about one court decision. -/
structure Section48Facts where
  /-- Trigger: ein Ablehnungsgesuch ist nicht angebracht. -/
  noRequestFiled : Bool
  /-- Ein Richter macht von einem Verhältnis Anzeige, das seine Ablehnung rechtfertigen könnte. -/
  reportsRelationship : Bool
  /-- Aus anderer Veranlassung entstehen Zweifel, ob ein Richter kraft Gesetzes ausgeschlossen sei. -/
  doubtsArise : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when a recusal motion was filed (§ 48 not engaged);
    Holds when one of the two alternative occasions is present;
    otherwise Negated. -/
def section48Verdict (f : Section48Facts) : StatutoryVerdict :=
  if f.noRequestFiled then
    (if f.reportsRelationship || f.doubtsArise then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- A recusal motion was filed: § 48 is not engaged. -/
def factsSilent : Section48Facts :=
  { noRequestFiled := false, reportsRelationship := false, doubtsArise := false }

/-- No motion filed, the judge reports a relationship (the first alternative). -/
def factsHolds : Section48Facts :=
  { noRequestFiled := true, reportsRelationship := true, doubtsArise := false }

/-- No motion filed, neither alternative present. -/
def factsNegated : Section48Facts :=
  { noRequestFiled := true, reportsRelationship := false, doubtsArise := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the reports-relationship alternative from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section48Verdict factsHolds = StatutoryVerdict.holds ∧
    section48Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternative occasions. -/
theorem holds_requires_trigger_and_alternative (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.holds) :
    f.noRequestFiled = true ∧
    (f.reportsRelationship = true ∨ f.doubtsArise = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when a recusal motion was filed. -/
theorem silent_requires_motion_filed (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.silent) :
    f.noRequestFiled = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS48
