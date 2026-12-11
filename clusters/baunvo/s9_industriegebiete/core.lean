import NormVM.DeonticCore

-- BauNVO § 9 Abs. 3 Satz 1 Nr. 1 (Industriegebiete): formal conditions for an exceptionally
-- admissible dwelling. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.BaunvoS9

open NormVM.DeonticCore

/-- The four conditions of § 9 Abs. 3 Satz 1 Nr. 1 as Boolean facts about one dwelling. -/
structure Section9Facts where
  /-- The area is an Industriegebiet (trigger). -/
  industriegebiet : Bool
  /-- Wohnung für Aufsichts- oder Bereitschaftsperson, Betriebsinhaber oder Betriebsleiter. -/
  wohnungAufsichtOderBetriebsperson : Bool
  /-- Dem Gewerbebetrieb zugeordnet. -/
  demGewerbebetriebZugeordnet : Bool
  /-- Gegenüber dem Gewerbebetrieb in Grundfläche und Baumasse untergeordnet. -/
  untergeordnetGrundflaecheBaumasse : Bool
  deriving DecidableEq, Repr

/-- Number of the four elements that hold (0 to 4). -/
def Section9Facts.satisfiedCount (f : Section9Facts) : Nat :=
  cond f.industriegebiet 1 0 + cond f.wohnungAufsichtOderBetriebsperson 1 0
    + cond f.demGewerbebetriebZugeordnet 1 0 + cond f.untergeordnetGrundflaecheBaumasse 1 0

/-- Three-valued verdict. Silent when the area is no Industriegebiet; Holds only when all
    conditions hold; otherwise Negated. -/
def section9Verdict (f : Section9Facts) : StatutoryVerdict :=
  if f.industriegebiet then
    (if f.wohnungAufsichtOderBetriebsperson && f.demGewerbebetriebZugeordnet
        && f.untergeordnetGrundflaecheBaumasse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Industriegebiet: § 9 Abs. 3 is not engaged. -/
def factsSilent : Section9Facts :=
  { industriegebiet := false, wohnungAufsichtOderBetriebsperson := false,
    demGewerbebetriebZugeordnet := false, untergeordnetGrundflaecheBaumasse := false }

/-- Dwelling not assigned to the enterprise (3 of 4 conditions). -/
def factsNotAssigned : Section9Facts :=
  { industriegebiet := true, wohnungAufsichtOderBetriebsperson := true,
    demGewerbebetriebZugeordnet := false, untergeordnetGrundflaecheBaumasse := true }

/-- All four conditions hold (4 of 4). -/
def factsExceptional : Section9Facts :=
  { industriegebiet := true, wohnungAufsichtOderBetriebsperson := true,
    demGewerbebetriebZugeordnet := true, untergeordnetGrundflaecheBaumasse := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a dwelling not assigned to the enterprise. -/
theorem negated_witness : section9Verdict factsNotAssigned = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section9Verdict factsExceptional = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions: adding the assignment
    to the enterprise flips Negated to Holds. -/
theorem boundary_witness :
    factsNotAssigned.satisfiedCount = 3 ∧ factsExceptional.satisfiedCount = 4 ∧
    section9Verdict factsNotAssigned = StatutoryVerdict.negated ∧
    section9Verdict factsExceptional = StatutoryVerdict.holds ∧
    factsExceptional.satisfiedCount = factsNotAssigned.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of § 9 Abs. 3 Satz 1 Nr. 1. -/
theorem holds_requires_all_elements (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.holds) :
    f.industriegebiet = true ∧ f.wohnungAufsichtOderBetriebsperson = true ∧
    f.demGewerbebetriebZugeordnet = true ∧ f.untergeordnetGrundflaecheBaumasse = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the area is no Industriegebiet. -/
theorem silent_requires_no_industriegebiet (f : Section9Facts)
    (h : section9Verdict f = StatutoryVerdict.silent) :
    f.industriegebiet = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BaunvoS9
