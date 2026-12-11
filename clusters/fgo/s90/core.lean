import NormVM.DeonticCore

-- FGO § 90 (Entscheidung auf Grund mündlicher Verhandlung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS90

open NormVM.DeonticCore

/-- The four condition elements of FGO § 90 Abs. 1 and Abs. 2 as Boolean facts. -/
structure Section90Facts where
  /-- E1: Das Gericht entscheidet (§ 90 Abs. 1 Satz 1). -/
  gerichtEntscheidet : Bool
  /-- E2: soweit nichts anderes bestimmt ist. -/
  nichtsAnderesBestimmt : Bool
  /-- E3: die Entscheidung ist ein Urteil. -/
  istUrteil : Bool
  /-- E4: mit Einverständnis der Beteiligten (§ 90 Abs. 2). -/
  einverstaendnis : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the court does not decide;
    Holds when the oral-hearing basis applies; otherwise Negated. -/
def section90Verdict (f : Section90Facts) : StatutoryVerdict :=
  if f.gerichtEntscheidet then
    (if f.nichtsAnderesBestimmt && f.istUrteil && !f.einverstaendnis
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No decision by the court: § 90 is not engaged. -/
def factsSilent : Section90Facts :=
  { gerichtEntscheidet := false, nichtsAnderesBestimmt := false, istUrteil := false,
    einverstaendnis := false }

/-- A decision that is not a judgment, with no consent: Negated (Abs. 1 Satz 2). -/
def factsNonUrteil : Section90Facts :=
  { gerichtEntscheidet := true, nichtsAnderesBestimmt := true, istUrteil := false,
    einverstaendnis := false }

/-- A judgment, no other provision, no consent: Holds. -/
def factsHolds : Section90Facts :=
  { gerichtEntscheidet := true, nichtsAnderesBestimmt := true, istUrteil := true,
    einverstaendnis := false }

/-- The Holds vector with the consent element flipped: Negated (Abs. 2). -/
def factsConsent : Section90Facts :=
  { gerichtEntscheidet := true, nichtsAnderesBestimmt := true, istUrteil := true,
    einverstaendnis := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section90Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a non-judgment decision without consent. -/
theorem negated_witness : section90Verdict factsNonUrteil = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a judgment without other provision and without consent. -/
theorem holds_witness : section90Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two vectors differ only in the consent element,
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    section90Verdict factsHolds = StatutoryVerdict.holds ∧
    section90Verdict factsConsent = StatutoryVerdict.negated ∧
    factsHolds.einverstaendnis = false ∧ factsConsent.einverstaendnis = true ∧
    factsHolds.gerichtEntscheidet = factsConsent.gerichtEntscheidet ∧
    factsHolds.nichtsAnderesBestimmt = factsConsent.nichtsAnderesBestimmt ∧
    factsHolds.istUrteil = factsConsent.istUrteil := by
  decide

/-- Holds forces each required condition and the absence of consent. -/
theorem holds_requires_conditions (f : Section90Facts)
    (h : section90Verdict f = StatutoryVerdict.holds) :
    f.gerichtEntscheidet = true ∧ f.nichtsAnderesBestimmt = true ∧
    f.istUrteil = true ∧ f.einverstaendnis = false := by
  cases f with
  | mk g n u e =>
    cases g <;> cases n <;> cases u <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the court does not decide. -/
theorem silent_requires_no_decision (f : Section90Facts)
    (h : section90Verdict f = StatutoryVerdict.silent) :
    f.gerichtEntscheidet = false := by
  cases f with
  | mk g n u e =>
    cases g <;> cases n <;> cases u <;> cases e <;> revert h <;> decide

end NormVM.Clusters.FgoS90
