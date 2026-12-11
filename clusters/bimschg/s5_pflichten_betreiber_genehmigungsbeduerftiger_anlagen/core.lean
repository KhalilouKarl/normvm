import NormVM.DeonticCore

-- BImSchG § 5 Abs. 1 (Pflichten der Betreiber genehmigungsbedürftiger Anlagen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BimschgS5

open NormVM.DeonticCore

/-- Trigger plus the four cumulative requirements of § 5 Abs. 1 Nr. 1 to 4, as Boolean facts. -/
structure Section5Facts where
  /-- Subject: genehmigungsbedürftige Anlage. -/
  anlageGenehmigungsbeduerftig : Bool
  /-- Nr. 1: schädliche Umwelteinwirkungen und sonstige Gefahren, erhebliche Nachteile und
      erhebliche Belästigungen können nicht hervorgerufen werden. -/
  nr1KeineSchaedlichenUmwelteinwirkungen : Bool
  /-- Nr. 2: Vorsorge gegen schädliche Umwelteinwirkungen wird getroffen. -/
  nr2VorsorgeStandDerTechnik : Bool
  /-- Nr. 3: Abfälle werden vermieden, verwertet oder ordnungsgemäß beseitigt. -/
  nr3AbfallVermeidungVerwertungBeseitigung : Bool
  /-- Nr. 4: Energie wird sparsam und effizient verwendet. -/
  nr4EnergieEffizient : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 5 Abs. 1 verdict. Silent when the installation is not genehmigungsbedürftig;
    Holds only when all four requirements hold; otherwise Negated. -/
def section5Verdict (f : Section5Facts) : StatutoryVerdict :=
  if f.anlageGenehmigungsbeduerftig then
    (if f.nr1KeineSchaedlichenUmwelteinwirkungen && f.nr2VorsorgeStandDerTechnik
        && f.nr3AbfallVermeidungVerwertungBeseitigung && f.nr4EnergieEffizient
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Subject is not a genehmigungsbedürftige Anlage: § 5 Abs. 1 is not engaged. -/
def factsSilent : Section5Facts :=
  { anlageGenehmigungsbeduerftig := false, nr1KeineSchaedlichenUmwelteinwirkungen := false,
    nr2VorsorgeStandDerTechnik := false, nr3AbfallVermeidungVerwertungBeseitigung := false,
    nr4EnergieEffizient := false }

/-- Genehmigungsbedürftige Anlage with none of the four requirements met. -/
def factsNegated : Section5Facts :=
  { anlageGenehmigungsbeduerftig := true, nr1KeineSchaedlichenUmwelteinwirkungen := false,
    nr2VorsorgeStandDerTechnik := false, nr3AbfallVermeidungVerwertungBeseitigung := false,
    nr4EnergieEffizient := false }

/-- Genehmigungsbedürftige Anlage with all four requirements met. -/
def factsHolds : Section5Facts :=
  { anlageGenehmigungsbeduerftig := true, nr1KeineSchaedlichenUmwelteinwirkungen := true,
    nr2VorsorgeStandDerTechnik := true, nr3AbfallVermeidungVerwertungBeseitigung := true,
    nr4EnergieEffizient := true }

/-- Boundary: Holds with only Nr. 4 (energy use) not met. -/
def factsNr4Missing : Section5Facts :=
  { anlageGenehmigungsbeduerftig := true, nr1KeineSchaedlichenUmwelteinwirkungen := true,
    nr2VorsorgeStandDerTechnik := true, nr3AbfallVermeidungVerwertungBeseitigung := true,
    nr4EnergieEffizient := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section5Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing only Nr. 4 from Holds flips the verdict to Negated. -/
theorem boundary_witness :
    section5Verdict factsNr4Missing = StatutoryVerdict.negated ∧
    section5Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.nr4EnergieEffizient = true ∧ factsNr4Missing.nr4EnergieEffizient = false := by
  decide

/-- Holds forces the subject and all four requirements. -/
theorem holds_requires_all_elements (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.holds) :
    f.anlageGenehmigungsbeduerftig = true ∧ f.nr1KeineSchaedlichenUmwelteinwirkungen = true ∧
    f.nr2VorsorgeStandDerTechnik = true ∧ f.nr3AbfallVermeidungVerwertungBeseitigung = true ∧
    f.nr4EnergieEffizient = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the subject is not a genehmigungsbedürftige Anlage. -/
theorem silent_requires_no_subject (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.silent) :
    f.anlageGenehmigungsbeduerftig = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.BimschgS5
