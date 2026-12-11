import NormVM.DeonticCore

-- TzBfG § 17 Satz 1 (Klagefrist bei befristetem Arbeitsvertrag): formal definition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS17

open NormVM.DeonticCore

/-- The three conditions of TzBfG § 17 Satz 1 as Boolean facts about one case. -/
structure S17Facts where
  /-- E1: der Arbeitnehmer macht geltend, dass die Befristung rechtsunwirksam ist. -/
  geltendMachen : Bool
  /-- E2: Klage beim Arbeitsgericht auf Feststellung, dass das Arbeitsverhältnis nicht beendet ist. -/
  feststellungsklage : Bool
  /-- E3: die Klage ist innerhalb von drei Wochen nach dem vereinbarten Ende erhoben. -/
  klageInnerhalbDreiWochen : Bool
  deriving DecidableEq, Repr

/-- Number of the three conditions that hold (0 to 3). -/
def S17Facts.satisfiedCount (f : S17Facts) : Nat :=
  cond f.geltendMachen 1 0 + cond f.feststellungsklage 1 0 + cond f.klageInnerhalbDreiWochen 1 0

/-- Three-valued verdict. Silent when nothing is asserted; Holds only when
    the action was filed and within the period; otherwise Negated. -/
def s17Verdict (f : S17Facts) : StatutoryVerdict :=
  if f.geltendMachen then
    (if f.feststellungsklage && f.klageInnerhalbDreiWochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No assertion of ineffectiveness: § 17 Satz 1 is not engaged. -/
def factsSilent : S17Facts :=
  { geltendMachen := false, feststellungsklage := false, klageInnerhalbDreiWochen := false }

/-- Assertion made and action filed, but outside the three-week period (2 of 3). -/
def factsLate : S17Facts :=
  { geltendMachen := true, feststellungsklage := true, klageInnerhalbDreiWochen := false }

/-- Assertion made, action filed within the three-week period (3 of 3). -/
def factsAct : S17Facts :=
  { geltendMachen := true, feststellungsklage := true, klageInnerhalbDreiWochen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : s17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the action is filed after the three-week period. -/
theorem negated_witness : s17Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: the action is filed within the three-week period. -/
theorem holds_witness : s17Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the timing element from false to true
    (2 of 3 versus 3 of 3 conditions) flips Negated to Holds. -/
theorem boundary_witness :
    factsLate.satisfiedCount = 2 ∧ factsAct.satisfiedCount = 3 ∧
    s17Verdict factsLate = StatutoryVerdict.negated ∧
    s17Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsLate.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of § 17 Satz 1. -/
theorem holds_requires_all_elements (f : S17Facts)
    (h : s17Verdict f = StatutoryVerdict.holds) :
    f.geltendMachen = true ∧ f.feststellungsklage = true ∧
    f.klageInnerhalbDreiWochen = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no ineffectiveness is asserted. -/
theorem silent_requires_no_assertion (f : S17Facts)
    (h : s17Verdict f = StatutoryVerdict.silent) :
    f.geltendMachen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TzbfgS17
