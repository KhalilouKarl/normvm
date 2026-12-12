import NormVM.DeonticCore

-- KStG § 23 Abs. 1 (Körperschaftsteuersatz nach Veranlagungszeitraum): formal definition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KstgS23Koerperschaftsteuer

open NormVM.DeonticCore

/-- Inputs for one claimed corporate income tax rate under § 23 Abs. 1. -/
structure KoerperschaftsteuerFacts where
  /-- Scope: the taxpayer is a Körperschaft whose zu versteuerndes Einkommen is assessed. -/
  isKoerperschaft : Bool
  /-- Veranlagungszeitraum as a calendar year. -/
  assessmentYear : Int
  /-- Rate claimed for this Veranlagungszeitraum, in percent. -/
  claimedRatePercent : Int
  deriving DecidableEq, Repr

/-- Statutory rate in percent for a Veranlagungszeitraum, as listed in § 23 Abs. 1 Nr. 1 to 6:
    15 up to 2027, 14 for 2028, 13 for 2029, 12 for 2030, 11 for 2031, 10 from 2032. -/
def koerperschaftsteuerRatePercent (year : Int) : Int :=
  if year ≤ 2027 then 15
  else if year = 2028 then 14
  else if year = 2029 then 13
  else if year = 2030 then 12
  else if year = 2031 then 11
  else 10

/-- Three-valued verdict. Silent when no Körperschaft is in scope;
    Holds when the claimed rate equals the statutory rate for the year; otherwise Negated. -/
def koerperschaftsteuerVerdict (f : KoerperschaftsteuerFacts) : StatutoryVerdict :=
  if f.isKoerperschaft then
    (if decide (f.claimedRatePercent = koerperschaftsteuerRatePercent f.assessmentYear)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Out of scope: no Körperschaft. -/
def factsSilent : KoerperschaftsteuerFacts :=
  { isKoerperschaft := false, assessmentYear := 2027, claimedRatePercent := 15 }

/-- Year 2028 with the 15 percent rate claimed: the 2027 rate does not carry over. -/
def factsNegated : KoerperschaftsteuerFacts :=
  { isKoerperschaft := true, assessmentYear := 2028, claimedRatePercent := 15 }

/-- Year 2027 with the 15 percent rate claimed: matches the statutory rate. -/
def factsHolds : KoerperschaftsteuerFacts :=
  { isKoerperschaft := true, assessmentYear := 2027, claimedRatePercent := 15 }

/-- Boundary year 2027, claimed rate 15. -/
def factsYear2027 : KoerperschaftsteuerFacts :=
  { isKoerperschaft := true, assessmentYear := 2027, claimedRatePercent := 15 }

/-- Year one above the boundary, 2028, same claimed rate 15. -/
def factsYear2028 : KoerperschaftsteuerFacts :=
  { isKoerperschaft := true, assessmentYear := 2028, claimedRatePercent := 15 }

/-- Non-empty Silent witness. -/
theorem silent_witness : koerperschaftsteuerVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: rate 15 claimed for 2028, where the statutory rate is 14. -/
theorem negated_witness : koerperschaftsteuerVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: rate 15 claimed for 2027. -/
theorem holds_witness : koerperschaftsteuerVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the year threshold 2027 versus 2028 with the same claimed rate 15:
    the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsYear2028.assessmentYear = factsYear2027.assessmentYear + 1 ∧
    koerperschaftsteuerVerdict factsYear2027 = StatutoryVerdict.holds ∧
    koerperschaftsteuerVerdict factsYear2028 = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.KstgS23Koerperschaftsteuer
