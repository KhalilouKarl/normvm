import NormVM.DeonticCore

-- VwGO § 22 (Ausschluss vom Amt des ehrenamtlichen Richters): Satzteile Nr. 1 bis 5 als Bedingungen.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS22

open NormVM.DeonticCore

/-- Trigger and the five exclusion categories of VwGO § 22 (Nr. 4a is repealed and not modelled). -/
structure Section22Facts where
  /-- Trigger: die Person soll zum ehrenamtlichen Richter berufen werden. -/
  appointmentIntended : Bool
  /-- Nr. 1: Mitglied des Bundestages, des Europäischen Parlaments, einer gesetzgebenden Körperschaft eines Landes, der Bundesregierung oder einer Landesregierung. -/
  legislativeOrGovernmentMember : Bool
  /-- Nr. 2: Richter. -/
  judge : Bool
  /-- Nr. 3: Beamter oder Angestellter im öffentlichen Dienst, soweit nicht ehrenamtlich tätig. -/
  publicServiceEmployeeNotHonorary : Bool
  /-- Nr. 4: Berufssoldat oder Soldat auf Zeit. -/
  armedForcesProfessionalOrTemporarySoldier : Bool
  /-- Nr. 5: Rechtsanwalt, Notar oder Person, die fremde Rechtsangelegenheiten geschäftsmäßig besorgt. -/
  legalServicesProvider : Bool
  deriving DecidableEq, Repr

/-- Silent when no appointment is intended; Holds when one exclusion category applies;
    otherwise Negated. -/
def section22Verdict (f : Section22Facts) : StatutoryVerdict :=
  if f.appointmentIntended then
    (if f.legislativeOrGovernmentMember || f.judge || f.publicServiceEmployeeNotHonorary
        || f.armedForcesProfessionalOrTemporarySoldier || f.legalServicesProvider
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appointment is intended: § 22 is not engaged. -/
def factsSilent : Section22Facts :=
  { appointmentIntended := false, legislativeOrGovernmentMember := false, judge := false,
    publicServiceEmployeeNotHonorary := false,
    armedForcesProfessionalOrTemporarySoldier := false, legalServicesProvider := false }

/-- Appointment intended, no exclusion category applies. -/
def factsNegated : Section22Facts :=
  { appointmentIntended := true, legislativeOrGovernmentMember := false, judge := false,
    publicServiceEmployeeNotHonorary := false,
    armedForcesProfessionalOrTemporarySoldier := false, legalServicesProvider := false }

/-- Appointment intended, the person is a judge (Nr. 2). -/
def factsHolds : Section22Facts :=
  { appointmentIntended := true, legislativeOrGovernmentMember := false, judge := true,
    publicServiceEmployeeNotHonorary := false,
    armedForcesProfessionalOrTemporarySoldier := false, legalServicesProvider := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section22Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section22Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section22Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the judge element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section22Verdict factsHolds = StatutoryVerdict.holds ∧
    section22Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the five exclusion categories. -/
theorem holds_requires_trigger_and_category (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.holds) :
    f.appointmentIntended = true ∧
    (f.legislativeOrGovernmentMember = true ∨ f.judge = true ∨
     f.publicServiceEmployeeNotHonorary = true ∨
     f.armedForcesProfessionalOrTemporarySoldier = true ∨
     f.legalServicesProvider = true) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;>
      revert h <;> decide

/-- Silent is reached only when no appointment is intended. -/
theorem silent_requires_no_appointment (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.silent) :
    f.appointmentIntended = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;>
      revert h <;> decide

end NormVM.Clusters.VwgoS22
