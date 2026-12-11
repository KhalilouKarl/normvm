import NormVM.DeonticCore

-- ZPO § 39 Satz 1 (Zuständigkeit infolge rügeloser Verhandlung) and its Satz 2 exception.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS39

open NormVM.DeonticCore

/-- Conditions of ZPO § 39 as Boolean facts about one case. -/
structure Section39Facts where
  /-- Trigger: der Beklagte verhandelt zur Hauptsache mündlich. -/
  beklagterHauptsacheMuendlich : Bool
  /-- Satz 1: der Beklagte macht die Unzuständigkeit geltend (negative condition). -/
  unzustaendigkeitGerugt : Bool
  /-- Satz 2: die Belehrung nach § 504 ist unterblieben (exception). -/
  belehrung504Unterblieben : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the defendant does not negotiate the main matter orally;
    Holds only when no objection was raised and the § 504 exception is absent;
    otherwise Negated. -/
def section39Verdict (f : Section39Facts) : StatutoryVerdict :=
  if f.beklagterHauptsacheMuendlich then
    (if !f.unzustaendigkeitGerugt && !f.belehrung504Unterblieben
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 39 Satz 1 is not engaged. -/
def factsSilent : Section39Facts :=
  { beklagterHauptsacheMuendlich := false, unzustaendigkeitGerugt := false,
    belehrung504Unterblieben := false }

/-- Oral negotiation of the main matter, no objection, no exception (all conditions met). -/
def factsHolds : Section39Facts :=
  { beklagterHauptsacheMuendlich := true, unzustaendigkeitGerugt := false,
    belehrung504Unterblieben := false }

/-- Same as factsHolds, but the lack of jurisdiction is raised. -/
def factsObjected : Section39Facts :=
  { beklagterHauptsacheMuendlich := true, unzustaendigkeitGerugt := true,
    belehrung504Unterblieben := false }

/-- Same as factsHolds, but the § 504 instruction was omitted (exception applies). -/
def factsExcepted : Section39Facts :=
  { beklagterHauptsacheMuendlich := true, unzustaendigkeitGerugt := false,
    belehrung504Unterblieben := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section39Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section39Verdict factsObjected = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section39Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the objection from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section39Verdict factsHolds = StatutoryVerdict.holds ∧
    section39Verdict factsObjected = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of both negative elements. -/
theorem holds_requires_all_elements (f : Section39Facts)
    (h : section39Verdict f = StatutoryVerdict.holds) :
    f.beklagterHauptsacheMuendlich = true ∧ f.unzustaendigkeitGerugt = false ∧
    f.belehrung504Unterblieben = false := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the defendant does not negotiate the main matter orally. -/
theorem silent_requires_trigger_absent (f : Section39Facts)
    (h : section39Verdict f = StatutoryVerdict.silent) :
    f.beklagterHauptsacheMuendlich = false := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS39
