import NormVM.DeonticCore

-- TierSchG § 10 Abs. 1 Satz 1 (Tierschutzbeauftragte): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS10

open NormVM.DeonticCore

/-- Conditions of TierSchG § 10 Abs. 1 Satz 1 as Boolean facts about one establishment. -/
structure Section10Facts where
  /-- Trigger: Einrichtung oder Betrieb, in dem Wirbeltiere oder Kopffüßer gehalten oder verwendet werden. -/
  facilityHoldsOrUsesAnimals : Bool
  /-- Nr. 1: die Tiere sind dazu bestimmt, in Tierversuchen verwendet zu werden. -/
  animalsDesignatedForExperiments : Bool
  /-- Nr. 2: deren Organe oder Gewebe sind dazu bestimmt, zu wissenschaftlichen Zwecken verwendet zu werden. -/
  organsDesignatedForScientificUse : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the establishment does not hold or use the animals;
    Holds when one of the two designations (Nr. 1 or Nr. 2) applies;
    otherwise Negated. -/
def section10Verdict (f : Section10Facts) : StatutoryVerdict :=
  if f.facilityHoldsOrUsesAnimals then
    (if f.animalsDesignatedForExperiments || f.organsDesignatedForScientificUse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No holding or use of animals in the establishment: § 10 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section10Facts :=
  { facilityHoldsOrUsesAnimals := false, animalsDesignatedForExperiments := false,
    organsDesignatedForScientificUse := false }

/-- Establishment holds or uses the animals; the animals are designated for experiments (Nr. 1). -/
def factsHolds : Section10Facts :=
  { facilityHoldsOrUsesAnimals := true, animalsDesignatedForExperiments := true,
    organsDesignatedForScientificUse := false }

/-- Establishment holds or uses the animals; neither designation applies. -/
def factsNegated : Section10Facts :=
  { facilityHoldsOrUsesAnimals := true, animalsDesignatedForExperiments := false,
    organsDesignatedForScientificUse := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section10Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section10Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 designation from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section10Verdict factsHolds = StatutoryVerdict.holds ∧
    section10Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the establishment condition and at least one of the two designations. -/
theorem holds_requires_all_elements (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.holds) :
    f.facilityHoldsOrUsesAnimals = true ∧
    (f.animalsDesignatedForExperiments = true ∨ f.organsDesignatedForScientificUse = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the establishment condition fails. -/
theorem silent_requires_no_facility (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.silent) :
    f.facilityHoldsOrUsesAnimals = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TierschgS10
