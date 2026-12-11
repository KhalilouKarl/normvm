import NormVM.DeonticCore

-- StGB § 73 Abs. 1 (Einziehung von Taterträgen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS73

open NormVM.DeonticCore

/-- The three conditions of § 73 Abs. 1 as Boolean facts about one acquisition. -/
structure Section73Facts where
  /-- E1: der Täter oder Teilnehmer hat etwas erlangt (trigger). -/
  acquiredSomething : Bool
  /-- E2: durch eine rechtswidrige Tat oder für sie erlangt. -/
  byUnlawfulAct : Bool
  /-- E3: erlangt durch den Täter oder Teilnehmer. -/
  actorPerpetratorOrParticipant : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 73 Abs. 1 verdict. Silent when nothing was acquired;
    Holds only when all three conditions hold; otherwise Negated. -/
def section73Verdict (f : Section73Facts) : StatutoryVerdict :=
  if f.acquiredSomething then
    (if f.byUnlawfulAct && f.actorPerpetratorOrParticipant
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Nothing acquired: § 73 is not engaged. -/
def factsSilent : Section73Facts :=
  { acquiredSomething := false, byUnlawfulAct := false, actorPerpetratorOrParticipant := false }

/-- Acquisition by the perpetrator, but not through or for an unlawful act (2 of 3). -/
def factsNoUnlawfulAct : Section73Facts :=
  { acquiredSomething := true, byUnlawfulAct := false, actorPerpetratorOrParticipant := true }

/-- Acquisition through an unlawful act by the perpetrator or participant (3 of 3). -/
def factsAct : Section73Facts :=
  { acquiredSomething := true, byUnlawfulAct := true, actorPerpetratorOrParticipant := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section73Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an acquisition not made through or for an unlawful act. -/
theorem negated_witness : section73Verdict factsNoUnlawfulAct = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: acquisition through an unlawful act by the perpetrator. -/
theorem holds_witness : section73Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied conditions: flipping only the
    unlawful-act condition turns Holds into Negated. -/
theorem boundary_witness :
    factsAct.byUnlawfulAct = true ∧ factsNoUnlawfulAct.byUnlawfulAct = false ∧
    factsAct.acquiredSomething = factsNoUnlawfulAct.acquiredSomething ∧
    factsAct.actorPerpetratorOrParticipant = factsNoUnlawfulAct.actorPerpetratorOrParticipant ∧
    section73Verdict factsAct = StatutoryVerdict.holds ∧
    section73Verdict factsNoUnlawfulAct = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 73 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section73Facts)
    (h : section73Verdict f = StatutoryVerdict.holds) :
    f.acquiredSomething = true ∧ f.byUnlawfulAct = true ∧
    f.actorPerpetratorOrParticipant = true := by
  cases f with
  | mk s u a =>
    cases s <;> cases u <;> cases a <;> revert h <;> decide

/-- Silent is reached only when nothing was acquired. -/
theorem silent_requires_no_acquisition (f : Section73Facts)
    (h : section73Verdict f = StatutoryVerdict.silent) :
    f.acquiredSomething = false := by
  cases f with
  | mk s u a =>
    cases s <;> cases u <;> cases a <;> revert h <;> decide

end NormVM.Clusters.StgbS73
