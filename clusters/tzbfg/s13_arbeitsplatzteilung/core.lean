import NormVM.DeonticCore

-- TzBfG § 13 Abs. 1 (Arbeitsplatzteilung): formal condition test for the substitution duty.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS13

open NormVM.DeonticCore

/-- The three condition elements of TzBfG § 13 Abs. 1 as Boolean facts about one case. -/
structure Tzbfg13Facts where
  /-- Trigger: Arbeitsplatzteilung ist vereinbart (mehrere Arbeitnehmer teilen sich die Arbeitszeit an einem Arbeitsplatz). -/
  arbeitsplatzteilungVereinbart : Bool
  /-- Ein Arbeitnehmer der Arbeitsplatzteilung ist an der Arbeitsleistung verhindert. -/
  arbeitnehmerVerhindert : Bool
  /-- Vertretungsgrundlage: Zustimmung im Einzelfall (Satz 2) oder dringende betriebliche Gründe, Vertretungsregelung im Arbeitsvertrag und Zumutbarkeit (Satz 3). -/
  vertretungsgrundlageGegeben : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def tzbfg13Verdict (f : Tzbfg13Facts) : StatutoryVerdict :=
  if f.arbeitsplatzteilungVereinbart then
    (if f.arbeitnehmerVerhindert && f.vertretungsgrundlageGegeben
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No job sharing agreed: the rule is not engaged. -/
def factsSilent : Tzbfg13Facts :=
  { arbeitsplatzteilungVereinbart := false, arbeitnehmerVerhindert := false,
    vertretungsgrundlageGegeben := false }

/-- Job sharing agreed and an employee prevented, but no substitution basis. -/
def factsNoBasis : Tzbfg13Facts :=
  { arbeitsplatzteilungVereinbart := true, arbeitnehmerVerhindert := true,
    vertretungsgrundlageGegeben := false }

/-- Job sharing agreed, an employee prevented, substitution basis given: all conditions met. -/
def factsHolds : Tzbfg13Facts :=
  { arbeitsplatzteilungVereinbart := true, arbeitnehmerVerhindert := true,
    vertretungsgrundlageGegeben := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : tzbfg13Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no substitution basis. -/
theorem negated_witness : tzbfg13Verdict factsNoBasis = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : tzbfg13Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the substitution-basis element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    tzbfg13Verdict factsHolds = StatutoryVerdict.holds ∧
    tzbfg13Verdict { factsHolds with vertretungsgrundlageGegeben := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Tzbfg13Facts)
    (h : tzbfg13Verdict f = StatutoryVerdict.holds) :
    f.arbeitsplatzteilungVereinbart = true ∧ f.arbeitnehmerVerhindert = true ∧
    f.vertretungsgrundlageGegeben = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TzbfgS13
