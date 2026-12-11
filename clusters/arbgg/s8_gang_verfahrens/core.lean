import NormVM.DeonticCore

-- ArbGG § 8 Abs. 4 (Beschwerde gegen Beschlüsse im Beschlußverfahren).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS8

open NormVM.DeonticCore

/-- The three elements of ArbGG § 8 Abs. 4 as Boolean facts about one ruling. -/
structure Section8Facts where
  /-- E1: die Entscheidung ist ein Beschluss (Trigger). -/
  decisionIsBeschluss : Bool
  /-- E2: erlassen von den Arbeitsgerichten oder ihren Vorsitzenden. -/
  issuedByArbeitsgerichtOrChair : Bool
  /-- E3: im Beschlußverfahren. -/
  inBeschlussverfahren : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 8 Abs. 4 verdict. Silent when the ruling is not a Beschluss;
    Holds only when E2 and E3 also hold; otherwise Negated. -/
def section8Verdict (f : Section8Facts) : StatutoryVerdict :=
  if f.decisionIsBeschluss then
    (if f.issuedByArbeitsgerichtOrChair && f.inBeschlussverfahren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- A Urteil: § 8 Abs. 4 is not engaged. -/
def factsSilent : Section8Facts :=
  { decisionIsBeschluss := false, issuedByArbeitsgerichtOrChair := true,
    inBeschlussverfahren := true }

/-- Beschluss of the Arbeitsgericht in Beschlussverfahren with a wrong issuer. -/
def factsWrongIssuer : Section8Facts :=
  { decisionIsBeschluss := true, issuedByArbeitsgerichtOrChair := false,
    inBeschlussverfahren := true }

/-- Beschluss of the Arbeitsgericht (or its Vorsitzender) in Beschlussverfahren. -/
def factsAct : Section8Facts :=
  { decisionIsBeschluss := true, issuedByArbeitsgerichtOrChair := true,
    inBeschlussverfahren := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: wrong issuer. -/
theorem negated_witness : section8Verdict factsWrongIssuer = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section8Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping E3 alone turns Holds into Negated. -/
theorem boundary_witness :
    section8Verdict factsAct = StatutoryVerdict.holds ∧
    section8Verdict { factsAct with inBeschlussverfahren := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element. -/
theorem holds_requires_all_elements (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.holds) :
    f.decisionIsBeschluss = true ∧ f.issuedByArbeitsgerichtOrChair = true ∧
    f.inBeschlussverfahren = true := by
  cases f with
  | mk d i p =>
    cases d <;> cases i <;> cases p <;> revert h <;> decide

/-- Silent is reached only when the ruling is not a Beschluss. -/
theorem silent_requires_no_beschluss (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.silent) :
    f.decisionIsBeschluss = false := by
  cases f with
  | mk d i p =>
    cases d <;> cases i <;> cases p <;> revert h <;> decide

end NormVM.Clusters.ArbggS8
