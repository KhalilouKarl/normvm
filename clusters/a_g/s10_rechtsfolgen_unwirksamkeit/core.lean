import NormVM.DeonticCore

-- AÜG § 10 Abs. 2 (Schadensersatz bei Unwirksamkeit des Vertrags nach § 9).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AGS10

open NormVM.DeonticCore

/-- The three conditions of § 10 Abs. 2 as Boolean facts about one case. -/
structure Section10Facts where
  /-- Im Fall der Unwirksamkeit seines Vertrags mit dem Verleiher nach § 9 (trigger). -/
  contractInvalid : Bool
  /-- Schaden, den er dadurch erleidet, daß er auf die Gültigkeit des Vertrags vertraut. -/
  relianceDamage : Bool
  /-- Der Leiharbeitnehmer kannte den Grund der Unwirksamkeit (exclusion). -/
  knewGround : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict for § 10 Abs. 2.
    Silent when no invalidity is present; Holds when reliance damage is present
    and the worker did not know the ground; otherwise Negated. -/
def section10Verdict (f : Section10Facts) : StatutoryVerdict :=
  if f.contractInvalid then
    (if f.relianceDamage && !f.knewGround
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No invalidity at all: § 10 Abs. 2 is not engaged. -/
def factsSilent : Section10Facts :=
  { contractInvalid := false, relianceDamage := false, knewGround := false }

/-- Invalidity and reliance damage, but the worker knew the ground. -/
def factsKnown : Section10Facts :=
  { contractInvalid := true, relianceDamage := true, knewGround := true }

/-- Invalidity, reliance damage, and no knowledge of the ground. -/
def factsClaim : Section10Facts :=
  { contractInvalid := true, relianceDamage := true, knewGround := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the worker knew the ground of invalidity. -/
theorem negated_witness : section10Verdict factsKnown = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: invalidity, reliance damage, no knowledge of the ground. -/
theorem holds_witness : section10Verdict factsClaim = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two vectors differ only in `knewGround`, with different verdicts. -/
theorem boundary_witness :
    section10Verdict factsClaim = StatutoryVerdict.holds ∧
    section10Verdict factsKnown = StatutoryVerdict.negated ∧
    factsClaim.contractInvalid = factsKnown.contractInvalid ∧
    factsClaim.relianceDamage = factsKnown.relianceDamage ∧
    factsClaim.knewGround = false ∧ factsKnown.knewGround = true := by
  decide

/-- Holds forces the trigger, the reliance damage, and the absence of knowledge. -/
theorem holds_requires_all_elements (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.holds) :
    f.contractInvalid = true ∧ f.relianceDamage = true ∧ f.knewGround = false := by
  cases f with
  | mk c r k =>
    cases c <;> cases r <;> cases k <;> revert h <;> decide

/-- Silent is reached only when no invalidity is present. -/
theorem silent_requires_no_trigger (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.silent) :
    f.contractInvalid = false := by
  cases f with
  | mk c r k =>
    cases c <;> cases r <;> cases k <;> revert h <;> decide

end NormVM.Clusters.AGS10
