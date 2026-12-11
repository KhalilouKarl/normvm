import NormVM.DeonticCore

-- FGO § 139 Abs. 3 Satz 1 (erstattungsfähige Gebühren und Auslagen eines Bevollmächtigten oder Beistands).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS139

open NormVM.DeonticCore

/-- The three conditions of FGO § 139 Abs. 3 Satz 1 as Boolean facts about one cost position. -/
structure Fgo139Facts where
  /-- Gebühren und Auslagen eines Bevollmächtigten oder Beistands liegen vor (Trigger). -/
  kostenBevollmaechtigter : Bool
  /-- Die Gebühren und Auslagen sind gesetzlich vorgesehen. -/
  gesetzlichVorgesehen : Bool
  /-- Der Bevollmächtigte oder Beistand ist nach dem Steuerberatungsgesetz zur geschäftsmäßigen
      Hilfeleistung in Steuersachen befugt. -/
  stbBefugt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no cost position of a Bevollmächtigter or Beistand is present;
    Holds only when both further conditions hold; otherwise Negated. -/
def fgo139Verdict (f : Fgo139Facts) : StatutoryVerdict :=
  if f.kostenBevollmaechtigter then
    (if f.gesetzlichVorgesehen && f.stbBefugt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No cost position of a Bevollmächtigter or Beistand: § 139 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Fgo139Facts :=
  { kostenBevollmaechtigter := false, gesetzlichVorgesehen := false, stbBefugt := false }

/-- Authorized representative, but the fees are not provided for by law. -/
def factsNegated : Fgo139Facts :=
  { kostenBevollmaechtigter := true, gesetzlichVorgesehen := false, stbBefugt := true }

/-- All three conditions present: the consequence of Satz 1 applies. -/
def factsHolds : Fgo139Facts :=
  { kostenBevollmaechtigter := true, gesetzlichVorgesehen := true, stbBefugt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : fgo139Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : fgo139Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : fgo139Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only `gesetzlichVorgesehen` from true to false flips Holds to Negated. -/
theorem boundary_witness :
    factsHolds.gesetzlichVorgesehen = true ∧ factsNegated.gesetzlichVorgesehen = false ∧
    factsHolds.kostenBevollmaechtigter = factsNegated.kostenBevollmaechtigter ∧
    factsHolds.stbBefugt = factsNegated.stbBefugt ∧
    fgo139Verdict factsHolds = StatutoryVerdict.holds ∧
    fgo139Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 139 Abs. 3 Satz 1. -/
theorem holds_requires_all_elements (f : Fgo139Facts)
    (h : fgo139Verdict f = StatutoryVerdict.holds) :
    f.kostenBevollmaechtigter = true ∧ f.gesetzlichVorgesehen = true ∧ f.stbBefugt = true := by
  cases f with
  | mk k g s =>
    cases k <;> cases g <;> cases s <;> revert h <;> decide

end NormVM.Clusters.FgoS139
