import NormVM.DeonticCore

-- IfSG § 23a (Verarbeitung personenbezogener Daten über Impf- und Serostatus von Beschäftigten).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS23a

open NormVM.DeonticCore

/-- Conditions of IfSG § 23a Satz 1 and the exception of Satz 2 as Boolean facts. -/
structure Section23aFacts where
  /-- Trigger: der Arbeitgeber verarbeitet personenbezogene Daten eines Beschäftigten über dessen Impf- und Serostatus. -/
  employeeVaccinationSerostatusProcessing : Bool
  /-- Satz 1: die Verarbeitung ist zur Erfüllung von Verpflichtungen aus § 23 Abs. 3 in Bezug auf übertragbare Krankheiten erforderlich. -/
  necessaryForSection23Abs3Obligations : Bool
  /-- Satz 1: die Verarbeitung dient dazu, über die Begründung eines Beschäftigungsverhältnisses oder über die Art und Weise einer Beschäftigung zu entscheiden. -/
  purposeHiringOrManner : Bool
  /-- Satz 2 (Ausnahme): die Krankheit kann im Rahmen einer leitliniengerechten Behandlung nicht mehr übertragen werden. -/
  diseaseNoLongerTransmissibleUnderTreatment : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the employer does not process such data;
    Holds only when the processing is necessary, serves the purpose, and the Satz 2 exception is absent;
    otherwise Negated. -/
def section23aVerdict (f : Section23aFacts) : StatutoryVerdict :=
  if f.employeeVaccinationSerostatusProcessing then
    (if f.necessaryForSection23Abs3Obligations && f.purposeHiringOrManner
        && !f.diseaseNoLongerTransmissibleUnderTreatment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No processing of vaccination or serostatus data: § 23a is not engaged. -/
def factsSilent : Section23aFacts :=
  { employeeVaccinationSerostatusProcessing := false, necessaryForSection23Abs3Obligations := false,
    purposeHiringOrManner := false, diseaseNoLongerTransmissibleUnderTreatment := false }

/-- Processing is necessary, serves the hiring or employment-manner decision, and the exception is absent. -/
def factsHolds : Section23aFacts :=
  { employeeVaccinationSerostatusProcessing := true, necessaryForSection23Abs3Obligations := true,
    purposeHiringOrManner := true, diseaseNoLongerTransmissibleUnderTreatment := false }

/-- Same as factsHolds, but the Satz 2 exception applies. -/
def factsExcluded : Section23aFacts :=
  { employeeVaccinationSerostatusProcessing := true, necessaryForSection23Abs3Obligations := true,
    purposeHiringOrManner := true, diseaseNoLongerTransmissibleUnderTreatment := true }

/-- Processing with several conditions failing and the exception present. -/
def factsMultiFail : Section23aFacts :=
  { employeeVaccinationSerostatusProcessing := true, necessaryForSection23Abs3Obligations := false,
    purposeHiringOrManner := false, diseaseNoLongerTransmissibleUnderTreatment := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section23aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section23aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section23aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section23aVerdict factsHolds = StatutoryVerdict.holds ∧
    section23aVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section23aFacts)
    (h : section23aVerdict f = StatutoryVerdict.holds) :
    f.employeeVaccinationSerostatusProcessing = true ∧
    f.necessaryForSection23Abs3Obligations = true ∧
    f.purposeHiringOrManner = true ∧
    f.diseaseNoLongerTransmissibleUnderTreatment = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_processing (f : Section23aFacts)
    (h : section23aVerdict f = StatutoryVerdict.silent) :
    f.employeeVaccinationSerostatusProcessing = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.IfsgS23a
