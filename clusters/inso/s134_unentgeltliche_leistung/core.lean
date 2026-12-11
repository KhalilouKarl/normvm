import NormVM.DeonticCore

-- InsO § 134 Abs. 1 (Anfechtbarkeit unentgeltlicher Leistungen des Schuldners).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.InsoS134

open NormVM.DeonticCore

/-- The three § 134 Abs. 1 conditions as Boolean facts about one performance. -/
structure Section134Facts where
  /-- Die Leistung geht vom Schuldner aus (Gegenstand der Anfechtung). -/
  leistungDesSchuldners : Bool
  /-- Die Leistung ist unentgeltlich. -/
  unentgeltlich : Bool
  /-- Die Leistung ist nicht früher als vier Jahre vor dem Antrag auf Eröffnung vorgenommen. -/
  innerhalbVierJahreVorAntrag : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 134 Abs. 1 verdict. Silent when no performance of the debtor is present;
    Holds only when the performance is gratuitous and falls within the four-year window;
    otherwise Negated. -/
def section134Verdict (f : Section134Facts) : StatutoryVerdict :=
  if f.leistungDesSchuldners then
    (if f.unentgeltlich && f.innerhalbVierJahreVorAntrag
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No performance of the debtor: § 134 Abs. 1 is not engaged. -/
def factsSilent : Section134Facts :=
  { leistungDesSchuldners := false, unentgeltlich := true, innerhalbVierJahreVorAntrag := true }

/-- Gratuitous performance by the debtor, made earlier than four years before the application. -/
def factsEarlier : Section134Facts :=
  { leistungDesSchuldners := true, unentgeltlich := true, innerhalbVierJahreVorAntrag := false }

/-- Gratuitous performance by the debtor within the four-year window (challengeable). -/
def factsAct : Section134Facts :=
  { leistungDesSchuldners := true, unentgeltlich := true, innerhalbVierJahreVorAntrag := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section134Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the performance is earlier than four years before the application. -/
theorem negated_witness : section134Verdict factsEarlier = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: gratuitous debtor performance within the four-year window. -/
theorem holds_witness : section134Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the four-year window flips the verdict from Negated to Holds
    while all other facts stay fixed. -/
theorem boundary_witness :
    section134Verdict factsEarlier = StatutoryVerdict.negated ∧
    section134Verdict factsAct = StatutoryVerdict.holds ∧
    factsEarlier.unentgeltlich = factsAct.unentgeltlich ∧
    factsEarlier.leistungDesSchuldners = factsAct.leistungDesSchuldners := by
  decide

/-- Holds forces every § 134 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section134Facts)
    (h : section134Verdict f = StatutoryVerdict.holds) :
    f.leistungDesSchuldners = true ∧ f.unentgeltlich = true ∧
    f.innerhalbVierJahreVorAntrag = true := by
  cases f with
  | mk l u i =>
    cases l <;> cases u <;> cases i <;> revert h <;> decide

/-- Silent is reached only when no performance of the debtor is present. -/
theorem silent_requires_no_performance (f : Section134Facts)
    (h : section134Verdict f = StatutoryVerdict.silent) :
    f.leistungDesSchuldners = false := by
  cases f with
  | mk l u i =>
    cases l <;> cases u <;> cases i <;> revert h <;> decide

end NormVM.Clusters.InsoS134
