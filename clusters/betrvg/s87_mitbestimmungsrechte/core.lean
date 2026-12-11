import NormVM.DeonticCore

-- BetrVG § 87 Abs. 1 Nr. 6 (technische Überwachungseinrichtungen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS87

open NormVM.DeonticCore

/-- The four conditions of § 87 Abs. 1 Nr. 6 as Boolean facts about one situation. -/
structure Section87Facts where
  /-- E1 (trigger): technische Einrichtung liegt vor. -/
  technicalDevice : Bool
  /-- E2: die Einrichtung ist dazu bestimmt, das Verhalten oder die Leistung der Arbeitnehmer zu überwachen. -/
  designedToMonitor : Bool
  /-- E3: Einführung oder Anwendung der Einrichtung. -/
  introducedOrApplied : Bool
  /-- E4: keine gesetzliche oder tarifliche Regelung besteht (soweit-Vorbehalt). -/
  noStatuteOrCollectiveRule : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no technical device is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section87Verdict (f : Section87Facts) : StatutoryVerdict :=
  if f.technicalDevice then
    (if f.designedToMonitor && f.introducedOrApplied && f.noStatuteOrCollectiveRule
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No technical device at all: § 87 Abs. 1 Nr. 6 is not engaged. -/
def factsSilent : Section87Facts :=
  { technicalDevice := false, designedToMonitor := false, introducedOrApplied := false,
    noStatuteOrCollectiveRule := false }

/-- Device present and introduced, but a statute already regulates the matter (E4 fails). -/
def factsStatute : Section87Facts :=
  { technicalDevice := true, designedToMonitor := true, introducedOrApplied := true,
    noStatuteOrCollectiveRule := false }

/-- All four conditions hold: the co-determination right applies. -/
def factsHolds : Section87Facts :=
  { technicalDevice := true, designedToMonitor := true, introducedOrApplied := true,
    noStatuteOrCollectiveRule := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section87Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the matter is already regulated by statute or collective agreement. -/
theorem negated_witness : section87Verdict factsStatute = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section87Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: two situations differing only in E4 (no statute or collective rule).
    Removing the gap in regulation flips Negated to Holds. -/
theorem boundary_witness :
    factsStatute.noStatuteOrCollectiveRule = false ∧
    factsHolds.noStatuteOrCollectiveRule = true ∧
    section87Verdict factsStatute = StatutoryVerdict.negated ∧
    section87Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every condition of § 87 Abs. 1 Nr. 6, including the absence of regulation. -/
theorem holds_requires_all_elements (f : Section87Facts)
    (h : section87Verdict f = StatutoryVerdict.holds) :
    f.technicalDevice = true ∧ f.designedToMonitor = true ∧
    f.introducedOrApplied = true ∧ f.noStatuteOrCollectiveRule = true := by
  cases f with
  | mk t m i n =>
    cases t <;> cases m <;> cases i <;> cases n <;> revert h <;> decide

/-- Silent is reached only when no technical device is present. -/
theorem silent_requires_no_device (f : Section87Facts)
    (h : section87Verdict f = StatutoryVerdict.silent) :
    f.technicalDevice = false := by
  cases f with
  | mk t m i n =>
    cases t <;> cases m <;> cases i <;> cases n <;> revert h <;> decide

end NormVM.Clusters.BetrvgS87
