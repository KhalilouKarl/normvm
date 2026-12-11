import NormVM.DeonticCore

-- BGB § 626 Abs. 1 (Kündigung aus wichtigem Grund): formal conditions and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS626

open NormVM.DeonticCore

/-- The three conditions of BGB § 626 Abs. 1 as Boolean facts about one termination. -/
structure Section626Facts where
  /-- E1: Tatsachen liegen vor (trigger). -/
  tatsachenVorliegen : Bool
  /-- E2: die kündigende Partei ist ein Vertragsteil. -/
  kuendigenderVertragsteil : Bool
  /-- E3: nach Abwägung ist die Fortsetzung bis zum Ablauf der Frist nicht zumutbar. -/
  fortsetzungUnzumutbar : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 626 Abs. 1 verdict. Silent when no Tatsachen are present;
    Holds only when E2 and E3 also hold; otherwise Negated. -/
def section626Verdict (f : Section626Facts) : StatutoryVerdict :=
  if f.tatsachenVorliegen then
    (if f.kuendigenderVertragsteil && f.fortsetzungUnzumutbar
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Tatsachen at all: § 626 Abs. 1 is not engaged. -/
def factsSilent : Section626Facts :=
  { tatsachenVorliegen := false, kuendigenderVertragsteil := false,
    fortsetzungUnzumutbar := false }

/-- Tatsachen present and a party terminates, but continuing is still reasonable. -/
def factsReasonable : Section626Facts :=
  { tatsachenVorliegen := true, kuendigenderVertragsteil := true,
    fortsetzungUnzumutbar := false }

/-- Tatsachen present, a party terminates, and continuing is unreasonable (all conditions). -/
def factsCause : Section626Facts :=
  { tatsachenVorliegen := true, kuendigenderVertragsteil := true,
    fortsetzungUnzumutbar := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section626Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: same Tatsachen, but continuing is reasonable. -/
theorem negated_witness : section626Verdict factsReasonable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions of Abs. 1 are met. -/
theorem holds_witness : section626Verdict factsCause = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only E3 (fortsetzungUnzumutbar) from false to true
    flips Negated to Holds. -/
theorem boundary_witness :
    factsReasonable.fortsetzungUnzumutbar = false ∧
    factsCause.fortsetzungUnzumutbar = true ∧
    section626Verdict factsReasonable = StatutoryVerdict.negated ∧
    section626Verdict factsCause = StatutoryVerdict.holds := by
  decide

/-- Holds forces every Abs. 1 condition, including the weighing of interests. -/
theorem holds_requires_all_elements (f : Section626Facts)
    (h : section626Verdict f = StatutoryVerdict.holds) :
    f.tatsachenVorliegen = true ∧ f.kuendigenderVertragsteil = true ∧
    f.fortsetzungUnzumutbar = true := by
  cases f with
  | mk t k u =>
    cases t <;> cases k <;> cases u <;> revert h <;> decide

/-- Silent is reached only when no Tatsachen are present. -/
theorem silent_requires_no_tatsachen (f : Section626Facts)
    (h : section626Verdict f = StatutoryVerdict.silent) :
    f.tatsachenVorliegen = false := by
  cases f with
  | mk t k u =>
    cases t <;> cases k <;> cases u <;> revert h <;> decide

end NormVM.Clusters.BgbS626
