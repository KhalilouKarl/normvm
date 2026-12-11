import NormVM.DeonticCore

-- InsO § 143 Abs. 2 (Rückgewähr einer unentgeltlichen Leistung): formal model of the conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.InsoS143

open NormVM.DeonticCore

/-- The three condition elements of InsO § 143 Abs. 2 as Boolean facts about one recipient. -/
structure Section143Facts where
  /-- Recipient of a gratuitous performance (Abs. 2 Satz 1). -/
  gratuitousPerformance : Bool
  /-- Recipient is enriched by the performance (Abs. 2 Satz 1, "soweit"). -/
  recipientEnriched : Bool
  /-- Recipient knows or must under the circumstances know of the creditor prejudice (Abs. 2 Satz 2). -/
  recipientKnewOrShouldKnow : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no gratuitous performance is present;
    Holds when the recipient is enriched and the Satz 2 exception does not apply;
    otherwise Negated. -/
def section143Verdict (f : Section143Facts) : StatutoryVerdict :=
  if f.gratuitousPerformance then
    (if f.recipientEnriched && !f.recipientKnewOrShouldKnow
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No gratuitous performance: Abs. 2 is not engaged. -/
def factsSilent : Section143Facts :=
  { gratuitousPerformance := false, recipientEnriched := false,
    recipientKnewOrShouldKnow := false }

/-- Gratuitous performance, but the recipient is not enriched. -/
def factsNotEnriched : Section143Facts :=
  { gratuitousPerformance := true, recipientEnriched := false,
    recipientKnewOrShouldKnow := false }

/-- Gratuitous performance, enriched recipient, no knowledge of the prejudice. -/
def factsHolds : Section143Facts :=
  { gratuitousPerformance := true, recipientEnriched := true,
    recipientKnewOrShouldKnow := false }

/-- Same as factsHolds, but the recipient knows or must know of the prejudice. -/
def factsKnows : Section143Facts :=
  { gratuitousPerformance := true, recipientEnriched := true,
    recipientKnewOrShouldKnow := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section143Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the Satz 2 exception applies. -/
theorem negated_witness : section143Verdict factsKnows = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: enriched recipient without knowledge of the prejudice. -/
theorem holds_witness : section143Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the knowledge element turns Holds into Negated. -/
theorem boundary_witness :
    section143Verdict factsHolds = StatutoryVerdict.holds ∧
    section143Verdict factsKnows = StatutoryVerdict.negated ∧
    factsHolds.gratuitousPerformance = factsKnows.gratuitousPerformance ∧
    factsHolds.recipientEnriched = factsKnows.recipientEnriched ∧
    factsHolds.recipientKnewOrShouldKnow = false ∧
    factsKnows.recipientKnewOrShouldKnow = true := by
  decide

/-- Additional Negated witness: no enrichment, so no return beyond the enrichment. -/
theorem not_enriched_witness : section143Verdict factsNotEnriched = StatutoryVerdict.negated := by
  decide

/-- Holds forces every required element: gratuitous performance, enrichment,
    and the absence of the Satz 2 knowledge condition. -/
theorem holds_requires_all_elements (f : Section143Facts)
    (h : section143Verdict f = StatutoryVerdict.holds) :
    f.gratuitousPerformance = true ∧ f.recipientEnriched = true ∧
    f.recipientKnewOrShouldKnow = false := by
  cases f with
  | mk g e k =>
    cases g <;> cases e <;> cases k <;> revert h <;> decide

/-- Silent is reached only when no gratuitous performance is present. -/
theorem silent_requires_no_gratuitous (f : Section143Facts)
    (h : section143Verdict f = StatutoryVerdict.silent) :
    f.gratuitousPerformance = false := by
  cases f with
  | mk g e k =>
    cases g <;> cases e <;> cases k <;> revert h <;> decide

end NormVM.Clusters.InsoS143
