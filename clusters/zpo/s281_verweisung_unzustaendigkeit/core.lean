import NormVM.DeonticCore

-- ZPO § 281 Abs. 1 Satz 1 (Verweisung bei Unzuständigkeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS281

open NormVM.DeonticCore

/-- Conditions of ZPO § 281 Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section281Facts where
  /-- Trigger: die Unzuständigkeit des Gerichts ist auszusprechen. -/
  unzustaendigkeitAuszusprechen : Bool
  /-- Satz 1, sofern: das zuständige Gericht kann bestimmt werden. -/
  zustaendigesGerichtBestimmbar : Bool
  /-- Satz 1: auf Antrag des Klägers. -/
  aufAntragDesKlaegers : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when lack of jurisdiction is not to be declared;
    Holds only when the competent court can be determined and the referral is made
    on the plaintiff's application; otherwise Negated. -/
def section281Verdict (f : Section281Facts) : StatutoryVerdict :=
  if f.unzustaendigkeitAuszusprechen then
    (if f.zustaendigesGerichtBestimmbar && f.aufAntragDesKlaegers
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No lack of jurisdiction to be declared: § 281 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section281Facts :=
  { unzustaendigkeitAuszusprechen := false, zustaendigesGerichtBestimmbar := false,
    aufAntragDesKlaegers := false }

/-- Lack of jurisdiction to be declared, competent court determinable, referral on the
    plaintiff's application (all conditions met). -/
def factsHolds : Section281Facts :=
  { unzustaendigkeitAuszusprechen := true, zustaendigesGerichtBestimmbar := true,
    aufAntragDesKlaegers := true }

/-- Same as factsHolds, but the referral is not made on the plaintiff's application. -/
def factsNoApplication : Section281Facts :=
  { unzustaendigkeitAuszusprechen := true, zustaendigesGerichtBestimmbar := true,
    aufAntragDesKlaegers := false }

/-- Lack of jurisdiction to be declared, but neither the competent court can be determined
    nor is there a plaintiff's application. -/
def factsMultiFail : Section281Facts :=
  { unzustaendigkeitAuszusprechen := true, zustaendigesGerichtBestimmbar := false,
    aufAntragDesKlaegers := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section281Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section281Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section281Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the plaintiff's application from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section281Verdict factsHolds = StatutoryVerdict.holds ∧
    section281Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section281Facts)
    (h : section281Verdict f = StatutoryVerdict.holds) :
    f.unzustaendigkeitAuszusprechen = true ∧ f.zustaendigesGerichtBestimmbar = true ∧
    f.aufAntragDesKlaegers = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when lack of jurisdiction is not to be declared. -/
theorem silent_requires_no_trigger (f : Section281Facts)
    (h : section281Verdict f = StatutoryVerdict.silent) :
    f.unzustaendigkeitAuszusprechen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS281
