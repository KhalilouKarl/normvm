import NormVM.DeonticCore

-- MarkenG § 6a (Verbot des Gebrauchs von Hoheitszeichen und amtlichen Zeichen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MarkengS6a

open NormVM.DeonticCore

/-- Conditions of MarkenG § 6a (first sentence, modelled as one operative prohibition)
    as Boolean facts about one use of a sign. -/
structure Section6aFacts where
  /-- Trigger: das Zeichen wird im geschäftlichen Verkehr zur Kennzeichnung von Waren oder
      Dienstleistungen benutzt. -/
  commercialDesignationUse : Bool
  /-- Das Zeichen ist eines der Zeichen der Nr. 1 bis 3 (Hoheitszeichen, amtliches Prüf- oder
      Gewährzeichen, Kennzeichen/Siegel/Bezeichnung einer internationalen Organisation). -/
  protectedOfficialSign : Bool
  /-- Die Benutzung erfolgt in identischer oder nachgeahmter Form. -/
  identicalOrImitatedForm : Bool
  /-- Die Benutzung ist widerrechtlich. -/
  unlawfulUse : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the use in commercial dealings is absent;
    Holds only when every condition holds; otherwise Negated. -/
def section6aVerdict (f : Section6aFacts) : StatutoryVerdict :=
  if f.commercialDesignationUse then
    (if f.protectedOfficialSign && f.identicalOrImitatedForm && f.unlawfulUse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No commercial designation use: § 6a is not engaged. -/
def factsSilent : Section6aFacts :=
  { commercialDesignationUse := false, protectedOfficialSign := false,
    identicalOrImitatedForm := false, unlawfulUse := false }

/-- Commercial designation use of a protected official sign, in identical form, unlawfully:
    all conditions met. -/
def factsHolds : Section6aFacts :=
  { commercialDesignationUse := true, protectedOfficialSign := true,
    identicalOrImitatedForm := true, unlawfulUse := true }

/-- Same as factsHolds, but the use is not in identical or imitated form. -/
def factsNotIdentical : Section6aFacts :=
  { commercialDesignationUse := true, protectedOfficialSign := true,
    identicalOrImitatedForm := false, unlawfulUse := true }

/-- Commercial use with several conditions failing. -/
def factsMultiFail : Section6aFacts :=
  { commercialDesignationUse := true, protectedOfficialSign := false,
    identicalOrImitatedForm := false, unlawfulUse := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the identical-or-imitated-form condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section6aVerdict factsHolds = StatutoryVerdict.holds ∧
    section6aVerdict factsNotIdentical = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 6a. -/
theorem holds_requires_all_elements (f : Section6aFacts)
    (h : section6aVerdict f = StatutoryVerdict.holds) :
    f.commercialDesignationUse = true ∧ f.protectedOfficialSign = true ∧
    f.identicalOrImitatedForm = true ∧ f.unlawfulUse = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the commercial designation use is absent. -/
theorem silent_requires_no_use (f : Section6aFacts)
    (h : section6aVerdict f = StatutoryVerdict.silent) :
    f.commercialDesignationUse = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.MarkengS6a
