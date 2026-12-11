import NormVM.DeonticCore

-- BauNVO § 12 Abs. 3 (Unzulässige Stellplätze und Garagen), Nr. 1 and Nr. 2: formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS12

open NormVM.DeonticCore

/-- The four condition elements of BauNVO § 12 Abs. 3 as Boolean facts about one case. -/
structure BaunvoS12Facts where
  /-- Baugrundstück liegt in einem reinen Wohngebiet (Nr. 1, Teil des Tatbestands). -/
  inReinemWohngebiet : Bool
  /-- Baugrundstück liegt in einem Kleinsiedlungsgebiet oder allgemeinen Wohngebiet (Nr. 2, Teil des Tatbestands). -/
  inKleinsiedlungOderAllgemeinem : Bool
  /-- Stellplätze oder Garagen sind für Lastkraftwagen, Kraftomnibusse oder Anhänger dieser Kraftfahrzeuge bestimmt (Nr. 1). -/
  fahrzeugLkwKraftomnibusOderAnhaenger : Bool
  /-- Stellplätze oder Garagen sind für Kraftfahrzeuge mit einem Eigengewicht über 3,5 Tonnen oder für Anhänger dieser Kraftfahrzeuge bestimmt (Nr. 2). -/
  kfzEigengewichtUeber35t : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when neither Baugebiet group applies; Holds when one of the two
    alternatives of Nr. 1 or Nr. 2 is fully met; otherwise Negated. -/
def baunvoS12Verdict (f : BaunvoS12Facts) : StatutoryVerdict :=
  if f.inReinemWohngebiet || f.inKleinsiedlungOderAllgemeinem then
    (if (f.inReinemWohngebiet && f.fahrzeugLkwKraftomnibusOderAnhaenger)
        || (f.inKleinsiedlungOderAllgemeinem && f.kfzEigengewichtUeber35t)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No covered Baugebiet: the rule is not engaged. -/
def factsSilent : BaunvoS12Facts :=
  { inReinemWohngebiet := false, inKleinsiedlungOderAllgemeinem := false,
    fahrzeugLkwKraftomnibusOderAnhaenger := false, kfzEigengewichtUeber35t := false }

/-- Reines Wohngebiet, but the spaces are for vehicles outside Nr. 1 and Nr. 2. -/
def factsNegated : BaunvoS12Facts :=
  { inReinemWohngebiet := true, inKleinsiedlungOderAllgemeinem := true,
    fahrzeugLkwKraftomnibusOderAnhaenger := false, kfzEigengewichtUeber35t := false }

/-- Reines Wohngebiet with spaces for Lastkraftwagen: Nr. 1 is fully met. -/
def factsHolds : BaunvoS12Facts :=
  { inReinemWohngebiet := true, inKleinsiedlungOderAllgemeinem := false,
    fahrzeugLkwKraftomnibusOderAnhaenger := true, kfzEigengewichtUeber35t := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : baunvoS12Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a covered Baugebiet, but no alternative is fully met. -/
theorem negated_witness : baunvoS12Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: Nr. 1 fully met. -/
theorem holds_witness : baunvoS12Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the vehicle element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    baunvoS12Verdict factsHolds = StatutoryVerdict.holds ∧
    baunvoS12Verdict { factsHolds with fahrzeugLkwKraftomnibusOderAnhaenger := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces a covered Baugebiet and one fully met alternative of Nr. 1 or Nr. 2. -/
theorem holds_requires_trigger_and_alternative (f : BaunvoS12Facts)
    (h : baunvoS12Verdict f = StatutoryVerdict.holds) :
    (f.inReinemWohngebiet = true ∨ f.inKleinsiedlungOderAllgemeinem = true) ∧
    ((f.inReinemWohngebiet = true ∧ f.fahrzeugLkwKraftomnibusOderAnhaenger = true) ∨
     (f.inKleinsiedlungOderAllgemeinem = true ∧ f.kfzEigengewichtUeber35t = true)) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BaunvoS12
