import NormVM.DeonticCore

-- EStG § 33a Abs. 1 (Unterhaltsaufwendungen für eine unterhaltene Person): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS33a

open NormVM.DeonticCore

/-- Conditions of EStG § 33a Abs. 1 Satz 1, Satz 3 and Satz 4 as Boolean facts. -/
structure S33aFacts where
  /-- Trigger: dem Steuerpflichtigen erwachsen Aufwendungen für den Unterhalt (Satz 1). -/
  aufwendungenErwachsen : Bool
  /-- Satz 1 und Satz 3: gesetzlich unterhaltsberechtigt oder gleichgestellt. -/
  unterhaltsberechtigtePerson : Bool
  /-- Satz 4 erster Halbsatz: kein Anspruch auf Freibetrag nach § 32 Abs. 6 oder Kindergeld. -/
  keinAnspruchFreibetragOderKindergeld : Bool
  /-- Satz 4 zweiter Halbsatz: kein oder nur geringes Vermögen der unterhaltenen Person. -/
  keinOderGeringesVermoegen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Aufwendungen for maintenance are incurred;
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def s33aVerdict (f : S33aFacts) : StatutoryVerdict :=
  if f.aufwendungenErwachsen then
    (if f.unterhaltsberechtigtePerson && f.keinAnspruchFreibetragOderKindergeld
        && f.keinOderGeringesVermoegen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No maintenance expenses incurred: § 33a Abs. 1 is not engaged. -/
def factsSilent : S33aFacts :=
  { aufwendungenErwachsen := false, unterhaltsberechtigtePerson := false,
    keinAnspruchFreibetragOderKindergeld := false, keinOderGeringesVermoegen := false }

/-- Expenses incurred for a legally entitled person, no competing allowance or child benefit
    claim, and minor assets: all conditions met. -/
def factsHolds : S33aFacts :=
  { aufwendungenErwachsen := true, unterhaltsberechtigtePerson := true,
    keinAnspruchFreibetragOderKindergeld := true, keinOderGeringesVermoegen := true }

/-- Same as factsHolds, but the dependent person has assets beyond the minor amount. -/
def factsVermoegen : S33aFacts :=
  { aufwendungenErwachsen := true, unterhaltsberechtigtePerson := true,
    keinAnspruchFreibetragOderKindergeld := true, keinOderGeringesVermoegen := false }

/-- Expenses incurred, but several conditions fail (no legal entitlement, a claim to
    child benefit exists, assets not minor). -/
def factsMultiFail : S33aFacts :=
  { aufwendungenErwachsen := true, unterhaltsberechtigtePerson := false,
    keinAnspruchFreibetragOderKindergeld := false, keinOderGeringesVermoegen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s33aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s33aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s33aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 4 asset condition from minor to beyond the threshold
    turns Holds into Negated. -/
theorem boundary_witness :
    s33aVerdict factsHolds = StatutoryVerdict.holds ∧
    s33aVerdict factsVermoegen = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 to be met. -/
theorem holds_requires_all_elements (f : S33aFacts)
    (h : s33aVerdict f = StatutoryVerdict.holds) :
    f.aufwendungenErwachsen = true ∧ f.unterhaltsberechtigtePerson = true ∧
    f.keinAnspruchFreibetragOderKindergeld = true ∧ f.keinOderGeringesVermoegen = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no maintenance expenses are incurred. -/
theorem silent_requires_no_expenses (f : S33aFacts)
    (h : s33aVerdict f = StatutoryVerdict.silent) :
    f.aufwendungenErwachsen = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS33a
