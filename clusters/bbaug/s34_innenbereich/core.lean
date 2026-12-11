import NormVM.DeonticCore

-- BBauG § 34 Abs. 1 (Zulässigkeit im Innenbereich, Einfügen in die nähere Umgebung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BbaugS34Innenbereich

open NormVM.DeonticCore

/-- Scope gate and the five cumulative elements of BBauG § 34 Abs. 1 as Boolean facts about one Vorhaben. -/
structure Bbaug34Facts where
  /-- Gate: Vorhaben innerhalb der im Zusammenhang bebauten Ortsteile. -/
  inBuiltUpLocalityArea : Bool
  /-- E1: Art der baulichen Nutzung fügt sich in die Eigenart der näheren Umgebung ein. -/
  fitsNatureOfUse : Bool
  /-- E2: Maß der baulichen Nutzung, Bauweise und überbaute Grundstücksfläche fügen sich ein. -/
  fitsMeasureAndLayout : Bool
  /-- E3: die Erschließung ist gesichert. -/
  developmentSecured : Bool
  /-- E4: gesunde Wohn- und Arbeitsverhältnisse bleiben gewahrt. -/
  healthyLivingConditionsKept : Bool
  /-- E5: das Ortsbild wird nicht beeinträchtigt. -/
  townscapeKept : Bool
  deriving DecidableEq, Repr

/-- Number of the five cumulative elements that hold (0 to 5). -/
def Bbaug34Facts.satisfiedCount (f : Bbaug34Facts) : Nat :=
  cond f.fitsNatureOfUse 1 0 + cond f.fitsMeasureAndLayout 1 0 + cond f.developmentSecured 1 0
    + cond f.healthyLivingConditionsKept 1 0 + cond f.townscapeKept 1 0

/-- Three-valued verdict. Silent when the built-up-locality gate fails.
    Holds when E1 to E5 all hold. Negated when the gate holds but one of E1 to E5 fails. -/
def bbaugS34Verdict (f : Bbaug34Facts) : StatutoryVerdict :=
  if f.inBuiltUpLocalityArea then
    (if f.fitsNatureOfUse && f.fitsMeasureAndLayout && f.developmentSecured
        && f.healthyLivingConditionsKept && f.townscapeKept
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

/-- Outside the built-up locality: § 34 Abs. 1 is not engaged. -/
def factsSilent : Bbaug34Facts :=
  { inBuiltUpLocalityArea := false, fitsNatureOfUse := false, fitsMeasureAndLayout := false,
    developmentSecured := false, healthyLivingConditionsKept := false, townscapeKept := false }

/-- Inside the locality, all elements except the townscape requirement (4 of 5). -/
def factsNegated : Bbaug34Facts :=
  { inBuiltUpLocalityArea := true, fitsNatureOfUse := true, fitsMeasureAndLayout := true,
    developmentSecured := true, healthyLivingConditionsKept := true, townscapeKept := false }

/-- Inside the locality, all five elements hold (5 of 5). -/
def factsHolds : Bbaug34Facts :=
  { inBuiltUpLocalityArea := true, fitsNatureOfUse := true, fitsMeasureAndLayout := true,
    developmentSecured := true, healthyLivingConditionsKept := true, townscapeKept := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : bbaugS34Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the townscape requirement fails. -/
theorem negated_witness : bbaugS34Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: every element holds inside the locality. -/
theorem holds_witness : bbaugS34Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 4 versus 5 satisfied elements:
    restoring the townscape requirement flips Negated to Holds. -/
theorem boundary_witness :
    factsNegated.satisfiedCount = 4 ∧ factsHolds.satisfiedCount = 5 ∧
    bbaugS34Verdict factsNegated = StatutoryVerdict.negated ∧
    bbaugS34Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.satisfiedCount = factsNegated.satisfiedCount + 1 := by
  decide

end NormVM.Clusters.BbaugS34Innenbereich
