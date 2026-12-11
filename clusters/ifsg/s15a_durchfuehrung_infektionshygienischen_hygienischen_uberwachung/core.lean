import NormVM.DeonticCore

-- IfSG § 15a Abs. 2 (Auskunfts- und Vorlagepflicht bei infektionshygienischer und hygienischer Überwachung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS15a

open NormVM.DeonticCore

/-- Conditions of IfSG § 15a Abs. 2 as Boolean facts about one monitoring situation. -/
structure Section15aFacts where
  /-- Trigger: die Überwachung ist eine der in Abs. 1 Nr. 1 bis 4 genannten Überwachungen. -/
  monitoringAbs1Type : Bool
  /-- Die Person kann über Tatsachen Auskunft geben, die für die Überwachung von Bedeutung sind. -/
  personHoldsRelevantFacts : Bool
  /-- Die beauftragten Personen verlangen die erforderlichen Auskünfte oder Unterlagen. -/
  informationDemanded : Bool
  /-- Die Beantwortung würde den Verpflichteten oder einen Angehörigen der Gefahr aussetzen,
      wegen einer Straftat oder Ordnungswidrigkeit verfolgt zu werden (Verweigerungsrecht). -/
  exposesToProsecution : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the monitoring is not one of those in Abs. 1 Nr. 1 to 4;
    Holds when the person holds relevant facts, information is demanded, and no refusal right
    under the prosecution exposure applies; otherwise Negated. -/
def section15aVerdict (f : Section15aFacts) : StatutoryVerdict :=
  if f.monitoringAbs1Type then
    (if f.personHoldsRelevantFacts && f.informationDemanded && !f.exposesToProsecution
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Monitoring outside Abs. 1: § 15a Abs. 2 is not engaged. -/
def factsSilent : Section15aFacts :=
  { monitoringAbs1Type := false, personHoldsRelevantFacts := false,
    informationDemanded := false, exposesToProsecution := false }

/-- Listed monitoring, relevant facts held, information demanded, no prosecution exposure. -/
def factsHolds : Section15aFacts :=
  { monitoringAbs1Type := true, personHoldsRelevantFacts := true,
    informationDemanded := true, exposesToProsecution := false }

/-- Same as factsHolds, but the answer would expose the person to prosecution (refusal right). -/
def factsExposed : Section15aFacts :=
  { monitoringAbs1Type := true, personHoldsRelevantFacts := true,
    informationDemanded := true, exposesToProsecution := true }

/-- Listed monitoring, but no information is demanded and the person holds no relevant facts,
    with the prosecution exposure present. -/
def factsMultiFail : Section15aFacts :=
  { monitoringAbs1Type := true, personHoldsRelevantFacts := false,
    informationDemanded := false, exposesToProsecution := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section15aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section15aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the prosecution exposure from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section15aVerdict factsHolds = StatutoryVerdict.holds ∧
    section15aVerdict factsExposed = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 and the absence of the prosecution exposure. -/
theorem holds_requires_all_elements (f : Section15aFacts)
    (h : section15aVerdict f = StatutoryVerdict.holds) :
    f.monitoringAbs1Type = true ∧ f.personHoldsRelevantFacts = true ∧
    f.informationDemanded = true ∧ f.exposesToProsecution = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the monitoring is not one of those in Abs. 1 Nr. 1 to 4. -/
theorem silent_requires_no_monitoring (f : Section15aFacts)
    (h : section15aVerdict f = StatutoryVerdict.silent) :
    f.monitoringAbs1Type = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.IfsgS15a
