import NormVM.DeonticCore

-- BVFG § 15 Abs. 4 Satz 1 und 2: formal test for withdrawal with retroactive effect.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS15

open NormVM.DeonticCore

/-- The three elements of the modelled rule, as Boolean facts about one certificate. -/
structure Section15Facts where
  /-- Trigger: eine Bescheinigung nach diesem Gesetz liegt vor (Abs. 1 oder Abs. 2). -/
  bescheinigungVorliegt : Bool
  /-- Abs. 4 Satz 1: erwirkt durch Täuschung/Drohung/Bestechung oder wesentliche Angaben. -/
  erwirktDurchTauschungOderAngaben : Bool
  /-- Abs. 4 Satz 2: Rücknahme bis zum Ablauf von fünf Jahren nach Ausstellung. -/
  innerhalbFuenfJahreFrist : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no certificate is present;
    Holds only when all three elements hold; otherwise Negated. -/
def section15Verdict (f : Section15Facts) : StatutoryVerdict :=
  if f.bescheinigungVorliegt then
    (if f.erwirktDurchTauschungOderAngaben && f.innerhalbFuenfJahreFrist
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No certificate: the rule is not engaged. -/
def factsSilent : Section15Facts :=
  { bescheinigungVorliegt := false, erwirktDurchTauschungOderAngaben := true,
    innerhalbFuenfJahreFrist := true }

/-- Certificate present, but not procured by the listed conduct. -/
def factsNotProcured : Section15Facts :=
  { bescheinigungVorliegt := true, erwirktDurchTauschungOderAngaben := false,
    innerhalbFuenfJahreFrist := true }

/-- Certificate procured by the listed conduct, withdrawal within five years (all three hold). -/
def factsAct : Section15Facts :=
  { bescheinigungVorliegt := true, erwirktDurchTauschungOderAngaben := true,
    innerhalbFuenfJahreFrist := true }

/-- Silent witness: no certificate, rule not engaged. -/
theorem silent_witness : section15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Negated witness: procured by none of the listed conduct. -/
theorem negated_witness : section15Verdict factsNotProcured = StatutoryVerdict.negated := by
  decide

/-- Holds witness: all three elements hold. -/
theorem holds_witness : section15Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: the five-year element flips Holds to Negated, one element apart. -/
theorem boundary_witness :
    section15Verdict { factsAct with innerhalbFuenfJahreFrist := true } = StatutoryVerdict.holds ∧
    section15Verdict { factsAct with innerhalbFuenfJahreFrist := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element. -/
theorem holds_requires_all_elements (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.holds) :
    f.bescheinigungVorliegt = true ∧ f.erwirktDurchTauschungOderAngaben = true ∧
    f.innerhalbFuenfJahreFrist = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no certificate is present. -/
theorem silent_requires_no_certificate (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.silent) :
    f.bescheinigungVorliegt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BvfgS15
