import NormVM.DeonticCore

-- VwVfG § 18 Abs. 1 Satz 1 (gemeinsamer Vertreter bei mehr als 50 Beteiligten im gleichen Interesse).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS18

open NormVM.DeonticCore

/-- Conditions of VwVfG § 18 Abs. 1 Satz 1 as facts about one administrative procedure. -/
structure S18Facts where
  /-- Trigger: Anzahl der im gleichen Interesse beteiligten Personen (Schwelle: mehr als 50). -/
  personsInSameInterest : Int
  /-- Die Personen sind ohne vertreten zu sein beteiligt. -/
  unrepresented : Bool
  /-- Ohne gemeinsamen Vertreter wäre die ordnungsmäßige Durchführung des Verfahrens beeinträchtigt. -/
  impairedWithoutRepresentative : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when 50 or fewer persons participate in the same interest;
    Holds when more than 50 participate, all are unrepresented and the impairment condition holds;
    otherwise Negated. -/
def s18Verdict (f : S18Facts) : StatutoryVerdict :=
  if 50 < f.personsInSameInterest then
    (if f.unrepresented && f.impairedWithoutRepresentative then
      StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Silent: no more than 50 persons in the same interest. -/
def factsSilent : S18Facts :=
  { personsInSameInterest := 0, unrepresented := false, impairedWithoutRepresentative := false }

/-- Holds: 51 persons in the same interest, unrepresented, impairment condition met. -/
def factsHolds : S18Facts :=
  { personsInSameInterest := 51, unrepresented := true, impairedWithoutRepresentative := true }

/-- Negated: 51 persons, unrepresented, but the impairment condition is not met. -/
def factsNotImpaired : S18Facts :=
  { personsInSameInterest := 51, unrepresented := true, impairedWithoutRepresentative := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s18Verdict factsNotImpaired = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s18Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the count threshold. With all other conditions met, 51 persons give Holds and
    50 persons give Silent. -/
theorem boundary_witness :
    s18Verdict factsHolds = StatutoryVerdict.holds ∧
    s18Verdict { factsHolds with personsInSameInterest := 50 } = StatutoryVerdict.silent := by
  decide

/-- Holds forces more than 50 persons, the unrepresented condition and the impairment condition. -/
theorem holds_requires_all_elements (f : S18Facts)
    (h : s18Verdict f = StatutoryVerdict.holds) :
    50 < f.personsInSameInterest ∧ f.unrepresented = true ∧
    f.impairedWithoutRepresentative = true := by
  unfold s18Verdict at h
  split at h
  · rename_i hlt
    split at h
    · rename_i hand
      exact ⟨hlt, ((Bool.and_eq_true _ _).mp hand).1, ((Bool.and_eq_true _ _).mp hand).2⟩
    · contradiction
  · contradiction

/-- Silent is reached only when 50 or fewer persons participate in the same interest. -/
theorem silent_requires_threshold (f : S18Facts)
    (h : s18Verdict f = StatutoryVerdict.silent) :
    f.personsInSameInterest ≤ 50 := by
  unfold s18Verdict at h
  split at h
  · split at h <;> contradiction
  · rename_i hnot
    exact Int.not_lt.mp hnot

end NormVM.Clusters.VwvfgS18
