import NormVM.DeonticCore

-- StBerG § 3f Abs. 1 (Untersagung der weiteren Hilfeleistung in Steuersachen gegenüber einer
-- partiell zugelassenen Person): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS3f

open NormVM.DeonticCore

/-- Trigger and the five alternative grounds (Nr. 1 to Nr. 5) of StBerG § 3f Abs. 1 as Boolean
    facts about one partially licensed person. -/
structure Section3fFacts where
  /-- Trigger: die Person ist eine partiell zugelassene Person. -/
  partiallyLicensed : Bool
  /-- Nr. 1: der Person im Herkunftsmitgliedstaat wurde die Ausübung der Tätigkeit untersagt. -/
  bannedInHomeMemberState : Bool
  /-- Nr. 2: die Person verfügt im Einzelfall nicht über die erforderlichen deutschen Sprachkenntnisse. -/
  lacksGermanLanguageSkills : Bool
  /-- Nr. 3: die Person führt wiederholt eine unrichtige Berufsbezeichnung. -/
  repeatedIncorrectTitle : Bool
  /-- Nr. 4: die Person überschreitet die Befugnis nach § 3e Abs. 1 Satz 1 und 2. -/
  exceedsLimitedScope : Bool
  /-- Nr. 5: die Person verstößt besonders schwerwiegend oder wiederholt gegen § 3e Abs. 1 Satz 3 bis 6. -/
  grave3eBreach : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails (not a partially licensed person);
    Holds when the trigger holds and at least one of the five grounds holds;
    otherwise Negated. -/
def section3fVerdict (f : Section3fFacts) : StatutoryVerdict :=
  if f.partiallyLicensed then
    (if f.bannedInHomeMemberState || f.lacksGermanLanguageSkills || f.repeatedIncorrectTitle
        || f.exceedsLimitedScope || f.grave3eBreach
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a partially licensed person: § 3f is not engaged. -/
def factsSilent : Section3fFacts :=
  { partiallyLicensed := false, bannedInHomeMemberState := false,
    lacksGermanLanguageSkills := false, repeatedIncorrectTitle := false,
    exceedsLimitedScope := false, grave3eBreach := false }

/-- Partially licensed person, ground Nr. 1 present, no other ground. -/
def factsHolds : Section3fFacts :=
  { partiallyLicensed := true, bannedInHomeMemberState := true,
    lacksGermanLanguageSkills := false, repeatedIncorrectTitle := false,
    exceedsLimitedScope := false, grave3eBreach := false }

/-- Same as factsHolds with the Nr. 1 ground removed: no ground present. -/
def factsNegated : Section3fFacts :=
  { partiallyLicensed := true, bannedInHomeMemberState := false,
    lacksGermanLanguageSkills := false, repeatedIncorrectTitle := false,
    exceedsLimitedScope := false, grave3eBreach := false }

/-- Partially licensed person with all five grounds present. -/
def factsAllGrounds : Section3fFacts :=
  { partiallyLicensed := true, bannedInHomeMemberState := true,
    lacksGermanLanguageSkills := true, repeatedIncorrectTitle := true,
    exceedsLimitedScope := true, grave3eBreach := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section3fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section3fVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section3fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 ground from absent to present turns Negated into Holds. -/
theorem boundary_witness :
    section3fVerdict factsNegated = StatutoryVerdict.negated ∧
    section3fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one of the five grounds. -/
theorem holds_requires_trigger_and_ground (f : Section3fFacts)
    (h : section3fVerdict f = StatutoryVerdict.holds) :
    f.partiallyLicensed = true ∧
    (f.bannedInHomeMemberState = true ∨ f.lacksGermanLanguageSkills = true ∨
     f.repeatedIncorrectTitle = true ∨ f.exceedsLimitedScope = true ∨
     f.grave3eBreach = true) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.StbergS3f
