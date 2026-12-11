import NormVM.DeonticCore

-- GewStG § 11 Abs. 1 Satz 3 (Abrundung auf 100 Euro und Freibetrag bei der Kürzung): formal definition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GewstgS11Steuermesszahl

open NormVM.DeonticCore

/-- Inputs for one claimed Freibetrag deduction under § 11 Abs. 1 Satz 3. Money in EUR cents. -/
structure GewerbesteuerKuerzungFacts where
  /-- Scope: a Gewerbeertrag is being determined for trade tax. -/
  tradeTaxEngaged : Bool
  /-- Freibetrag group 1 (Satz 3 Nr. 1): natural persons and partnerships. -/
  naturalPersonOrPartnership : Bool
  /-- Freibetrag group 2 (Satz 3 Nr. 2): undertakings under § 2 Abs. 3 and the listed § 3 numbers, and undertakings of legal persons under public law. -/
  nr2Undertaking : Bool
  /-- Gewerbeertrag before rounding, in EUR cents. -/
  gewerbeertragCents : Int
  /-- Deduction claimed under the Freibetrag rule, in EUR cents. -/
  claimedDeductionCents : Int
  deriving DecidableEq, Repr

/-- Gewerbeertrag rounded down to full 100 euro (10000 cents). -/
def roundedGewerbeertragCents (x : Int) : Int :=
  (x / 10000) * 10000

/-- Freibetrag: 24 500 Euro (2450000 cents) for group 1, 5 000 Euro (500000 cents) for group 2. -/
def freibetragCents (naturalPersonOrPartnership : Bool) : Int :=
  if naturalPersonOrPartnership then 2450000 else 500000

/-- Statutory deduction: the Freibetrag, capped at the rounded Gewerbeertrag ("höchstens jedoch"). -/
def statutoryDeductionCents (f : GewerbesteuerKuerzungFacts) : Int :=
  if decide (roundedGewerbeertragCents f.gewerbeertragCents ≤ freibetragCents f.naturalPersonOrPartnership)
  then roundedGewerbeertragCents f.gewerbeertragCents
  else freibetragCents f.naturalPersonOrPartnership

/-- Three-valued verdict. Silent when no trade tax is engaged or the two Freibetrag groups
    do not apply exactly one of them; Holds when the claimed deduction equals the statutory
    deduction; otherwise Negated. -/
def gewerbesteuerKuerzungVerdict (f : GewerbesteuerKuerzungFacts) : StatutoryVerdict :=
  if f.tradeTaxEngaged && (f.naturalPersonOrPartnership != f.nr2Undertaking) then
    (if decide (f.claimedDeductionCents = statutoryDeductionCents f)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Out of scope: no trade tax engaged. -/
def factsSilent : GewerbesteuerKuerzungFacts :=
  { tradeTaxEngaged := false, naturalPersonOrPartnership := true, nr2Undertaking := false,
    gewerbeertragCents := 3000000, claimedDeductionCents := 2450000 }

/-- Gewerbeertrag EUR 30 000 with no deduction claimed, where 2450000 is due. -/
def factsNegated : GewerbesteuerKuerzungFacts :=
  { tradeTaxEngaged := true, naturalPersonOrPartnership := true, nr2Undertaking := false,
    gewerbeertragCents := 3000000, claimedDeductionCents := 0 }

/-- Gewerbeertrag EUR 30 000 with the full Freibetrag 2450000 claimed. -/
def factsHolds : GewerbesteuerKuerzungFacts :=
  { tradeTaxEngaged := true, naturalPersonOrPartnership := true, nr2Undertaking := false,
    gewerbeertragCents := 3000000, claimedDeductionCents := 2450000 }

/-- Gewerbeertrag one cent below EUR 24 500: rounds down to EUR 24 400, so the claim of 2450000 is not met. -/
def factsBelowLimit : GewerbesteuerKuerzungFacts :=
  { tradeTaxEngaged := true, naturalPersonOrPartnership := true, nr2Undertaking := false,
    gewerbeertragCents := 2449999, claimedDeductionCents := 2450000 }

/-- Gewerbeertrag exactly EUR 24 500: the full Freibetrag 2450000 is deducted. -/
def factsAtLimit : GewerbesteuerKuerzungFacts :=
  { tradeTaxEngaged := true, naturalPersonOrPartnership := true, nr2Undertaking := false,
    gewerbeertragCents := 2450000, claimedDeductionCents := 2450000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : gewerbesteuerKuerzungVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no deduction claimed where the Freibetrag applies. -/
theorem negated_witness : gewerbesteuerKuerzungVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: the full Freibetrag claimed. -/
theorem holds_witness : gewerbesteuerKuerzungVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the Freibetrag of EUR 24 500 (2450000 cents): one cent below, after
    rounding down to full 100 euro and the cap, the claim of 2450000 is Negated; at the limit it is Holds. -/
theorem boundary_witness :
    factsAtLimit.gewerbeertragCents = factsBelowLimit.gewerbeertragCents + 1 ∧
    gewerbesteuerKuerzungVerdict factsBelowLimit = StatutoryVerdict.negated ∧
    gewerbesteuerKuerzungVerdict factsAtLimit = StatutoryVerdict.holds := by
  decide

end NormVM.Clusters.GewstgS11Steuermesszahl
