import NormVM.DeonticCore

-- BauNVO § 11 Abs. 3 Satz 1: Zulässigkeitsvorbehalt für Betriebe nach Nummer 1 bis 3.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS11

open NormVM.DeonticCore

/-- The three elements of the Satz 1 rule as Boolean facts about one operation and site. -/
structure Facts where
  /-- E1: Betrieb einer Art nach Satz 1 Nummer 1 bis 3. -/
  largeRetailType : Bool
  /-- E2: Lage im Kerngebiet. -/
  inKerngebiet : Bool
  /-- E3: Lage in einem für sie festgesetzten Sondergebiet. -/
  festgesetztesSondergebiet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E1 holds and neither
    Kerngebiet (E2) nor festgesetztes Sondergebiet (E3) applies; otherwise Negated. -/
def bauNVOS11Verdict (f : Facts) : StatutoryVerdict :=
  if f.largeRetailType then
    (if (!f.inKerngebiet) && (!f.festgesetztesSondergebiet)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an operation of a listed type: § 11 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Facts :=
  { largeRetailType := false, inKerngebiet := false, festgesetztesSondergebiet := false }

/-- Listed operation located in a Kerngebiet: the restriction does not apply. -/
def factsKern : Facts :=
  { largeRetailType := true, inKerngebiet := true, festgesetztesSondergebiet := false }

/-- Listed operation outside a Kerngebiet and outside any designated Sondergebiet. -/
def factsRestricted : Facts :=
  { largeRetailType := true, inKerngebiet := false, festgesetztesSondergebiet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : bauNVOS11Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a listed operation inside a Kerngebiet. -/
theorem negated_witness : bauNVOS11Verdict factsKern = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a listed operation outside Kerngebiet and outside a Sondergebiet. -/
theorem holds_witness : bauNVOS11Verdict factsRestricted = StatutoryVerdict.holds := by
  decide

/-- Boundary: two inputs differing only in E2 (Kerngebiet) carry different verdicts. -/
theorem boundary_witness :
    bauNVOS11Verdict factsRestricted = StatutoryVerdict.holds ∧
    bauNVOS11Verdict factsKern = StatutoryVerdict.negated ∧
    factsRestricted.largeRetailType = factsKern.largeRetailType ∧
    factsRestricted.festgesetztesSondergebiet = factsKern.festgesetztesSondergebiet ∧
    factsRestricted.inKerngebiet = false ∧ factsKern.inKerngebiet = true := by
  decide

/-- Holds forces E1 and the absence of both E2 and E3. -/
theorem holds_requires_all_elements (f : Facts)
    (h : bauNVOS11Verdict f = StatutoryVerdict.holds) :
    f.largeRetailType = true ∧ f.inKerngebiet = false ∧
    f.festgesetztesSondergebiet = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_no_listed_operation (f : Facts)
    (h : bauNVOS11Verdict f = StatutoryVerdict.silent) :
    f.largeRetailType = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BaunvoS11
