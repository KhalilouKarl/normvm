import NormVM.DeonticCore

-- BVFG § 11 Abs. 1 (Leistungen bei Krankheit für Spätaussiedler): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS11

open NormVM.DeonticCore

/-- Conditions of BVFG § 11 Abs. 1 as Boolean facts about one late repatriate. -/
structure Section11Facts where
  /-- Trigger: Spätaussiedler aus den Aussiedlungsgebieten hat im Geltungsbereich seinen ständigen Aufenthalt genommen. -/
  spaetaussiedlerAufenthalt : Bool
  /-- Innerhalb von zwei Monaten nach dem Verlassen dieser Gebiete. -/
  aufenthaltInnerhalbZweiMonate : Bool
  /-- Leistungsgrund am Tag der Aufenthaltsnahme gegeben oder innerhalb von drei Monaten danach eingetreten. -/
  leistungsgrundRechtzeitig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails (norm not engaged);
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def section11Verdict (f : Section11Facts) : StatutoryVerdict :=
  if f.spaetaussiedlerAufenthalt then
    (if f.aufenthaltInnerhalbZweiMonate && f.leistungsgrundRechtzeitig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late repatriate with residence in the Geltungsbereich: § 11 Abs. 1 is not engaged. -/
def factsSilent : Section11Facts :=
  { spaetaussiedlerAufenthalt := false, aufenthaltInnerhalbZweiMonate := false,
    leistungsgrundRechtzeitig := false }

/-- Late repatriate, residence taken within two months, benefit ground in time (all conditions met). -/
def factsHolds : Section11Facts :=
  { spaetaussiedlerAufenthalt := true, aufenthaltInnerhalbZweiMonate := true,
    leistungsgrundRechtzeitig := true }

/-- Same as factsHolds, but the residence was not taken within two months. -/
def factsLateResidence : Section11Facts :=
  { spaetaussiedlerAufenthalt := true, aufenthaltInnerhalbZweiMonate := false,
    leistungsgrundRechtzeitig := true }

/-- Late repatriate with both timing conditions failing. -/
def factsMultiFail : Section11Facts :=
  { spaetaussiedlerAufenthalt := true, aufenthaltInnerhalbZweiMonate := false,
    leistungsgrundRechtzeitig := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section11Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section11Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section11Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the two-month condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section11Verdict factsHolds = StatutoryVerdict.holds ∧
    section11Verdict factsLateResidence = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section11Facts)
    (h : section11Verdict f = StatutoryVerdict.holds) :
    f.spaetaussiedlerAufenthalt = true ∧ f.aufenthaltInnerhalbZweiMonate = true ∧
    f.leistungsgrundRechtzeitig = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section11Facts)
    (h : section11Verdict f = StatutoryVerdict.silent) :
    f.spaetaussiedlerAufenthalt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BvfgS11
