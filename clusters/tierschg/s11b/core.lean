import NormVM.DeonticCore

-- TierSchG § 11b Abs. 1 (Zucht- und Veränderungsverbot): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS11b

open NormVM.DeonticCore

/-- Conditions of TierSchG § 11b Abs. 1 (and the Abs. 3 exception) as Boolean facts. -/
structure Section11bFacts where
  /-- Trigger: Wirbeltiere werden gezüchtet oder durch biotechnische Maßnahmen verändert. -/
  breedingOrModification : Bool
  /-- Nr. 1: erblich bedingt fehlende, untaugliche oder umgestaltete Körperteile oder Organe
      führen zu Schmerzen, Leiden oder Schäden (Erwartung). -/
  nr1BodilyDefect : Bool
  /-- Nr. 2 a-c: bei den Nachkommen Verhaltensstörungen, Schmerzen bei Artgenossenkontakt
      oder Haltung nur unter Schmerzen (Erwartung). -/
  nr2OffspringDefect : Bool
  /-- Abs. 3: die Wirbeltiere sind für wissenschaftliche Zwecke notwendig (Ausnahme). -/
  scientificPurposeException : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the breeding or modification does not take place;
    Holds only when Nr. 1 or Nr. 2 is expected and the Abs. 3 exception is absent;
    otherwise Negated. -/
def section11bVerdict (f : Section11bFacts) : StatutoryVerdict :=
  if f.breedingOrModification then
    (if (f.nr1BodilyDefect || f.nr2OffspringDefect) && !f.scientificPurposeException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No breeding or modification: Abs. 1 is not engaged. -/
def factsSilent : Section11bFacts :=
  { breedingOrModification := false, nr1BodilyDefect := false, nr2OffspringDefect := false,
    scientificPurposeException := false }

/-- Breeding with an expected bodily defect under Nr. 1, no scientific-purpose exception. -/
def factsHolds : Section11bFacts :=
  { breedingOrModification := true, nr1BodilyDefect := true, nr2OffspringDefect := false,
    scientificPurposeException := false }

/-- Same as factsHolds, but the Abs. 3 scientific-purpose exception applies. -/
def factsExcluded : Section11bFacts :=
  { breedingOrModification := true, nr1BodilyDefect := true, nr2OffspringDefect := false,
    scientificPurposeException := true }

/-- Breeding with no expected defect under Nr. 1 or Nr. 2. -/
def factsNoDefect : Section11bFacts :=
  { breedingOrModification := true, nr1BodilyDefect := false, nr2OffspringDefect := false,
    scientificPurposeException := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section11bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section11bVerdict factsNoDefect = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section11bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 3 exception from absent to present turns Holds into
    Negated. -/
theorem boundary_witness :
    section11bVerdict factsHolds = StatutoryVerdict.holds ∧
    section11bVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the breeding or modification, an expected Nr. 1 or Nr. 2 result,
    and the absence of the Abs. 3 exception. -/
theorem holds_requires_all_elements (f : Section11bFacts)
    (h : section11bVerdict f = StatutoryVerdict.holds) :
    f.breedingOrModification = true ∧
    (f.nr1BodilyDefect = true ∨ f.nr2OffspringDefect = true) ∧
    f.scientificPurposeException = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the breeding or modification does not take place. -/
theorem silent_requires_no_trigger (f : Section11bFacts)
    (h : section11bVerdict f = StatutoryVerdict.silent) :
    f.breedingOrModification = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.TierschgS11b
