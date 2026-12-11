import NormVM.DeonticCore

-- VwGO § 167 Abs. 2 (vorläufige Vollstreckbarkeit von Anfechtungs- und Verpflichtungsurteilen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS167

open NormVM.DeonticCore

/-- The two Abs. 2 facts about one judgment. -/
structure Section167Facts where
  /-- Urteil auf eine Anfechtungs- oder Verpflichtungsklage. -/
  judgmentOnAnfechtungsOderVerpflichtungsklage : Bool
  /-- Vorläufige Vollstreckbarkeit auch hinsichtlich der Hauptsache erklärt. -/
  meritsEnforceabilityDeclared : Bool
  deriving DecidableEq, Repr

/-- Silent when the judgment is not one on an Anfechtungs- or Verpflichtungsklage;
    Holds when it is and no enforceability declaration reaches the merits;
    Negated when it is and such a declaration is made. -/
def section167Verdict (f : Section167Facts) : StatutoryVerdict :=
  if f.judgmentOnAnfechtungsOderVerpflichtungsklage then
    (if f.meritsEnforceabilityDeclared then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Not an Anfechtungs- or Verpflichtungsklage judgment: § 167 Abs. 2 not engaged. -/
def factsSilent : Section167Facts :=
  { judgmentOnAnfechtungsOderVerpflichtungsklage := false, meritsEnforceabilityDeclared := false }

/-- Anfechtungs- oder Verpflichtungsurteil, enforceability declared for costs only. -/
def factsCostsOnly : Section167Facts :=
  { judgmentOnAnfechtungsOderVerpflichtungsklage := true, meritsEnforceabilityDeclared := false }

/-- Anfechtungs- oder Verpflichtungsurteil, enforceability also declared as to the merits. -/
def factsMerits : Section167Facts :=
  { judgmentOnAnfechtungsOderVerpflichtungsklage := true, meritsEnforceabilityDeclared := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section167Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: merits enforceability declared on an Anfechtungs- oder Verpflichtungsurteil. -/
theorem negated_witness : section167Verdict factsMerits = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: costs-only enforceability declaration. -/
theorem holds_witness : section167Verdict factsCostsOnly = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the merits element and yield different verdicts. -/
theorem boundary_witness :
    factsCostsOnly.judgmentOnAnfechtungsOderVerpflichtungsklage =
      factsMerits.judgmentOnAnfechtungsOderVerpflichtungsklage ∧
    factsCostsOnly.meritsEnforceabilityDeclared = false ∧
    factsMerits.meritsEnforceabilityDeclared = true ∧
    section167Verdict factsCostsOnly = StatutoryVerdict.holds ∧
    section167Verdict factsMerits = StatutoryVerdict.negated := by
  decide

/-- Holds forces the judgment element and excludes a merits declaration. -/
theorem holds_requires_elements (f : Section167Facts)
    (h : section167Verdict f = StatutoryVerdict.holds) :
    f.judgmentOnAnfechtungsOderVerpflichtungsklage = true ∧
    f.meritsEnforceabilityDeclared = false := by
  cases f with
  | mk j m =>
    cases j <;> cases m <;> revert h <;> decide

/-- Silent is reached only when the judgment element is absent. -/
theorem silent_requires_no_judgment (f : Section167Facts)
    (h : section167Verdict f = StatutoryVerdict.silent) :
    f.judgmentOnAnfechtungsOderVerpflichtungsklage = false := by
  cases f with
  | mk j m =>
    cases j <;> cases m <;> revert h <;> decide

end NormVM.Clusters.VwgoS167
