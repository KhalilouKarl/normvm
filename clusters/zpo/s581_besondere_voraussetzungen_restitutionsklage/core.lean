import NormVM.DeonticCore

-- ZPO § 581 Abs. 1 (besondere Voraussetzungen der Restitutionsklage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS581

open NormVM.DeonticCore

/-- Conditions of ZPO § 581 Abs. 1 as Boolean facts about one Restitutionsklage. -/
structure Section581Facts where
  /-- Trigger: In den Fällen des vorhergehenden Paragraphen Nummern 1 bis 5. -/
  restitutionsgrundNr1Bis5 : Bool
  /-- First alternative: wegen der Straftat ist eine rechtskräftige Verurteilung ergangen. -/
  verurteilungWegenStraftat : Bool
  /-- Second alternative: Einleitung oder Durchführung eines Strafverfahrens kann aus anderen
      Gründen als wegen Mangels an Beweis nicht erfolgen. -/
  strafverfahrenNichtMoeglich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the case is not one of Nummern 1 bis 5;
    Holds when at least one of the two alternatives holds; otherwise Negated. -/
def section581Verdict (f : Section581Facts) : StatutoryVerdict :=
  if f.restitutionsgrundNr1Bis5 then
    (if f.verurteilungWegenStraftat || f.strafverfahrenNichtMoeglich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not one of the cases of Nummern 1 bis 5: § 581 Abs. 1 is not engaged. -/
def factsSilent : Section581Facts :=
  { restitutionsgrundNr1Bis5 := false, verurteilungWegenStraftat := false,
    strafverfahrenNichtMoeglich := false }

/-- Case of Nummern 1 bis 5 with a final conviction for the offence. -/
def factsHolds : Section581Facts :=
  { restitutionsgrundNr1Bis5 := true, verurteilungWegenStraftat := true,
    strafverfahrenNichtMoeglich := false }

/-- Same case, but no conviction and no impossibility of criminal proceedings. -/
def factsNegated : Section581Facts :=
  { restitutionsgrundNr1Bis5 := true, verurteilungWegenStraftat := false,
    strafverfahrenNichtMoeglich := false }

/-- Same case, no conviction, but criminal proceedings cannot take place for other reasons. -/
def factsHoldsAlt2 : Section581Facts :=
  { restitutionsgrundNr1Bis5 := true, verurteilungWegenStraftat := false,
    strafverfahrenNichtMoeglich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section581Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section581Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section581Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the conviction alternative from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    section581Verdict factsHolds = StatutoryVerdict.holds ∧
    section581Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the case of Nummern 1 bis 5 and at least one of the two alternatives. -/
theorem holds_requires_some_alternative (f : Section581Facts)
    (h : section581Verdict f = StatutoryVerdict.holds) :
    f.restitutionsgrundNr1Bis5 = true ∧
    (f.verurteilungWegenStraftat = true ∨ f.strafverfahrenNichtMoeglich = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the case is not one of Nummern 1 bis 5. -/
theorem silent_requires_no_trigger (f : Section581Facts)
    (h : section581Verdict f = StatutoryVerdict.silent) :
    f.restitutionsgrundNr1Bis5 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS581
