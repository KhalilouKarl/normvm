import NormVM.DeonticCore

-- KSchG § 23 Abs. 2 (Geltungsbereich des Dritten Abschnitts).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KschgS23

open NormVM.DeonticCore

/-- The three modelled conditions of KSchG § 23 Abs. 2 as Boolean facts about one entity. -/
structure Section23Facts where
  /-- Betriebe und Verwaltungen (trigger). -/
  betriebOderVerwaltung : Bool
  /-- Betriebe des privaten Rechts, oder Betriebe, die von einer öffentlichen Verwaltung geführt werden. -/
  privatOderOeffentlichGefuehrt : Bool
  /-- Soweit sie wirtschaftliche Zwecke verfolgen. -/
  wirtschaftlicheZwecke : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict for Abs. 2. Silent when no Betrieb or Verwaltung is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def section23Verdict (f : Section23Facts) : StatutoryVerdict :=
  if f.betriebOderVerwaltung then
    (if f.privatOderOeffentlichGefuehrt && f.wirtschaftlicheZwecke
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Betrieb and no Verwaltung: Abs. 2 is not engaged. -/
def factsNoEntity : Section23Facts :=
  { betriebOderVerwaltung := false, privatOderOeffentlichGefuehrt := false,
    wirtschaftlicheZwecke := false }

/-- Private-law undertaking without economic purposes (2 of 3 conditions fail to hold together). -/
def factsNoEconomic : Section23Facts :=
  { betriebOderVerwaltung := true, privatOderOeffentlichGefuehrt := true,
    wirtschaftlicheZwecke := false }

/-- Private-law undertaking pursuing economic purposes (all 3 conditions). -/
def factsHolds : Section23Facts :=
  { betriebOderVerwaltung := true, privatOderOeffentlichGefuehrt := true,
    wirtschaftlicheZwecke := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section23Verdict factsNoEntity = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an undertaking without economic purposes. -/
theorem negated_witness : section23Verdict factsNoEconomic = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an undertaking of private law pursuing economic purposes. -/
theorem holds_witness : section23Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the economic-purpose condition turns Holds into Negated. -/
theorem boundary_witness :
    section23Verdict factsHolds = StatutoryVerdict.holds ∧
    section23Verdict factsNoEconomic = StatutoryVerdict.negated ∧
    factsHolds.betriebOderVerwaltung = factsNoEconomic.betriebOderVerwaltung ∧
    factsHolds.privatOderOeffentlichGefuehrt = factsNoEconomic.privatOderOeffentlichGefuehrt ∧
    factsHolds.wirtschaftlicheZwecke = true ∧
    factsNoEconomic.wirtschaftlicheZwecke = false := by
  decide

/-- Holds forces every Abs. 2 condition. -/
theorem holds_requires_all_elements (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.holds) :
    f.betriebOderVerwaltung = true ∧ f.privatOderOeffentlichGefuehrt = true ∧
    f.wirtschaftlicheZwecke = true := by
  cases f with
  | mk b p w =>
    cases b <;> cases p <;> cases w <;> revert h <;> decide

/-- Silent is reached only when no Betrieb or Verwaltung is present. -/
theorem silent_requires_no_entity (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.silent) :
    f.betriebOderVerwaltung = false := by
  cases f with
  | mk b p w =>
    cases b <;> cases p <;> cases w <;> revert h <;> decide

end NormVM.Clusters.KschgS23
