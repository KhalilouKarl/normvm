import NormVM.DeonticCore

-- VwVfG § 46 (Folgen von Verfahrens- und Formfehlern): formal test of the
-- defect-without-effect rule for annulment claims.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS46

open NormVM.DeonticCore

/-- The four conditions of VwVfG § 46 as Boolean facts about one administrative act. -/
structure Section46Facts where
  /-- E1: Verletzung von Vorschriften über das Verfahren, die Form oder die örtliche Zuständigkeit. -/
  proceduralDefect : Bool
  /-- E2: der Verwaltungsakt ist nicht nach § 44 nichtig. -/
  notVoid44 : Bool
  /-- E3: die Aufhebung wird allein deshalb beansprucht, weil der Verwaltungsakt fehlerhaft zustande gekommen ist. -/
  claimSolelyOnDefect : Bool
  /-- E4: offensichtlich ist, dass die Verletzung die Entscheidung in der Sache nicht beeinflusst hat. -/
  noInfluenceEvident : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 46 verdict. Silent when no procedural, form or jurisdiction defect is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section46Verdict (f : Section46Facts) : StatutoryVerdict :=
  if f.proceduralDefect then
    (if f.notVoid44 && f.claimSolelyOnDefect && f.noInfluenceEvident
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No defect at all: § 46 is not engaged. -/
def factsSilent : Section46Facts :=
  { proceduralDefect := false, notVoid44 := false, claimSolelyOnDefect := false,
    noInfluenceEvident := false }

/-- Defect present, but the act is void under § 44 and the defect is not evidently harmless. -/
def factsNegated : Section46Facts :=
  { proceduralDefect := true, notVoid44 := false, claimSolelyOnDefect := false,
    noInfluenceEvident := false }

/-- Defect present, act not void, annulment claimed only on the defect, and the defect evidently
    did not affect the decision on the merits (4 of 4). -/
def factsHolds : Section46Facts :=
  { proceduralDefect := true, notVoid44 := true, claimSolelyOnDefect := true,
    noInfluenceEvident := true }

/-- Same as factsHolds except that the effect on the decision is not evident (3 of 4). -/
def factsNoEvidentHarmlessness : Section46Facts :=
  { proceduralDefect := true, notVoid44 := true, claimSolelyOnDefect := true,
    noInfluenceEvident := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section46Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a defect is present but the other conditions fail. -/
theorem negated_witness : section46Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section46Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 4 versus 3 satisfied conditions: the verdict flips from Holds
    to Negated when the evident absence of influence is removed. -/
theorem boundary_witness :
    factsHolds.notVoid44 = true ∧ factsNoEvidentHarmlessness.noInfluenceEvident = false ∧
    section46Verdict factsHolds = StatutoryVerdict.holds ∧
    section46Verdict factsNoEvidentHarmlessness = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 46 condition, including the evident absence of influence. -/
theorem holds_requires_all_elements (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.holds) :
    f.proceduralDefect = true ∧ f.notVoid44 = true ∧
    f.claimSolelyOnDefect = true ∧ f.noInfluenceEvident = true := by
  cases f with
  | mk p n c i =>
    cases p <;> cases n <;> cases c <;> cases i <;> revert h <;> decide

/-- Silent is reached only when no procedural, form or jurisdiction defect is present. -/
theorem silent_requires_no_defect (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.silent) :
    f.proceduralDefect = false := by
  cases f with
  | mk p n c i =>
    cases p <;> cases n <;> cases c <;> cases i <;> revert h <;> decide

end NormVM.Clusters.VwvfgS46
