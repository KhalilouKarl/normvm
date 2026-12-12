import NormVM.DeonticCore

-- ZPO § 30a (Gerichtsstand bei Bergungsansprüchen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS30a

open NormVM.DeonticCore

/-- Conditions of ZPO § 30a as Boolean facts about one action. -/
structure Section30aFacts where
  /-- Trigger: Klage wegen Ansprüchen aus Bergung von Schiffen oder sonstigen Vermögensgegenständen in einem Gewässer. -/
  salvageClaim : Bool
  /-- Die Person, gegen die geklagt wird, hat im Inland keinen Gerichtsstand. -/
  defendantLacksDomesticForum : Bool
  /-- Der Kläger hat im Inland seinen allgemeinen Gerichtsstand. -/
  plaintiffHasDomesticGeneralForum : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the action is not a salvage claim of § 30a;
    Holds when the defendant has no domestic forum and the plaintiff has its general forum
    in Germany; otherwise Negated. -/
def section30aVerdict (f : Section30aFacts) : StatutoryVerdict :=
  if f.salvageClaim then
    (if f.defendantLacksDomesticForum && f.plaintiffHasDomesticGeneralForum
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a salvage claim: § 30a is not engaged. -/
def factsSilent : Section30aFacts :=
  { salvageClaim := false, defendantLacksDomesticForum := true,
    plaintiffHasDomesticGeneralForum := true }

/-- Salvage claim against a defendant without domestic forum, plaintiff with general forum
    in Germany (all conditions met). -/
def factsHolds : Section30aFacts :=
  { salvageClaim := true, defendantLacksDomesticForum := true,
    plaintiffHasDomesticGeneralForum := true }

/-- Same as factsHolds, but the plaintiff has no general forum in Germany. -/
def factsNoPlaintiffForum : Section30aFacts :=
  { salvageClaim := true, defendantLacksDomesticForum := true,
    plaintiffHasDomesticGeneralForum := false }

/-- Salvage claim, but the defendant already has a domestic forum and the plaintiff has none. -/
def factsMultiFail : Section30aFacts :=
  { salvageClaim := true, defendantLacksDomesticForum := false,
    plaintiffHasDomesticGeneralForum := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section30aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section30aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section30aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the plaintiff's domestic general forum from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section30aVerdict factsHolds = StatutoryVerdict.holds ∧
    section30aVerdict factsNoPlaintiffForum = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both forum conditions. -/
theorem holds_requires_all_elements (f : Section30aFacts)
    (h : section30aVerdict f = StatutoryVerdict.holds) :
    f.salvageClaim = true ∧ f.defendantLacksDomesticForum = true ∧
    f.plaintiffHasDomesticGeneralForum = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_salvage_claim (f : Section30aFacts)
    (h : section30aVerdict f = StatutoryVerdict.silent) :
    f.salvageClaim = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS30a
