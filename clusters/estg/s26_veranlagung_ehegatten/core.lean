import NormVM.DeonticCore

-- EStG § 26 Abs. 1 Satz 1 (Wahlrecht der Ehegatten zwischen Einzel- und Zusammenveranlagung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS26

open NormVM.DeonticCore

/-- Conditions of EStG § 26 Abs. 1 Satz 1 as Boolean facts about one couple and one assessment period. -/
structure Section26Facts where
  /-- Trigger: die Beteiligten sind Ehegatten. -/
  ehegatten : Bool
  /-- Nr. 1: beide sind unbeschränkt einkommensteuerpflichtig. -/
  beideUnbeschraenkt : Bool
  /-- Nr. 2: sie leben nicht dauernd getrennt. -/
  nichtDauerndGetrennt : Bool
  /-- Nr. 3: die Voraussetzungen aus Nr. 1 und 2 lagen zu Beginn vor oder traten im Laufe ein. -/
  voraussetzungenZeitpunkt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the parties are not spouses; Holds only when every
    condition of Abs. 1 Satz 1 holds; otherwise Negated. -/
def section26Verdict (f : Section26Facts) : StatutoryVerdict :=
  if f.ehegatten then
    (if f.beideUnbeschraenkt && f.nichtDauerndGetrennt && f.voraussetzungenZeitpunkt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not spouses: § 26 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section26Facts :=
  { ehegatten := false, beideUnbeschraenkt := false, nichtDauerndGetrennt := false,
    voraussetzungenZeitpunkt := false }

/-- Spouses with all conditions of Abs. 1 Satz 1 met. -/
def factsHolds : Section26Facts :=
  { ehegatten := true, beideUnbeschraenkt := true, nichtDauerndGetrennt := true,
    voraussetzungenZeitpunkt := true }

/-- Same as factsHolds, but the timing condition of Nr. 3 is not met. -/
def factsTimingFails : Section26Facts :=
  { ehegatten := true, beideUnbeschraenkt := true, nichtDauerndGetrennt := true,
    voraussetzungenZeitpunkt := false }

/-- Spouses with several conditions failing. -/
def factsMultiFail : Section26Facts :=
  { ehegatten := true, beideUnbeschraenkt := false, nichtDauerndGetrennt := false,
    voraussetzungenZeitpunkt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section26Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section26Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section26Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 3 timing condition from met to not met turns Holds into Negated. -/
theorem boundary_witness :
    section26Verdict factsHolds = StatutoryVerdict.holds ∧
    section26Verdict factsTimingFails = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section26Facts)
    (h : section26Verdict f = StatutoryVerdict.holds) :
    f.ehegatten = true ∧ f.beideUnbeschraenkt = true ∧
    f.nichtDauerndGetrennt = true ∧ f.voraussetzungenZeitpunkt = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the parties are not spouses. -/
theorem silent_requires_no_spouses (f : Section26Facts)
    (h : section26Verdict f = StatutoryVerdict.silent) :
    f.ehegatten = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS26
