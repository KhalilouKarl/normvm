import NormVM.DeonticCore

-- AsylbLG § 5 Abs. 4 Satz 1 (Arbeitsgelegenheiten): formal condition test for the duty to take up a provided work opportunity.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AsylblgS5

open NormVM.DeonticCore

/-- The four condition elements of AsylbLG § 5 Abs. 4 Satz 1 as Boolean facts about one case. -/
structure Asylblg5Facts where
  /-- Trigger: eine Arbeitsgelegenheit wird zur Verfügung gestellt. -/
  arbeitsgelegenheitZurVerfuegungGestellt : Bool
  /-- Die Person ist arbeitsfähig. -/
  arbeitsfaehig : Bool
  /-- Die Person ist nicht erwerbstätig. -/
  nichtErwerbstaetig : Bool
  /-- Die Person ist nicht mehr im schulpflichtigen Alter. -/
  nichtSchulpflichtig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no work opportunity is provided; Holds only when all conditions hold;
    otherwise Negated. -/
def asylblg5Verdict (f : Asylblg5Facts) : StatutoryVerdict :=
  if f.arbeitsgelegenheitZurVerfuegungGestellt then
    (if f.arbeitsfaehig && f.nichtErwerbstaetig && f.nichtSchulpflichtig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No work opportunity provided: the rule is not engaged. -/
def factsSilent : Asylblg5Facts :=
  { arbeitsgelegenheitZurVerfuegungGestellt := false, arbeitsfaehig := false,
    nichtErwerbstaetig := false, nichtSchulpflichtig := false }

/-- Work opportunity provided, but the person is not nicht erwerbstätig. -/
def factsErwerbstaetig : Asylblg5Facts :=
  { arbeitsgelegenheitZurVerfuegungGestellt := true, arbeitsfaehig := true,
    nichtErwerbstaetig := false, nichtSchulpflichtig := true }

/-- Work opportunity provided, person arbeitsfähig, nicht erwerbstätig and nicht schulpflichtig: all conditions met. -/
def factsHolds : Asylblg5Facts :=
  { arbeitsgelegenheitZurVerfuegungGestellt := true, arbeitsfaehig := true,
    nichtErwerbstaetig := true, nichtSchulpflichtig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : asylblg5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: person is erwerbstätig. -/
theorem negated_witness : asylblg5Verdict factsErwerbstaetig = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : asylblg5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the arbeitsfähig element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    asylblg5Verdict factsHolds = StatutoryVerdict.holds ∧
    asylblg5Verdict { factsHolds with arbeitsfaehig := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the trigger. -/
theorem holds_requires_all_elements (f : Asylblg5Facts)
    (h : asylblg5Verdict f = StatutoryVerdict.holds) :
    f.arbeitsgelegenheitZurVerfuegungGestellt = true ∧ f.arbeitsfaehig = true ∧
    f.nichtErwerbstaetig = true ∧ f.nichtSchulpflichtig = true := by
  cases f with
  | mk t a n s =>
    cases t <;> cases a <;> cases n <;> cases s <;> revert h <;> decide

end NormVM.Clusters.AsylblgS5
