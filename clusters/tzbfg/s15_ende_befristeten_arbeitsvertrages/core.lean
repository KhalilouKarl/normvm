import NormVM.DeonticCore

-- TzBfG § 15 Abs. 2 (Ende des zweckbefristeten Arbeitsvertrages): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS15

open NormVM.DeonticCore

/-- The four condition elements of TzBfG § 15 Abs. 2 as Boolean facts about one case. -/
structure Tzbfg15Facts where
  /-- Trigger: der Arbeitsvertrag ist zweckbefristet. -/
  zweckbefristeterVertrag : Bool
  /-- Der Zweck ist erreicht. -/
  zweckErreicht : Bool
  /-- Die schriftliche Unterrichtung des Arbeitnehmers über den Zeitpunkt der Zweckerreichung ist zugegangen. -/
  unterrichtungZugegangen : Bool
  /-- Zwei Wochen sind seit dem Zugang der Unterrichtung verstrichen. -/
  zweiWochenVerstrichen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three
    conditions hold; otherwise Negated. -/
def tzbfg15Verdict (f : Tzbfg15Facts) : StatutoryVerdict :=
  if f.zweckbefristeterVertrag then
    (if f.zweckErreicht && f.unterrichtungZugegangen && f.zweiWochenVerstrichen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No purpose-limited contract: the rule is not engaged. -/
def factsSilent : Tzbfg15Facts :=
  { zweckbefristeterVertrag := false, zweckErreicht := false,
    unterrichtungZugegangen := false, zweiWochenVerstrichen := false }

/-- Purpose-limited contract, but the purpose is not yet reached. -/
def factsNotReached : Tzbfg15Facts :=
  { zweckbefristeterVertrag := true, zweckErreicht := false,
    unterrichtungZugegangen := true, zweiWochenVerstrichen := true }

/-- Purpose-limited contract, purpose reached, notice received, two weeks passed: all conditions met. -/
def factsHolds : Tzbfg15Facts :=
  { zweckbefristeterVertrag := true, zweckErreicht := true,
    unterrichtungZugegangen := true, zweiWochenVerstrichen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : tzbfg15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: purpose not reached. -/
theorem negated_witness : tzbfg15Verdict factsNotReached = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : tzbfg15Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two-week element alone flips Holds to Negated.
    Before the two weeks have passed the contract does not yet end under Abs. 2. -/
theorem boundary_witness :
    tzbfg15Verdict factsHolds = StatutoryVerdict.holds ∧
    tzbfg15Verdict { factsHolds with zweiWochenVerstrichen := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the two-week element. -/
theorem holds_requires_all_elements (f : Tzbfg15Facts)
    (h : tzbfg15Verdict f = StatutoryVerdict.holds) :
    f.zweckbefristeterVertrag = true ∧ f.zweckErreicht = true ∧
    f.unterrichtungZugegangen = true ∧ f.zweiWochenVerstrichen = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.TzbfgS15
