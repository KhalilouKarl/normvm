import NormVM.DeonticCore

-- EStG § 43b Abs. 1 Satz 1 und Satz 4 (Freistellung der Kapitalertragsteuer auf Antrag): Tatbestand.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS43b

open NormVM.DeonticCore

/-- Conditions of EStG § 43b Abs. 1 Satz 1 and Satz 4 as Boolean facts about one distribution. -/
structure Section43bFacts where
  /-- Trigger: Kapitalerträge nach § 20 Abs. 1 Nr. 1 fließen aus Ausschüttungen einer Tochtergesellschaft zu. -/
  kapitalertragAusTochter : Bool
  /-- Satz 1: auf Antrag. -/
  aufAntrag : Bool
  /-- Satz 1: Empfänger ist eine Muttergesellschaft ohne Sitz oder Geschäftsleitung im Inland,
      oder deren EU-Betriebsstätte. -/
  recipientForeignParentOrEuPe : Bool
  /-- Satz 4: Zufluss anlässlich der Liquidation oder Umwandlung der Tochtergesellschaft (Ausnahme). -/
  liquidationOderUmwandlung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no distribution from a subsidiary is involved;
    Holds only when relief is requested, the recipient qualifies and the liquidation or
    transformation exception is absent; otherwise Negated. -/
def section43bVerdict (f : Section43bFacts) : StatutoryVerdict :=
  if f.kapitalertragAusTochter then
    (if f.aufAntrag && f.recipientForeignParentOrEuPe && !f.liquidationOderUmwandlung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No distribution from a subsidiary: § 43b Abs. 1 is not engaged. -/
def factsSilent : Section43bFacts :=
  { kapitalertragAusTochter := false, aufAntrag := false,
    recipientForeignParentOrEuPe := false, liquidationOderUmwandlung := false }

/-- Distribution from a subsidiary, relief requested, qualifying recipient, no exception. -/
def factsHolds : Section43bFacts :=
  { kapitalertragAusTochter := true, aufAntrag := true,
    recipientForeignParentOrEuPe := true, liquidationOderUmwandlung := false }

/-- Same as factsHolds, but the liquidation or transformation exception applies. -/
def factsLiquidation : Section43bFacts :=
  { kapitalertragAusTochter := true, aufAntrag := true,
    recipientForeignParentOrEuPe := true, liquidationOderUmwandlung := true }

/-- Distribution from a subsidiary without request and with a non-qualifying recipient. -/
def factsMultiFail : Section43bFacts :=
  { kapitalertragAusTochter := true, aufAntrag := false,
    recipientForeignParentOrEuPe := false, liquidationOderUmwandlung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 4 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section43bVerdict factsHolds = StatutoryVerdict.holds ∧
    section43bVerdict factsLiquidation = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the absence of the Satz 4 exception. -/
theorem holds_requires_all_elements (f : Section43bFacts)
    (h : section43bVerdict f = StatutoryVerdict.holds) :
    f.kapitalertragAusTochter = true ∧ f.aufAntrag = true ∧
    f.recipientForeignParentOrEuPe = true ∧ f.liquidationOderUmwandlung = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no distribution from a subsidiary is involved. -/
theorem silent_requires_no_trigger (f : Section43bFacts)
    (h : section43bVerdict f = StatutoryVerdict.silent) :
    f.kapitalertragAusTochter = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS43b
