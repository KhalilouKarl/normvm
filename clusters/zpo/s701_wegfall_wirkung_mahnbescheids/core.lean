import NormVM.DeonticCore

-- ZPO § 701 (Wegfall der Wirkung des Mahnbescheids): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS701

open NormVM.DeonticCore

/-- Conditions of ZPO § 701 Satz 1 and Satz 2 as Boolean facts about one payment order. -/
structure Section701Facts where
  /-- Trigger: Widerspruch ist nicht erhoben. -/
  widerspruchNichtErhoben : Bool
  /-- Satz 1: Vollstreckungsbescheid binnen der sechsmonatigen Frist beantragt. -/
  antragBinnenSechsMonaten : Bool
  /-- Satz 2: der rechtzeitig beantragte Antrag wird zurückgewiesen. -/
  antragZurueckgewiesen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when an objection was raised; Holds when the application
    was not made within the period, or the timely application is rejected; otherwise Negated. -/
def section701Verdict (f : Section701Facts) : StatutoryVerdict :=
  if f.widerspruchNichtErhoben then
    (if !f.antragBinnenSechsMonaten || (f.antragBinnenSechsMonaten && f.antragZurueckgewiesen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection raised: § 701 is not engaged. -/
def factsSilent : Section701Facts :=
  { widerspruchNichtErhoben := false, antragBinnenSechsMonaten := false,
    antragZurueckgewiesen := false }

/-- No objection, application not made within the period (Satz 1 applies). -/
def factsHolds : Section701Facts :=
  { widerspruchNichtErhoben := true, antragBinnenSechsMonaten := false,
    antragZurueckgewiesen := false }

/-- No objection, timely application that is rejected (Satz 2 applies). -/
def factsHoldsRejected : Section701Facts :=
  { widerspruchNichtErhoben := true, antragBinnenSechsMonaten := true,
    antragZurueckgewiesen := true }

/-- No objection, timely application that is not rejected (no condition of the norm met). -/
def factsNegated : Section701Facts :=
  { widerspruchNichtErhoben := true, antragBinnenSechsMonaten := true,
    antragZurueckgewiesen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section701Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section701Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section701Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timeliness fact from absent to present turns Holds into Negated
    (the rejected-application case is not present in factsNegated). -/
theorem boundary_witness :
    section701Verdict factsHolds = StatutoryVerdict.holds ∧
    section701Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the objection trigger and that either the application was not made within
    the period or the timely application was rejected. -/
theorem holds_requires_trigger (f : Section701Facts)
    (h : section701Verdict f = StatutoryVerdict.holds) :
    f.widerspruchNichtErhoben = true ∧
    (!f.antragBinnenSechsMonaten || f.antragZurueckgewiesen) = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when an objection was raised. -/
theorem silent_requires_objection (f : Section701Facts)
    (h : section701Verdict f = StatutoryVerdict.silent) :
    f.widerspruchNichtErhoben = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS701
