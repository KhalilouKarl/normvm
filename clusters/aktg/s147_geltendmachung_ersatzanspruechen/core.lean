import NormVM.DeonticCore

-- AktG § 147 Abs. 2 Satz 2 (Bestellung eines Vertreters durch das Gericht auf Antrag von Aktionären):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.AktgS147

open NormVM.DeonticCore

/-- Conditions of AktG § 147 Abs. 2 Satz 2 as facts about one application. -/
structure Section147Facts where
  /-- Trigger: der Antrag wird von Aktionären gestellt. -/
  applicationByShareholders : Bool
  /-- Anteile zusammen den zehnten Teil des Grundkapitals (1000 Basispunkte) erreichen. -/
  shareholdingBps : Int
  /-- oder den anteiligen Betrag von einer Million Euro (100000000 Cent) erreichen. -/
  shareholdingNominalCents : Int
  /-- Die Bestellung erscheint dem Gericht für eine gehörige Geltendmachung zweckmäßig. -/
  appointmentExpedient : Bool
  deriving DecidableEq, Repr

/-- Either threshold of Satz 2 is reached. -/
def thresholdMet (f : Section147Facts) : Bool :=
  decide (f.shareholdingBps ≥ 1000) || decide (f.shareholdingNominalCents ≥ 100000000)

/-- Silent when no application by shareholders; Holds only when a threshold is reached and the
    appointment is expedient; otherwise Negated. -/
def section147Verdict (f : Section147Facts) : StatutoryVerdict :=
  if f.applicationByShareholders then
    (if thresholdMet f then
       (if f.appointmentExpedient then StatutoryVerdict.holds else StatutoryVerdict.negated)
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application by shareholders: § 147 Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section147Facts :=
  { applicationByShareholders := false, shareholdingBps := 0, shareholdingNominalCents := 0,
    appointmentExpedient := false }

/-- Application by shareholders holding one tenth of the share capital, appointment expedient. -/
def factsHolds : Section147Facts :=
  { applicationByShareholders := true, shareholdingBps := 1000, shareholdingNominalCents := 0,
    appointmentExpedient := true }

/-- Application with the nominal-amount alternative reached instead, appointment expedient. -/
def factsHoldsNominal : Section147Facts :=
  { applicationByShareholders := true, shareholdingBps := 0, shareholdingNominalCents := 100000000,
    appointmentExpedient := true }

/-- Same as factsHolds, but the court does not consider the appointment expedient. -/
def factsNotExpedient : Section147Facts :=
  { applicationByShareholders := true, shareholdingBps := 1000, shareholdingNominalCents := 0,
    appointmentExpedient := false }

/-- Same as factsHolds, but the holding is one basis point below one tenth of the capital. -/
def factsBelowBoundary : Section147Facts :=
  { applicationByShareholders := true, shareholdingBps := 999, shareholdingNominalCents := 0,
    appointmentExpedient := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section147Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section147Verdict factsNotExpedient = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section147Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Second Holds witness, using the nominal-amount alternative. -/
theorem holds_nominal_witness : section147Verdict factsHoldsNominal = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the holding from one tenth (1000) to 999 basis points, with all other
    elements unchanged, turns Holds into Negated. -/
theorem boundary_witness :
    section147Verdict factsHolds = StatutoryVerdict.holds ∧
    section147Verdict factsBelowBoundary = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application by shareholders. -/
theorem holds_requires_application (f : Section147Facts)
    (h : section147Verdict f = StatutoryVerdict.holds) :
    f.applicationByShareholders = true := by
  unfold section147Verdict at h
  split at h
  all_goals (try split at h)
  all_goals (try split at h)
  all_goals first | assumption | cases h

/-- Holds forces one of the two thresholds of Satz 2 to be reached. -/
theorem holds_requires_threshold (f : Section147Facts)
    (h : section147Verdict f = StatutoryVerdict.holds) :
    thresholdMet f = true := by
  unfold section147Verdict at h
  split at h
  all_goals (try split at h)
  all_goals (try split at h)
  all_goals first | assumption | cases h

end NormVM.Clusters.AktgS147
