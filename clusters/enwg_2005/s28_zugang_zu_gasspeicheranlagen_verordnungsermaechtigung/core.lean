import NormVM.DeonticCore

-- EnWG 2005 § 28 Abs. 1 Satz 1–2 (Zugangspflicht) und Abs. 2 Satz 1 (Nachweis der Verweigerung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Enwg2005S28

open NormVM.DeonticCore

/-- The three elements of EnWG 2005 § 28 as Boolean facts about one case. -/
structure Enwg28Facts where
  /-- Abs. 1 Satz 1: der Zugang ist technisch oder wirtschaftlich erforderlich ("sofern"). -/
  zugangErforderlich : Bool
  /-- Abs. 1 Satz 2: Untergrundspeicher, mit Ausnahme von unterirdischen Röhrenspeichern. -/
  untergrundspeicherOhneRoehrenspeicher : Bool
  /-- Abs. 2 Satz 1: Betreiber weist nach, dass der Zugang nicht möglich oder nicht zumutbar ist. -/
  nachweisUnmoeglichOderUnzumutbar : Bool
  deriving DecidableEq, Repr

/-- Silent when neither engaging route applies; Holds when an engaging route applies and the
    operator has not proven a refusal ground; otherwise Negated. -/
def enwg28Verdict (f : Enwg28Facts) : StatutoryVerdict :=
  if f.zugangErforderlich || f.untergrundspeicherOhneRoehrenspeicher then
    (if !f.nachweisUnmoeglichOderUnzumutbar then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No engaging route: the rule is not engaged. -/
def factsSilent : Enwg28Facts :=
  { zugangErforderlich := false, untergrundspeicherOhneRoehrenspeicher := false,
    nachweisUnmoeglichOderUnzumutbar := false }

/-- Access required; no refusal ground proven: all conditions of the duty are met. -/
def factsHolds : Enwg28Facts :=
  { zugangErforderlich := true, untergrundspeicherOhneRoehrenspeicher := false,
    nachweisUnmoeglichOderUnzumutbar := false }

/-- Access required, and the operator has proven that access is not possible or not reasonable. -/
def factsNegated : Enwg28Facts :=
  { zugangErforderlich := true, untergrundspeicherOhneRoehrenspeicher := false,
    nachweisUnmoeglichOderUnzumutbar := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : enwg28Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: refusal ground proven. -/
theorem negated_witness : enwg28Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : enwg28Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transitions from the Holds case: proving the refusal ground flips Holds to Negated;
    removing the engaging route flips Holds to Silent. -/
theorem boundary_witness :
    enwg28Verdict factsHolds = StatutoryVerdict.holds ∧
    enwg28Verdict { factsHolds with nachweisUnmoeglichOderUnzumutbar := true } = StatutoryVerdict.negated ∧
    enwg28Verdict { factsHolds with zugangErforderlich := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces an engaging route to apply and the refusal ground not to be proven. -/
theorem holds_requires_all_elements (f : Enwg28Facts)
    (h : enwg28Verdict f = StatutoryVerdict.holds) :
    (f.zugangErforderlich || f.untergrundspeicherOhneRoehrenspeicher) = true ∧
    f.nachweisUnmoeglichOderUnzumutbar = false := by
  cases f with
  | mk z u n =>
    cases z <;> cases u <;> cases n <;> revert h <;> decide

end NormVM.Clusters.Enwg2005S28
