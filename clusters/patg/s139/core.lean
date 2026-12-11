import NormVM.DeonticCore

-- PatG § 139 Abs. 1 (Unterlassungsanspruch bei Patentverletzung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PatgS139

open NormVM.DeonticCore

/-- The four modelled conditions of PatG § 139 Abs. 1 as Boolean facts about one case. -/
structure Section139Facts where
  /-- E1: entgegen den §§ 9 bis 13 eine patentierte Erfindung benutzt (Trigger). -/
  patentUseInScope : Bool
  /-- E2: der Anspruch wird von dem Verletzten geltend gemacht. -/
  claimantIsInjuredParty : Bool
  /-- E3: Wiederholungsgefahr oder erstmalig drohende Zuwiderhandlung. -/
  repetitionOrFirstThreat : Bool
  /-- E4: unverhältnismäßige, durch das Ausschließlichkeitsrecht nicht gerechtfertigte Härte (Satz 3). -/
  hardshipDisproportionate : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E1, E2 and E3 hold and E4 does not;
    otherwise Negated. -/
def section139Verdict (f : Section139Facts) : StatutoryVerdict :=
  if f.patentUseInScope then
    (if f.claimantIsInjuredParty && f.repetitionOrFirstThreat && !f.hardshipDisproportionate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Case with a patent use, the injured party claiming, a threat, and no hardship (Holds). -/
def factsAct : Section139Facts :=
  { patentUseInScope := true, claimantIsInjuredParty := true,
    repetitionOrFirstThreat := true, hardshipDisproportionate := false }

/-- Same case, but no risk of repetition and no first threat (Negated). -/
def factsNoThreat : Section139Facts :=
  { patentUseInScope := true, claimantIsInjuredParty := true,
    repetitionOrFirstThreat := false, hardshipDisproportionate := false }

/-- Same case as factsAct, but enforcement would be a disproportionate hardship (Negated). -/
def factsHardship : Section139Facts :=
  { patentUseInScope := true, claimantIsInjuredParty := true,
    repetitionOrFirstThreat := true, hardshipDisproportionate := true }

/-- No patent use in scope at all: § 139 Abs. 1 is not engaged (Silent). -/
def factsSilent : Section139Facts :=
  { patentUseInScope := false, claimantIsInjuredParty := true,
    repetitionOrFirstThreat := true, hardshipDisproportionate := false }

/-- Holds witness. -/
theorem holds_witness : section139Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Negated witness: no repetition risk and no first threat. -/
theorem negated_witness : section139Verdict factsNoThreat = StatutoryVerdict.negated := by
  decide

/-- Silent witness: trigger E1 absent. -/
theorem silent_witness : section139Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary: the two inputs differ only in E4 (hardship), and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsAct.hardshipDisproportionate = false ∧ factsHardship.hardshipDisproportionate = true ∧
    section139Verdict factsAct = StatutoryVerdict.holds ∧
    section139Verdict factsHardship = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1, E2 and E3 and rules out E4. -/
theorem holds_requires_each_element (f : Section139Facts)
    (h : section139Verdict f = StatutoryVerdict.holds) :
    f.patentUseInScope = true ∧ f.claimantIsInjuredParty = true ∧
    f.repetitionOrFirstThreat = true ∧ f.hardshipDisproportionate = false := by
  cases f with
  | mk e1 e2 e3 e4 =>
    cases e1 <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

/-- Silent is reached only when the trigger E1 is absent. -/
theorem silent_requires_no_use (f : Section139Facts)
    (h : section139Verdict f = StatutoryVerdict.silent) :
    f.patentUseInScope = false := by
  cases f with
  | mk e1 e2 e3 e4 =>
    cases e1 <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

end NormVM.Clusters.PatgS139
