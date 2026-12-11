import NormVM.DeonticCore

-- StGB § 57 Abs. 1 (Aussetzung des Strafrestes bei zeitiger Freiheitsstrafe):
-- the five conditions of Abs. 1 as Boolean facts. Subsections 2 to 7 are out of scope.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS57

open NormVM.DeonticCore

/-- The five Abs. 1 conditions as Boolean facts about one case. -/
structure Section57Facts where
  /-- E1: Rest einer zeitigen Freiheitsstrafe (trigger). -/
  zeitigeFreiheitsstrafe : Bool
  /-- E2: zwei Drittel der verhängten Strafe verbüßt. -/
  zweiDrittelVerbuesst : Bool
  /-- E3: mindestens jedoch zwei Monate verbüßt. -/
  mindestensZweiMonateVerbuesst : Bool
  /-- E4: Verantwortbarkeit unter dem Sicherheitsinteresse der Allgemeinheit. -/
  sicherheitsinteresseVertretbar : Bool
  /-- E5: die verurteilte Person willigt ein. -/
  einwilligung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no time-limited remainder is present;
    Holds only when all five conditions hold; otherwise Negated. -/
def section57Verdict (f : Section57Facts) : StatutoryVerdict :=
  if f.zeitigeFreiheitsstrafe then
    (if f.zweiDrittelVerbuesst && f.mindestensZweiMonateVerbuesst
        && f.sicherheitsinteresseVertretbar && f.einwilligung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No time-limited remainder: § 57 Abs. 1 is not engaged. -/
def factsSilent : Section57Facts :=
  { zeitigeFreiheitsstrafe := false, zweiDrittelVerbuesst := false,
    mindestensZweiMonateVerbuesst := false, sicherheitsinteresseVertretbar := false,
    einwilligung := false }

/-- All conditions hold except the consent of the sentenced person (4 of 5 without E5). -/
def factsNoConsent : Section57Facts :=
  { zeitigeFreiheitsstrafe := true, zweiDrittelVerbuesst := true,
    mindestensZweiMonateVerbuesst := true, sicherheitsinteresseVertretbar := true,
    einwilligung := false }

/-- All five conditions hold. -/
def factsAll : Section57Facts :=
  { zeitigeFreiheitsstrafe := true, zweiDrittelVerbuesst := true,
    mindestensZweiMonateVerbuesst := true, sicherheitsinteresseVertretbar := true,
    einwilligung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section57Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: remainder present, consent missing. -/
theorem negated_witness : section57Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all five conditions hold. -/
theorem holds_witness : section57Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary: the single condition E5 (consent) separates Negated from Holds. -/
theorem boundary_witness :
    section57Verdict factsNoConsent = StatutoryVerdict.negated ∧
    section57Verdict factsAll = StatutoryVerdict.holds ∧
    factsNoConsent.einwilligung = false ∧ factsAll.einwilligung = true := by
  decide

/-- Holds forces every Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.holds) :
    f.zeitigeFreiheitsstrafe = true ∧ f.zweiDrittelVerbuesst = true ∧
    f.mindestensZweiMonateVerbuesst = true ∧ f.sicherheitsinteresseVertretbar = true ∧
    f.einwilligung = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no time-limited remainder is present. -/
theorem silent_requires_no_remainder (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.silent) :
    f.zeitigeFreiheitsstrafe = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StgbS57
