import NormVM.DeonticCore

-- EStG § 4f Abs. 1 (Verteilung des Aufwands bei Übertragung von Verpflichtungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS4f

open NormVM.DeonticCore

/-- Conditions of EStG § 4f Abs. 1 Satz 1 and the exception of Satz 3 as Boolean facts. -/
structure Section4fFacts where
  /-- Trigger: Verpflichtungen werden übertragen. -/
  obligationTransferred : Bool
  /-- Satz 1: die Verpflichtungen haben beim ursprünglich Verpflichteten Ansatzverboten,
      -beschränkungen oder Bewertungsvorbehalten unterlegen. -/
  transferorRecognitionRestricted : Bool
  /-- Satz 3: ein Ausnahmefall liegt vor (Veräußerung oder Aufgabe des ganzen Betriebes oder
      Mitunternehmeranteils, Arbeitnehmerwechsel mit Pensionsansprüchen, Gewinngrenze des § 7g). -/
  distributionExclusionCase : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no obligation is transferred; Holds only when the
    transferor recognition restriction is present and no Satz 3 exception applies; otherwise Negated. -/
def section4fVerdict (f : Section4fFacts) : StatutoryVerdict :=
  if f.obligationTransferred then
    (if f.transferorRecognitionRestricted && !f.distributionExclusionCase
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No transfer of obligations: § 4f Abs. 1 is not engaged. -/
def factsSilent : Section4fFacts :=
  { obligationTransferred := false, transferorRecognitionRestricted := false,
    distributionExclusionCase := false }

/-- Transfer of obligations that were restricted at the transferor, no Satz 3 exception. -/
def factsHolds : Section4fFacts :=
  { obligationTransferred := true, transferorRecognitionRestricted := true,
    distributionExclusionCase := false }

/-- Same as factsHolds, but a Satz 3 exception case applies. -/
def factsExcluded : Section4fFacts :=
  { obligationTransferred := true, transferorRecognitionRestricted := true,
    distributionExclusionCase := true }

/-- Transfer of obligations with no restriction at the transferor and a Satz 3 exception. -/
def factsMultiFail : Section4fFacts :=
  { obligationTransferred := true, transferorRecognitionRestricted := false,
    distributionExclusionCase := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4fVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 exception case from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section4fVerdict factsHolds = StatutoryVerdict.holds ∧
    section4fVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the transfer, the transferor restriction and the absence of the Satz 3 exception. -/
theorem holds_requires_all_elements (f : Section4fFacts)
    (h : section4fVerdict f = StatutoryVerdict.holds) :
    f.obligationTransferred = true ∧ f.transferorRecognitionRestricted = true ∧
    f.distributionExclusionCase = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no obligation is transferred. -/
theorem silent_requires_no_transfer (f : Section4fFacts)
    (h : section4fVerdict f = StatutoryVerdict.silent) :
    f.obligationTransferred = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS4f
