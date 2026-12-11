import NormVM.DeonticCore

-- EStG § 7a Abs. 8 (Verzeichnis für erhöhte Absetzungen bei Betriebsvermögen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS7a

open NormVM.DeonticCore

/-- Conditions of EStG § 7a Abs. 8 as Boolean facts about one depreciable asset. -/
structure Section7aAbs8Facts where
  /-- Trigger: das Wirtschaftsgut gehört zu einem Betriebsvermögen. -/
  betriebsvermoegen : Bool
  /-- Satz 1: die erhöhten Absetzungen sind in das besondere, laufend zu führende Verzeichnis aufgenommen. -/
  inVerzeichnisAufgenommen : Bool
  /-- Satz 2: die Angaben sind aus der Buchführung ersichtlich. -/
  angabenAusBuchfuehrungErsichtlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the asset does not belong to a Betriebsvermögen;
    Holds when the list entry exists or the details are apparent from the bookkeeping;
    otherwise Negated. -/
def section7aAbs8Verdict (f : Section7aAbs8Facts) : StatutoryVerdict :=
  if f.betriebsvermoegen then
    (if f.inVerzeichnisAufgenommen || f.angabenAusBuchfuehrungErsichtlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Asset outside a Betriebsvermögen: § 7a Abs. 8 is not engaged. -/
def factsSilent : Section7aAbs8Facts :=
  { betriebsvermoegen := false, inVerzeichnisAufgenommen := false,
    angabenAusBuchfuehrungErsichtlich := false }

/-- Business asset, entry in the list present, details not apparent from bookkeeping. -/
def factsHolds : Section7aAbs8Facts :=
  { betriebsvermoegen := true, inVerzeichnisAufgenommen := true,
    angabenAusBuchfuehrungErsichtlich := false }

/-- Business asset, no list entry, but details apparent from bookkeeping (Satz 2). -/
def factsHoldsViaBuchfuehrung : Section7aAbs8Facts :=
  { betriebsvermoegen := true, inVerzeichnisAufgenommen := false,
    angabenAusBuchfuehrungErsichtlich := true }

/-- Business asset, neither list entry nor apparent details. -/
def factsNegated : Section7aAbs8Facts :=
  { betriebsvermoegen := true, inVerzeichnisAufgenommen := false,
    angabenAusBuchfuehrungErsichtlich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section7aAbs8Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section7aAbs8Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section7aAbs8Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the same business asset with the list entry (Holds) versus without it and without
    apparent details (Negated). Only `inVerzeichnisAufgenommen` differs. -/
theorem boundary_witness :
    section7aAbs8Verdict factsHolds = StatutoryVerdict.holds ∧
    section7aAbs8Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Boundary for the trigger: the business-asset element flips the verdict to Silent. -/
theorem trigger_boundary_witness :
    section7aAbs8Verdict factsHolds = StatutoryVerdict.holds ∧
    section7aAbs8Verdict
      { factsHolds with betriebsvermoegen := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives of Satz 1 and Satz 2. -/
theorem holds_requires_trigger_and_alternative (f : Section7aAbs8Facts)
    (h : section7aAbs8Verdict f = StatutoryVerdict.holds) :
    f.betriebsvermoegen = true ∧
    (f.inVerzeichnisAufgenommen = true ∨ f.angabenAusBuchfuehrungErsichtlich = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the asset does not belong to a Betriebsvermögen. -/
theorem silent_requires_no_betriebsvermoegen (f : Section7aAbs8Facts)
    (h : section7aAbs8Verdict f = StatutoryVerdict.silent) :
    f.betriebsvermoegen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS7a
