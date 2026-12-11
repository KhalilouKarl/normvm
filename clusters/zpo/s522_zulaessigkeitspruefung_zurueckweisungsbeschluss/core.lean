import NormVM.DeonticCore

-- ZPO § 522 Abs. 2 Satz 1 (Zurückweisung der Berufung durch Beschluss): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS522

open NormVM.DeonticCore

/-- The five conditions of ZPO § 522 Abs. 2 Satz 1 as Boolean facts about one appeal. -/
structure Section522Facts where
  /-- Das Berufungsgericht ist einstimmig davon überzeugt (Satz 1). -/
  unanimousConviction : Bool
  /-- Nr. 1: die Berufung offensichtlich keine Aussicht auf Erfolg hat. -/
  noProspectOfSuccess : Bool
  /-- Nr. 2: die Rechtssache keine grundsätzliche Bedeutung hat. -/
  noFundamentalSignificance : Bool
  /-- Nr. 3: Fortbildung des Rechts oder einheitliche Rechtsprechung erfordert keine Entscheidung. -/
  noDevelopmentNeeded : Bool
  /-- Nr. 4: eine mündliche Verhandlung ist nicht geboten. -/
  noOralHearingRequired : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the court is not unanimously convinced;
    Holds only when the conviction and all four numbered conditions hold; otherwise Negated. -/
def section522Verdict (f : Section522Facts) : StatutoryVerdict :=
  if f.unanimousConviction then
    (if f.noProspectOfSuccess && f.noFundamentalSignificance
        && f.noDevelopmentNeeded && f.noOralHearingRequired
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not unanimously convinced: the norm is not engaged. -/
def factsSilent : Section522Facts :=
  { unanimousConviction := false, noProspectOfSuccess := false, noFundamentalSignificance := false,
    noDevelopmentNeeded := false, noOralHearingRequired := false }

/-- Conviction present, but the appeal has prospects of success (Nr. 1 fails). -/
def factsNr1Fails : Section522Facts :=
  { unanimousConviction := true, noProspectOfSuccess := false, noFundamentalSignificance := true,
    noDevelopmentNeeded := true, noOralHearingRequired := true }

/-- All five conditions hold. -/
def factsAll : Section522Facts :=
  { unanimousConviction := true, noProspectOfSuccess := true, noFundamentalSignificance := true,
    noDevelopmentNeeded := true, noOralHearingRequired := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section522Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: conviction present, Nr. 1 fails. -/
theorem negated_witness : section522Verdict factsNr1Fails = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: conviction and all four numbered conditions. -/
theorem holds_witness : section522Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ in exactly one element
    (Nr. 1 flips from false to true) and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    section522Verdict factsNr1Fails = StatutoryVerdict.negated ∧
    section522Verdict factsAll = StatutoryVerdict.holds ∧
    factsNr1Fails.unanimousConviction = factsAll.unanimousConviction ∧
    factsNr1Fails.noFundamentalSignificance = factsAll.noFundamentalSignificance ∧
    factsNr1Fails.noDevelopmentNeeded = factsAll.noDevelopmentNeeded ∧
    factsNr1Fails.noOralHearingRequired = factsAll.noOralHearingRequired := by
  decide

/-- Holds forces every element, including the unanimous conviction. -/
theorem holds_requires_all_elements (f : Section522Facts)
    (h : section522Verdict f = StatutoryVerdict.holds) :
    f.unanimousConviction = true ∧ f.noProspectOfSuccess = true ∧
    f.noFundamentalSignificance = true ∧ f.noDevelopmentNeeded = true ∧
    f.noOralHearingRequired = true := by
  cases f with
  | mk u p s d o =>
    cases u <;> cases p <;> cases s <;> cases d <;> cases o <;> revert h <;> decide

/-- Silent is reached only when the unanimous conviction is absent. -/
theorem silent_requires_no_conviction (f : Section522Facts)
    (h : section522Verdict f = StatutoryVerdict.silent) :
    f.unanimousConviction = false := by
  cases f with
  | mk u p s d o =>
    cases u <;> cases p <;> cases s <;> cases d <;> cases o <;> revert h <;> decide

end NormVM.Clusters.ZpoS522
