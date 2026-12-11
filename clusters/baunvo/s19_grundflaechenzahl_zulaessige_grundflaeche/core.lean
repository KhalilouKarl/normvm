import NormVM.DeonticCore

-- BauNVO § 19 Abs. 4 Satz 2 (Überschreitung der zulässigen Grundfläche): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS19

open NormVM.DeonticCore

/-- The three condition elements of BauNVO § 19 Abs. 4 Satz 2 as facts about one case.
    Integer elements are in Basispunkte (1 = 0,01 %; 5000 = 50 vom Hundert; 8000 = Grundflächenzahl 0,8). -/
structure Baunvo19Facts where
  /-- Trigger: die zulässige Grundfläche wird durch die Grundflächen der in Satz 1 bezeichneten Anlagen überschritten. -/
  anlagenSatz1Ueberschreitung : Bool
  /-- Überschreitung der zulässigen Grundfläche durch diese Anlagen, in Basispunkten der zulässigen Grundfläche. -/
  ueberschreitungBps : Int
  /-- Resultierende Grundflächenzahl, in Basispunkten. -/
  grzBps : Int
  deriving DecidableEq, Repr

/-- Silent when the trigger is absent; Holds when the overrun is at most 50 vom Hundert and the resulting
    Grundflächenzahl is at most 0,8; otherwise Negated. -/
def baunvo19Verdict (f : Baunvo19Facts) : StatutoryVerdict :=
  if f.anlagenSatz1Ueberschreitung then
    (if f.ueberschreitungBps ≤ 5000 ∧ f.grzBps ≤ 8000
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No overrun by Satz 1 installations: the rule is not engaged. -/
def factsSilent : Baunvo19Facts :=
  { anlagenSatz1Ueberschreitung := false, ueberschreitungBps := 0, grzBps := 0 }

/-- Overrun by Satz 1 installations exceeds the 50 vom Hundert cap; the Grundflächenzahl is within 0,8. -/
def factsOverrunOverCap : Baunvo19Facts :=
  { anlagenSatz1Ueberschreitung := true, ueberschreitungBps := 5001, grzBps := 6000 }

/-- Overrun within 50 vom Hundert and resulting Grundflächenzahl at the 0,8 limit: all conditions met. -/
def factsHolds : Baunvo19Facts :=
  { anlagenSatz1Ueberschreitung := true, ueberschreitungBps := 5000, grzBps := 8000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : baunvo19Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the 50 vom Hundert cap is exceeded. -/
theorem negated_witness : baunvo19Verdict factsOverrunOverCap = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : baunvo19Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the overrun cap: 5000 Basispunkte holds, 5001 is negated. -/
theorem boundary_witness :
    baunvo19Verdict factsHolds = StatutoryVerdict.holds ∧
    baunvo19Verdict { factsHolds with ueberschreitungBps := 5001 } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element: the trigger, the 50 vom Hundert cap and the 0,8 cap. -/
theorem holds_requires_all_elements (f : Baunvo19Facts)
    (h : baunvo19Verdict f = StatutoryVerdict.holds) :
    f.anlagenSatz1Ueberschreitung = true ∧ f.ueberschreitungBps ≤ 5000 ∧ f.grzBps ≤ 8000 := by
  cases f with
  | mk a u g =>
    unfold baunvo19Verdict at h
    split at h
    · rename_i ha
      split at h
      · rename_i hc
        exact ⟨ha, hc.1, hc.2⟩
      · cases h
    · cases h

end NormVM.Clusters.BaunvoS19
