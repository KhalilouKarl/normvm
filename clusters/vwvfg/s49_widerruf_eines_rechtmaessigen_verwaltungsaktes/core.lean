import NormVM.DeonticCore

-- VwVfG § 49 Abs. 1 (Widerruf eines rechtmäßigen nicht begünstigenden Verwaltungsaktes).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS49

open NormVM.DeonticCore

/-- The three Boolean facts of VwVfG § 49 Abs. 1 about one administrative act. -/
structure Section49Facts where
  /-- Trigger: ein rechtmäßiger nicht begünstigender Verwaltungsakt. -/
  rechtmaessigNichtBeguenstigend : Bool
  /-- Ausnahme 1: ein Verwaltungsakt gleichen Inhalts müsste erneut erlassen werden. -/
  erneutErlassErforderlich : Bool
  /-- Ausnahme 2: aus anderen Gründen ist ein Widerruf unzulässig. -/
  anderenGruendenUnzulaessig : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 49 Abs. 1 verdict. Silent when the act is not a lawful
    non-favourable act; Holds when neither exception applies; otherwise Negated. -/
def section49Verdict (f : Section49Facts) : StatutoryVerdict :=
  if f.rechtmaessigNichtBeguenstigend then
    (if !f.erneutErlassErforderlich && !f.anderenGruendenUnzulaessig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 49 Abs. 1 is not engaged. -/
def factsSilent : Section49Facts :=
  { rechtmaessigNichtBeguenstigend := false, erneutErlassErforderlich := false,
    anderenGruendenUnzulaessig := false }

/-- Lawful non-favourable act, no exception applies (Holds vector). -/
def factsHolds : Section49Facts :=
  { rechtmaessigNichtBeguenstigend := true, erneutErlassErforderlich := false,
    anderenGruendenUnzulaessig := false }

/-- Same act, but a new identical order would have to be issued (exception 1). -/
def factsNegated : Section49Facts :=
  { rechtmaessigNichtBeguenstigend := true, erneutErlassErforderlich := true,
    anderenGruendenUnzulaessig := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section49Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section49Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section49Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only `erneutErlassErforderlich` from false to true
    turns Holds into Negated, with the trigger unchanged. -/
theorem boundary_witness :
    section49Verdict factsHolds = StatutoryVerdict.holds ∧
    section49Verdict factsNegated = StatutoryVerdict.negated ∧
    factsHolds.rechtmaessigNichtBeguenstigend = factsNegated.rechtmaessigNichtBeguenstigend ∧
    factsHolds.anderenGruendenUnzulaessig = factsNegated.anderenGruendenUnzulaessig ∧
    factsHolds.erneutErlassErforderlich = false ∧
    factsNegated.erneutErlassErforderlich = true := by
  decide

/-- Holds forces the trigger and the absence of both exceptions. -/
theorem holds_requires_all_elements (f : Section49Facts)
    (h : section49Verdict f = StatutoryVerdict.holds) :
    f.rechtmaessigNichtBeguenstigend = true ∧ f.erneutErlassErforderlich = false ∧
    f.anderenGruendenUnzulaessig = false := by
  cases f with
  | mk r e a =>
    cases r <;> cases e <;> cases a <;> revert h <;> decide

end NormVM.Clusters.VwvfgS49
