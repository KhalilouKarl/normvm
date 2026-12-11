import NormVM.DeonticCore

-- VwGO § 152 Abs. 1: Ausschluss der Beschwerde gegen Entscheidungen des Oberverwaltungsgerichts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS152

open NormVM.DeonticCore

/-- Boolean facts about one decision for VwGO § 152 Abs. 1. -/
structure Section152Facts where
  /-- E1 (trigger): Entscheidung eines Oberverwaltungsgerichts. -/
  ovgDecision : Bool
  /-- E2: Vorbehalt nach § 99 Abs. 2 VwGO ist einschlägig. -/
  reserved99Abs2 : Bool
  /-- E3: Vorbehalt nach § 133 Abs. 1 VwGO ist einschlägig. -/
  reserved133Abs1 : Bool
  /-- E4: Vorbehalt nach § 17a Abs. 4 Satz 4 GVG ist einschlägig. -/
  reserved17aGvg : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no OVG decision is at issue; Holds when the
    OVG decision is at issue and no reservation applies; otherwise Negated. -/
def section152Verdict (f : Section152Facts) : StatutoryVerdict :=
  if f.ovgDecision then
    (if f.reserved99Abs2 || f.reserved133Abs1 || f.reserved17aGvg
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No OVG decision: § 152 Abs. 1 is not engaged. -/
def factsSilent : Section152Facts :=
  { ovgDecision := false, reserved99Abs2 := false, reserved133Abs1 := false,
    reserved17aGvg := false }

/-- OVG decision with no reservation: the appeal exclusion applies. -/
def factsHolds : Section152Facts :=
  { ovgDecision := true, reserved99Abs2 := false, reserved133Abs1 := false,
    reserved17aGvg := false }

/-- OVG decision with the § 99 Abs. 2 reservation: the exclusion does not apply. -/
def factsNegated : Section152Facts :=
  { ovgDecision := true, reserved99Abs2 := true, reserved133Abs1 := false,
    reserved17aGvg := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section152Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a reservation under § 99 Abs. 2 VwGO applies. -/
theorem negated_witness : section152Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: OVG decision and no reservation. -/
theorem holds_witness : section152Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the § 99 Abs. 2 element, and the verdict
    flips from Holds to Negated. -/
theorem boundary_witness :
    factsNegated = { factsHolds with reserved99Abs2 := true } ∧
    factsHolds.reserved99Abs2 = false ∧ factsNegated.reserved99Abs2 = true ∧
    section152Verdict factsHolds = StatutoryVerdict.holds ∧
    section152Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces an OVG decision and the absence of all three reservations. -/
theorem holds_requires_ovg_and_no_reservation (f : Section152Facts)
    (h : section152Verdict f = StatutoryVerdict.holds) :
    f.ovgDecision = true ∧ f.reserved99Abs2 = false ∧
    f.reserved133Abs1 = false ∧ f.reserved17aGvg = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no OVG decision is present. -/
theorem silent_requires_no_ovg_decision (f : Section152Facts)
    (h : section152Verdict f = StatutoryVerdict.silent) :
    f.ovgDecision = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS152
