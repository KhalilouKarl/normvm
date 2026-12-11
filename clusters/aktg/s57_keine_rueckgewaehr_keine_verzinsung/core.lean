import NormVM.DeonticCore

-- AktG § 57 Abs. 1 Satz 1 (Verbot der Rückgewähr der Einlagen an Aktionäre) with the exceptions of Satz 2 to 4.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS57

open NormVM.DeonticCore

/-- Conditions of AktG § 57 Abs. 1 as Boolean facts about one payment or benefit to shareholders. -/
structure Section57Facts where
  /-- Trigger part: die Einlagen werden den Aktionären zurückgewährt (Satz 1). -/
  einlageRueckgewaehr : Bool
  /-- Satz 2: Zahlung des Erwerbspreises beim zulässigen Erwerb eigener Aktien (not a Rückgewähr). -/
  erwerbspreisEigeneAktien : Bool
  /-- Satz 3: Leistung bei Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291). -/
  beherrschungGewinnabfuehrung : Bool
  /-- Satz 3: Leistung durch einen vollwertigen Gegenleistungs- oder Rückgewähranspruch gegen den Aktionär gedeckt. -/
  gegenleistungGedeckt : Bool
  /-- Satz 4: Rückgewähr eines Aktionärsdarlehens oder entsprechende Leistung auf Forderungen. -/
  aktionaerdarlehen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Rückgewähr in the sense of Satz 1 and Satz 2 is present;
    Holds when the Rückgewähr is present and none of the exceptions of Satz 3 and 4 applies;
    otherwise Negated. -/
def section57Verdict (f : Section57Facts) : StatutoryVerdict :=
  if f.einlageRueckgewaehr && !f.erwerbspreisEigeneAktien then
    (if !f.beherrschungGewinnabfuehrung && !f.gegenleistungGedeckt && !f.aktionaerdarlehen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rückgewähr of Einlagen to shareholders: AktG § 57 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section57Facts :=
  { einlageRueckgewaehr := false, erwerbspreisEigeneAktien := false,
    beherrschungGewinnabfuehrung := true, gegenleistungGedeckt := false, aktionaerdarlehen := false }

/-- Rückgewähr present, no exception: the Satz 1 prohibition applies. -/
def factsHolds : Section57Facts :=
  { einlageRueckgewaehr := true, erwerbspreisEigeneAktien := false,
    beherrschungGewinnabfuehrung := false, gegenleistungGedeckt := false, aktionaerdarlehen := false }

/-- Same as factsHolds, but a Beherrschungs- oder Gewinnabführungsvertrag exists (Satz 3 exception). -/
def factsExcluded : Section57Facts :=
  { einlageRueckgewaehr := true, erwerbspreisEigeneAktien := false,
    beherrschungGewinnabfuehrung := true, gegenleistungGedeckt := false, aktionaerdarlehen := false }

/-- Rückgewähr present with several exceptions applying at once. -/
def factsMultiFail : Section57Facts :=
  { einlageRueckgewaehr := true, erwerbspreisEigeneAktien := false,
    beherrschungGewinnabfuehrung := true, gegenleistungGedeckt := true, aktionaerdarlehen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section57Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section57Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section57Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 Beherrschungs- oder Gewinnabführungsvertrag element
    from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section57Verdict factsHolds = StatutoryVerdict.holds ∧
    section57Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Rückgewähr and the absence of the Erwerbspreis case and of every exception. -/
theorem holds_requires_all_elements (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.holds) :
    f.einlageRueckgewaehr = true ∧ f.erwerbspreisEigeneAktien = false ∧
    f.beherrschungGewinnabfuehrung = false ∧ f.gegenleistungGedeckt = false ∧
    f.aktionaerdarlehen = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the trigger part (Rückgewähr that is not an Erwerbspreis payment) fails. -/
theorem silent_requires_no_ruckgewaehr (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.silent) :
    (f.einlageRueckgewaehr && !f.erwerbspreisEigeneAktien) = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS57
