import NormVM.DeonticCore

-- AktG § 135a Abs. 1 (Mehrstimmrechtsaktien): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS135a

open NormVM.DeonticCore

/-- Conditions of AktG § 135a Abs. 1 as Boolean facts about one share-structure setting. -/
structure Section135aFacts where
  /-- Trigger: die Satzung sieht Namensaktien mit Mehrstimmrechten vor (Satz 1). -/
  multivoteSharesInArticles : Bool
  /-- Satz 2: die Mehrstimmrechte betragen höchstens das Zehnfache des Stimmrechts nach § 134 Abs. 1 Satz 1. -/
  votesNotAboveTenfold : Bool
  /-- Satz 3: der Beschluss zur Ausstattung oder Ausgabe hat die Zustimmung aller betroffenen Aktionäre. -/
  consentAllAffectedShareholders : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the articles do not provide multiple-vote shares;
    Holds only when the tenfold limit and the consent of all affected shareholders are both met;
    otherwise Negated. -/
def section135aVerdict (f : Section135aFacts) : StatutoryVerdict :=
  if f.multivoteSharesInArticles then
    (if f.votesNotAboveTenfold && f.consentAllAffectedShareholders
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No multiple-vote shares provided in the articles: § 135a Abs. 1 is not engaged. -/
def factsSilent : Section135aFacts :=
  { multivoteSharesInArticles := false, votesNotAboveTenfold := false,
    consentAllAffectedShareholders := false }

/-- Multiple-vote shares provided, tenfold limit kept, all affected shareholders consent. -/
def factsHolds : Section135aFacts :=
  { multivoteSharesInArticles := true, votesNotAboveTenfold := true,
    consentAllAffectedShareholders := true }

/-- Same as factsHolds, but the tenfold limit is exceeded. -/
def factsTenfoldExceeded : Section135aFacts :=
  { multivoteSharesInArticles := true, votesNotAboveTenfold := false,
    consentAllAffectedShareholders := true }

/-- Multiple-vote shares provided, tenfold limit kept, but consent of not all affected shareholders. -/
def factsNoFullConsent : Section135aFacts :=
  { multivoteSharesInArticles := true, votesNotAboveTenfold := true,
    consentAllAffectedShareholders := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section135aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: both conditions fail. -/
theorem negated_witness :
    section135aVerdict
      { multivoteSharesInArticles := true, votesNotAboveTenfold := false,
        consentAllAffectedShareholders := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section135aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the tenfold limit from kept to exceeded turns Holds into Negated. -/
theorem boundary_witness :
    section135aVerdict factsHolds = StatutoryVerdict.holds ∧
    section135aVerdict factsTenfoldExceeded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section135aFacts)
    (h : section135aVerdict f = StatutoryVerdict.holds) :
    f.multivoteSharesInArticles = true ∧ f.votesNotAboveTenfold = true ∧
    f.consentAllAffectedShareholders = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the articles do not provide multiple-vote shares. -/
theorem silent_requires_trigger_absent (f : Section135aFacts)
    (h : section135aVerdict f = StatutoryVerdict.silent) :
    f.multivoteSharesInArticles = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS135a
