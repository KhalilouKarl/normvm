import NormVM.DeonticCore

-- SGG § 160a Abs. 2 (Begründung der Beschwerde gegen die Nichtzulassung der Revision): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS160a

open NormVM.DeonticCore

/-- The three condition elements of SGG § 160a Abs. 2 as Boolean facts about one case. -/
structure Sgg160aFacts where
  /-- Trigger: Die Nichtzulassung der Revision wird durch Beschwerde angefochten (Abs. 1 Satz 1). -/
  beschwerdeEingelegt : Bool
  /-- Die Beschwerde wird innerhalb von zwei Monaten nach Zustellung des Urteils begründet (Abs. 2 Satz 1). -/
  begruendungInnerhalbFrist : Bool
  /-- Die Begründung bezeichnet die grundsätzliche Bedeutung, die Abweichung oder den Verfahrensmangel (Abs. 2 Satz 3). -/
  begruendungZulassungsgrund : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def sgg160aVerdict (f : Sgg160aFacts) : StatutoryVerdict :=
  if f.beschwerdeEingelegt then
    (if f.begruendungInnerhalbFrist && f.begruendungZulassungsgrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No complaint filed: the rule is not engaged. -/
def factsSilent : Sgg160aFacts :=
  { beschwerdeEingelegt := false, begruendungInnerhalbFrist := false,
    begruendungZulassungsgrund := false }

/-- Complaint filed, but the substantiation was not given within the period. -/
def factsLateGrounds : Sgg160aFacts :=
  { beschwerdeEingelegt := true, begruendungInnerhalbFrist := false,
    begruendungZulassungsgrund := true }

/-- Complaint filed and substantiated within the period, with all three conditions met. -/
def factsHolds : Sgg160aFacts :=
  { beschwerdeEingelegt := true, begruendungInnerhalbFrist := true,
    begruendungZulassungsgrund := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg160aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: substantiation outside the period. -/
theorem negated_witness : sgg160aVerdict factsLateGrounds = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg160aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the period element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg160aVerdict factsHolds = StatutoryVerdict.holds ∧
    sgg160aVerdict { factsHolds with begruendungInnerhalbFrist := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the content element. -/
theorem holds_requires_all_elements (f : Sgg160aFacts)
    (h : sgg160aVerdict f = StatutoryVerdict.holds) :
    f.beschwerdeEingelegt = true ∧ f.begruendungInnerhalbFrist = true ∧
    f.begruendungZulassungsgrund = true := by
  cases f with
  | mk b p z =>
    cases b <;> cases p <;> cases z <;> revert h <;> decide

end NormVM.Clusters.SggS160a
