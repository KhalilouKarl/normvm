import NormVM.DeonticCore

-- StGB § 224 Abs. 1 (Gefährliche Körperverletzung): qualifying means test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS224

open NormVM.DeonticCore

/-- The trigger and the five alternative qualifying means of § 224 Abs. 1 as Boolean facts. -/
structure StgbS224Facts where
  /-- Trigger: die Körperverletzung wird begangen. -/
  koerperverletzungBegangen : Bool
  /-- Nr. 1: durch Beibringung von Gift oder anderen gesundheitsschädlichen Stoffen. -/
  mittelGift : Bool
  /-- Nr. 2: mittels einer Waffe oder eines anderen gefährlichen Werkzeugs. -/
  mittelWaffe : Bool
  /-- Nr. 3: mittels eines hinterlistigen Überfalls. -/
  mittelHinterlist : Bool
  /-- Nr. 4: mit einem anderen Beteiligten gemeinschaftlich. -/
  gemeinschaftlich : Bool
  /-- Nr. 5: mittels einer das Leben gefährdenden Behandlung. -/
  mittelLebensgefaehrdend : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the trigger
    is present and at least one of Nr. 1 to Nr. 5 holds; otherwise Negated. -/
def stgbS224Verdict (f : StgbS224Facts) : StatutoryVerdict :=
  if f.koerperverletzungBegangen then
    (if f.mittelGift || f.mittelWaffe || f.mittelHinterlist || f.gemeinschaftlich
        || f.mittelLebensgefaehrdend
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 224 is not engaged. -/
def factsSilent : StgbS224Facts :=
  { koerperverletzungBegangen := false, mittelGift := false, mittelWaffe := false,
    mittelHinterlist := false, gemeinschaftlich := false, mittelLebensgefaehrdend := false }

/-- Trigger present, no qualifying means. -/
def factsPlain : StgbS224Facts :=
  { koerperverletzungBegangen := true, mittelGift := false, mittelWaffe := false,
    mittelHinterlist := false, gemeinschaftlich := false, mittelLebensgefaehrdend := false }

/-- Trigger present, Nr. 1 (poison or harmful substances) holds. -/
def factsGift : StgbS224Facts :=
  { koerperverletzungBegangen := true, mittelGift := true, mittelWaffe := false,
    mittelHinterlist := false, gemeinschaftlich := false, mittelLebensgefaehrdend := false }

/-- Same as factsGift with only Nr. 1 switched off. -/
def factsGiftOff : StgbS224Facts :=
  { factsGift with mittelGift := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : stgbS224Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a bodily injury without any listed qualifying means. -/
theorem negated_witness : stgbS224Verdict factsPlain = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a bodily injury by administering poison (Nr. 1). -/
theorem holds_witness : stgbS224Verdict factsGift = StatutoryVerdict.holds := by
  decide

/-- Boundary: factsGift and factsGiftOff differ only in Nr. 1 and yield Holds versus Negated. -/
theorem boundary_witness :
    stgbS224Verdict factsGift = StatutoryVerdict.holds ∧
    stgbS224Verdict factsGiftOff = StatutoryVerdict.negated ∧
    factsGift.mittelGift = true ∧ factsGiftOff.mittelGift = false := by
  decide

/-- Holds forces the trigger and at least one of the five qualifying means. -/
theorem holds_requires_trigger_and_means (f : StgbS224Facts)
    (h : stgbS224Verdict f = StatutoryVerdict.holds) :
    f.koerperverletzungBegangen = true ∧
    (f.mittelGift || f.mittelWaffe || f.mittelHinterlist || f.gemeinschaftlich
      || f.mittelLebensgefaehrdend) = true := by
  cases f with
  | mk k g w u m l =>
    cases k <;> cases g <;> cases w <;> cases u <;> cases m <;> cases l <;>
      revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : StgbS224Facts)
    (h : stgbS224Verdict f = StatutoryVerdict.silent) :
    f.koerperverletzungBegangen = false := by
  cases f with
  | mk k g w u m l =>
    cases k <;> cases g <;> cases w <;> cases u <;> cases m <;> cases l <;>
      revert h <;> decide

end NormVM.Clusters.StgbS224
