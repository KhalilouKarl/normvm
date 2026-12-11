import NormVM.DeonticCore

-- BauNVO § 21a Abs. 3 Satz 1 (Überschreitung der zulässigen Grundfläche durch überdachte
-- Stellplätze und Garagen): formal condition test for one operative rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS21a

open NormVM.DeonticCore

/-- The three condition elements of BauNVO § 21a Abs. 3 Satz 1 as facts about one case. -/
structure BaunvoS21aFacts where
  /-- Trigger: die Überschreitung der zulässigen Grundfläche erfolgt durch überdachte Stellplätze
      und Garagen. -/
  ueberdachteStellplaetzeUeberschreitung : Bool
  /-- § 19 Absatz 4 steht nicht entgegen. -/
  s19Abs4NichtEntgegen : Bool
  /-- Überschreitung als Anteil an der Fläche des Baugrundstücks, in Basispunkten (1000 = 0,1). -/
  anteilBps : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when both Boolean conditions
    hold and the exceedance is at most 1000 basis points (0,1); otherwise Negated. -/
def baunvoS21aVerdict (f : BaunvoS21aFacts) : StatutoryVerdict :=
  if f.ueberdachteStellplaetzeUeberschreitung then
    (if f.s19Abs4NichtEntgegen then
      (if f.anteilBps ≤ 1000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No covered-parking exceedance: the rule is not engaged. -/
def factsSilent : BaunvoS21aFacts :=
  { ueberdachteStellplaetzeUeberschreitung := false, s19Abs4NichtEntgegen := false,
    anteilBps := 0 }

/-- Covered-parking exceedance, but § 19 Absatz 4 stands in the way. -/
def factsBlockedBy19 : BaunvoS21aFacts :=
  { ueberdachteStellplaetzeUeberschreitung := true, s19Abs4NichtEntgegen := false,
    anteilBps := 500 }

/-- Covered-parking exceedance, § 19 Absatz 4 not opposed, exceedance within 0,1 of the plot area. -/
def factsHolds : BaunvoS21aFacts :=
  { ueberdachteStellplaetzeUeberschreitung := true, s19Abs4NichtEntgegen := true,
    anteilBps := 1000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : baunvoS21aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: § 19 Absatz 4 stands in the way. -/
theorem negated_witness : baunvoS21aVerdict factsBlockedBy19 = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met at the upper bound. -/
theorem holds_witness : baunvoS21aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the threshold 1000 versus 1001 basis points flips Holds to Negated. -/
theorem boundary_witness :
    baunvoS21aVerdict factsHolds = StatutoryVerdict.holds ∧
    baunvoS21aVerdict { factsHolds with anteilBps := 1001 } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the 1000 basis points bound. -/
theorem holds_requires_all_elements (f : BaunvoS21aFacts)
    (h : baunvoS21aVerdict f = StatutoryVerdict.holds) :
    f.ueberdachteStellplaetzeUeberschreitung = true ∧ f.s19Abs4NichtEntgegen = true ∧
    f.anteilBps ≤ 1000 := by
  cases f with
  | mk t s a =>
    unfold baunvoS21aVerdict at h
    split at h
    · split at h
      · split at h
        · exact ⟨by assumption, by assumption, by assumption⟩
        · cases h
      · cases h
    · cases h

end NormVM.Clusters.BaunvoS21a
