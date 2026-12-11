import NormVM.DeonticCore

-- BEEG § 21 Abs. 1 (sachlicher Grund: Vertretung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeegS21

open NormVM.DeonticCore

/-- Conditions of BEEG § 21 Abs. 1 as Boolean facts about one fixed-term hire. -/
structure Section21Facts where
  /-- Trigger: die Person wird zur Vertretung eines anderen Arbeitnehmers eingestellt. -/
  replacementHire : Bool
  /-- Die Vertretung betrifft ein Beschäftigungsverbot, eine Elternzeit oder eine
      Arbeitsfreistellung zur Betreuung eines Kindes (Tarifvertrag, Betriebsvereinbarung
      oder einzelvertragliche Vereinbarung). -/
  absenceCauseListed : Bool
  /-- Die Einstellung erfolgt für die Dauer dieser Zeiten, zusammen oder für Teile davon. -/
  hireCoversAbsence : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the hire is not a replacement hire;
    Holds only when both the listed absence cause and the matching duration hold;
    otherwise Negated. -/
def section21Verdict (f : Section21Facts) : StatutoryVerdict :=
  if f.replacementHire then
    (if f.absenceCauseListed && f.hireCoversAbsence
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a replacement hire: § 21 Abs. 1 is not engaged. -/
def factsSilent : Section21Facts :=
  { replacementHire := false, absenceCauseListed := false, hireCoversAbsence := false }

/-- Replacement hire for a listed absence, for the duration of the absence (all conditions met). -/
def factsHolds : Section21Facts :=
  { replacementHire := true, absenceCauseListed := true, hireCoversAbsence := true }

/-- Same as factsHolds, but the hire does not match the duration of the listed absence. -/
def factsDurationMismatch : Section21Facts :=
  { replacementHire := true, absenceCauseListed := true, hireCoversAbsence := false }

/-- Replacement hire, but the absence is not one of the listed causes and the duration
    does not match (several conditions failing). -/
def factsMultiFail : Section21Facts :=
  { replacementHire := true, absenceCauseListed := false, hireCoversAbsence := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section21Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the duration condition from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section21Verdict factsHolds = StatutoryVerdict.holds ∧
    section21Verdict factsDurationMismatch = StatutoryVerdict.negated := by
  decide

/-- Holds forces the replacement hire, the listed absence cause and the matching duration. -/
theorem holds_requires_all_elements (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.holds) :
    f.replacementHire = true ∧ f.absenceCauseListed = true ∧ f.hireCoversAbsence = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the hire is not a replacement hire. -/
theorem silent_requires_no_replacement (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.silent) :
    f.replacementHire = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BeegS21
