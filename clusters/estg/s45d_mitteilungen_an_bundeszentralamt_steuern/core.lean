import NormVM.DeonticCore

-- EStG § 45d Abs. 1 Satz 1 Nr. 1 und 2 (Mitteilungspflicht an das Bundeszentralamt für Steuern): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS45d

open NormVM.DeonticCore

/-- Conditions of EStG § 45d Abs. 1 Satz 1 as Boolean facts about one capital income case. -/
structure Section45dFacts where
  /-- Trigger: Wer nach § 44 Abs. 1 EStG und nach § 7 InvStG zum Steuerabzug verpflichtet ist. -/
  withholdingObligor : Bool
  /-- Nr. 1: Kapitalerträge, für die ein Freistellungsauftrag erteilt worden ist. -/
  freistellungsauftragErteilt : Bool
  /-- Nr. 1 Buchst. a bzw. b: Abstand genommen oder erstattet, bzw. Erstattung beim BZSt beantragt. -/
  freistellungOutcomeOrRequest : Bool
  /-- Nr. 2: Nichtveranlagungs-Bescheinigung, Abstand genommen oder Erstattung vorgenommen. -/
  nichtveranlagungBescheinigung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the withholding obligor condition fails;
    Holds when the obligor condition holds and either Nr. 1 (Freistellungsauftrag with
    outcome or request) or Nr. 2 (Nichtveranlagungs-Bescheinigung) holds; otherwise Negated. -/
def section45dVerdict (f : Section45dFacts) : StatutoryVerdict :=
  if f.withholdingObligor then
    (if (f.freistellungsauftragErteilt && f.freistellungOutcomeOrRequest)
        || f.nichtveranlagungBescheinigung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not obligated to withhold: § 45d Abs. 1 is not engaged. -/
def factsSilent : Section45dFacts :=
  { withholdingObligor := false, freistellungsauftragErteilt := false,
    freistellungOutcomeOrRequest := false, nichtveranlagungBescheinigung := false }

/-- Obligor with a Freistellungsauftrag whose capital income has an outcome or refund request. -/
def factsHolds : Section45dFacts :=
  { withholdingObligor := true, freistellungsauftragErteilt := true,
    freistellungOutcomeOrRequest := true, nichtveranlagungBescheinigung := false }

/-- Same as factsHolds, but without the Freistellungsauftrag (Nr. 1 fails). -/
def factsNoFsa : Section45dFacts :=
  { withholdingObligor := true, freistellungsauftragErteilt := false,
    freistellungOutcomeOrRequest := true, nichtveranlagungBescheinigung := false }

/-- Obligor with no relief basis of Nr. 1 or Nr. 2. -/
def factsNoBasis : Section45dFacts :=
  { withholdingObligor := true, freistellungsauftragErteilt := false,
    freistellungOutcomeOrRequest := false, nichtveranlagungBescheinigung := false }

/-- Obligor with only a Nichtveranlagungs-Bescheinigung (Nr. 2). -/
def factsHoldsNv : Section45dFacts :=
  { withholdingObligor := true, freistellungsauftragErteilt := false,
    freistellungOutcomeOrRequest := false, nichtveranlagungBescheinigung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section45dVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section45dVerdict factsNoBasis = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section45dVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Freistellungsauftrag (Nr. 1) from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section45dVerdict factsHolds = StatutoryVerdict.holds ∧
    section45dVerdict factsNoFsa = StatutoryVerdict.negated := by
  decide

/-- Nr. 2 alone also yields Holds. -/
theorem holds_nv_witness : section45dVerdict factsHoldsNv = StatutoryVerdict.holds := by
  decide

/-- Holds forces the obligor condition and either Nr. 1 (with outcome or request) or Nr. 2. -/
theorem holds_requires_obligor_and_relief (f : Section45dFacts)
    (h : section45dVerdict f = StatutoryVerdict.holds) :
    f.withholdingObligor = true ∧
    ((f.freistellungsauftragErteilt = true ∧ f.freistellungOutcomeOrRequest = true) ∨
      f.nichtveranlagungBescheinigung = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the withholding obligor condition fails. -/
theorem silent_requires_no_obligor (f : Section45dFacts)
    (h : section45dVerdict f = StatutoryVerdict.silent) :
    f.withholdingObligor = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS45d
