import NormVM.DeonticCore

-- ArbGG § 2 Abs. 1 Nr. 3 (Gerichte für Arbeitssachen, bürgerliche Rechtsstreitigkeiten
-- zwischen Arbeitnehmern und Arbeitgebern). Scientific research artifact.
-- Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS2

open NormVM.DeonticCore

/-- The three elements modelled from ArbGG § 2 Abs. 1 Nr. 3, as Boolean facts about one dispute. -/
structure ArbggS2Facts where
  /-- E1: bürgerliche Rechtsstreitigkeit (Eingangsteil der Nr. 3). -/
  buergerlichRechtsstreit : Bool
  /-- E2: zwischen Arbeitnehmern und Arbeitgebern. -/
  arbeitnehmerArbeitgeber : Bool
  /-- E3: aus dem Arbeitsverhältnis (Buchst. a) oder über das Bestehen oder Nichtbestehen
      eines Arbeitsverhältnisses (Buchst. b). -/
  arbeitsverhaeltnisBezug : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E1 to E3 all hold; otherwise Negated. -/
def arbggS2Verdict (f : ArbggS2Facts) : StatutoryVerdict :=
  if f.buergerlichRechtsstreit then
    (if f.arbeitnehmerArbeitgeber && f.arbeitsverhaeltnisBezug
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Dispute not engaged: no civil dispute at all. -/
def factsSilent : ArbggS2Facts :=
  { buergerlichRechtsstreit := false, arbeitnehmerArbeitgeber := false,
    arbeitsverhaeltnisBezug := false }

/-- Civil dispute between employee and employer, but no employment-relationship reference. -/
def factsNoBezug : ArbggS2Facts :=
  { buergerlichRechtsstreit := true, arbeitnehmerArbeitgeber := true,
    arbeitsverhaeltnisBezug := false }

/-- Civil dispute between employee and employer arising from the employment relationship. -/
def factsAct : ArbggS2Facts :=
  { buergerlichRechtsstreit := true, arbeitnehmerArbeitgeber := true,
    arbeitsverhaeltnisBezug := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : arbggS2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: civil dispute without employment-relationship reference. -/
theorem negated_witness : arbggS2Verdict factsNoBezug = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: civil dispute between employee and employer from the employment relationship. -/
theorem holds_witness : arbggS2Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the only difference between the two inputs is E3,
    and that single element flips Negated to Holds. -/
theorem boundary_witness :
    factsNoBezug.arbeitnehmerArbeitgeber = factsAct.arbeitnehmerArbeitgeber ∧
    factsNoBezug.buergerlichRechtsstreit = factsAct.buergerlichRechtsstreit ∧
    factsNoBezug.arbeitsverhaeltnisBezug = false ∧
    factsAct.arbeitsverhaeltnisBezug = true ∧
    arbggS2Verdict factsNoBezug = StatutoryVerdict.negated ∧
    arbggS2Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Holds forces every modelled element, E1 to E3. -/
theorem holds_requires_all_elements (f : ArbggS2Facts)
    (h : arbggS2Verdict f = StatutoryVerdict.holds) :
    f.buergerlichRechtsstreit = true ∧ f.arbeitnehmerArbeitgeber = true ∧
    f.arbeitsverhaeltnisBezug = true := by
  cases f with
  | mk b a r =>
    cases b <;> cases a <;> cases r <;> revert h <;> decide

/-- Silent is reached only when E1 (the trigger) is absent. -/
theorem silent_requires_no_dispute (f : ArbggS2Facts)
    (h : arbggS2Verdict f = StatutoryVerdict.silent) :
    f.buergerlichRechtsstreit = false := by
  cases f with
  | mk b a r =>
    cases b <;> cases a <;> cases r <;> revert h <;> decide

end NormVM.Clusters.ArbggS2
