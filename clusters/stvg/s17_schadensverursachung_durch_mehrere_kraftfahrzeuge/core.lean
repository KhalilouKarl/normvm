import NormVM.DeonticCore

-- StVG § 17 Abs. 3 (unabwendbares Ereignis) with Abs. 1 and 2 as trigger context.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS17

open NormVM.DeonticCore

/-- The five elements as Boolean facts about one accident with several motor vehicles. -/
structure StvgS17Facts where
  /-- E1: Schaden durch mehrere Kraftfahrzeuge verursacht. -/
  multiVehicleDamage : Bool
  /-- E2: beteiligte Fahrzeughalter kraft Gesetzes einem Dritten zum Ersatz verpflichtet. -/
  holdersLiableToThirdParty : Bool
  /-- E3: Unfall durch ein unabwendbares Ereignis verursacht. -/
  unavoidableEvent : Bool
  /-- E4: Ereignis weder auf Fehler der Beschaffenheit noch auf Versagen der Vorrichtungen beruhend. -/
  notVehicleDefectBased : Bool
  /-- E5: Halter und Führer haben jede gebotene Sorgfalt beobachtet. -/
  dueCareObservedBoth : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 or E2 fails (Abs. 1 and 2 not engaged);
    Holds when E3, E4 and E5 all hold (exclusion applies); otherwise Negated. -/
def stvgS17Verdict (f : StvgS17Facts) : StatutoryVerdict :=
  if f.multiVehicleDamage && f.holdersLiableToThirdParty then
    (if f.unavoidableEvent && f.notVehicleDefectBased && f.dueCareObservedBoth
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Norm not engaged: no damage by several vehicles. -/
def factsSilent : StvgS17Facts :=
  { multiVehicleDamage := false, holdersLiableToThirdParty := true,
    unavoidableEvent := true, notVehicleDefectBased := true, dueCareObservedBoth := true }

/-- Engaged, all conditions of the exclusion met. -/
def factsHolds : StvgS17Facts :=
  { multiVehicleDamage := true, holdersLiableToThirdParty := true,
    unavoidableEvent := true, notVehicleDefectBased := true, dueCareObservedBoth := true }

/-- Engaged, but the accident is not an unavoidable event: exclusion does not apply. -/
def factsNotUnavoidable : StvgS17Facts :=
  { multiVehicleDamage := true, holdersLiableToThirdParty := true,
    unavoidableEvent := false, notVehicleDefectBased := true, dueCareObservedBoth := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stvgS17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : stvgS17Verdict factsNotUnavoidable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : stvgS17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two facts differ only in E3 (unavoidable event), and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    stvgS17Verdict factsHolds = StatutoryVerdict.holds ∧
    stvgS17Verdict factsNotUnavoidable = StatutoryVerdict.negated ∧
    factsHolds.unavoidableEvent = true ∧ factsNotUnavoidable.unavoidableEvent = false ∧
    factsHolds.notVehicleDefectBased = factsNotUnavoidable.notVehicleDefectBased ∧
    factsHolds.dueCareObservedBoth = factsNotUnavoidable.dueCareObservedBoth := by
  decide

/-- Holds forces every element of the exclusion (E3, E4 and E5). -/
theorem holds_requires_exclusion_elements (f : StvgS17Facts)
    (h : stvgS17Verdict f = StatutoryVerdict.holds) :
    f.unavoidableEvent = true ∧ f.notVehicleDefectBased = true ∧
    f.dueCareObservedBoth = true := by
  cases f with
  | mk m l u n c =>
    cases m <;> cases l <;> cases u <;> cases n <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger (E1 and E2) is not met. -/
theorem silent_requires_no_trigger (f : StvgS17Facts)
    (h : stvgS17Verdict f = StatutoryVerdict.silent) :
    (f.multiVehicleDamage && f.holdersLiableToThirdParty) = false := by
  cases f with
  | mk m l u n c =>
    cases m <;> cases l <;> cases u <;> cases n <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StvgS17
