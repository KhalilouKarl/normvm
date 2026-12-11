import NormVM.DeonticCore

-- EStG § 23 Abs. 1 Satz 1 Nr. 2 (Veräußerungsgeschäfte bei anderen Wirtschaftsgütern),
-- with Satz 2 (täglicher Gebrauch) and Satz 4 (zehn Jahre bei Einkünften).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS23

open NormVM.DeonticCore

/-- The five elements of EStG § 23 Abs. 1 Satz 1 Nr. 2 as Boolean facts about one disposal. -/
structure Section23Facts where
  /-- Trigger: Veräußerungsgeschäft bei anderen Wirtschaftsgütern als Grundstücken oder Rechten nach Nr. 1. -/
  veraeusserungAnderes : Bool
  /-- Zeitraum zwischen Anschaffung und Veräußerung nicht mehr als ein Jahr. -/
  zeitEinJahr : Bool
  /-- Zeitraum nicht mehr als zehn Jahre (Satz 4). -/
  zeitZehnJahre : Bool
  /-- Einkünfte aus der Nutzung als Einkunftsquelle in zumindest einem Kalenderjahr (Satz 4). -/
  einkuenfte : Bool
  /-- Gegenstand des täglichen Gebrauchs (Satz 2). -/
  taeglich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no disposal of another asset is present;
    Holds when the trigger holds, the everyday-item exclusion does not apply, and
    either the one-year period holds or the ten-year period holds with income;
    otherwise Negated. -/
def section23Verdict (f : Section23Facts) : StatutoryVerdict :=
  if f.veraeusserungAnderes then
    (if (!f.taeglich) && (f.zeitEinJahr || (f.einkuenfte && f.zeitZehnJahre))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No disposal of another asset: § 23 Abs. 1 Satz 1 Nr. 2 is not engaged. -/
def factsSilent : Section23Facts :=
  { veraeusserungAnderes := false, zeitEinJahr := false, zeitZehnJahre := false,
    einkuenfte := false, taeglich := false }

/-- Disposal within ten years with income in a calendar year (Holds by Satz 4). -/
def factsTenYearIncome : Section23Facts :=
  { veraeusserungAnderes := true, zeitEinJahr := false, zeitZehnJahre := true,
    einkuenfte := true, taeglich := false }

/-- Same disposal without income in any calendar year (Negated). -/
def factsTenYearNoIncome : Section23Facts :=
  { veraeusserungAnderes := true, zeitEinJahr := false, zeitZehnJahre := true,
    einkuenfte := false, taeglich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section23Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a disposal beyond one year without income is not covered. -/
theorem negated_witness : section23Verdict factsTenYearNoIncome = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a disposal within ten years with income in a calendar year. -/
theorem holds_witness : section23Verdict factsTenYearIncome = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the income element turns Holds into Negated. -/
theorem boundary_witness :
    section23Verdict factsTenYearIncome = StatutoryVerdict.holds ∧
    section23Verdict factsTenYearNoIncome = StatutoryVerdict.negated ∧
    factsTenYearIncome.einkuenfte = true ∧ factsTenYearNoIncome.einkuenfte = false ∧
    factsTenYearIncome.zeitZehnJahre = factsTenYearNoIncome.zeitZehnJahre ∧
    factsTenYearIncome.taeglich = factsTenYearNoIncome.taeglich ∧
    factsTenYearIncome.zeitEinJahr = factsTenYearNoIncome.zeitEinJahr := by
  decide

/-- Holds forces the trigger and excludes everyday items. -/
theorem holds_requires_trigger_and_no_everyday_item (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.holds) :
    f.veraeusserungAnderes = true ∧ f.taeglich = false := by
  cases f with
  | mk v z1 z10 e t =>
    cases v <;> cases z1 <;> cases z10 <;> cases e <;> cases t <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_disposal (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.silent) :
    f.veraeusserungAnderes = false := by
  cases f with
  | mk v z1 z10 e t =>
    cases v <;> cases z1 <;> cases z10 <;> cases e <;> cases t <;> revert h <;> decide

end NormVM.Clusters.EstgS23
