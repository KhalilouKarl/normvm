import NormVM.DeonticCore

-- EStG § 50i Abs. 1 Satz 1 (Besteuerung bestimmter Einkünfte bei Übertragung in eine
-- Personengesellschaft): formal conditions only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS50i

open NormVM.DeonticCore

/-- Conditions of EStG § 50i Abs. 1 Satz 1 Nr. 1 to 3 as Boolean facts. -/
structure Section50iFacts where
  /-- Trigger: Wirtschaftsgüter des Betriebsvermögens oder Anteile im Sinne des § 17 vor dem
      29. Juni 2013 in das Betriebsvermögen einer Personengesellschaft übertragen oder überführt. -/
  transferredToPartnershipBefore2013 : Bool
  /-- Nr. 2: Besteuerung der stillen Reserven im Zeitpunkt der Übertragung oder Überführung
      unterblieben. -/
  untaxedAtTransfer : Bool
  /-- Nr. 3: Recht der Bundesrepublik Deutschland hinsichtlich der Besteuerung des Gewinns
      vor dem 1. Januar 2017 ausgeschlossen oder beschränkt worden. -/
  germanRightRestricted2017 : Bool
  deriving DecidableEq, Repr

/-- Silent when the transfer trigger fails; Holds only when every condition holds;
    otherwise Negated. -/
def section50iVerdict (f : Section50iFacts) : StatutoryVerdict :=
  if f.transferredToPartnershipBefore2013 then
    (if f.untaxedAtTransfer && f.germanRightRestricted2017
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No qualifying transfer: § 50i Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section50iFacts :=
  { transferredToPartnershipBefore2013 := false, untaxedAtTransfer := false,
    germanRightRestricted2017 := false }

/-- Transfer before 29 June 2013 with all conditions met. -/
def factsHolds : Section50iFacts :=
  { transferredToPartnershipBefore2013 := true, untaxedAtTransfer := true,
    germanRightRestricted2017 := true }

/-- Same as factsHolds, but the reserves were taxed at the time of the transfer. -/
def factsTaxedAtTransfer : Section50iFacts :=
  { transferredToPartnershipBefore2013 := true, untaxedAtTransfer := false,
    germanRightRestricted2017 := true }

/-- Transfer with the German taxation right not restricted before 2017 and reserves taxed. -/
def factsMultiFail : Section50iFacts :=
  { transferredToPartnershipBefore2013 := true, untaxedAtTransfer := false,
    germanRightRestricted2017 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section50iVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section50iVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section50iVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the untaxed-reserves condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section50iVerdict factsHolds = StatutoryVerdict.holds ∧
    section50iVerdict factsTaxedAtTransfer = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both remaining conditions. -/
theorem holds_requires_all_elements (f : Section50iFacts)
    (h : section50iVerdict f = StatutoryVerdict.holds) :
    f.transferredToPartnershipBefore2013 = true ∧ f.untaxedAtTransfer = true ∧
    f.germanRightRestricted2017 = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the transfer trigger fails. -/
theorem silent_requires_no_transfer (f : Section50iFacts)
    (h : section50iVerdict f = StatutoryVerdict.silent) :
    f.transferredToPartnershipBefore2013 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS50i
