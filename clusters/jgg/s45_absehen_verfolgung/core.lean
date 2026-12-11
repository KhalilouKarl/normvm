import NormVM.DeonticCore

-- JGG § 45 Abs. 2 (Absehen von der Verfolgung durch den Staatsanwalt): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS45

open NormVM.DeonticCore

/-- The three condition elements of JGG § 45 Abs. 2 as Boolean facts about one case. -/
structure Jgg45Facts where
  /-- Trigger: eine erzieherische Maßnahme bereits durchgeführt oder eingeleitet ist
      (gleichgestellt: das Bemühen des Jugendlichen, einen Ausgleich mit dem Verletzten zu erreichen). -/
  erzieherischeMassnahme : Bool
  /-- Der Staatsanwalt hält eine Beteiligung des Richters nach Absatz 3 für erforderlich. -/
  richterbeteiligungErforderlich : Bool
  /-- Der Staatsanwalt hält die Erhebung der Anklage für erforderlich. -/
  anklageErforderlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the trigger is present
    and neither judge participation nor an indictment is considered necessary; otherwise Negated. -/
def jgg45Verdict (f : Jgg45Facts) : StatutoryVerdict :=
  if f.erzieherischeMassnahme then
    (if !f.richterbeteiligungErforderlich && !f.anklageErforderlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No educational measure: the rule is not engaged. -/
def factsSilent : Jgg45Facts :=
  { erzieherischeMassnahme := false, richterbeteiligungErforderlich := false,
    anklageErforderlich := false }

/-- Educational measure present, but the prosecutor considers judge participation necessary. -/
def factsJudgeNeeded : Jgg45Facts :=
  { erzieherischeMassnahme := true, richterbeteiligungErforderlich := true,
    anklageErforderlich := false }

/-- Educational measure present, no judge participation and no indictment considered necessary. -/
def factsHolds : Jgg45Facts :=
  { erzieherischeMassnahme := true, richterbeteiligungErforderlich := false,
    anklageErforderlich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg45Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: judge participation considered necessary. -/
theorem negated_witness : jgg45Verdict factsJudgeNeeded = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions of Abs. 2 met. -/
theorem holds_witness : jgg45Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting only the indictment element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    jgg45Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg45Verdict { factsHolds with anklageErforderlich := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both negated conditions. -/
theorem holds_requires_all_elements (f : Jgg45Facts)
    (h : jgg45Verdict f = StatutoryVerdict.holds) :
    f.erzieherischeMassnahme = true ∧ f.richterbeteiligungErforderlich = false ∧
    f.anklageErforderlich = false := by
  cases f with
  | mk e r a =>
    cases e <;> cases r <;> cases a <;> revert h <;> decide

end NormVM.Clusters.JggS45
