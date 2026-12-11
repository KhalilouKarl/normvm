import NormVM.DeonticCore

-- VwGO § 113 Abs. 1 Satz 1 (Aufhebung des rechtswidrigen Verwaltungsakts).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS113

open NormVM.DeonticCore

/-- The two conditions of § 113 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section113Facts where
  /-- E1: Der Verwaltungsakt ist rechtswidrig. -/
  rechtswidrig : Bool
  /-- E2: Der Kläger ist dadurch in seinen Rechten verletzt. -/
  klaegerInRechtenVerletzt : Bool
  deriving DecidableEq, Repr

/-- Number of the two § 113 Abs. 1 Satz 1 conditions that hold (0 to 2). -/
def Section113Facts.satisfiedCount (f : Section113Facts) : Nat :=
  cond f.rechtswidrig 1 0 + cond f.klaegerInRechtenVerletzt 1 0

/-- Three-valued verdict. Silent when the act is not unlawful (norm not engaged);
    Holds only when both conditions hold; otherwise Negated. -/
def section113Verdict (f : Section113Facts) : StatutoryVerdict :=
  if f.rechtswidrig then
    (if f.klaegerInRechtenVerletzt then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Lawful act: § 113 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section113Facts :=
  { rechtswidrig := false, klaegerInRechtenVerletzt := false }

/-- Unlawful act without injury to the plaintiff's rights. -/
def factsNoInjury : Section113Facts :=
  { rechtswidrig := true, klaegerInRechtenVerletzt := false }

/-- Unlawful act with injury to the plaintiff's rights. -/
def factsInjury : Section113Facts :=
  { rechtswidrig := true, klaegerInRechtenVerletzt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section113Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: unlawful, but the plaintiff is not injured. -/
theorem negated_witness : section113Verdict factsNoInjury = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: unlawful and the plaintiff is injured in their rights. -/
theorem holds_witness : section113Verdict factsInjury = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the injury element flips Negated to Holds. -/
theorem boundary_witness :
    factsNoInjury.satisfiedCount = 1 ∧ factsInjury.satisfiedCount = 2 ∧
    section113Verdict factsNoInjury = StatutoryVerdict.negated ∧
    section113Verdict factsInjury = StatutoryVerdict.holds ∧
    factsInjury.satisfiedCount = factsNoInjury.satisfiedCount + 1 := by
  decide

/-- Holds forces both conditions. -/
theorem holds_requires_all_elements (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.holds) :
    f.rechtswidrig = true ∧ f.klaegerInRechtenVerletzt = true := by
  cases f with
  | mk r k =>
    cases r <;> cases k <;> revert h <;> decide

/-- Silent is reached only when the act is not unlawful. -/
theorem silent_requires_lawful (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.silent) :
    f.rechtswidrig = false := by
  cases f with
  | mk r k =>
    cases r <;> cases k <;> revert h <;> decide

end NormVM.Clusters.VwgoS113
