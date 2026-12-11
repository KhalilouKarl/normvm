import NormVM.DeonticCore

-- IfSG § 5a Abs. 1 Satz 1 und Satz 2 (Ausübung heilkundlicher Tätigkeiten in der epidemischen Lage).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS5a

open NormVM.DeonticCore

/-- Conditions of IfSG § 5a Abs. 1 Satz 1 and Satz 2 as Boolean facts about one activity. -/
structure Section5aFacts where
  /-- Trigger: Im Rahmen einer epidemischen Lage von nationaler Tragweite. -/
  epidemicSituationNational : Bool
  /-- Satz 1: die Person gehört zu einer der Nummern 1 bis 5. -/
  listedProfession : Bool
  /-- Satz 2 Nr. 1: eigenverantwortliche Durchführung der Maßnahme. -/
  competenceSelfResponsible : Bool
  /-- Satz 2 Nr. 2: keine zwingende ärztliche Behandlung, aber ärztliche Beteiligung wäre erforderlich. -/
  physicianTreatmentNotCompelled : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no epidemic situation of national scope exists;
    Holds only when the person is listed and both Satz 2 conditions hold;
    otherwise Negated. -/
def section5aVerdict (f : Section5aFacts) : StatutoryVerdict :=
  if f.epidemicSituationNational then
    (if f.listedProfession && f.competenceSelfResponsible && f.physicianTreatmentNotCompelled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No epidemic situation of national scope: § 5a Abs. 1 is not engaged. -/
def factsSilent : Section5aFacts :=
  { epidemicSituationNational := false, listedProfession := false,
    competenceSelfResponsible := false, physicianTreatmentNotCompelled := false }

/-- Epidemic situation, listed profession, competence and Nr. 2 condition all met. -/
def factsHolds : Section5aFacts :=
  { epidemicSituationNational := true, listedProfession := true,
    competenceSelfResponsible := true, physicianTreatmentNotCompelled := true }

/-- Same as factsHolds, but the person is not able to carry out the measure self-responsibly. -/
def factsNoCompetence : Section5aFacts :=
  { epidemicSituationNational := true, listedProfession := true,
    competenceSelfResponsible := false, physicianTreatmentNotCompelled := true }

/-- Epidemic situation, but the person is not in one of the listed professions and no other
    condition holds. -/
def factsMultiFail : Section5aFacts :=
  { epidemicSituationNational := true, listedProfession := false,
    competenceSelfResponsible := false, physicianTreatmentNotCompelled := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section5aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section5aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 Nr. 1 competence from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section5aVerdict factsHolds = StatutoryVerdict.holds ∧
    section5aVerdict factsNoCompetence = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and Satz 2 together with the trigger. -/
theorem holds_requires_all_elements (f : Section5aFacts)
    (h : section5aVerdict f = StatutoryVerdict.holds) :
    f.epidemicSituationNational = true ∧ f.listedProfession = true ∧
    f.competenceSelfResponsible = true ∧ f.physicianTreatmentNotCompelled = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no epidemic situation of national scope exists. -/
theorem silent_requires_no_epidemic (f : Section5aFacts)
    (h : section5aVerdict f = StatutoryVerdict.silent) :
    f.epidemicSituationNational = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.IfsgS5a
