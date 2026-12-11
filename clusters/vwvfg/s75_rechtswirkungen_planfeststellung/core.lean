import NormVM.DeonticCore

-- VwVfG § 75 Abs. 5 (Fristen und Adressat für Ansprüche nach Abs. 4).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS75

open NormVM.DeonticCore

/-- The four § 75 Abs. 5 elements as Boolean facts about one application. -/
structure Section75Facts where
  /-- E1: Antrag auf Herstellung von Einrichtungen oder auf Entschädigung nach Abs. 4 Satz 2 und 4. -/
  claimFiled : Bool
  /-- E2: an die Planfeststellungsbehörde gerichtet. -/
  addressedToAuthority : Bool
  /-- E3: innerhalb von drei Jahren nach Kenntnis der nachteiligen Wirkungen. -/
  withinThreeYears : Bool
  /-- E4: seit Herstellung des dem Plan entsprechenden Zustands sind 30 Jahre verstrichen. -/
  thirtyYearsElapsed : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 75 Abs. 5 verdict. Silent when no claim is filed; Holds only when
    E2 and E3 hold and E4 does not; otherwise Negated. -/
def section75Verdict (f : Section75Facts) : StatutoryVerdict :=
  if f.claimFiled then
    (if f.addressedToAuthority && f.withinThreeYears && !f.thirtyYearsElapsed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No claim filed: § 75 Abs. 5 is not engaged. -/
def factsSilent : Section75Facts :=
  { claimFiled := false, addressedToAuthority := false,
    withinThreeYears := false, thirtyYearsElapsed := false }

/-- Claim filed in time, addressed to the authority, before thirty years have elapsed (Holds). -/
def factsHolds : Section75Facts :=
  { claimFiled := true, addressedToAuthority := true,
    withinThreeYears := true, thirtyYearsElapsed := false }

/-- Same as factsHolds, but the claim is not addressed to the authority (Negated). -/
def factsNotAddressed : Section75Facts :=
  { claimFiled := true, addressedToAuthority := false,
    withinThreeYears := true, thirtyYearsElapsed := false }

/-- Same as factsHolds, but filed after the three-year period (Negated). -/
def factsAfterThreeYears : Section75Facts :=
  { claimFiled := true, addressedToAuthority := true,
    withinThreeYears := false, thirtyYearsElapsed := false }

/-- Same as factsHolds, but thirty years have elapsed (Negated). -/
def factsAfterThirtyYears : Section75Facts :=
  { claimFiled := true, addressedToAuthority := true,
    withinThreeYears := true, thirtyYearsElapsed := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section75Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the claim is not addressed to the Planfeststellungsbehörde. -/
theorem negated_witness : section75Verdict factsNotAddressed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a timely claim addressed to the authority. -/
theorem holds_witness : section75Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary at the three-year period: the same application flips from Holds to Negated
    when only the timing condition E3 changes. -/
theorem boundary_witness :
    section75Verdict factsHolds = StatutoryVerdict.holds ∧
    section75Verdict factsAfterThreeYears = StatutoryVerdict.negated ∧
    factsHolds.withinThreeYears = true ∧ factsAfterThreeYears.withinThreeYears = false := by
  decide

/-- Boundary at the thirty-year period: the same application flips from Holds to Negated
    when only the exclusion condition E4 changes. -/
theorem boundary_thirty_witness :
    section75Verdict factsHolds = StatutoryVerdict.holds ∧
    section75Verdict factsAfterThirtyYears = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1 and E2 and E3, and excludes E4. -/
theorem holds_requires_all_elements (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.holds) :
    f.claimFiled = true ∧ f.addressedToAuthority = true ∧
    f.withinThreeYears = true ∧ f.thirtyYearsElapsed = false := by
  cases f with
  | mk c a w t =>
    cases c <;> cases a <;> cases w <;> cases t <;> revert h <;> decide

/-- Silent is reached only when no claim is filed. -/
theorem silent_requires_no_claim (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.silent) :
    f.claimFiled = false := by
  cases f with
  | mk c a w t =>
    cases c <;> cases a <;> cases w <;> cases t <;> revert h <;> decide

end NormVM.Clusters.VwvfgS75
