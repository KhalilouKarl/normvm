import NormVM.DeonticCore

-- EStG § 35a Abs. 3 (Steuerermäßigung für Handwerkerleistungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS35a

open NormVM.DeonticCore

/-- Conditions of EStG § 35a Abs. 3 (with the Abs. 4 Satz 1 location condition and the
    Abs. 5 Satz 3 invoice and payment condition) as Boolean facts about one service. -/
structure Section35aFacts where
  /-- Trigger: Handwerkerleistungen für Renovierungs-, Erhaltungs- und Modernisierungsmaßnahmen. -/
  handwerkerRenovationService : Bool
  /-- Abs. 3 Satz 2: öffentlich geförderte Maßnahme mit zinsverbilligten Darlehen oder
      steuerfreien Zuschüssen (exception). -/
  publiclySubsidizedMeasure : Bool
  /-- Abs. 4 Satz 1: Leistung in einem Haushalt des Steuerpflichtigen in der EU oder dem EWR. -/
  serviceInEuEeaHousehold : Bool
  /-- Abs. 5 Satz 3: Rechnung erhalten und Zahlung auf das Konto des Erbringers. -/
  invoicePaidToProvider : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Handwerkerleistung for renovation, maintenance or
    modernisation is used; Holds only when the exception is absent and the location and
    invoice-and-payment conditions hold; otherwise Negated. -/
def section35aVerdict (f : Section35aFacts) : StatutoryVerdict :=
  if f.handwerkerRenovationService then
    (if !f.publiclySubsidizedMeasure && f.serviceInEuEeaHousehold && f.invoicePaidToProvider
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No craftsman service used: § 35a Abs. 3 is not engaged. -/
def factsSilent : Section35aFacts :=
  { handwerkerRenovationService := false, publiclySubsidizedMeasure := false,
    serviceInEuEeaHousehold := false, invoicePaidToProvider := false }

/-- Craftsman service with all conditions met and no public subsidy. -/
def factsHolds : Section35aFacts :=
  { handwerkerRenovationService := true, publiclySubsidizedMeasure := false,
    serviceInEuEeaHousehold := true, invoicePaidToProvider := true }

/-- Same as factsHolds, but the publicly subsidised measure exception applies. -/
def factsSubsidized : Section35aFacts :=
  { handwerkerRenovationService := true, publiclySubsidizedMeasure := true,
    serviceInEuEeaHousehold := true, invoicePaidToProvider := true }

/-- Craftsman service with several conditions failing. -/
def factsMultiFail : Section35aFacts :=
  { handwerkerRenovationService := true, publiclySubsidizedMeasure := true,
    serviceInEuEeaHousehold := false, invoicePaidToProvider := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section35aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section35aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section35aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 3 Satz 2 exception from absent to present turns
    Holds into Negated. -/
theorem boundary_witness :
    section35aVerdict factsHolds = StatutoryVerdict.holds ∧
    section35aVerdict factsSubsidized = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the absence of the exception, and the location and
    invoice-and-payment conditions. -/
theorem holds_requires_all_elements (f : Section35aFacts)
    (h : section35aVerdict f = StatutoryVerdict.holds) :
    f.handwerkerRenovationService = true ∧ f.publiclySubsidizedMeasure = false ∧
    f.serviceInEuEeaHousehold = true ∧ f.invoicePaidToProvider = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no craftsman service for renovation is used. -/
theorem silent_requires_no_service (f : Section35aFacts)
    (h : section35aVerdict f = StatutoryVerdict.silent) :
    f.handwerkerRenovationService = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS35a
