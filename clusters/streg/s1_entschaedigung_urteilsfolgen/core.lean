import NormVM.DeonticCore

-- StrEG § 1 Abs. 1 (Entschädigung für Urteilsfolgen): formal condition test for the compensation rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StregS1

open NormVM.DeonticCore

/-- The three condition elements of StrEG § 1 Abs. 1 as Boolean facts about one case. -/
structure StregS1Facts where
  /-- Trigger: Wer durch eine strafgerichtliche Verurteilung einen Schaden erlitten hat. -/
  schadenDurchVerurteilung : Bool
  /-- Die Verurteilung ist rechtskräftig geworden. -/
  verurteilungRechtskraeftig : Bool
  /-- Die Verurteilung fällt im Wiederaufnahmeverfahren oder sonst in einem Strafverfahren fort
      oder wird gemildert. -/
  verurteilungFortgefallenOderGemildert : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def stregS1Verdict (f : StregS1Facts) : StatutoryVerdict :=
  if f.schadenDurchVerurteilung then
    (if f.verurteilungRechtskraeftig && f.verurteilungFortgefallenOderGemildert
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No damage through a conviction: the rule is not engaged. -/
def factsSilent : StregS1Facts :=
  { schadenDurchVerurteilung := false, verurteilungRechtskraeftig := false,
    verurteilungFortgefallenOderGemildert := false }

/-- Damage through a conviction, but the conviction has not become final. -/
def factsNotFinal : StregS1Facts :=
  { schadenDurchVerurteilung := true, verurteilungRechtskraeftig := false,
    verurteilungFortgefallenOderGemildert := true }

/-- Damage through a final conviction that is abolished or mitigated in a criminal proceeding. -/
def factsHolds : StregS1Facts :=
  { schadenDurchVerurteilung := true, verurteilungRechtskraeftig := true,
    verurteilungFortgefallenOderGemildert := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stregS1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the conviction is not final. -/
theorem negated_witness : stregS1Verdict factsNotFinal = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : stregS1Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the abolition-or-mitigation element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    stregS1Verdict factsHolds = StatutoryVerdict.holds ∧
    stregS1Verdict { factsHolds with verurteilungFortgefallenOderGemildert := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the finality element. -/
theorem holds_requires_all_elements (f : StregS1Facts)
    (h : stregS1Verdict f = StatutoryVerdict.holds) :
    f.schadenDurchVerurteilung = true ∧ f.verurteilungRechtskraeftig = true ∧
    f.verurteilungFortgefallenOderGemildert = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StregS1
