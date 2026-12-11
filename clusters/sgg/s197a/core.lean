import NormVM.DeonticCore

-- SGG § 197a Abs. 1 (Kostenregime in einem Rechtszug): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS197a

open NormVM.DeonticCore

/-- The four conditions of SGG § 197a Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure S197aFacts where
  /-- Verfahren in einem Rechtszug (trigger). -/
  inRechtszug : Bool
  /-- Der Kläger gehört zu den in § 183 genannten Personen. -/
  klaeger183 : Bool
  /-- Der Beklagte gehört zu den in § 183 genannten Personen. -/
  beklagter183 : Bool
  /-- Verfahren wegen eines überlangen Gerichtsverfahrens (§ 202 Satz 2). -/
  ueberlangesVerfahren : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict of Abs. 1 Satz 1. Silent when the proceeding is not in one Rechtszug;
    Holds when the overlong-proceeding case applies or neither party is a § 183 person;
    otherwise Negated. -/
def abs1Verdict (f : S197aFacts) : StatutoryVerdict :=
  if f.inRechtszug then
    (if f.ueberlangesVerfahren || (!f.klaeger183 && !f.beklagter183)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside a Rechtszug: Abs. 1 is not engaged. -/
def factsSilent : S197aFacts :=
  { inRechtszug := false, klaeger183 := false, beklagter183 := false,
    ueberlangesVerfahren := false }

/-- In one Rechtszug, neither party is a § 183 person, no overlong proceeding. -/
def factsHolds : S197aFacts :=
  { inRechtszug := true, klaeger183 := false, beklagter183 := false,
    ueberlangesVerfahren := false }

/-- As factsHolds, but the Kläger is a § 183 person (single element changed). -/
def factsNegated : S197aFacts :=
  { inRechtszug := true, klaeger183 := true, beklagter183 := false,
    ueberlangesVerfahren := false }

/-- As factsNegated, but the proceeding is an overlong proceeding (single element changed). -/
def factsOverlong : S197aFacts :=
  { inRechtszug := true, klaeger183 := true, beklagter183 := false,
    ueberlangesVerfahren := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : abs1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Holds witness: no party is a § 183 person. -/
theorem holds_witness : abs1Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness: the Kläger is a § 183 person and the proceeding is not overlong. -/
theorem negated_witness : abs1Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Boundary on the Kläger element: setting the Kläger to a § 183 person flips Holds to Negated. -/
theorem boundary_witness :
    abs1Verdict factsHolds = StatutoryVerdict.holds ∧
    abs1Verdict factsNegated = StatutoryVerdict.negated ∧
    factsNegated = { factsHolds with klaeger183 := true } := by
  decide

/-- Boundary on the overlong element: the overlong-proceeding condition flips Negated to Holds. -/
theorem overlong_boundary_witness :
    abs1Verdict factsNegated = StatutoryVerdict.negated ∧
    abs1Verdict factsOverlong = StatutoryVerdict.holds ∧
    factsOverlong = { factsNegated with ueberlangesVerfahren := true } := by
  decide

/-- Holds forces either the overlong-proceeding condition or the absence of both § 183 parties. -/
theorem holds_requires_condition (f : S197aFacts)
    (h : abs1Verdict f = StatutoryVerdict.holds) :
    f.ueberlangesVerfahren = true ∨ (f.klaeger183 = false ∧ f.beklagter183 = false) := by
  cases f with
  | mk r k b o =>
    cases r <;> cases k <;> cases b <;> cases o <;> revert h <;> decide

/-- Silent is reached only when the proceeding is not in one Rechtszug. -/
theorem silent_requires_no_rechtszug (f : S197aFacts)
    (h : abs1Verdict f = StatutoryVerdict.silent) :
    f.inRechtszug = false := by
  cases f with
  | mk r k b o =>
    cases r <;> cases k <;> cases b <;> cases o <;> revert h <;> decide

end NormVM.Clusters.SggS197a
