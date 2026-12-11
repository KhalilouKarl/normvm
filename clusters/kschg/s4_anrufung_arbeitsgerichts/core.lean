import NormVM.DeonticCore

-- KSchG § 4 Satz 1 (Klageerhebung gegen eine Kündigung beim Arbeitsgericht).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KschgS4

open NormVM.DeonticCore

/-- The four conditions of KSchG § 4 Satz 1 as Boolean facts about one dismissal. -/
structure KschgS4Facts where
  /-- E1: Arbeitnehmer macht geltend, dass die Kündigung sozial ungerechtfertigt oder aus anderen Gründen rechtsunwirksam ist. -/
  geltendGemacht : Bool
  /-- E2: die schriftliche Kündigung ist zugegangen. -/
  zugangSchriftlich : Bool
  /-- E3: Klage beim Arbeitsgericht auf Feststellung, dass das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist. -/
  klageErhoben : Bool
  /-- E4: Klage innerhalb von drei Wochen nach Zugang der schriftlichen Kündigung erhoben. -/
  innerhalbDreiWochen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the employee asserts no defect of the dismissal;
    Holds only when E1 to E4 all hold; otherwise Negated. -/
def kschgS4Verdict (f : KschgS4Facts) : StatutoryVerdict :=
  if f.geltendGemacht then
    (if f.zugangSchriftlich && f.klageErhoben && f.innerhalbDreiWochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No assertion of a defect: § 4 is not engaged. -/
def factsSilent : KschgS4Facts :=
  { geltendGemacht := false, zugangSchriftlich := false, klageErhoben := false,
    innerhalbDreiWochen := false }

/-- Assertion made, but no action was filed (E3 fails). -/
def factsKlageFehlt : KschgS4Facts :=
  { geltendGemacht := true, zugangSchriftlich := true, klageErhoben := false,
    innerhalbDreiWochen := true }

/-- All four conditions hold. -/
def factsHolds : KschgS4Facts :=
  { geltendGemacht := true, zugangSchriftlich := true, klageErhoben := true,
    innerhalbDreiWochen := true }

/-- Action filed, but not within the stated period (E4 fails). -/
def factsFristVersaeumt : KschgS4Facts :=
  { geltendGemacht := true, zugangSchriftlich := true, klageErhoben := true,
    innerhalbDreiWochen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : kschgS4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the dismissal is challenged but no action is filed. -/
theorem negated_witness : kschgS4Verdict factsKlageFehlt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: assertion, receipt, action filed and within the period. -/
theorem holds_witness : kschgS4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the same facts with the period met (true) versus not met (false)
    differ in exactly one element and flip Holds to Negated. -/
theorem boundary_witness :
    kschgS4Verdict factsHolds = StatutoryVerdict.holds ∧
    kschgS4Verdict factsFristVersaeumt = StatutoryVerdict.negated ∧
    factsHolds.innerhalbDreiWochen = true ∧
    factsFristVersaeumt.innerhalbDreiWochen = false ∧
    factsHolds.klageErhoben = factsFristVersaeumt.klageErhoben := by
  decide

/-- Holds forces every condition of § 4 Satz 1, including the period. -/
theorem holds_requires_all_elements (f : KschgS4Facts)
    (h : kschgS4Verdict f = StatutoryVerdict.holds) :
    f.geltendGemacht = true ∧ f.zugangSchriftlich = true ∧
    f.klageErhoben = true ∧ f.innerhalbDreiWochen = true := by
  cases f with
  | mk g z k i =>
    cases g <;> cases z <;> cases k <;> cases i <;> revert h <;> decide

end NormVM.Clusters.KschgS4
