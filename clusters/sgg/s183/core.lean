import NormVM.DeonticCore

-- SGG § 183 Satz 1 und 3 bis 4 (Kostenfreiheit im Verfahren der Sozialgerichtsbarkeit).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS183

open NormVM.DeonticCore

/-- The five elements of SGG § 183 (modelled operative rule) as Boolean facts about one proceeding. -/
structure Sgg183Facts where
  /-- E1: Verfahren vor den Gerichten der Sozialgerichtsbarkeit. -/
  sggProceeding : Bool
  /-- E2: Person nach Satz 1 (Versicherte, Leistungsempfänger, Menschen mit Behinderungen, Sonderrechtsnachfolger). -/
  listedPerson : Bool
  /-- E3: Person nach Satz 3 oder Satz 4 gleichgestellt. -/
  equatedPerson : Bool
  /-- E4: beteiligt als Kläger oder Beklagte in dieser Eigenschaft. -/
  partyCapacity : Bool
  /-- E5: Verfahren wegen eines überlangen Gerichtsverfahrens (§ 202 Satz 2). -/
  overlongProceeding : Bool
  deriving DecidableEq, Repr

/-- Three-valued SGG § 183 verdict. Silent when no proceeding before the SGG courts;
    Holds when E1 holds, E2 or E3 holds, E4 holds and E5 does not; otherwise Negated. -/
def sgg183Verdict (f : Sgg183Facts) : StatutoryVerdict :=
  if f.sggProceeding then
    (if (f.listedPerson || f.equatedPerson) && f.partyCapacity && !f.overlongProceeding
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No proceeding before the SGG courts: § 183 is not engaged. -/
def factsSilent : Sgg183Facts :=
  { sggProceeding := false, listedPerson := true, equatedPerson := false,
    partyCapacity := true, overlongProceeding := false }

/-- Listed person, party as claimant, not an overlong-proceeding case (Holds). -/
def factsCostFree : Sgg183Facts :=
  { sggProceeding := true, listedPerson := true, equatedPerson := false,
    partyCapacity := true, overlongProceeding := false }

/-- Same proceeding, but the case concerns an overlong court proceeding (Negated). -/
def factsOverlong : Sgg183Facts :=
  { sggProceeding := true, listedPerson := true, equatedPerson := false,
    partyCapacity := true, overlongProceeding := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg183Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the overlong-proceeding exclusion applies. -/
theorem negated_witness : sgg183Verdict factsOverlong = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: cost-free proceeding for a listed person. -/
theorem holds_witness : sgg183Verdict factsCostFree = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the same proceeding flips from Holds to Negated when only
    the overlong-proceeding element changes from false to true. -/
theorem boundary_witness :
    factsCostFree.overlongProceeding = false ∧ factsOverlong.overlongProceeding = true ∧
    factsCostFree.listedPerson = factsOverlong.listedPerson ∧
    factsCostFree.equatedPerson = factsOverlong.equatedPerson ∧
    factsCostFree.partyCapacity = factsOverlong.partyCapacity ∧
    factsCostFree.sggProceeding = factsOverlong.sggProceeding ∧
    sgg183Verdict factsCostFree = StatutoryVerdict.holds ∧
    sgg183Verdict factsOverlong = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1, E4 and the absence of E5, and at least one of E2 and E3. -/
theorem holds_requires_elements (f : Sgg183Facts)
    (h : sgg183Verdict f = StatutoryVerdict.holds) :
    f.sggProceeding = true ∧ (f.listedPerson = true ∨ f.equatedPerson = true) ∧
    f.partyCapacity = true ∧ f.overlongProceeding = false := by
  cases f with
  | mk s l e p o =>
    cases s <;> cases l <;> cases e <;> cases p <;> cases o <;> revert h <;> decide

/-- Silent is reached only when no proceeding before the SGG courts is present. -/
theorem silent_requires_no_proceeding (f : Sgg183Facts)
    (h : sgg183Verdict f = StatutoryVerdict.silent) :
    f.sggProceeding = false := by
  cases f with
  | mk s l e p o =>
    cases s <;> cases l <;> cases e <;> cases p <;> cases o <;> revert h <;> decide

end NormVM.Clusters.SggS183
