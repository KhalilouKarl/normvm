import NormVM.DeonticCore

-- KrWG § 18 Absatz 1 (Anzeigeverfahren für Sammlungen): formal definition of the notification duty.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KrwgS18

open NormVM.DeonticCore

/-- The four conditions of § 18 Absatz 1 as Boolean facts about one collection. -/
structure Section18Facts where
  /-- E1: gemeinnützige Sammlung (§ 17 Absatz 2 Satz 1 Nummer 3) oder gewerbliche Sammlung (Nummer 4). -/
  collectionInScope : Bool
  /-- E2: Anzeige durch den Träger der Sammlung. -/
  filedByCarrier : Bool
  /-- E3: Anzeige an die zuständige Behörde. -/
  filedWithCompetentAuthority : Bool
  /-- E4: Anzeige spätestens drei Monate vor der beabsichtigten Aufnahme. -/
  filedThreeMonthsBeforeStart : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 18 Absatz 1 conditions that hold (0 to 4). -/
def Section18Facts.satisfiedCount (f : Section18Facts) : Nat :=
  cond f.collectionInScope 1 0 + cond f.filedByCarrier 1 0
    + cond f.filedWithCompetentAuthority 1 0 + cond f.filedThreeMonthsBeforeStart 1 0

/-- Three-valued verdict. Silent when the collection is not in scope;
    Holds only when all four conditions hold; otherwise Negated. -/
def section18Verdict (f : Section18Facts) : StatutoryVerdict :=
  if f.collectionInScope then
    (if f.filedByCarrier && f.filedWithCompetentAuthority && f.filedThreeMonthsBeforeStart
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Collection outside § 17 Absatz 2 Satz 1 Nummer 3 and 4: § 18 Absatz 1 is not engaged. -/
def factsSilent : Section18Facts :=
  { collectionInScope := false, filedByCarrier := false,
    filedWithCompetentAuthority := false, filedThreeMonthsBeforeStart := false }

/-- In-scope collection notified by a third party to the authority, in time (3 of 4 conditions). -/
def factsNotByCarrier : Section18Facts :=
  { collectionInScope := true, filedByCarrier := false,
    filedWithCompetentAuthority := true, filedThreeMonthsBeforeStart := true }

/-- In-scope collection, notified by the carrier to the competent authority in time (4 of 4). -/
def factsNotified : Section18Facts :=
  { collectionInScope := true, filedByCarrier := true,
    filedWithCompetentAuthority := true, filedThreeMonthsBeforeStart := true }

/-- In-scope collection notified by the carrier to the competent authority, but too late (3 of 4). -/
def factsLate : Section18Facts :=
  { collectionInScope := true, filedByCarrier := true,
    filedWithCompetentAuthority := true, filedThreeMonthsBeforeStart := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a notification not made by the carrier is incomplete under § 18 Absatz 1. -/
theorem negated_witness : section18Verdict factsNotByCarrier = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an in-scope collection notified by the carrier, to the authority, in time. -/
theorem holds_witness : section18Verdict factsNotified = StatutoryVerdict.holds := by
  decide

/-- Boundary transition on the timing condition: the same notification flips from Holds to Negated
    when it is filed less than three months before the intended start. -/
theorem boundary_witness :
    factsNotified.satisfiedCount = 4 ∧ factsLate.satisfiedCount = 3 ∧
    section18Verdict factsNotified = StatutoryVerdict.holds ∧
    section18Verdict factsLate = StatutoryVerdict.negated ∧
    factsNotified.satisfiedCount = factsLate.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 18 Absatz 1 condition. -/
theorem holds_requires_all_elements (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.holds) :
    f.collectionInScope = true ∧ f.filedByCarrier = true ∧
    f.filedWithCompetentAuthority = true ∧ f.filedThreeMonthsBeforeStart = true := by
  cases f with
  | mk c b a t =>
    cases c <;> cases b <;> cases a <;> cases t <;> revert h <;> decide

/-- Silent is reached only when the collection is not in scope. -/
theorem silent_requires_no_collection (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.silent) :
    f.collectionInScope = false := by
  cases f with
  | mk c b a t =>
    cases c <;> cases b <;> cases a <;> cases t <;> revert h <;> decide

end NormVM.Clusters.KrwgS18
