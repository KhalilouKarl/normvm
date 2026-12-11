import NormVM.DeonticCore

-- EStG § 39f Abs. 1 (Faktorverfahren anstelle der Steuerklassenkombination III/V): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS39f

open NormVM.DeonticCore

/-- Conditions of EStG § 39f Abs. 1 Satz 1 to Satz 3 and Satz 4 as facts about one couple.
    The amounts Y and X are integers in cents. -/
structure Section39fFacts where
  /-- Trigger: Ehegatten, die in die Steuerklasse IV gehören. -/
  steuerklasseIvEhegatten : Bool
  /-- Satz 1: auf Antrag beider Ehegatten. -/
  antragBeiderEhegatten : Bool
  /-- Satz 3: Y, voraussichtliche Einkommensteuer beider Ehegatten nach dem Splittingverfahren, in Cent. -/
  yEinkommensteuerCents : Int
  /-- Satz 4: X, Summe der voraussichtlichen Lohnsteuer bei Steuerklasse IV, in Cent. -/
  xLohnsteuerSummeCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the couple is not in Steuerklasse IV;
    Holds only when the application of both spouses is made and Y is strictly below X
    (the factor Y : X is below 1); otherwise Negated. -/
def section39fVerdict (f : Section39fFacts) : StatutoryVerdict :=
  if f.steuerklasseIvEhegatten then
    (if f.antragBeiderEhegatten && decide (f.yEinkommensteuerCents < f.xLohnsteuerSummeCents)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not in Steuerklasse IV: § 39f is not engaged. -/
def factsSilent : Section39fFacts :=
  { steuerklasseIvEhegatten := false, antragBeiderEhegatten := false,
    yEinkommensteuerCents := 0, xLohnsteuerSummeCents := 0 }

/-- Steuerklasse IV, application by both spouses, Y below X (all conditions met). -/
def factsHolds : Section39fFacts :=
  { steuerklasseIvEhegatten := true, antragBeiderEhegatten := true,
    yEinkommensteuerCents := 1000000, xLohnsteuerSummeCents := 1500000 }

/-- Same as factsHolds, but Y is one cent below X: still below 1 as factor. -/
def factsBelowX : Section39fFacts :=
  { steuerklasseIvEhegatten := true, antragBeiderEhegatten := true,
    yEinkommensteuerCents := 1499999, xLohnsteuerSummeCents := 1500000 }

/-- Same as factsBelowX, but Y equals X: factor exactly 1, not below 1. -/
def factsEqualX : Section39fFacts :=
  { steuerklasseIvEhegatten := true, antragBeiderEhegatten := true,
    yEinkommensteuerCents := 1500000, xLohnsteuerSummeCents := 1500000 }

/-- Several conditions failing: no joint application, Y above X. -/
def factsMultiFail : Section39fFacts :=
  { steuerklasseIvEhegatten := true, antragBeiderEhegatten := false,
    yEinkommensteuerCents := 2000000, xLohnsteuerSummeCents := 1000000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section39fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section39fVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section39fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: Y one cent below X gives Holds; Y equal to X gives Negated. -/
theorem boundary_witness :
    section39fVerdict factsBelowX = StatutoryVerdict.holds ∧
    section39fVerdict factsEqualX = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the application of both spouses, and Y strictly below X. -/
theorem holds_requires_all_elements (f : Section39fFacts)
    (h : section39fVerdict f = StatutoryVerdict.holds) :
    f.steuerklasseIvEhegatten = true ∧ f.antragBeiderEhegatten = true ∧
    f.yEinkommensteuerCents < f.xLohnsteuerSummeCents := by
  unfold section39fVerdict at h
  split at h
  · rename_i hT
    split at h
    · rename_i hC
      have hA := Bool.and_eq_true_iff.mp hC
      exact ⟨hT, hA.1, of_decide_eq_true hA.2⟩
    · cases h
  · cases h

end NormVM.Clusters.EstgS39f
