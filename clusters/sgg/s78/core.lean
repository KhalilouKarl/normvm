import NormVM.DeonticCore

-- SGG § 78 Abs. 1 (Vorverfahren): formal condition test for the preliminary-procedure rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS78

open NormVM.DeonticCore

/-- The four condition elements of SGG § 78 Abs. 1 as Boolean facts about one case. -/
structure SggS78Facts where
  /-- Trigger: gegen einen Verwaltungsakt soll Anfechtungsklage erhoben werden. -/
  anfechtungsklage : Bool
  /-- Nr. 1: ein Gesetz bestimmt dies für besondere Fälle. -/
  gesetzBesondereFaelle : Bool
  /-- Nr. 2: Verwaltungsakt von oberster Bundesbehörde, oberster Landesbehörde oder Vorstand der BA
      erlassen, außer ein Gesetz schreibt die Nachprüfung vor. -/
  obersteBehoerdeOhneNachpruefung : Bool
  /-- Nr. 3: ein Land, ein Versicherungsträger oder einer seiner Verbände will klagen. -/
  landVersicherungstraegerKlagt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent. Holds when the trigger is present and no
    exemption of Abs. 1 Satz 2 applies (the preliminary procedure is required). Otherwise Negated. -/
def sggS78Verdict (f : SggS78Facts) : StatutoryVerdict :=
  if f.anfechtungsklage then
    (if !f.gesetzBesondereFaelle && !f.obersteBehoerdeOhneNachpruefung && !f.landVersicherungstraegerKlagt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Anfechtungsklage to be brought: the rule is not engaged. -/
def factsSilent : SggS78Facts :=
  { anfechtungsklage := false, gesetzBesondereFaelle := false,
    obersteBehoerdeOhneNachpruefung := false, landVersicherungstraegerKlagt := false }

/-- Trigger present, Nr. 1 exemption applies by law. -/
def factsExemptByLaw : SggS78Facts :=
  { anfechtungsklage := true, gesetzBesondereFaelle := true,
    obersteBehoerdeOhneNachpruefung := false, landVersicherungstraegerKlagt := false }

/-- Trigger present, no exemption applies: the preliminary procedure is required. -/
def factsHolds : SggS78Facts :=
  { anfechtungsklage := true, gesetzBesondereFaelle := false,
    obersteBehoerdeOhneNachpruefung := false, landVersicherungstraegerKlagt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sggS78Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: exemption by law for special cases. -/
theorem negated_witness : sggS78Verdict factsExemptByLaw = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: trigger present and no exemption applies. -/
theorem holds_witness : sggS78Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: a Land or insurance carrier becoming the claimant flips Holds to Negated. -/
theorem boundary_witness :
    sggS78Verdict factsHolds = StatutoryVerdict.holds ∧
    sggS78Verdict { factsHolds with landVersicherungstraegerKlagt := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of every exemption element. -/
theorem holds_requires_all_elements (f : SggS78Facts)
    (h : sggS78Verdict f = StatutoryVerdict.holds) :
    f.anfechtungsklage = true ∧ f.gesetzBesondereFaelle = false ∧
    f.obersteBehoerdeOhneNachpruefung = false ∧ f.landVersicherungstraegerKlagt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.SggS78
