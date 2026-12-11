import NormVM.DeonticCore

-- AktG § 192 Abs. 3 Satz 1 (Höchstbetrag des bedingten Kapitals): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS192

open NormVM.DeonticCore

/-- Elements of AktG § 192 Abs. 3 Satz 1 as facts about one conditional capital resolution.
    Amounts are in EUR cents. -/
structure Section192Facts where
  /-- Trigger: die Hauptversammlung beschließt eine bedingte Kapitalerhöhung. -/
  conditionalCapitalResolution : Bool
  /-- Abs. 3 Satz 2 oder Satz 3: eine Ausnahme vom Höchstbetrag liegt vor. -/
  exceptionSatz2Or3 : Bool
  /-- Nennbetrag des bedingten Kapitals (Euro-Cent). -/
  conditionalNominalCents : Int
  /-- Grundkapital zur Zeit der Beschlussfassung (Euro-Cent). -/
  grundkapitalCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no conditional capital resolution is made.
    Holds when an exception applies, or when the nominal amount is at most 60 per cent
    of the share capital (100 * nominal <= 60 * capital). Otherwise Negated. -/
def section192Verdict (f : Section192Facts) : StatutoryVerdict :=
  if f.conditionalCapitalResolution then
    (if f.exceptionSatz2Or3 || decide (f.conditionalNominalCents * 100 ≤ f.grundkapitalCents * 60)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No conditional capital resolution: § 192 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section192Facts :=
  { conditionalCapitalResolution := false, exceptionSatz2Or3 := false,
    conditionalNominalCents := 6000, grundkapitalCents := 10000 }

/-- Resolution with nominal amount exactly 60 per cent of the share capital, no exception. -/
def factsHolds : Section192Facts :=
  { conditionalCapitalResolution := true, exceptionSatz2Or3 := false,
    conditionalNominalCents := 6000, grundkapitalCents := 10000 }

/-- Same as factsHolds, but the nominal amount is one cent above the 60 per cent limit. -/
def factsOver : Section192Facts :=
  { conditionalCapitalResolution := true, exceptionSatz2Or3 := false,
    conditionalNominalCents := 6001, grundkapitalCents := 10000 }

/-- Resolution with nominal amount above 60 per cent, but an exception applies. -/
def factsExcepted : Section192Facts :=
  { conditionalCapitalResolution := true, exceptionSatz2Or3 := true,
    conditionalNominalCents := 9000, grundkapitalCents := 10000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section192Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section192Verdict factsOver = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section192Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: raising the nominal amount from 6000 to 6001 cents (one cent over 60 per cent of
    10000 cents) turns Holds into Negated. -/
theorem boundary_witness :
    section192Verdict factsHolds = StatutoryVerdict.holds ∧
    section192Verdict factsOver = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger: a conditional capital resolution is made. -/
theorem holds_requires_trigger (f : Section192Facts)
    (h : section192Verdict f = StatutoryVerdict.holds) :
    f.conditionalCapitalResolution = true := by
  cases f with
  | mk a b n g =>
    cases a with
    | false =>
      have hs : section192Verdict
          { conditionalCapitalResolution := false, exceptionSatz2Or3 := b,
            conditionalNominalCents := n, grundkapitalCents := g } = StatutoryVerdict.silent :=
        rfl
      rw [hs] at h
      cases h
    | true => rfl

end NormVM.Clusters.AktgS192
