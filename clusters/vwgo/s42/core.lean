import NormVM.DeonticCore

-- VwGO § 42 Abs. 2 (Klagebefugnis): formal gate for Anfechtungs- and Verpflichtungsklage.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS42

open NormVM.DeonticCore

/-- The three conditions of VwGO § 42 Abs. 2 as Boolean facts about one action. -/
structure Section42Facts where
  /-- Trigger: the Klage is directed at a Verwaltungsakt or its Ablehnung or Unterlassung (Abs. 1 type). -/
  concernsAdministrativeAct : Bool
  /-- Exception: gesetzlich ist etwas anderes bestimmt (Abs. 2, Halbsatz 1). -/
  otherStatutoryRuleApplies : Bool
  /-- Gate: der Kläger macht geltend, in seinen Rechten verletzt zu sein (Abs. 2, Halbsatz 2). -/
  assertsRightsViolation : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 42 Abs. 2 verdict. Silent when the action is not a Klage against an
    Verwaltungsakt; Holds when the gate is passed (statutory exception, or asserted
    Rechtsverletzung); otherwise Negated. -/
def vwgoS42Verdict (f : Section42Facts) : StatutoryVerdict :=
  if f.concernsAdministrativeAct then
    (if f.otherStatutoryRuleApplies || f.assertsRightsViolation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not engaged: no Klage against an Verwaltungsakt. -/
def factsSilent : Section42Facts :=
  { concernsAdministrativeAct := false, otherStatutoryRuleApplies := false,
    assertsRightsViolation := false }

/-- Engaged, no exception, no asserted Rechtsverletzung. -/
def factsNoClaim : Section42Facts :=
  { concernsAdministrativeAct := true, otherStatutoryRuleApplies := false,
    assertsRightsViolation := false }

/-- Engaged, the plaintiff asserts a Rechtsverletzung and no exception applies. -/
def factsClaim : Section42Facts :=
  { concernsAdministrativeAct := true, otherStatutoryRuleApplies := false,
    assertsRightsViolation := true }

/-- Engaged, an other statutory rule applies and no Rechtsverletzung is asserted. -/
def factsExceptionNoClaim : Section42Facts :=
  { concernsAdministrativeAct := true, otherStatutoryRuleApplies := true,
    assertsRightsViolation := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : vwgoS42Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Klage against an Verwaltungsakt without any asserted Rechtsverletzung. -/
theorem negated_witness : vwgoS42Verdict factsNoClaim = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a Klage with asserted Rechtsverletzung. -/
theorem holds_witness : vwgoS42Verdict factsClaim = StatutoryVerdict.holds := by
  decide

/-- Boundary transitions: flipping the asserted Rechtsverletzung (one element) turns Negated
    into Holds; flipping the statutory exception (one element) does the same. -/
theorem boundary_witness :
    vwgoS42Verdict factsNoClaim = StatutoryVerdict.negated ∧
    vwgoS42Verdict factsClaim = StatutoryVerdict.holds ∧
    vwgoS42Verdict factsExceptionNoClaim = StatutoryVerdict.holds ∧
    factsClaim.assertsRightsViolation = true ∧
    factsNoClaim.assertsRightsViolation = false := by
  decide

/-- Holds forces the engagement trigger and the gate (exception or asserted Rechtsverletzung). -/
theorem holds_requires_engagement_and_gate (f : Section42Facts)
    (h : vwgoS42Verdict f = StatutoryVerdict.holds) :
    f.concernsAdministrativeAct = true ∧
    (f.otherStatutoryRuleApplies = true ∨ f.assertsRightsViolation = true) := by
  cases f with
  | mk c o a =>
    cases c <;> cases o <;> cases a <;> revert h <;> decide

/-- Silent is reached only when the action is not a Klage against an Verwaltungsakt. -/
theorem silent_requires_no_act (f : Section42Facts)
    (h : vwgoS42Verdict f = StatutoryVerdict.silent) :
    f.concernsAdministrativeAct = false := by
  cases f with
  | mk c o a =>
    cases c <;> cases o <;> cases a <;> revert h <;> decide

end NormVM.Clusters.VwgoS42
