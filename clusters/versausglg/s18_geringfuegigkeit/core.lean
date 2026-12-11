import NormVM.DeonticCore

-- VersAusglG § 18 Abs. 1 and Abs. 3 (Geringfügigkeit): formal test for the
-- family court's discretion not to offset small value differences.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VersausglgS18

open NormVM.DeonticCore

/-- The modelled elements of VersAusglG § 18 Abs. 1 with the Abs. 3 threshold. -/
structure Section18Facts where
  /-- E1: beiderseitige Anrechte gleicher Art (Abs. 1). -/
  anrechteGleicherArt : Bool
  /-- E2: Rentenbetrag als maßgebliche Bezugsgröße am Ende der Ehezeit (Abs. 3, erster Fall). -/
  rentenbetragBezugsgroesse : Bool
  /-- E3: Wertunterschied in Basispunkten der maßgeblichen Bezugsgröße (Abs. 1, Abs. 3). -/
  wertdifferenzBps : Int
  deriving DecidableEq, Repr

/-- Three-valued § 18 verdict. Silent when no reciprocal entitlements of the same kind
    exist; Holds when the difference is at most 100 bps (pension case) or at most
    12000 bps (all other cases); otherwise Negated. -/
def section18Verdict (f : Section18Facts) : StatutoryVerdict :=
  if f.anrechteGleicherArt then
    (if (f.rentenbetragBezugsgroesse && decide (f.wertdifferenzBps ≤ 100))
        || (!f.rentenbetragBezugsgroesse && decide (f.wertdifferenzBps ≤ 12000))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No reciprocal entitlements of the same kind: § 18 Abs. 1 is not engaged. -/
def factsSilent : Section18Facts :=
  { anrechteGleicherArt := false, rentenbetragBezugsgroesse := false, wertdifferenzBps := 5000 }

/-- Capital-value case with a difference of 5000 bps (50 Prozent of the Bezugsgröße). -/
def factsKapitalHolds : Section18Facts :=
  { anrechteGleicherArt := true, rentenbetragBezugsgroesse := false, wertdifferenzBps := 5000 }

/-- Same facts as factsKapitalHolds, but the Rentenbetrag threshold (100 bps) applies and is exceeded. -/
def factsRenteNegated : Section18Facts :=
  { anrechteGleicherArt := true, rentenbetragBezugsgroesse := true, wertdifferenzBps := 5000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Holds witness: a capital-value difference within 120 Prozent. -/
theorem holds_witness : section18Verdict factsKapitalHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness: the Rentenbetrag threshold of 1 Prozent is exceeded. -/
theorem negated_witness : section18Verdict factsRenteNegated = StatutoryVerdict.negated := by
  decide

/-- Boundary at the capital-value threshold: 12000 bps holds, 12001 bps is negated. -/
theorem boundary_witness :
    section18Verdict { anrechteGleicherArt := true, rentenbetragBezugsgroesse := false,
                       wertdifferenzBps := 12000 } = StatutoryVerdict.holds ∧
    section18Verdict { anrechteGleicherArt := true, rentenbetragBezugsgroesse := false,
                       wertdifferenzBps := 12001 } = StatutoryVerdict.negated := by
  decide

/-- Boundary at the pension threshold: 100 bps holds, 101 bps is negated. -/
theorem boundary_rente_witness :
    section18Verdict { anrechteGleicherArt := true, rentenbetragBezugsgroesse := true,
                       wertdifferenzBps := 100 } = StatutoryVerdict.holds ∧
    section18Verdict { anrechteGleicherArt := true, rentenbetragBezugsgroesse := true,
                       wertdifferenzBps := 101 } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the reciprocal-entitlement element (E1). -/
theorem holds_requires_anrechte (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.holds) :
    f.anrechteGleicherArt = true := by
  unfold section18Verdict at h
  split at h
  · rename_i hA
    exact hA
  · exact absurd h (by decide)

/-- Silent is reached only when no reciprocal entitlements of the same kind are present. -/
theorem silent_requires_no_anrechte (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.silent) :
    f.anrechteGleicherArt = false := by
  unfold section18Verdict at h
  split at h
  · exact absurd h (by split <;> decide)
  · rename_i hA
    cases hb : f.anrechteGleicherArt
    · rfl
    · exact absurd hb hA

end NormVM.Clusters.VersausglgS18
