import NormVM.DeonticCore

-- KSchG § 9 Abs. 1 Satz 1: court-ordered dissolution of the employment relationship.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KschgS9

open NormVM.DeonticCore

/-- The three elements of KSchG § 9 Abs. 1 Satz 1 (employee request branch) as Boolean facts. -/
structure Section9Facts where
  /-- E1: Gericht stellt fest, dass das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist. -/
  kuendigungNichtAufgeloest : Bool
  /-- E2: dem Arbeitnehmer ist die Fortsetzung des Arbeitsverhältnisses nicht zuzumuten. -/
  fortsetzungUnzumutbar : Bool
  /-- E3: Antrag des Arbeitnehmers. -/
  antragArbeitnehmer : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails (norm not engaged);
    Holds when E1, E2 and E3 all hold; otherwise Negated. -/
def section9Verdict (f : Section9Facts) : StatutoryVerdict :=
  if f.kuendigungNichtAufgeloest then
    (if f.fortsetzungUnzumutbar && f.antragArbeitnehmer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Termination not found ineffective: § 9 is not engaged. -/
def factsSilent : Section9Facts :=
  { kuendigungNichtAufgeloest := false, fortsetzungUnzumutbar := true, antragArbeitnehmer := true }

/-- Employee request, but continuation is reasonably expected of the employee (E2 fails). -/
def factsZumutbar : Section9Facts :=
  { kuendigungNichtAufgeloest := true, fortsetzungUnzumutbar := false, antragArbeitnehmer := true }

/-- All three elements hold. -/
def factsAct : Section9Facts :=
  { kuendigungNichtAufgeloest := true, fortsetzungUnzumutbar := true, antragArbeitnehmer := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: continuation is reasonably expected, so no dissolution. -/
theorem negated_witness : section9Verdict factsZumutbar = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section9Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the employee request (E3) moves Holds to Negated. -/
theorem boundary_witness :
    section9Verdict factsAct = StatutoryVerdict.holds ∧
    section9Verdict { factsAct with antragArbeitnehmer := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 9 Abs. 1 Satz 1 element. -/
theorem holds_requires_all_elements (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.holds) :
    f.kuendigungNichtAufgeloest = true ∧ f.fortsetzungUnzumutbar = true ∧
    f.antragArbeitnehmer = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_no_finding (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.silent) :
    f.kuendigungNichtAufgeloest = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.KschgS9
