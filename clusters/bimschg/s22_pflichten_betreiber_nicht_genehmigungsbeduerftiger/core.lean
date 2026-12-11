import NormVM.DeonticCore

-- BImSchG § 22 Abs. 1a Satz 1 und 2 (Geräuscheinwirkungen von Kindereinrichtungen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.
-- Out of scope: § 22 Abs. 1 Satz 1 Nr. 1 bis 3, Abs. 1 Satz 2 und Abs. 2.

namespace NormVM.Clusters.BimschgS22

open NormVM.DeonticCore

/-- The three elements of § 22 Abs. 1a Satz 1 as Boolean facts about one noise impact. -/
structure Section22Facts where
  /-- E1 (Auslöser): Geräuscheinwirkungen liegen vor. -/
  noiseImpact : Bool
  /-- E2: die Einwirkungen gehen von einer Kindertageseinrichtung, einem Kinderspielplatz
      oder einer ähnlichen Einrichtung aus. -/
  childFacility : Bool
  /-- E3: die Einwirkungen werden durch Kinder hervorgerufen. -/
  causedByChildren : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no noise impact is present;
    Holds only when the facility and the child origin both hold; otherwise Negated. -/
def section22Verdict (f : Section22Facts) : StatutoryVerdict :=
  if f.noiseImpact then
    (if f.childFacility && f.causedByChildren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No noise impact at all: Abs. 1a is not engaged. -/
def factsSilent : Section22Facts :=
  { noiseImpact := false, childFacility := false, causedByChildren := false }

/-- Noise from a child facility, caused by children, with the facility element failing. -/
def factsNoFacility : Section22Facts :=
  { noiseImpact := true, childFacility := false, causedByChildren := true }

/-- Noise from a child facility, caused by children (3 of 3 elements). -/
def factsAll : Section22Facts :=
  { noiseImpact := true, childFacility := true, causedByChildren := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section22Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the facility element fails. -/
theorem negated_witness : section22Verdict factsNoFacility = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section22Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the facility element between two otherwise
    identical noise impacts changes Holds to Negated. -/
theorem boundary_witness :
    section22Verdict factsAll = StatutoryVerdict.holds ∧
    section22Verdict factsNoFacility = StatutoryVerdict.negated ∧
    factsAll.causedByChildren = factsNoFacility.causedByChildren ∧
    factsAll.noiseImpact = factsNoFacility.noiseImpact := by
  decide

/-- Holds forces every element of Abs. 1a Satz 1. -/
theorem holds_requires_all_elements (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.holds) :
    f.noiseImpact = true ∧ f.childFacility = true ∧ f.causedByChildren = true := by
  cases f with
  | mk n c k =>
    cases n <;> cases c <;> cases k <;> revert h <;> decide

/-- Silent is reached only when no noise impact is present. -/
theorem silent_requires_no_impact (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.silent) :
    f.noiseImpact = false := by
  cases f with
  | mk n c k =>
    cases n <;> cases c <;> cases k <;> revert h <;> decide

end NormVM.Clusters.BimschgS22
