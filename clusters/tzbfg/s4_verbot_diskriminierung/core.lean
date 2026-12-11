import NormVM.DeonticCore

-- TzBfG § 4 Abs. 1 Satz 1 (Verbot der Diskriminierung teilzeitbeschäftigter Arbeitnehmer).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS4

open NormVM.DeonticCore

/-- The four elements of TzBfG § 4 Abs. 1 Satz 1 as Boolean facts about one situation. -/
structure Section4Facts where
  /-- E1 (trigger): teilzeitbeschäftigter Arbeitnehmer. -/
  partTimeEmployee : Bool
  /-- E2: vergleichbarer vollzeitbeschäftigter Arbeitnehmer. -/
  comparableFullTimeEmployee : Bool
  /-- E3: wegen der Teilzeitarbeit schlechter behandelt. -/
  lessFavourableBecausePartTime : Bool
  /-- E4: sachliche Gründe rechtfertigen eine unterschiedliche Behandlung. -/
  objectiveReasonsJustify : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E1, E2 and E3 hold and E4 does not;
    otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.partTimeEmployee then
    (if f.comparableFullTimeEmployee && f.lessFavourableBecausePartTime && !f.objectiveReasonsJustify
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a part-time employee: § 4 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section4Facts :=
  { partTimeEmployee := false, comparableFullTimeEmployee := false,
    lessFavourableBecausePartTime := false, objectiveReasonsJustify := false }

/-- Part-time employee, comparator present, worse treatment, no objective justification. -/
def factsHolds : Section4Facts :=
  { partTimeEmployee := true, comparableFullTimeEmployee := true,
    lessFavourableBecausePartTime := true, objectiveReasonsJustify := false }

/-- Same as factsHolds, except that objective reasons justify the different treatment. -/
def factsJustified : Section4Facts :=
  { partTimeEmployee := true, comparableFullTimeEmployee := true,
    lessFavourableBecausePartTime := true, objectiveReasonsJustify := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the different treatment is justified by objective reasons. -/
theorem negated_witness : section4Verdict factsJustified = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: unjustified worse treatment of a part-time employee. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E4, and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.objectiveReasonsJustify = false ∧
    factsJustified.objectiveReasonsJustify = true ∧
    factsHolds.partTimeEmployee = factsJustified.partTimeEmployee ∧
    factsHolds.comparableFullTimeEmployee = factsJustified.comparableFullTimeEmployee ∧
    factsHolds.lessFavourableBecausePartTime = factsJustified.lessFavourableBecausePartTime ∧
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    section4Verdict factsJustified = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1, E2 and E3 and the absence of E4. -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.partTimeEmployee = true ∧ f.comparableFullTimeEmployee = true ∧
    f.lessFavourableBecausePartTime = true ∧ f.objectiveReasonsJustify = false := by
  cases f with
  | mk p c l j =>
    cases p <;> cases c <;> cases l <;> cases j <;> revert h <;> decide

end NormVM.Clusters.TzbfgS4
