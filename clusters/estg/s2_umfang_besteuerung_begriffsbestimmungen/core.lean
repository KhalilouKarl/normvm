import NormVM.DeonticCore

-- EStG § 2 Abs. 1 Satz 1 (Umfang der Einkommensteuer): formal scope test for one income item.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS2

open NormVM.DeonticCore

/-- The three conditions of § 2 Abs. 1 Satz 1 as Boolean facts about one income item. -/
structure Section2Facts where
  /-- E1: Einkünfte gehören zu einer der Nummern 1 bis 7 des Satzes 1. -/
  listedIncomeKind : Bool
  /-- E2: die Einkünfte werden während unbeschränkter Einkommensteuerpflicht erzielt. -/
  realisedUnbeschraenkt : Bool
  /-- E3: inländische Einkünfte, die während beschränkter Einkommensteuerpflicht erzielt werden. -/
  inlaendischBeschraenkt : Bool
  deriving DecidableEq, Repr

/-- Three-valued scope verdict. Silent when the income is not of a listed kind;
    Holds when E1 holds and at least one of the two liability alternatives (E2, E3) holds;
    otherwise Negated. -/
def section2Verdict (f : Section2Facts) : StatutoryVerdict :=
  if f.listedIncomeKind then
    (if f.realisedUnbeschraenkt || f.inlaendischBeschraenkt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Income outside the seven listed kinds: § 2 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section2Facts :=
  { listedIncomeKind := false, realisedUnbeschraenkt := true, inlaendischBeschraenkt := false }

/-- Listed kind realised during unlimited liability, no domestic limited-liability element. -/
def factsUnbeschraenkt : Section2Facts :=
  { listedIncomeKind := true, realisedUnbeschraenkt := true, inlaendischBeschraenkt := false }

/-- Listed kind realised neither during unlimited liability nor as domestic limited-liability income. -/
def factsNeither : Section2Facts :=
  { listedIncomeKind := true, realisedUnbeschraenkt := false, inlaendischBeschraenkt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a listed kind outside both liability alternatives. -/
theorem negated_witness : section2Verdict factsNeither = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a listed kind realised during unlimited liability. -/
theorem holds_witness : section2Verdict factsUnbeschraenkt = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only E2 from false to true flips Negated to Holds. -/
theorem boundary_witness :
    section2Verdict factsNeither = StatutoryVerdict.negated ∧
    section2Verdict factsUnbeschraenkt = StatutoryVerdict.holds ∧
    factsNeither.listedIncomeKind = factsUnbeschraenkt.listedIncomeKind ∧
    factsNeither.inlaendischBeschraenkt = factsUnbeschraenkt.inlaendischBeschraenkt ∧
    factsNeither.realisedUnbeschraenkt = false ∧
    factsUnbeschraenkt.realisedUnbeschraenkt = true := by
  decide

/-- Holds forces E1, and at least one of the two liability alternatives E2 or E3. -/
theorem holds_requires_listed_and_liability (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.holds) :
    f.listedIncomeKind = true ∧
    (f.realisedUnbeschraenkt = true ∨ f.inlaendischBeschraenkt = true) := by
  cases f with
  | mk l u i =>
    cases l <;> cases u <;> cases i <;> revert h <;> decide

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_listed_kind (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.silent) :
    f.listedIncomeKind = false := by
  cases f with
  | mk l u i =>
    cases l <;> cases u <;> cases i <;> revert h <;> decide

end NormVM.Clusters.EstgS2
