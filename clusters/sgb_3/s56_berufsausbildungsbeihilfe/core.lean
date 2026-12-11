import NormVM.DeonticCore

-- SGB 3 § 56 Abs. 1 (Berufsausbildungsbeihilfe): formal condition test for the entitlement rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb3S56

open NormVM.DeonticCore

/-- The four elements of SGB 3 § 56 Abs. 1 as Boolean facts about one case. -/
structure Sgb3S56Facts where
  /-- Trigger: Auszubildende befinden sich während einer Berufsausbildung. -/
  waehrendBerufsausbildung : Bool
  /-- Die Berufsausbildung ist förderungsfähig (Nr. 1). -/
  berufsausbildungFoerderungsfaehig : Bool
  /-- Die Auszubildenden gehören zum förderungsberechtigten Personenkreis (Nr. 2). -/
  foerderungsberechtigterPersonenkreis : Bool
  /-- Die erforderlichen Mittel zur Deckung des Gesamtbedarfs stehen nicht anderweitig zur Verfügung (Nr. 3). -/
  bedarfNichtAnderweitigGedeckt : Bool
  deriving DecidableEq, Repr

/-- Four-valued input, three-valued verdict. Silent when the trigger is absent; Holds only when all
    conditions hold; otherwise Negated. -/
def sgb3s56Verdict (f : Sgb3S56Facts) : StatutoryVerdict :=
  if f.waehrendBerufsausbildung then
    (if f.berufsausbildungFoerderungsfaehig && f.foerderungsberechtigterPersonenkreis
        && f.bedarfNichtAnderweitigGedeckt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Berufsausbildung: the rule is not engaged. -/
def factsSilent : Sgb3S56Facts :=
  { waehrendBerufsausbildung := false, berufsausbildungFoerderungsfaehig := false,
    foerderungsberechtigterPersonenkreis := false, bedarfNichtAnderweitigGedeckt := false }

/-- Berufsausbildung present, but the training is not eligible for support. -/
def factsNotEligible : Sgb3S56Facts :=
  { waehrendBerufsausbildung := true, berufsausbildungFoerderungsfaehig := false,
    foerderungsberechtigterPersonenkreis := true, bedarfNichtAnderweitigGedeckt := true }

/-- Berufsausbildung present, all conditions met. -/
def factsHolds : Sgb3S56Facts :=
  { waehrendBerufsausbildung := true, berufsausbildungFoerderungsfaehig := true,
    foerderungsberechtigterPersonenkreis := true, bedarfNichtAnderweitigGedeckt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb3s56Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: training not eligible for support. -/
theorem negated_witness : sgb3s56Verdict factsNotEligible = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements met. -/
theorem holds_witness : sgb3s56Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the eligibility element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb3s56Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb3s56Verdict { factsHolds with berufsausbildungFoerderungsfaehig := false } =
      StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger and the Nr. 3 means condition. -/
theorem holds_requires_all_elements (f : Sgb3S56Facts)
    (h : sgb3s56Verdict f = StatutoryVerdict.holds) :
    f.waehrendBerufsausbildung = true ∧ f.berufsausbildungFoerderungsfaehig = true ∧
    f.foerderungsberechtigterPersonenkreis = true ∧ f.bedarfNichtAnderweitigGedeckt = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.Sgb3S56
