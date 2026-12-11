import NormVM.DeonticCore

-- StPO § 153a Abs. 1 Satz 1 (Absehen von der Verfolgung unter Auflagen und Weisungen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS153a

open NormVM.DeonticCore

/-- The five elements of StPO § 153a Abs. 1 Satz 1 as Boolean facts. -/
structure Facts where
  /-- E1 (trigger): bei einem Vergehen. -/
  isVergehen : Bool
  /-- E2: Zustimmung des für die Eröffnung des Hauptverfahrens zuständigen Gerichts. -/
  courtConsent : Bool
  /-- E3: Zustimmung des Beschuldigten. -/
  accusedConsent : Bool
  /-- E4: Auflagen und Weisungen sind geeignet, das öffentliche Interesse an der Strafverfolgung zu beseitigen. -/
  suitablePublicInterest : Bool
  /-- E5: die Schwere der Schuld steht nicht entgegen. -/
  guiltNotOpposed : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the offence is not a Vergehen;
    Holds only when all four conditions hold; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if f.isVergehen then
    (if f.courtConsent && f.accusedConsent && f.suitablePublicInterest && f.guiltNotOpposed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Vergehen: § 153a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Facts :=
  { isVergehen := false, courtConsent := false, accusedConsent := false,
    suitablePublicInterest := false, guiltNotOpposed := false }

/-- Vergehen, but the court has not consented (E2 fails). -/
def factsNoCourtConsent : Facts :=
  { isVergehen := true, courtConsent := false, accusedConsent := true,
    suitablePublicInterest := true, guiltNotOpposed := true }

/-- Vergehen with all conditions satisfied. -/
def factsAct : Facts :=
  { isVergehen := true, courtConsent := true, accusedConsent := true,
    suitablePublicInterest := true, guiltNotOpposed := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: one missing condition on a Vergehen. -/
theorem negated_witness : verdict factsNoCourtConsent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions on a Vergehen. -/
theorem holds_witness : verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the court consent (E2) changes Holds to Negated. -/
theorem boundary_witness :
    factsNoCourtConsent.courtConsent = false ∧ factsAct.courtConsent = true ∧
    verdict factsNoCourtConsent = StatutoryVerdict.negated ∧
    verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Holds forces every element, including the Vergehen trigger. -/
theorem holds_requires_all_elements (f : Facts)
    (h : verdict f = StatutoryVerdict.holds) :
    f.isVergehen = true ∧ f.courtConsent = true ∧ f.accusedConsent = true ∧
    f.suitablePublicInterest = true ∧ f.guiltNotOpposed = true := by
  cases f with
  | mk v c a s g =>
    cases v <;> cases c <;> cases a <;> cases s <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the trigger (Vergehen) is absent. -/
theorem silent_requires_not_vergehen (f : Facts)
    (h : verdict f = StatutoryVerdict.silent) :
    f.isVergehen = false := by
  cases f with
  | mk v c a s g =>
    cases v <;> cases c <;> cases a <;> cases s <;> cases g <;> revert h <;> decide

end NormVM.Clusters.StpoS153a
