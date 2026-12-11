import NormVM.DeonticCore

-- AktG § 123 Abs. 2 Satz 1 und 2 (Anmeldung zur Hauptversammlung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS123

open NormVM.DeonticCore

/-- Conditions of AktG § 123 Abs. 2 Satz 1 and Satz 2 as facts about one registration. -/
structure Section123Facts where
  /-- Trigger: die Satzung macht Teilnahme oder Stimmrechtsausübung von vorheriger Anmeldung abhängig. -/
  satzungRegistrationRequired : Bool
  /-- Satz 2: die Anmeldung geht unter der in der Einberufung mitgeteilten Adresse zu. -/
  atNotifiedAddress : Bool
  /-- Satz 2: Anzahl der Tage zwischen Zugang und Versammlung (Tag des Zugangs nicht mitgerechnet). -/
  daysBeforeMeeting : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the articles do not require a prior registration;
    Holds only when the registration reaches the notified address at least 6 days before
    the meeting; otherwise Negated. -/
def section123Verdict (f : Section123Facts) : StatutoryVerdict :=
  if f.satzungRegistrationRequired then
    (if f.atNotifiedAddress && decide (6 ≤ f.daysBeforeMeeting)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No registration requirement in the articles: § 123 Abs. 2 is not engaged. -/
def factsSilent : Section123Facts :=
  { satzungRegistrationRequired := false, atNotifiedAddress := false, daysBeforeMeeting := 0 }

/-- Registration requirement present, registration at the notified address, 6 days before. -/
def factsHolds : Section123Facts :=
  { satzungRegistrationRequired := true, atNotifiedAddress := true, daysBeforeMeeting := 6 }

/-- Same as factsHolds, but only 5 days before the meeting. -/
def factsDaysShort : Section123Facts :=
  { satzungRegistrationRequired := true, atNotifiedAddress := true, daysBeforeMeeting := 5 }

/-- Registration requirement present, wrong address and no days left. -/
def factsMultiFail : Section123Facts :=
  { satzungRegistrationRequired := true, atNotifiedAddress := false, daysBeforeMeeting := 0 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section123Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section123Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section123Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the threshold x = 6 versus x - 1 = 5 days, all other facts fixed,
    turns Holds into Negated. -/
theorem boundary_witness :
    section123Verdict factsHolds = StatutoryVerdict.holds ∧
    section123Verdict factsDaysShort = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the notified address and at least 6 days. -/
theorem holds_requires_all_elements (f : Section123Facts)
    (h : section123Verdict f = StatutoryVerdict.holds) :
    f.satzungRegistrationRequired = true ∧ f.atNotifiedAddress = true ∧
    6 ≤ f.daysBeforeMeeting := by
  unfold section123Verdict at h
  split at h
  · rename_i hT
    split at h
    · rename_i hAll
      rw [Bool.and_eq_true] at hAll
      exact ⟨hT, hAll.1, of_decide_eq_true hAll.2⟩
    · cases h
  · cases h

/-- Silent is reached only when the articles do not require a prior registration. -/
theorem silent_requires_no_trigger (f : Section123Facts)
    (h : section123Verdict f = StatutoryVerdict.silent) :
    f.satzungRegistrationRequired = false := by
  unfold section123Verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i hT
    exact Bool.eq_false_iff.mpr hT

end NormVM.Clusters.AktgS123
