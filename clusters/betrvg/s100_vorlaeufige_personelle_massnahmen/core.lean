import NormVM.DeonticCore

-- BetrVG § 100 Abs. 2 Satz 3 (Aufrechterhaltung einer vorläufigen personellen Maßnahme).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS100

open NormVM.DeonticCore

/-- The four elements of BetrVG § 100 Abs. 2 Satz 3 as facts about one provisional measure. -/
structure Section100Facts where
  /-- Auslöser: der Betriebsrat bestreitet, dass die Maßnahme aus sachlichen Gründen dringend erforderlich ist. -/
  bestritten : Bool
  /-- Der Antrag wird beim Arbeitsgericht gestellt. -/
  beimArbeitsgericht : Bool
  /-- Der Antrag betrifft die Ersetzung der Zustimmung und die Feststellung der dringenden Erforderlichkeit. -/
  ersetzungUndFeststellung : Bool
  /-- Anzahl der Tage bis zur Antragstellung. -/
  fristTage : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the works council does not dispute urgency;
    Holds only when the application is filed with the labour court, covers both
    requests, and is filed within three days; otherwise Negated. -/
def section100Verdict (f : Section100Facts) : StatutoryVerdict :=
  if f.bestritten then
    (if f.beimArbeitsgericht && f.ersetzungUndFeststellung && decide (f.fristTage ≤ 3)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No dispute by the works council: § 100 Abs. 2 Satz 3 is not engaged. -/
def factsSilent : Section100Facts :=
  { bestritten := false, beimArbeitsgericht := false, ersetzungUndFeststellung := false,
    fristTage := 0 }

/-- Dispute, but the application is not filed within three days (4 days). -/
def factsLate : Section100Facts :=
  { bestritten := true, beimArbeitsgericht := true, ersetzungUndFeststellung := true,
    fristTage := 4 }

/-- Dispute, application with the labour court within three days (3 days). -/
def factsInTime : Section100Facts :=
  { bestritten := true, beimArbeitsgericht := true, ersetzungUndFeststellung := true,
    fristTage := 3 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section100Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the application comes four days after the dispute. -/
theorem negated_witness : section100Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: the application is filed within three days. -/
theorem holds_witness : section100Verdict factsInTime = StatutoryVerdict.holds := by
  decide

/-- Integer boundary: 3 days (Holds) versus 4 days (Negated), differing only in fristTage. -/
theorem boundary_witness :
    section100Verdict factsInTime = StatutoryVerdict.holds ∧
    section100Verdict factsLate = StatutoryVerdict.negated ∧
    factsLate.fristTage = factsInTime.fristTage + 1 ∧
    factsLate.bestritten = factsInTime.bestritten ∧
    factsLate.beimArbeitsgericht = factsInTime.beimArbeitsgericht ∧
    factsLate.ersetzungUndFeststellung = factsInTime.ersetzungUndFeststellung := by
  decide

/-- Holds forces every element of § 100 Abs. 2 Satz 3, including the three-day limit. -/
theorem holds_requires_all_elements (f : Section100Facts)
    (h : section100Verdict f = StatutoryVerdict.holds) :
    f.bestritten = true ∧ f.beimArbeitsgericht = true ∧
    f.ersetzungUndFeststellung = true ∧ f.fristTage ≤ 3 := by
  unfold section100Verdict at h
  split at h
  · rename_i hb
    split at h
    · rename_i hc
      rw [Bool.and_eq_true, Bool.and_eq_true] at hc
      obtain ⟨⟨hd1, hd2⟩, hd3⟩ := hc
      exact ⟨hb, hd1, hd2, of_decide_eq_true hd3⟩
    · cases h
  · cases h

/-- Silent is reached only when the works council does not dispute urgency. -/
theorem silent_requires_no_dispute (f : Section100Facts)
    (h : section100Verdict f = StatutoryVerdict.silent) :
    f.bestritten = false := by
  unfold section100Verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i hb
    exact Bool.eq_false_iff.mpr hb

end NormVM.Clusters.BetrvgS100
