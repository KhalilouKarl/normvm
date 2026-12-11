import NormVM.DeonticCore

-- StBerG § 4 Abs. 1 (with Abs. 3) Befugnis der Lohnsteuerhilfevereine: formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS4

open NormVM.DeonticCore

/-- Conditions of StBerG § 4 Abs. 1 and Abs. 3 as Boolean facts about one help relationship. -/
structure Section4Facts where
  /-- Trigger: geschäftsmäßige Hilfe in Steuersachen wird einem Mitglied geleistet. -/
  helpInTaxMatters : Bool
  /-- Abs. 1 Nr. 1 bis 4: Einkünfte aus der aufgezählten Art. -/
  memberIncomeListed : Bool
  /-- Abs. 3 Satz 1: Einkünfte aus Land- und Forstwirtschaft, Gewerbebetrieb oder selbständiger Arbeit, oder umsatzsteuerpflichtige Umsätze. -/
  memberExcludedIncome : Bool
  /-- Abs. 3 Satz 2: die zugrundeliegenden Einnahmen sind nach § 3 EStG in voller Höhe steuerfrei. -/
  excludedIncomeExempt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no help in tax matters is given to a member;
    Holds when the listed income is present and the Abs. 3 exclusion is absent or fully exempt;
    otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.helpInTaxMatters then
    (if f.memberIncomeListed && (!f.memberExcludedIncome || f.excludedIncomeExempt)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No help in tax matters to a member: § 4 Abs. 1 is not engaged. -/
def factsSilent : Section4Facts :=
  { helpInTaxMatters := false, memberIncomeListed := false, memberExcludedIncome := false,
    excludedIncomeExempt := false }

/-- Help to a member with listed income and no Abs. 3 exclusion. -/
def factsHolds : Section4Facts :=
  { helpInTaxMatters := true, memberIncomeListed := true, memberExcludedIncome := false,
    excludedIncomeExempt := false }

/-- Help to a member with listed income, Abs. 3 exclusion present and fully exempt under Satz 2. -/
def factsHoldsExempt : Section4Facts :=
  { helpInTaxMatters := true, memberIncomeListed := true, memberExcludedIncome := true,
    excludedIncomeExempt := true }

/-- Help to a member with listed income, Abs. 3 exclusion present and not exempt. -/
def factsExcludedNotExempt : Section4Facts :=
  { helpInTaxMatters := true, memberIncomeListed := true, memberExcludedIncome := true,
    excludedIncomeExempt := false }

/-- Help to a member without listed income and with the Abs. 3 exclusion not exempt. -/
def factsMultiFail : Section4Facts :=
  { helpInTaxMatters := true, memberIncomeListed := false, memberExcludedIncome := true,
    excludedIncomeExempt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: factsExcludedNotExempt and factsHoldsExempt differ only in the Abs. 3 Satz 2
    exemption (absent versus present), and the verdict changes from Negated to Holds.
    factsHolds (no Abs. 3 exclusion) is the base Holds witness. -/
theorem boundary_witness :
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    section4Verdict factsExcludedNotExempt = StatutoryVerdict.negated ∧
    section4Verdict factsHoldsExempt = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger, the listed income, and the Abs. 3 qualification. -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.helpInTaxMatters = true ∧ f.memberIncomeListed = true ∧
    (f.memberExcludedIncome = false ∨ f.excludedIncomeExempt = true) := by
  cases f with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no help in tax matters is given to a member. -/
theorem silent_requires_no_help (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    f.helpInTaxMatters = false := by
  cases f with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.StbergS4
