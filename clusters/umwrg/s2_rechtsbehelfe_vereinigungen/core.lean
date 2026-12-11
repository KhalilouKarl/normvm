import NormVM.DeonticCore

-- UmwRG § 2 Absatz 1 Satz 1 (Rechtsbehelfe von Vereinigungen): formal condition set.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.UmwrgS2

open NormVM.DeonticCore

/-- The five modelled conditions of UmwRG § 2 Absatz 1 Satz 1 as Boolean facts about one appeal. -/
structure Umwrg2Facts where
  /-- E1: nach § 3 anerkannte Vereinigung. -/
  recognizedPar3 : Bool
  /-- E2: Rechtsbehelf gegen eine Entscheidung nach § 1 Absatz 1 Satz 1 oder deren Unterlassen. -/
  decisionOrOmission : Bool
  /-- E3: Geltendmachung, dass die Entscheidung Rechtsvorschriften widerspricht (Nummer 1). -/
  claimsConflictLaw : Bool
  /-- E4: Geltendmachung der Berührung im Aufgabenbereich (Nummer 2). -/
  claimsAffectedTaskArea : Bool
  /-- E5: Beteiligungsberechtigung im Verfahren nach § 1 Absatz 1 Satz 1 (Nummer 3 Buchstabe a). -/
  participationRightPar1 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E2 fails; Holds only when all five elements hold; otherwise Negated. -/
def umwrg2Verdict (f : Umwrg2Facts) : StatutoryVerdict :=
  if f.decisionOrOmission then
    (if f.recognizedPar3 && f.decisionOrOmission && f.claimsConflictLaw
        && f.claimsAffectedTaskArea && f.participationRightPar1
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No decision or omission under § 1 Absatz 1 Satz 1 is challenged: § 2 Absatz 1 is not engaged. -/
def factsSilent : Umwrg2Facts :=
  { recognizedPar3 := false, decisionOrOmission := false, claimsConflictLaw := false,
    claimsAffectedTaskArea := false, participationRightPar1 := false }

/-- A decision is challenged, but no element beyond the trigger holds. -/
def factsNoConditions : Umwrg2Facts :=
  { recognizedPar3 := false, decisionOrOmission := true, claimsConflictLaw := false,
    claimsAffectedTaskArea := false, participationRightPar1 := false }

/-- All five conditions hold for a recognized association. -/
def factsFull : Umwrg2Facts :=
  { recognizedPar3 := true, decisionOrOmission := true, claimsConflictLaw := true,
    claimsAffectedTaskArea := true, participationRightPar1 := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : umwrg2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the same appeal without the recognition under § 3. -/
theorem negated_witness :
    umwrg2Verdict { factsFull with recognizedPar3 := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : umwrg2Verdict factsFull = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nummer 1 claim (E3) moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    umwrg2Verdict factsFull = StatutoryVerdict.holds ∧
    umwrg2Verdict { factsFull with claimsConflictLaw := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every modelled element, including the trigger. -/
theorem holds_requires_all_elements (f : Umwrg2Facts)
    (h : umwrg2Verdict f = StatutoryVerdict.holds) :
    f.recognizedPar3 = true ∧ f.decisionOrOmission = true ∧
    f.claimsConflictLaw = true ∧ f.claimsAffectedTaskArea = true ∧
    f.participationRightPar1 = true := by
  cases f with
  | mk r d c a p =>
    cases r <;> cases d <;> cases c <;> cases a <;> cases p <;> revert h <;> decide

/-- Silent is reached only when the trigger (E2) is absent. -/
theorem silent_requires_no_decision (f : Umwrg2Facts)
    (h : umwrg2Verdict f = StatutoryVerdict.silent) :
    f.decisionOrOmission = false := by
  cases f with
  | mk r d c a p =>
    cases r <;> cases d <;> cases c <;> cases a <;> cases p <;> revert h <;> decide

end NormVM.Clusters.UmwrgS2
