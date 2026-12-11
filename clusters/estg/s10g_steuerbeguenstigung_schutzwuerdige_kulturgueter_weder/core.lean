import NormVM.DeonticCore

-- EStG § 10g Abs. 1 Satz 1 bis 3 (Steuerbegünstigung schutzwürdiger Kulturgüter): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS10g

open NormVM.DeonticCore

/-- Conditions of EStG § 10g Abs. 1 as Boolean facts about one taxpayer and one cultural property. -/
structure Section10gFacts where
  /-- Trigger: Aufwendungen für Herstellungs- und Erhaltungsmaßnahmen an eigenen schutzwürdigen Kulturgütern im Inland. -/
  eigeneAufwendungenKulturgut : Bool
  /-- Satz 2: Kulturgut im Sinne des Satzes 1 (Nr. 1 bis 4). -/
  kulturgutImSinneSatz2 : Bool
  /-- Satz 2: Zugänglichmachung in einem den Verhältnissen entsprechenden Umfang. -/
  zugangGewaehrt : Bool
  /-- Satz 2: zwingende Gründe des Denkmal- oder Archivschutzes stehen dem Zugang entgegen. -/
  zwingendeGruendeEntgegen : Bool
  /-- Satz 3: Maßnahmen erforderlich und in Abstimmung mit der Stelle nach Absatz 3 durchgeführt. -/
  massnahmeErforderlichAbgestimmt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no qualifying expense exists;
    Holds only when the Kulturgut, the access requirement (or its compelling-grounds exception)
    and the measure requirement all hold; otherwise Negated. -/
def section10gVerdict (f : Section10gFacts) : StatutoryVerdict :=
  if f.eigeneAufwendungenKulturgut then
    (if f.kulturgutImSinneSatz2 && (f.zugangGewaehrt || f.zwingendeGruendeEntgegen)
        && f.massnahmeErforderlichAbgestimmt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No qualifying expense: § 10g Abs. 1 is not engaged. -/
def factsSilent : Section10gFacts :=
  { eigeneAufwendungenKulturgut := false, kulturgutImSinneSatz2 := false, zugangGewaehrt := false,
    zwingendeGruendeEntgegen := false, massnahmeErforderlichAbgestimmt := false }

/-- Expenses on own protected cultural property; access granted; measures required and coordinated. -/
def factsHolds : Section10gFacts :=
  { eigeneAufwendungenKulturgut := true, kulturgutImSinneSatz2 := true, zugangGewaehrt := true,
    zwingendeGruendeEntgegen := false, massnahmeErforderlichAbgestimmt := true }

/-- Same as factsHolds, but the access requirement is met by compelling grounds instead of access. -/
def factsHoldsZwingend : Section10gFacts :=
  { eigeneAufwendungenKulturgut := true, kulturgutImSinneSatz2 := true, zugangGewaehrt := false,
    zwingendeGruendeEntgegen := true, massnahmeErforderlichAbgestimmt := true }

/-- Same as factsHolds, but the measures were not required or not coordinated with the Stelle. -/
def factsMassnahmeFehlt : Section10gFacts :=
  { eigeneAufwendungenKulturgut := true, kulturgutImSinneSatz2 := true, zugangGewaehrt := true,
    zwingendeGruendeEntgegen := false, massnahmeErforderlichAbgestimmt := false }

/-- Several conditions failing: not a Kulturgut, no access and no compelling grounds. -/
def factsMultiFail : Section10gFacts :=
  { eigeneAufwendungenKulturgut := true, kulturgutImSinneSatz2 := false, zugangGewaehrt := false,
    zwingendeGruendeEntgegen := false, massnahmeErforderlichAbgestimmt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10gVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section10gVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section10gVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the measure element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section10gVerdict factsHolds = StatutoryVerdict.holds ∧
    section10gVerdict factsMassnahmeFehlt = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the Kulturgut element, the access-or-compelling-grounds alternative
    and the measure element. -/
theorem holds_requires_all_elements (f : Section10gFacts)
    (h : section10gVerdict f = StatutoryVerdict.holds) :
    f.eigeneAufwendungenKulturgut = true ∧ f.kulturgutImSinneSatz2 = true ∧
    (f.zugangGewaehrt = true ∨ f.zwingendeGruendeEntgegen = true) ∧
    f.massnahmeErforderlichAbgestimmt = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no qualifying expense exists. -/
theorem silent_requires_no_expense (f : Section10gFacts)
    (h : section10gVerdict f = StatutoryVerdict.silent) :
    f.eigeneAufwendungenKulturgut = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.EstgS10g
