import NormVM.DeonticCore

-- IfSG § 32 Satz 1: Ermächtigung der Landesregierungen zu Rechtsverordnungen.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS32

open NormVM.DeonticCore

/-- The three conditions of IfSG § 32 Satz 1 as Boolean facts about one ordinance. -/
structure Section32Facts where
  /-- E1: Gebote und Verbote zur Bekämpfung übertragbarer Krankheiten. -/
  geboteVerbote : Bool
  /-- E2: erlassen durch die Landesregierungen. -/
  landesregierungErlaesst : Bool
  /-- E3: Voraussetzungen für Maßnahmen nach §§ 28 bis 28b und 29 bis 31 maßgebend und erfüllt. -/
  voraussetzungen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Gebot or Verbot is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def section32Verdict (f : Section32Facts) : StatutoryVerdict :=
  if f.geboteVerbote then
    (if f.landesregierungErlaesst && f.voraussetzungen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Gebot or Verbot: the authorization is not engaged. -/
def factsSilent : Section32Facts :=
  { geboteVerbote := false, landesregierungErlaesst := false, voraussetzungen := false }

/-- Gebote and Verbote issued by the Landesregierung, but the §§ 28 to 31 preconditions are not met. -/
def factsNegated : Section32Facts :=
  { geboteVerbote := true, landesregierungErlaesst := true, voraussetzungen := false }

/-- All three conditions met. -/
def factsHolds : Section32Facts :=
  { geboteVerbote := true, landesregierungErlaesst := true, voraussetzungen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section32Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section32Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section32Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the § 28 to 31 precondition;
    that single condition flips Negated to Holds. -/
theorem boundary_witness :
    section32Verdict factsNegated = StatutoryVerdict.negated ∧
    section32Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNegated.landesregierungErlaesst = factsHolds.landesregierungErlaesst ∧
    factsNegated.geboteVerbote = factsHolds.geboteVerbote := by
  decide

/-- Holds forces every § 32 Satz 1 condition. -/
theorem holds_requires_all_elements (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.holds) :
    f.geboteVerbote = true ∧ f.landesregierungErlaesst = true ∧
    f.voraussetzungen = true := by
  cases f with
  | mk g l v =>
    cases g <;> cases l <;> cases v <;> revert h <;> decide

/-- Silent is reached only when no Gebot or Verbot is present. -/
theorem silent_requires_no_gebot (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.silent) :
    f.geboteVerbote = false := by
  cases f with
  | mk g l v =>
    cases g <;> cases l <;> cases v <;> revert h <;> decide

end NormVM.Clusters.IfsgS32
