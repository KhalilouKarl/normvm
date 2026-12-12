import NormVM.DeonticCore

-- ZPO § 323 Abs. 1 Satz 1–2 und Abs. 2 (Abänderungsklage: Zulässigkeitsvoraussetzungen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS323

open NormVM.DeonticCore

/-- Conditions of ZPO § 323 Abs. 1 Satz 1–2 and Abs. 2 as Boolean facts. -/
structure Section323Facts where
  /-- Trigger: das Urteil enthält eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen. -/
  judgmentRecurringObligation : Bool
  /-- Abs. 1 Satz 2: Tatsachen, aus denen sich eine wesentliche Veränderung ergibt, werden vorgetragen. -/
  materialChangePleaded : Bool
  /-- Abs. 2: die Gründe sind nach Schluss der Tatsachenverhandlung entstanden. -/
  groundsAfterHearingClose : Bool
  /-- Abs. 2: die Geltendmachung durch Einspruch ist nicht möglich oder war nicht möglich. -/
  groundsNotAssertableByObjection : Bool
  deriving DecidableEq, Repr

/-- Silent when the judgment contains no recurring obligation; Holds when every condition
    holds; otherwise Negated. -/
def section323Verdict (f : Section323Facts) : StatutoryVerdict :=
  if f.judgmentRecurringObligation then
    (if f.materialChangePleaded && f.groundsAfterHearingClose && f.groundsNotAssertableByObjection
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 323 is not engaged. -/
def factsSilent : Section323Facts :=
  { judgmentRecurringObligation := false, materialChangePleaded := false,
    groundsAfterHearingClose := false, groundsNotAssertableByObjection := false }

/-- All conditions met. -/
def factsHolds : Section323Facts :=
  { judgmentRecurringObligation := true, materialChangePleaded := true,
    groundsAfterHearingClose := true, groundsNotAssertableByObjection := true }

/-- Same as factsHolds, but the grounds were not asserted after the close of the hearing. -/
def factsGroundsEarly : Section323Facts :=
  { judgmentRecurringObligation := true, materialChangePleaded := true,
    groundsAfterHearingClose := false, groundsNotAssertableByObjection := true }

/-- Several conditions failing. -/
def factsMultiFail : Section323Facts :=
  { judgmentRecurringObligation := true, materialChangePleaded := false,
    groundsAfterHearingClose := false, groundsNotAssertableByObjection := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section323Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section323Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section323Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 timing condition from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    section323Verdict factsHolds = StatutoryVerdict.holds ∧
    section323Verdict factsGroundsEarly = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1–2 and Abs. 2. -/
theorem holds_requires_all_elements (f : Section323Facts)
    (h : section323Verdict f = StatutoryVerdict.holds) :
    f.judgmentRecurringObligation = true ∧ f.materialChangePleaded = true ∧
    f.groundsAfterHearingClose = true ∧ f.groundsNotAssertableByObjection = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_obligation (f : Section323Facts)
    (h : section323Verdict f = StatutoryVerdict.silent) :
    f.judgmentRecurringObligation = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS323
