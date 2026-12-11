import NormVM.DeonticCore

-- BauNVO § 7 Abs. 4 Satz 1 (Teile eines Kerngebiets, Festsetzung von Wohnnutzung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS7

open NormVM.DeonticCore

/-- The four modelled conditions of BauNVO § 7 Abs. 4 Satz 1 as Boolean facts. -/
structure Section7Facts where
  /-- E1: Festsetzung betrifft Teile eines Kerngebiets. -/
  teilKerngebiet : Bool
  /-- E2: besondere städtebauliche Gründe rechtfertigen dies (§ 9 Abs. 3 BauGB). -/
  besondereGruende : Bool
  /-- E3 (Nr. 1): oberhalb eines Geschosses nur Wohnungen zulässig. -/
  wohnungenOberhalb : Bool
  /-- E4 (Nr. 2): Anteil oder Größe der Geschossfläche für Wohnungen festgelegt. -/
  wohnanteil : Bool
  deriving DecidableEq, Repr

/-- Number of the four modelled conditions that hold (0 to 4). -/
def Section7Facts.satisfiedCount (f : Section7Facts) : Nat :=
  cond f.teilKerngebiet 1 0 + cond f.besondereGruende 1 0
    + cond f.wohnungenOberhalb 1 0 + cond f.wohnanteil 1 0

/-- Three-valued verdict. Silent when the norm is not engaged (no part of a Kerngebiet);
    Holds when E2 holds and at least one alternative (E3 or E4) holds; otherwise Negated. -/
def section7Verdict (f : Section7Facts) : StatutoryVerdict :=
  if f.teilKerngebiet then
    (if f.besondereGruende && (f.wohnungenOberhalb || f.wohnanteil)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a part of a Kerngebiet: norm not engaged. -/
def factsSilent : Section7Facts :=
  { teilKerngebiet := false, besondereGruende := true,
    wohnungenOberhalb := true, wohnanteil := false }

/-- Part of a Kerngebiet, reasons present, but neither alternative fixed (Negated). -/
def factsNoAlternative : Section7Facts :=
  { teilKerngebiet := true, besondereGruende := true,
    wohnungenOberhalb := false, wohnanteil := false }

/-- Part of a Kerngebiet, reasons present, Nr. 1 fixed (Holds). -/
def factsNr1 : Section7Facts :=
  { teilKerngebiet := true, besondereGruende := true,
    wohnungenOberhalb := true, wohnanteil := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section7Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no alternative of Nr. 1 or Nr. 2 is fixed. -/
theorem negated_witness : section7Verdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: Nr. 1 fixed for a part of a Kerngebiet. -/
theorem holds_witness : section7Verdict factsNr1 = StatutoryVerdict.holds := by
  decide

/-- Boundary at the threshold of one additional satisfied alternative:
    adding Nr. 2 (wohnanteil) to factsNoAlternative flips Negated to Holds. -/
theorem boundary_witness :
    section7Verdict factsNoAlternative = StatutoryVerdict.negated ∧
    section7Verdict { factsNoAlternative with wohnanteil := true } = StatutoryVerdict.holds ∧
    (Section7Facts.satisfiedCount { factsNoAlternative with wohnanteil := true }
      = Section7Facts.satisfiedCount factsNoAlternative + 1) := by
  decide

/-- Holds forces E1, E2 and at least one of the alternatives E3, E4. -/
theorem holds_requires_elements (f : Section7Facts)
    (h : section7Verdict f = StatutoryVerdict.holds) :
    f.teilKerngebiet = true ∧ f.besondereGruende = true ∧
    (f.wohnungenOberhalb = true ∨ f.wohnanteil = true) := by
  cases f with
  | mk t b w a =>
    cases t <;> cases b <;> cases w <;> cases a <;> revert h <;> decide

/-- Silent is reached only when the norm is not engaged (E1 false). -/
theorem silent_requires_no_kerngebiet (f : Section7Facts)
    (h : section7Verdict f = StatutoryVerdict.silent) :
    f.teilKerngebiet = false := by
  cases f with
  | mk t b w a =>
    cases t <;> cases b <;> cases w <;> cases a <;> revert h <;> decide

end NormVM.Clusters.BaunvoS7
