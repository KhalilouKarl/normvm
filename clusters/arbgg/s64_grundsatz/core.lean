import NormVM.DeonticCore

-- ArbGG § 64 Abs. 2 (Zulässigkeit der Berufung gegen Urteile der Arbeitsgerichte).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS64

open NormVM.DeonticCore

/-- Elements of ArbGG § 64 Abs. 2 as facts about one appeal. -/
structure Section64Facts where
  /-- Trigger: Berufung gegen ein Urteil des Arbeitsgerichts. -/
  appealAgainstJudgment : Bool
  /-- Buchst. a: in dem Urteil des Arbeitsgerichts zugelassen. -/
  admittedInJudgment : Bool
  /-- Buchst. b: Wert des Beschwerdegegenstandes in Euro-Cent. -/
  amountCents : Int
  /-- Buchst. c: Rechtsstreit über Bestehen, Nichtbestehen oder Kündigung eines Arbeitsverhältnisses. -/
  employmentDispute : Bool
  /-- Buchst. d: Versäumnisurteil ohne statthaften Einspruch, Berufung auf fehlende schuldhafte Versäumung gestützt. -/
  defaultJudgmentAppeal : Bool

/-- At least one of the four alternatives of Abs. 2 Buchst. a to d holds. -/
def Section64Facts.alternativeHolds (f : Section64Facts) : Bool :=
  f.admittedInJudgment || decide (60000 < f.amountCents) || f.employmentDispute || f.defaultJudgmentAppeal

/-- Three-valued verdict. Silent when the trigger is absent; Holds when an alternative
    of Abs. 2 is met; otherwise Negated. -/
def section64Verdict (f : Section64Facts) : StatutoryVerdict :=
  if f.appealAgainstJudgment then
    (if f.alternativeHolds then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal against an Arbeitsgericht judgment: Abs. 2 is not engaged. -/
def factsSilent : Section64Facts :=
  { appealAgainstJudgment := false, admittedInJudgment := false, amountCents := 0,
    employmentDispute := false, defaultJudgmentAppeal := false }

/-- Appeal against a judgment, amount exactly 600 Euro, no other alternative. -/
def factsAt600 : Section64Facts :=
  { appealAgainstJudgment := true, admittedInJudgment := false, amountCents := 60000,
    employmentDispute := false, defaultJudgmentAppeal := false }

/-- Same appeal, amount 600 Euro and one cent. -/
def factsAbove600 : Section64Facts :=
  { appealAgainstJudgment := true, admittedInJudgment := false, amountCents := 60001,
    employmentDispute := false, defaultJudgmentAppeal := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section64Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: amount at the threshold does not exceed 600 Euro. -/
theorem negated_witness : section64Verdict factsAt600 = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: amount exceeds 600 Euro by one cent. -/
theorem holds_witness : section64Verdict factsAbove600 = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 60000 versus 60001 cents: the strict "übersteigt" flips Negated to Holds. -/
theorem boundary_witness :
    section64Verdict factsAt600 = StatutoryVerdict.negated ∧
    section64Verdict factsAbove600 = StatutoryVerdict.holds ∧
    factsAbove600.amountCents = factsAt600.amountCents + 1 := by
  decide

/-- Holds forces the trigger: Abs. 2 only governs appeals against Arbeitsgericht judgments. -/
theorem holds_requires_trigger (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.holds) :
    f.appealAgainstJudgment = true := by
  unfold section64Verdict at h
  split at h
  · rename_i hA
    exact hA
  · cases h

end NormVM.Clusters.ArbggS64
