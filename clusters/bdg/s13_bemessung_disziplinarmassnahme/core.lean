import NormVM.DeonticCore

-- BDG § 13 Abs. 4 Satz 1: removal from civil service after a serious service offence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BdgS13

open NormVM.DeonticCore

/-- The three conditions of BDG § 13 Abs. 4 Satz 1 as Boolean facts. -/
structure Section13Facts where
  /-- Ein Beamter. -/
  beamter : Bool
  /-- durch ein schweres Dienstvergehen (trigger). -/
  schwereDienstvergehen : Bool
  /-- das Vertrauen des Dienstherrn oder der Allgemeinheit endgültig verloren hat. -/
  vertrauenEndgueltigVerloren : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no serious service offence is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def section13Verdict (f : Section13Facts) : StatutoryVerdict :=
  if f.schwereDienstvergehen then
    (if f.beamter && f.vertrauenEndgueltigVerloren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: the norm is not engaged, even though the other conditions hold. -/
def factsSilent : Section13Facts :=
  { beamter := true, schwereDienstvergehen := false, vertrauenEndgueltigVerloren := true }

/-- Serious offence without a final loss of trust (3 conditions, 2 hold). -/
def factsNegated : Section13Facts :=
  { beamter := true, schwereDienstvergehen := true, vertrauenEndgueltigVerloren := false }

/-- All three conditions hold. -/
def factsHolds : Section13Facts :=
  { beamter := true, schwereDienstvergehen := true, vertrauenEndgueltigVerloren := true }

theorem silent_witness : section13Verdict factsSilent = StatutoryVerdict.silent := by
  decide

theorem negated_witness : section13Verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem holds_witness : section13Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ in exactly one element
    (vertrauenEndgueltigVerloren), and that single change flips Negated to Holds. -/
theorem boundary_witness :
    factsHolds = { factsNegated with vertrauenEndgueltigVerloren := true } ∧
    section13Verdict factsNegated = StatutoryVerdict.negated ∧
    section13Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every condition of Abs. 4 Satz 1. -/
theorem holds_requires_all_elements (f : Section13Facts)
    (h : section13Verdict f = StatutoryVerdict.holds) :
    f.beamter = true ∧ f.schwereDienstvergehen = true ∧
    f.vertrauenEndgueltigVerloren = true := by
  cases f with
  | mk b s v =>
    cases b <;> cases s <;> cases v <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_offence (f : Section13Facts)
    (h : section13Verdict f = StatutoryVerdict.silent) :
    f.schwereDienstvergehen = false := by
  cases f with
  | mk b s v =>
    cases b <;> cases s <;> cases v <;> revert h <;> decide

end NormVM.Clusters.BdgS13
