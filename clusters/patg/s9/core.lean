import NormVM.DeonticCore

-- PatG § 9 Satz 2 Nr. 1 (Erzeugnis, das Gegenstand des Patents ist): formal prohibition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PatgS9

open NormVM.DeonticCore

/-- The four elements of PatG § 9 Nr. 1 as Boolean facts about one act. -/
structure Section9Facts where
  /-- E1: ein Erzeugnis, das Gegenstand des Patents ist (trigger). -/
  patentedProduct : Bool
  /-- E2: Jedem Dritten (the acting person is a third party). -/
  thirdParty : Bool
  /-- E3: ohne seine Zustimmung. -/
  withoutConsent : Bool
  /-- E4: herzustellen, anzubieten, in Verkehr zu bringen, zu gebrauchen, einzuführen oder zu besitzen. -/
  listedAct : Bool
  deriving DecidableEq, Repr

/-- Number of the four elements that hold (0 to 4). -/
def Section9Facts.satisfiedCount (f : Section9Facts) : Nat :=
  cond f.patentedProduct 1 0 + cond f.thirdParty 1 0
    + cond f.withoutConsent 1 0 + cond f.listedAct 1 0

/-- Three-valued verdict. Silent when no patented product is concerned;
    Holds only when all four elements hold; otherwise Negated. -/
def section9Verdict (f : Section9Facts) : StatutoryVerdict :=
  if f.patentedProduct then
    (if f.thirdParty && f.withoutConsent && f.listedAct
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No patented product: Nr. 1 is not engaged. -/
def factsSilent : Section9Facts :=
  { patentedProduct := false, thirdParty := false, withoutConsent := false, listedAct := false }

/-- Act by a third party with consent (3 of 4 elements). -/
def factsWithConsent : Section9Facts :=
  { patentedProduct := true, thirdParty := true, withoutConsent := false, listedAct := true }

/-- Unauthorised act by a third party on a listed act (4 of 4 elements). -/
def factsHolds : Section9Facts :=
  { patentedProduct := true, thirdParty := true, withoutConsent := true, listedAct := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the act is done with the patent holder's consent. -/
theorem negated_witness : section9Verdict factsWithConsent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section9Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied elements:
    withdrawing consent (adding the missing element) flips Negated to Holds. -/
theorem boundary_witness :
    factsWithConsent.satisfiedCount = 3 ∧ factsHolds.satisfiedCount = 4 ∧
    section9Verdict factsWithConsent = StatutoryVerdict.negated ∧
    section9Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.satisfiedCount = factsWithConsent.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 9 Nr. 1 element. -/
theorem holds_requires_all_elements (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.holds) :
    f.patentedProduct = true ∧ f.thirdParty = true ∧
    f.withoutConsent = true ∧ f.listedAct = true := by
  cases f with
  | mk p t w l =>
    cases p <;> cases t <;> cases w <;> cases l <;> revert h <;> decide

end NormVM.Clusters.PatgS9
