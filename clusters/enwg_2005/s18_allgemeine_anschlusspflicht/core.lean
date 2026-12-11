import NormVM.DeonticCore

-- EnWG 2005 § 18 Abs. 1 Satz 1 (Allgemeine Anschlusspflicht): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Enwg2005S18

open NormVM.DeonticCore

/-- The four condition elements of EnWG 2005 § 18 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Enwg18Facts where
  /-- Trigger: Betreiber betreibt Energieversorgungsnetze der allgemeinen Versorgung von
      Letztverbrauchern im Gemeindegebiet. -/
  allgemeineVersorgungGemeindegebiet : Bool
  /-- Netzanschluss von Letztverbrauchern in Niederspannung oder Niederdruck. -/
  niederspannungOderNiederdruck : Bool
  /-- Ausnahme Nr. 1: Anschluss oder Anschlussnutzung ist für den Betreiber aus wirtschaftlichen Gründen nicht zumutbar. -/
  anschlussWirtschaftlichUnzumutbar : Bool
  /-- Ausnahme Nr. 2: Anschlussbegehren an ein L-Gasversorgungsnetz ab dem 21. Dezember 2018 mit Nachweis
      der technischen Möglichkeit und wirtschaftlichen Zumutbarkeit eines H-Gasanschlusses. -/
  ausnahmeNr2LGas : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the connection condition holds
    and neither exception applies; otherwise Negated. -/
def enwg18Verdict (f : Enwg18Facts) : StatutoryVerdict :=
  if f.allgemeineVersorgungGemeindegebiet then
    (if f.niederspannungOderNiederdruck && !f.anschlussWirtschaftlichUnzumutbar && !f.ausnahmeNr2LGas
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No general-supply network in the municipality: the rule is not engaged. -/
def factsSilent : Enwg18Facts :=
  { allgemeineVersorgungGemeindegebiet := false, niederspannungOderNiederdruck := true,
    anschlussWirtschaftlichUnzumutbar := false, ausnahmeNr2LGas := false }

/-- Duty engaged, but the connection is not low voltage or low pressure. -/
def factsNotLowVoltage : Enwg18Facts :=
  { allgemeineVersorgungGemeindegebiet := true, niederspannungOderNiederdruck := false,
    anschlussWirtschaftlichUnzumutbar := false, ausnahmeNr2LGas := false }

/-- Duty engaged, connection in low voltage, no exception: all conditions met. -/
def factsHolds : Enwg18Facts :=
  { allgemeineVersorgungGemeindegebiet := true, niederspannungOderNiederdruck := true,
    anschlussWirtschaftlichUnzumutbar := false, ausnahmeNr2LGas := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : enwg18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: connection not in low voltage or low pressure. -/
theorem negated_witness : enwg18Verdict factsNotLowVoltage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met, no exception. -/
theorem holds_witness : enwg18Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting only the Nr. 1 exception to true flips Holds to Negated. -/
theorem boundary_witness :
    enwg18Verdict factsHolds = StatutoryVerdict.holds ∧
    enwg18Verdict { factsHolds with anschlussWirtschaftlichUnzumutbar := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the low-voltage/low-pressure condition, and excludes both exceptions. -/
theorem holds_requires_all_elements (f : Enwg18Facts)
    (h : enwg18Verdict f = StatutoryVerdict.holds) :
    f.allgemeineVersorgungGemeindegebiet = true ∧ f.niederspannungOderNiederdruck = true ∧
    f.anschlussWirtschaftlichUnzumutbar = false ∧ f.ausnahmeNr2LGas = false := by
  cases f with
  | mk a n w l =>
    cases a <;> cases n <;> cases w <;> cases l <;> revert h <;> decide

end NormVM.Clusters.Enwg2005S18
