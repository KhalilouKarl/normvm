import NormVM.DeonticCore

-- SGG § 131 Abs. 1 Satz 1 (Rückgängigmachung der Vollziehung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS131

open NormVM.DeonticCore

/-- The three elements of SGG § 131 Abs. 1 as Boolean facts about one case. -/
structure Sgg131Facts where
  /-- Trigger: ein bereits vollzogener Verwaltungsakt oder Widerspruchsbescheid wurde aufgehoben. -/
  aufhebungVollzogenerVa : Bool
  /-- Die Verwaltungsstelle ist rechtlich dazu in der Lage. -/
  behoerdeRechtlichInDerLage : Bool
  /-- Die Frage ist ohne weiteres in jeder Beziehung spruchreif. -/
  spruchreifInJederBeziehung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def sgg131Verdict (f : Sgg131Facts) : StatutoryVerdict :=
  if f.aufhebungVollzogenerVa then
    (if f.behoerdeRechtlichInDerLage && f.spruchreifInJederBeziehung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No annulment identified: the rule is not engaged. -/
def factsSilent : Sgg131Facts :=
  { aufhebungVollzogenerVa := false, behoerdeRechtlichInDerLage := false,
    spruchreifInJederBeziehung := false }

/-- Annulment identified, but the administrative body is not legally able to reverse the enforcement. -/
def factsNotAble : Sgg131Facts :=
  { aufhebungVollzogenerVa := true, behoerdeRechtlichInDerLage := false,
    spruchreifInJederBeziehung := true }

/-- Annulment identified, authority able, question ripe in every respect: all elements met. -/
def factsHolds : Sgg131Facts :=
  { aufhebungVollzogenerVa := true, behoerdeRechtlichInDerLage := true,
    spruchreifInJederBeziehung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg131Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the authority is not able to reverse the enforcement. -/
theorem negated_witness : sgg131Verdict factsNotAble = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements met. -/
theorem holds_witness : sgg131Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the ripeness element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg131Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg131Verdict { factsHolds with spruchreifInJederBeziehung := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the ripeness element. -/
theorem holds_requires_all_elements (f : Sgg131Facts)
    (h : sgg131Verdict f = StatutoryVerdict.holds) :
    f.aufhebungVollzogenerVa = true ∧ f.behoerdeRechtlichInDerLage = true ∧
    f.spruchreifInJederBeziehung = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SggS131
