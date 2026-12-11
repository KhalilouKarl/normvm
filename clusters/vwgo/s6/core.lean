import NormVM.DeonticCore

-- VwGO § 6 Abs. 1 (Übertragung des Rechtsstreits auf den Einzelrichter): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS6

open NormVM.DeonticCore

/-- Conditions of VwGO § 6 Abs. 1 as Boolean facts about one lawsuit. -/
structure Section6Facts where
  /-- Trigger: der Rechtsstreit liegt bei der Kammer. -/
  rechtsstreitVorKammer : Bool
  /-- Satz 1 Nr. 1: die Sache weist keine besonderen Schwierigkeiten tatsächlicher oder rechtlicher Art auf. -/
  sacheOhneBesondereSchwierigkeiten : Bool
  /-- Satz 1 Nr. 2: die Rechtssache hat keine grundsätzliche Bedeutung. -/
  rechtssacheOhneGrundsaetzlicheBedeutung : Bool
  /-- Satz 2: der vorgesehene Einzelrichter ist Richter auf Probe im ersten Jahr nach seiner Ernennung. -/
  designeeProbationFirstYear : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the lawsuit is not before the chamber;
    Holds only when all conditions of Abs. 1 hold and the probationary-judge bar is absent;
    otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.rechtsstreitVorKammer then
    (if f.sacheOhneBesondereSchwierigkeiten && f.rechtssacheOhneGrundsaetzlicheBedeutung
        && !f.designeeProbationFirstYear
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Lawsuit not before the chamber: § 6 Abs. 1 is not engaged. -/
def factsSilent : Section6Facts :=
  { rechtsstreitVorKammer := false, sacheOhneBesondereSchwierigkeiten := false,
    rechtssacheOhneGrundsaetzlicheBedeutung := false, designeeProbationFirstYear := false }

/-- Lawsuit before the chamber, all conditions met, designee not a probationary judge. -/
def factsHolds : Section6Facts :=
  { rechtsstreitVorKammer := true, sacheOhneBesondereSchwierigkeiten := true,
    rechtssacheOhneGrundsaetzlicheBedeutung := true, designeeProbationFirstYear := false }

/-- Same as factsHolds, but the designee is a probationary judge in the first year. -/
def factsProbation : Section6Facts :=
  { rechtsstreitVorKammer := true, sacheOhneBesondereSchwierigkeiten := true,
    rechtssacheOhneGrundsaetzlicheBedeutung := true, designeeProbationFirstYear := true }

/-- Lawsuit before the chamber with several conditions failing. -/
def factsMultiFail : Section6Facts :=
  { rechtsstreitVorKammer := true, sacheOhneBesondereSchwierigkeiten := false,
    rechtssacheOhneGrundsaetzlicheBedeutung := false, designeeProbationFirstYear := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the probationary-judge element from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section6Verdict factsHolds = StatutoryVerdict.holds ∧
    section6Verdict factsProbation = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the probationary-judge bar. -/
theorem holds_requires_all_elements (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.rechtsstreitVorKammer = true ∧ f.sacheOhneBesondereSchwierigkeiten = true ∧
    f.rechtssacheOhneGrundsaetzlicheBedeutung = true ∧ f.designeeProbationFirstYear = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the lawsuit is not before the chamber. -/
theorem silent_requires_no_chamber (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.rechtsstreitVorKammer = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS6
