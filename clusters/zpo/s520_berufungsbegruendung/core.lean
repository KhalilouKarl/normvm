import NormVM.DeonticCore

-- ZPO § 520 Abs. 3 (Inhalt der Berufungsbegründung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS520

open NormVM.DeonticCore

/-- The five conditions of ZPO § 520 Abs. 3 as Boolean facts about one filing. -/
structure Section520Facts where
  /-- Satz 1: Begründung in einem Schriftsatz beim Berufungsgericht oder in der Berufungsschrift. -/
  begruendungForm : Bool
  /-- Nr. 1: Erklärung über den Umfang der Anfechtung und Abänderungsanträge. -/
  berufungsantraege : Bool
  /-- Nr. 2: Umstände der Rechtsverletzung und deren Erheblichkeit. -/
  rechtsverletzungUmstaende : Bool
  /-- Nr. 3: konkrete Anhaltspunkte für Zweifel an den Tatsachenfeststellungen. -/
  zweifelAnhaltspunkte : Bool
  /-- Nr. 4: neue Angriffs- und Verteidigungsmittel sowie Tatsachen nach § 531 Abs. 2. -/
  neueMittelBezeichnet : Bool
  deriving DecidableEq, Repr

/-- Number of the five § 520 Abs. 3 conditions that hold (0 to 5). -/
def Section520Facts.satisfiedCount (f : Section520Facts) : Nat :=
  cond f.begruendungForm 1 0 + cond f.berufungsantraege 1 0
    + cond f.rechtsverletzungUmstaende 1 0 + cond f.zweifelAnhaltspunkte 1 0
    + cond f.neueMittelBezeichnet 1 0

/-- Three-valued verdict. Silent when the filing form is absent (norm not engaged);
    Holds only when all five conditions hold; otherwise Negated. -/
def section520Verdict (f : Section520Facts) : StatutoryVerdict :=
  if f.begruendungForm then
    (if f.berufungsantraege && f.rechtsverletzungUmstaende && f.zweifelAnhaltspunkte
        && f.neueMittelBezeichnet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No grounds filed in the required form: the norm is not engaged. -/
def factsSilent : Section520Facts :=
  { begruendungForm := false, berufungsantraege := false, rechtsverletzungUmstaende := false,
    zweifelAnhaltspunkte := false, neueMittelBezeichnet := false }

/-- Grounds filed, but Nr. 3 (concrete indications) is missing: 4 of 5 conditions. -/
def factsMissingNr3 : Section520Facts :=
  { begruendungForm := true, berufungsantraege := true, rechtsverletzungUmstaende := true,
    zweifelAnhaltspunkte := false, neueMittelBezeichnet := true }

/-- Grounds filed with all four content items present: 5 of 5 conditions. -/
def factsComplete : Section520Facts :=
  { begruendungForm := true, berufungsantraege := true, rechtsverletzungUmstaende := true,
    zweifelAnhaltspunkte := true, neueMittelBezeichnet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section520Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: Nr. 3 missing. -/
theorem negated_witness : section520Verdict factsMissingNr3 = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all five conditions present. -/
theorem holds_witness : section520Verdict factsComplete = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 4 versus 5 satisfied conditions:
    adding the concrete indications (Nr. 3) flips Negated to Holds. -/
theorem boundary_witness :
    factsMissingNr3.satisfiedCount = 4 ∧ factsComplete.satisfiedCount = 5 ∧
    section520Verdict factsMissingNr3 = StatutoryVerdict.negated ∧
    section520Verdict factsComplete = StatutoryVerdict.holds ∧
    factsComplete.satisfiedCount = factsMissingNr3.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 520 Abs. 3 condition. -/
theorem holds_requires_all_elements (f : Section520Facts)
    (h : section520Verdict f = StatutoryVerdict.holds) :
    f.begruendungForm = true ∧ f.berufungsantraege = true ∧
    f.rechtsverletzungUmstaende = true ∧ f.zweifelAnhaltspunkte = true ∧
    f.neueMittelBezeichnet = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the filing form is absent. -/
theorem silent_requires_no_form (f : Section520Facts)
    (h : section520Verdict f = StatutoryVerdict.silent) :
    f.begruendungForm = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.ZpoS520
