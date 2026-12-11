import NormVM.DeonticCore

-- SGB V § 5 Abs. 1 Nr. 9 (Versicherungspflicht der Studenten).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb5S5

open NormVM.DeonticCore

/-- The elements of SGB V § 5 Abs. 1 Nr. 9, Abs. 5 Satz 1, Abs. 7 Satz 1 as facts about one case. -/
structure Facts where
  /-- Student an staatlicher oder staatlich anerkannter Hochschule eingeschrieben (Auslöser) -/
  eingeschrieben : Bool
  /-- Kein Anspruch auf Sachleistungen nach über- oder zwischenstaatlichem Recht -/
  keinSachleistungsanspruch : Bool
  /-- Vollendete Lebensjahre des Studenten -/
  alterJahre : Int
  /-- Art der Ausbildung oder familiäre oder persönliche Gründe rechtfertigen die Überschreitung der Altersgrenze -/
  gruendeRechtfertigen : Bool
  /-- Versicherungspflichtig nach Abs. 1 Nr. 1 bis 8, 11 bis 12 oder nach § 10 versichert (Abs. 7 Satz 1) -/
  vorrangigVersichert : Bool
  /-- Rückausnahme des Abs. 7 Satz 1 (Ehegatte, Lebenspartner oder Kind nicht versichert, oder Nr. 11b über die Altersgrenze hinaus) -/
  rueckausnahmeAbs7 : Bool
  /-- Hauptberuflich selbständig erwerbstätig (Abs. 5) -/
  hauptberuflichSelbstaendig : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.eingeschrieben

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (f.keinSachleistungsanspruch && (decide (f.alterJahre < 30) || f.gruendeRechtfertigen) && (!(f.vorrangigVersichert) || f.rueckausnahmeAbs7) && !(f.hauptberuflichSelbstaendig))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { eingeschrieben := true, keinSachleistungsanspruch := true, alterJahre := 30, gruendeRechtfertigen := true, vorrangigVersichert := true, rueckausnahmeAbs7 := true, hauptberuflichSelbstaendig := false }
def factsNegated : Facts := { eingeschrieben := true, keinSachleistungsanspruch := false, alterJahre := 30, gruendeRechtfertigen := true, vorrangigVersichert := true, rueckausnahmeAbs7 := true, hauptberuflichSelbstaendig := false }
def factsSilent : Facts := { eingeschrieben := false, keinSachleistungsanspruch := false, alterJahre := 30, gruendeRechtfertigen := false, vorrangigVersichert := false, rueckausnahmeAbs7 := false, hauptberuflichSelbstaendig := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Holds forces the trigger and the conjunction of conditions. -/
theorem holds_requires_trigger_and_conditions (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    trig f = true ∧ cond f = true := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · rename_i h2
      exact ⟨h1, h2⟩
    · cases h
  · cases h

/-- Holds forces the trigger and each listed condition separately. -/
theorem holds_requires_each_condition (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    (f.eingeschrieben) = true ∧ (((((f.keinSachleistungsanspruch) = true) ∧ ((decide (f.alterJahre < 30) || f.gruendeRechtfertigen)) = true) ∧ ((!(f.vorrangigVersichert) || f.rueckausnahmeAbs7)) = true) ∧ (!(f.hauptberuflichSelbstaendig)) = true) := by
  have h12 := holds_requires_trigger_and_conditions f h
  have h1 := h12.1
  have h2 := h12.2
  unfold trig at h1
  unfold cond at h2
  repeat rw [Bool.and_eq_true] at h2
  exact ⟨h1, h2⟩

/-- Negated means triggered with at least one condition failing. -/
theorem negated_means_condition_fails (f : Facts) (h : verdict f = StatutoryVerdict.negated) :
    trig f = true ∧ cond f = false := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · cases h
    · rename_i h2
      exact ⟨h1, Bool.eq_false_iff.mpr h2⟩
  · cases h

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Facts) (h : verdict f = StatutoryVerdict.silent) :
    trig f = false := by
  unfold verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i h1
    exact Bool.eq_false_iff.mpr h1

end NormVM.Clusters.Sgb5S5
