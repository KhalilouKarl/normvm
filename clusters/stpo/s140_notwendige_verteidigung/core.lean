import NormVM.DeonticCore

-- StPO § 140 Abs. 1 Nr. 11 (notwendige Verteidigung bei seh-, hör- oder sprachbehindertem Beschuldigten).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS140

open NormVM.DeonticCore

/-- The three elements of StPO § 140 Abs. 1 Nr. 11 as Boolean facts about one case. -/
structure Section140Facts where
  /-- T1: ein Beschuldigter. -/
  beschuldigter : Bool
  /-- T2: seh-, hör- oder sprachbehindert. -/
  sinnesbehindert : Bool
  /-- T3: beantragt die Bestellung (eines Verteidigers). -/
  bestellungBeantragt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Beschuldigter; Holds only when all three
    elements hold; otherwise Negated. -/
def s140Verdict (f : Section140Facts) : StatutoryVerdict :=
  if f.beschuldigter then
    (if f.sinnesbehindert && f.bestellungBeantragt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a Beschuldigter: Nr. 11 is not engaged. -/
def factsSilent : Section140Facts :=
  { beschuldigter := false, sinnesbehindert := true, bestellungBeantragt := true }

/-- Beschuldigter without a sensory or speech impairment: Negated. -/
def factsNotImpaired : Section140Facts :=
  { beschuldigter := true, sinnesbehindert := false, bestellungBeantragt := true }

/-- Impaired Beschuldigter who has requested a defender: Holds. -/
def factsHolds : Section140Facts :=
  { beschuldigter := true, sinnesbehindert := true, bestellungBeantragt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : s140Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s140Verdict factsNotImpaired = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s140Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the impairment element (T2) turns Negated into Holds. -/
theorem boundary_witness :
    s140Verdict factsNotImpaired = StatutoryVerdict.negated ∧
    s140Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNotImpaired.sinnesbehindert = false ∧ factsHolds.sinnesbehindert = true ∧
    factsNotImpaired.beschuldigter = factsHolds.beschuldigter ∧
    factsNotImpaired.bestellungBeantragt = factsHolds.bestellungBeantragt := by
  decide

/-- Holds forces every element T1, T2 and T3. -/
theorem holds_requires_all_elements (f : Section140Facts)
    (h : s140Verdict f = StatutoryVerdict.holds) :
    f.beschuldigter = true ∧ f.sinnesbehindert = true ∧ f.bestellungBeantragt = true := by
  cases f with
  | mk b s r =>
    cases b <;> cases s <;> cases r <;> revert h <;> decide

end NormVM.Clusters.StpoS140
