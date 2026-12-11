import NormVM.DeonticCore

-- MarkenG § 14 Abs. 2 (Ausschließliches Recht des Inhabers einer Marke): Verletzungstatbestand.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MarkengS14

open NormVM.DeonticCore

/-- The three conditions of MarkenG § 14 Abs. 2 as Boolean facts about one use of a sign. -/
structure Section14Facts where
  /-- E1: Benutzung im geschäftlichen Verkehr (Abs. 2, Satzteil vor Nr. 1). -/
  imGeschaeftlichenVerkehr : Bool
  /-- E2: ohne Zustimmung des Inhabers der Marke. -/
  ohneZustimmung : Bool
  /-- E3: mindestens eine der Alternativen Nr. 1, Nr. 2 oder Nr. 3 ist erfüllt. -/
  alternativeNr1BisNr3 : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 14 Abs. 2 verdict. Silent when the use is not in business dealings;
    Holds only when every element holds; otherwise Negated. -/
def section14Verdict (f : Section14Facts) : StatutoryVerdict :=
  if f.imGeschaeftlichenVerkehr then
    (if f.ohneZustimmung && f.alternativeNr1BisNr3
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Use outside business dealings: Abs. 2 is not engaged. -/
def factsSilent : Section14Facts :=
  { imGeschaeftlichenVerkehr := false, ohneZustimmung := true, alternativeNr1BisNr3 := true }

/-- Business use with the consent of the owner: no prohibition under Abs. 2. -/
def factsConsented : Section14Facts :=
  { imGeschaeftlichenVerkehr := true, ohneZustimmung := false, alternativeNr1BisNr3 := true }

/-- Business use without consent, but no alternative Nr. 1 to Nr. 3 is met. -/
def factsNoAlternative : Section14Facts :=
  { imGeschaeftlichenVerkehr := true, ohneZustimmung := true, alternativeNr1BisNr3 := false }

/-- Business use without consent in one of the alternatives Nr. 1 to Nr. 3 (all elements hold). -/
def factsInfringing : Section14Facts :=
  { imGeschaeftlichenVerkehr := true, ohneZustimmung := true, alternativeNr1BisNr3 := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section14Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: business use with the owner's consent. -/
theorem negated_witness : section14Verdict factsConsented = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: business use without consent in one of Nr. 1 to Nr. 3. -/
theorem holds_witness : section14Verdict factsInfringing = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing the alternative Nr. 1 to Nr. 3 flips Holds to Negated,
    while every other element is kept fixed. -/
theorem boundary_witness :
    section14Verdict factsInfringing = StatutoryVerdict.holds ∧
    section14Verdict factsNoAlternative = StatutoryVerdict.negated ∧
    factsInfringing.imGeschaeftlichenVerkehr = factsNoAlternative.imGeschaeftlichenVerkehr ∧
    factsInfringing.ohneZustimmung = factsNoAlternative.ohneZustimmung := by
  decide

/-- Holds forces every § 14 Abs. 2 element. -/
theorem holds_requires_all_elements (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.holds) :
    f.imGeschaeftlichenVerkehr = true ∧ f.ohneZustimmung = true ∧
    f.alternativeNr1BisNr3 = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when the use is not in business dealings. -/
theorem silent_requires_no_business_use (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.silent) :
    f.imGeschaeftlichenVerkehr = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.MarkengS14
