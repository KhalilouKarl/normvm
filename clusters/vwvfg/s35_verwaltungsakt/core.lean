import NormVM.DeonticCore

-- VwVfG § 35 (Verwaltungsakt): formal definition and external legal-effect test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS35

open NormVM.DeonticCore

/-- The five cumulative elements of VwVfG § 35 as Boolean facts about one measure. -/
structure Section35Facts where
  /-- E1: Verfügung, Entscheidung oder andere hoheitliche Maßnahme. -/
  sovereignMeasure : Bool
  /-- E2: eine Behörde trifft die Maßnahme. -/
  byAuthority : Bool
  /-- E3: Regelung eines Einzelfalls (Satz 1) oder Allgemeinverfügung (Satz 2). -/
  individualOrGeneral : Bool
  /-- E4: auf dem Gebiet des öffentlichen Rechts. -/
  publicLaw : Bool
  /-- E5: auf unmittelbare Rechtswirkung nach außen gerichtet. -/
  directExternal : Bool
  deriving DecidableEq, Repr

/-- Number of the five § 35 elements that hold (0 to 5). -/
def Section35Facts.satisfiedCount (f : Section35Facts) : Nat :=
  cond f.sovereignMeasure 1 0 + cond f.byAuthority 1 0
    + cond f.individualOrGeneral 1 0 + cond f.publicLaw 1 0 + cond f.directExternal 1 0

/-- Three-valued § 35 verdict. Silent when no sovereign measure is present;
    Holds only when all five elements hold; otherwise Negated. -/
def section35Verdict (f : Section35Facts) : StatutoryVerdict :=
  if f.sovereignMeasure then
    (if f.byAuthority && f.individualOrGeneral && f.publicLaw && f.directExternal
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No sovereign measure at all: § 35 is not engaged. -/
def factsSilent : Section35Facts :=
  { sovereignMeasure := false, byAuthority := false, individualOrGeneral := false,
    publicLaw := false, directExternal := false }

/-- Internal instruction: every element except external legal effect (4 of 5). -/
def factsInternal : Section35Facts :=
  { sovereignMeasure := true, byAuthority := true, individualOrGeneral := true,
    publicLaw := true, directExternal := false }

/-- Individual administrative act with external legal effect (5 of 5). -/
def factsAct : Section35Facts :=
  { sovereignMeasure := true, byAuthority := true, individualOrGeneral := true,
    publicLaw := true, directExternal := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section35Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an internal instruction is not a Verwaltungsakt. -/
theorem negated_witness : section35Verdict factsInternal = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an individual act with external legal effect. -/
theorem holds_witness : section35Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 4 versus 5 satisfied elements:
    adding external legal effect flips Negated to Holds. -/
theorem boundary_witness :
    factsInternal.satisfiedCount = 4 ∧ factsAct.satisfiedCount = 5 ∧
    section35Verdict factsInternal = StatutoryVerdict.negated ∧
    section35Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsInternal.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 35 element, including external legal effect. -/
theorem holds_requires_all_elements (f : Section35Facts)
    (h : section35Verdict f = StatutoryVerdict.holds) :
    f.sovereignMeasure = true ∧ f.byAuthority = true ∧
    f.individualOrGeneral = true ∧ f.publicLaw = true ∧ f.directExternal = true := by
  cases f with
  | mk s a b p d =>
    cases s <;> cases a <;> cases b <;> cases p <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no sovereign measure is present. -/
theorem silent_requires_no_measure (f : Section35Facts)
    (h : section35Verdict f = StatutoryVerdict.silent) :
    f.sovereignMeasure = false := by
  cases f with
  | mk s a b p d =>
    cases s <;> cases a <;> cases b <;> cases p <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS35
