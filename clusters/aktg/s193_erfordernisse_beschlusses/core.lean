import NormVM.DeonticCore

-- AktG § 193 Abs. 1 Satz 1 (Mehrheit für den Beschluss über die bedingte Kapitalerhöhung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS193

open NormVM.DeonticCore

/-- Conditions of AktG § 193 Abs. 1 Satz 1 as facts about one resolution. -/
structure Section193Facts where
  /-- Trigger: der Beschluss betrifft die bedingte Kapitalerhöhung. -/
  conditionalCapitalResolution : Bool
  /-- Anteil des bei der Beschlussfassung vertretenen Grundkapitals in Basispunkten (10000 = 100 %). -/
  representedCapitalBps : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the resolution does not concern a conditional capital increase;
    Holds when the represented capital share reaches three quarters (7500 basis points);
    otherwise Negated. -/
def section193Verdict (f : Section193Facts) : StatutoryVerdict :=
  if f.conditionalCapitalResolution then
    (if 7500 ≤ f.representedCapitalBps then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No conditional capital resolution: § 193 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section193Facts :=
  { conditionalCapitalResolution := false, representedCapitalBps := 0 }

/-- Conditional capital resolution with exactly three quarters of the represented capital. -/
def factsHolds : Section193Facts :=
  { conditionalCapitalResolution := true, representedCapitalBps := 7500 }

/-- Same resolution, one basis point below the threshold. -/
def factsBelowThreshold : Section193Facts :=
  { conditionalCapitalResolution := true, representedCapitalBps := 7499 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section193Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section193Verdict factsBelowThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section193Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the represented capital share from 7500 to 7499 basis points, with all
    other facts equal, turns Holds into Negated. -/
theorem boundary_witness :
    section193Verdict factsHolds = StatutoryVerdict.holds ∧
    section193Verdict factsBelowThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the three-quarter threshold. -/
theorem holds_requires_threshold (f : Section193Facts)
    (h : section193Verdict f = StatutoryVerdict.holds) :
    f.conditionalCapitalResolution = true ∧ 7500 ≤ f.representedCapitalBps := by
  unfold section193Verdict at h
  split at h
  · rename_i hc
    split at h
    · exact ⟨hc, by assumption⟩
    · cases h
  · cases h

/-- Silent is reached only when the resolution does not concern a conditional capital increase. -/
theorem silent_requires_no_resolution (f : Section193Facts)
    (h : section193Verdict f = StatutoryVerdict.silent) :
    f.conditionalCapitalResolution = false := by
  unfold section193Verdict at h
  split at h
  · rename_i hc
    split at h <;> cases h
  · rename_i hc
    cases hb : f.conditionalCapitalResolution
    · rfl
    · exact absurd hb hc

end NormVM.Clusters.AktgS193
