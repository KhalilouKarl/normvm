import NormVM.DeonticCore

-- BauNVO § 3 Abs. 2 (zulässige Nutzungen in Reinen Wohngebieten): formal Tatbestand.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS3

open NormVM.DeonticCore

/-- The four modelled conditions of BauNVO § 3 Abs. 2 as Boolean facts about one use. -/
structure Section3Facts where
  /-- E1: im Reinen Wohngebiet gelegen (Abs. 1 Satz 1 und Abs. 2). -/
  reineWohngebiet : Bool
  /-- E2: Wohngebäude (Abs. 2 Nr. 1). -/
  wohngebaeude : Bool
  /-- E3: Anlage zur Kinderbetreuung (Abs. 2 Nr. 2). -/
  kinderbetreuung : Bool
  /-- E4: dient den Bedürfnissen der Bewohner des Gebiets (Abs. 2 Nr. 2). -/
  dientBewohnern : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent outside a reines Wohngebiet;
    Holds when a Wohngebäude, or a child-care facility serving the residents, is present;
    otherwise Negated. -/
def section3Verdict (f : Section3Facts) : StatutoryVerdict :=
  if f.reineWohngebiet then
    (if f.wohngebaeude || (f.kinderbetreuung && f.dientBewohnern)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside a reines Wohngebiet: § 3 is not engaged. -/
def factsSilent : Section3Facts :=
  { reineWohngebiet := false, wohngebaeude := false, kinderbetreuung := false,
    dientBewohnern := false }

/-- Inside, a use that is neither a Wohngebäude nor a child-care facility. -/
def factsNeither : Section3Facts :=
  { reineWohngebiet := true, wohngebaeude := false, kinderbetreuung := false,
    dientBewohnern := true }

/-- Inside, a Wohngebäude (Nr. 1). -/
def factsWohn : Section3Facts :=
  { reineWohngebiet := true, wohngebaeude := true, kinderbetreuung := false,
    dientBewohnern := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a child-care facility that does not serve the residents. -/
theorem negated_witness :
    section3Verdict
      { reineWohngebiet := true, wohngebaeude := false, kinderbetreuung := true,
        dientBewohnern := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a Wohngebäude inside a reines Wohngebiet. -/
theorem holds_witness : section3Verdict factsWohn = StatutoryVerdict.holds := by
  decide

/-- Boundary: the same use flips from Holds to Silent when only E1 changes. -/
theorem boundary_witness :
    section3Verdict factsWohn = StatutoryVerdict.holds ∧
    section3Verdict { factsWohn with reineWohngebiet := false } = StatutoryVerdict.silent := by
  decide

/-- Boundary: Negated flips to Holds when only E4 changes (child-care facility route). -/
theorem boundary_negated_to_holds :
    section3Verdict
      { reineWohngebiet := true, wohngebaeude := false, kinderbetreuung := true,
        dientBewohnern := false } = StatutoryVerdict.negated ∧
    section3Verdict
      { reineWohngebiet := true, wohngebaeude := false, kinderbetreuung := true,
        dientBewohnern := true } = StatutoryVerdict.holds := by
  decide

/-- Holds forces E1 (the norm is engaged). -/
theorem holds_requires_reine_wohngebiet (f : Section3Facts)
    (h : section3Verdict f = StatutoryVerdict.holds) :
    f.reineWohngebiet = true := by
  cases f with
  | mk r w k d =>
    cases r <;> cases w <;> cases k <;> cases d <;> revert h <;> decide

/-- Silent is reached only outside a reines Wohngebiet. -/
theorem silent_requires_outside (f : Section3Facts)
    (h : section3Verdict f = StatutoryVerdict.silent) :
    f.reineWohngebiet = false := by
  cases f with
  | mk r w k d =>
    cases r <;> cases w <;> cases k <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BaunvoS3
