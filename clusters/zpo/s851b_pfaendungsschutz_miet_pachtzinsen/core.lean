import NormVM.DeonticCore

-- ZPO § 851b Abs. 1 (Pfändungsschutz für Miet- und Pachtzinsen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS851b

open NormVM.DeonticCore

/-- Conditions of ZPO § 851b Abs. 1 as Boolean facts about one attachment. -/
structure Section851bFacts where
  /-- Trigger: die Pfändung betrifft Miete oder Pacht (Satz 1) oder Barmittel und Guthaben aus Miet- oder Pachtzahlungen (Satz 2). -/
  rentAttachment : Bool
  /-- Satz 1: auf Antrag des Schuldners. -/
  debtorApplication : Bool
  /-- Satz 1: die Einkünfte sind für die genannten Zwecke unentbehrlich. -/
  indispensableForPurposes : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the attachment does not concern rent, lease or
    their payments; Holds only when the debtor applied and the income is indispensable;
    otherwise Negated. -/
def section851bVerdict (f : Section851bFacts) : StatutoryVerdict :=
  if f.rentAttachment then
    (if f.debtorApplication && f.indispensableForPurposes
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No rent or lease attachment: § 851b Abs. 1 is not engaged. -/
def factsSilent : Section851bFacts :=
  { rentAttachment := false, debtorApplication := false, indispensableForPurposes := false }

/-- Rent attachment, application by the debtor, income indispensable (all conditions met). -/
def factsHolds : Section851bFacts :=
  { rentAttachment := true, debtorApplication := true, indispensableForPurposes := true }

/-- Same as factsHolds, but the income is not indispensable for the named purposes. -/
def factsNotIndispensable : Section851bFacts :=
  { rentAttachment := true, debtorApplication := true, indispensableForPurposes := false }

/-- Rent attachment with no application by the debtor and no indispensability. -/
def factsMultiFail : Section851bFacts :=
  { rentAttachment := true, debtorApplication := false, indispensableForPurposes := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section851bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section851bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section851bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the indispensability element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section851bVerdict factsHolds = StatutoryVerdict.holds ∧
    section851bVerdict factsNotIndispensable = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the application by the debtor and the indispensability. -/
theorem holds_requires_all_elements (f : Section851bFacts)
    (h : section851bVerdict f = StatutoryVerdict.holds) :
    f.rentAttachment = true ∧ f.debtorApplication = true ∧
    f.indispensableForPurposes = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the attachment does not concern rent, lease or their payments. -/
theorem silent_requires_no_rent_attachment (f : Section851bFacts)
    (h : section851bVerdict f = StatutoryVerdict.silent) :
    f.rentAttachment = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS851b
