import NormVM.DeonticCore

-- ZPO § 23 Satz 1 (Gerichtsstand des Vermögens und des Gegenstands): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS23

open NormVM.DeonticCore

/-- Conditions of ZPO § 23 Satz 1 as Boolean facts about one action. -/
structure Section23Facts where
  /-- Trigger: Klage wegen vermögensrechtlicher Ansprüche. -/
  vermoegensrechtlicherAnspruch : Bool
  /-- Person, gegen die sich die Klage richtet, hat im Inland keinen Wohnsitz. -/
  keinInlaendischerWohnsitz : Bool
  /-- Vermögen derselben oder der mit der Klage in Anspruch genommene Gegenstand befindet sich
      im Bezirk des Gerichts. -/
  vermoegenOderGegenstandImBezirk : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the action is not a claim for pecuniary claims;
    Holds only when the residence and the district conditions both hold;
    otherwise Negated. -/
def section23Verdict (f : Section23Facts) : StatutoryVerdict :=
  if f.vermoegensrechtlicherAnspruch then
    (if f.keinInlaendischerWohnsitz && f.vermoegenOderGegenstandImBezirk
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No pecuniary claim: § 23 Satz 1 is not engaged. -/
def factsSilent : Section23Facts :=
  { vermoegensrechtlicherAnspruch := false, keinInlaendischerWohnsitz := false,
    vermoegenOderGegenstandImBezirk := false }

/-- Pecuniary claim against a person without domestic residence, assets or object in the district. -/
def factsHolds : Section23Facts :=
  { vermoegensrechtlicherAnspruch := true, keinInlaendischerWohnsitz := true,
    vermoegenOderGegenstandImBezirk := true }

/-- Same as factsHolds, but the assets or object are not in the district. -/
def factsNoAssetsInDistrict : Section23Facts :=
  { vermoegensrechtlicherAnspruch := true, keinInlaendischerWohnsitz := true,
    vermoegenOderGegenstandImBezirk := false }

/-- Pecuniary claim where the defendant has domestic residence and no assets or object in the district. -/
def factsMultiFail : Section23Facts :=
  { vermoegensrechtlicherAnspruch := true, keinInlaendischerWohnsitz := false,
    vermoegenOderGegenstandImBezirk := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section23Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section23Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section23Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the district condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section23Verdict factsHolds = StatutoryVerdict.holds ∧
    section23Verdict factsNoAssetsInDistrict = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.holds) :
    f.vermoegensrechtlicherAnspruch = true ∧ f.keinInlaendischerWohnsitz = true ∧
    f.vermoegenOderGegenstandImBezirk = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_claim (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.silent) :
    f.vermoegensrechtlicherAnspruch = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS23
