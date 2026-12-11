import NormVM.DeonticCore

-- AGG § 22 (Beweislast): burden-of-proof shift for disadvantage cases.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AggS22

open NormVM.DeonticCore

/-- The three conditions of AGG § 22 Satz 1 as Boolean facts about one dispute. -/
structure Section22Facts where
  /-- A1: Im Streitfall. -/
  disputeInLitigation : Bool
  /-- A2: die eine Partei beweist Indizien. -/
  indiciaProvenByOneParty : Bool
  /-- A3: die Indizien lassen eine Benachteiligung wegen eines in § 1 genannten Grundes vermuten. -/
  indiciaPointToSection1Ground : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 22 conditions that hold (0 to 3). -/
def Section22Facts.satisfiedCount (f : Section22Facts) : Nat :=
  cond f.disputeInLitigation 1 0 + cond f.indiciaProvenByOneParty 1 0
    + cond f.indiciaPointToSection1Ground 1 0

/-- Three-valued § 22 verdict. Silent when no dispute is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def section22Verdict (f : Section22Facts) : StatutoryVerdict :=
  if f.disputeInLitigation then
    (if f.indiciaProvenByOneParty && f.indiciaPointToSection1Ground
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No dispute at all: § 22 is not engaged. -/
def factsSilent : Section22Facts :=
  { disputeInLitigation := false, indiciaProvenByOneParty := false,
    indiciaPointToSection1Ground := false }

/-- Dispute with indicia proven but not pointing to a § 1 ground (2 of 3). -/
def factsNoGround : Section22Facts :=
  { disputeInLitigation := true, indiciaProvenByOneParty := true,
    indiciaPointToSection1Ground := false }

/-- Dispute with indicia proven pointing to a § 1 ground (3 of 3). -/
def factsShift : Section22Facts :=
  { disputeInLitigation := true, indiciaProvenByOneParty := true,
    indiciaPointToSection1Ground := true }

/-- Non-empty Silent witness: no dispute, § 22 is not engaged. -/
theorem silent_witness : section22Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: dispute with indicia proven, but not on a § 1 ground. -/
theorem negated_witness : section22Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: dispute, indicia proven, pointing to a § 1 ground. -/
theorem holds_witness : section22Verdict factsShift = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied conditions:
    the § 1 ground condition flips Negated to Holds. -/
theorem boundary_witness :
    factsNoGround.satisfiedCount = 2 ∧ factsShift.satisfiedCount = 3 ∧
    section22Verdict factsNoGround = StatutoryVerdict.negated ∧
    section22Verdict factsShift = StatutoryVerdict.holds ∧
    factsShift.satisfiedCount = factsNoGround.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 22 condition. -/
theorem holds_requires_all_elements (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.holds) :
    f.disputeInLitigation = true ∧ f.indiciaProvenByOneParty = true ∧
    f.indiciaPointToSection1Ground = true := by
  cases f with
  | mk d i g =>
    cases d <;> cases i <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no dispute is present. -/
theorem silent_requires_no_dispute (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.silent) :
    f.disputeInLitigation = false := by
  cases f with
  | mk d i g =>
    cases d <;> cases i <;> cases g <;> revert h <;> decide

end NormVM.Clusters.AggS22
