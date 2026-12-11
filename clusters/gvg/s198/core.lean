import NormVM.DeonticCore

-- GVG § 198 Abs. 1 (Entschädigung wegen unangemessener Verfahrensdauer): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GvgS198

open NormVM.DeonticCore

/-- The four § 198 Abs. 1 conditions as Boolean facts about one case. -/
structure Section198Facts where
  /-- E1: ein Gerichtsverfahren im Sinne des Absatzes 6 Nummer 1. -/
  courtProceeding : Bool
  /-- E2: Verfahrensbeteiligter im Sinne des Absatzes 6 Nummer 2. -/
  procedureParticipant : Bool
  /-- E3: Dauer des Verfahrens ist unangemessen. -/
  unreasonableDuration : Bool
  /-- E4: Nachteil, der infolge der unangemessenen Dauer erlitten wird. -/
  disadvantageFromDuration : Bool
  deriving DecidableEq, Repr

/-- Number of the four conditions that hold (0 to 4). -/
def Section198Facts.satisfiedCount (f : Section198Facts) : Nat :=
  cond f.courtProceeding 1 0 + cond f.procedureParticipant 1 0
    + cond f.unreasonableDuration 1 0 + cond f.disadvantageFromDuration 1 0

/-- Three-valued § 198 Abs. 1 verdict. Silent when no court proceeding is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section198Verdict (f : Section198Facts) : StatutoryVerdict :=
  if f.courtProceeding then
    (if f.procedureParticipant && f.unreasonableDuration && f.disadvantageFromDuration
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No court proceeding at all: § 198 is not engaged. -/
def factsSilent : Section198Facts :=
  { courtProceeding := false, procedureParticipant := false, unreasonableDuration := false,
    disadvantageFromDuration := false }

/-- Proceeding and duration present, but no disadvantage suffered (3 of 4). -/
def factsNoDisadvantage : Section198Facts :=
  { courtProceeding := true, procedureParticipant := true, unreasonableDuration := true,
    disadvantageFromDuration := false }

/-- All four conditions hold (4 of 4). -/
def factsAct : Section198Facts :=
  { courtProceeding := true, procedureParticipant := true, unreasonableDuration := true,
    disadvantageFromDuration := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section198Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the disadvantage condition fails. -/
theorem negated_witness : section198Verdict factsNoDisadvantage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section198Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    adding the disadvantage condition flips Negated to Holds. -/
theorem boundary_witness :
    factsNoDisadvantage.satisfiedCount = 3 ∧ factsAct.satisfiedCount = 4 ∧
    section198Verdict factsNoDisadvantage = StatutoryVerdict.negated ∧
    section198Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsNoDisadvantage.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 198 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section198Facts)
    (h : section198Verdict f = StatutoryVerdict.holds) :
    f.courtProceeding = true ∧ f.procedureParticipant = true ∧
    f.unreasonableDuration = true ∧ f.disadvantageFromDuration = true := by
  cases f with
  | mk c p u d =>
    cases c <;> cases p <;> cases u <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no court proceeding is present. -/
theorem silent_requires_no_proceeding (f : Section198Facts)
    (h : section198Verdict f = StatutoryVerdict.silent) :
    f.courtProceeding = false := by
  cases f with
  | mk c p u d =>
    cases c <;> cases p <;> cases u <;> cases d <;> revert h <;> decide

end NormVM.Clusters.GvgS198
