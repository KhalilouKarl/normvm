import NormVM.DeonticCore

-- VwVfG § 45 Abs. 1 (Heilung von Verfahrens- und Formfehlern): unbeachtlich-Test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS45

open NormVM.DeonticCore

/-- The three cumulative conditions of § 45 Abs. 1 as Boolean facts about one defect. -/
structure Section45Facts where
  /-- E1: Verletzung von Verfahrens- oder Formvorschriften. -/
  proceduralDefect : Bool
  /-- E2: die Verletzung macht den Verwaltungsakt nicht nach § 44 nichtig. -/
  notNullityS44 : Bool
  /-- E3: eine Handlung nach Nr. 1 bis 5 wird nachgeholt. -/
  curativeAct : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 45 Abs. 1 verdict. Silent when no procedural or formal defect is present;
    Holds only when the defect is not void under § 44 and a curative act is performed;
    otherwise Negated. -/
def section45Verdict (f : Section45Facts) : StatutoryVerdict :=
  if f.proceduralDefect then
    (if f.notNullityS44 && f.curativeAct then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No defect at all: § 45 is not engaged. -/
def factsSilent : Section45Facts :=
  { proceduralDefect := false, notNullityS44 := false, curativeAct := false }

/-- Defect present, no curative act performed (defect not cured). -/
def factsUncured : Section45Facts :=
  { proceduralDefect := true, notNullityS44 := false, curativeAct := false }

/-- Defect not void under § 44 and cured by a curative act (all three elements). -/
def factsCured : Section45Facts :=
  { proceduralDefect := true, notNullityS44 := true, curativeAct := true }

/-- Defect not void under § 44 but no curative act performed. -/
def factsNoCure : Section45Facts :=
  { proceduralDefect := true, notNullityS44 := true, curativeAct := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section45Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a defect that is not cured. -/
theorem negated_witness : section45Verdict factsUncured = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a defect, not void under § 44, and cured. -/
theorem holds_witness : section45Verdict factsCured = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing only the curative act flips Holds to Negated. -/
theorem boundary_witness :
    section45Verdict factsCured = StatutoryVerdict.holds ∧
    section45Verdict factsNoCure = StatutoryVerdict.negated ∧
    factsCured.curativeAct = true ∧ factsNoCure.curativeAct = false ∧
    factsCured.proceduralDefect = factsNoCure.proceduralDefect ∧
    factsCured.notNullityS44 = factsNoCure.notNullityS44 := by
  decide

/-- Holds forces every § 45 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.holds) :
    f.proceduralDefect = true ∧ f.notNullityS44 = true ∧ f.curativeAct = true := by
  cases f with
  | mk d n c =>
    cases d <;> cases n <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no procedural or formal defect is present. -/
theorem silent_requires_no_defect (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.silent) :
    f.proceduralDefect = false := by
  cases f with
  | mk d n c =>
    cases d <;> cases n <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS45
