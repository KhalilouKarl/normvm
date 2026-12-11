import NormVM.DeonticCore

-- ZPO § 708 Nr. 11 (vorläufige Vollstreckbarkeit ohne Sicherheitsleistung).
-- Research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS708

open NormVM.DeonticCore

/-- Condition facts for ZPO § 708 Nr. 11, one judgment at a time.
    Amounts are in euro cents. -/
structure Facts where
  /-- Urteil in einer vermögensrechtlichen Streitigkeit (Nr. 11). -/
  vermoegensrechtlich : Bool
  /-- Urteil fällt nicht unter Nr. 1 bis 10 ("andere Urteile"). -/
  nichtNr1bis10 : Bool
  /-- Wert des Gegenstands der Verurteilung in der Hauptsache, in Cent. -/
  hauptsacheCents : Int
  /-- Nur die Entscheidung über die Kosten ist vollstreckbar. -/
  nurKosten : Bool
  /-- Wert der ermöglichten Vollstreckung, in Cent. -/
  vollstreckungCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the judgment is not a vermögensrechtliche
    Streitigkeit; Holds when the judgment is an "andere Urteil" and either the
    Hauptsache is at most 125000 cents or only the costs are enforceable and the
    enforcement value is at most 150000 cents; otherwise Negated. -/
def zpoS708Verdict (f : Facts) : StatutoryVerdict :=
  if f.vermoegensrechtlich = true then
    (if f.nichtNr1bis10 = true then
      (if f.hauptsacheCents ≤ 125000 ∨ (f.nurKosten = true ∧ f.vollstreckungCents ≤ 150000)
       then StatutoryVerdict.holds else StatutoryVerdict.negated)
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Holds base, Hauptsache alternative: 1.250 Euro (125000 cents) in the Hauptsache. -/
def factsHauptsacheBase : Facts :=
  { vermoegensrechtlich := true, nichtNr1bis10 := true, hauptsacheCents := 125000,
    nurKosten := false, vollstreckungCents := 0 }

/-- Holds base, cost alternative: only costs enforceable, enforcement value 1.500 Euro. -/
def factsCostBase : Facts :=
  { vermoegensrechtlich := true, nichtNr1bis10 := true, hauptsacheCents := 200000,
    nurKosten := true, vollstreckungCents := 150000 }

/-- Hauptsache one cent above the threshold, no cost alternative. -/
def factsHauptsacheOver : Facts :=
  { vermoegensrechtlich := true, nichtNr1bis10 := true, hauptsacheCents := 125001,
    nurKosten := false, vollstreckungCents := 0 }

/-- Non-empty Silent witness: not a vermögensrechtliche Streitigkeit. -/
def factsSilent : Facts :=
  { vermoegensrechtlich := false, nichtNr1bis10 := true, hauptsacheCents := 200000,
    nurKosten := true, vollstreckungCents := 150000 }

/-- Non-empty Negated witness: a judgment that is not an "andere Urteil". -/
def factsNotOther : Facts :=
  { vermoegensrechtlich := true, nichtNr1bis10 := false, hauptsacheCents := 200000,
    nurKosten := true, vollstreckungCents := 150000 }

/-- Non-empty Holds witness (Hauptsache alternative). -/
theorem holds_witness : zpoS708Verdict factsHauptsacheBase = StatutoryVerdict.holds := by
  decide

/-- Non-empty Holds witness (cost alternative). -/
theorem holds_cost_witness : zpoS708Verdict factsCostBase = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : zpoS708Verdict factsHauptsacheOver = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness. -/
theorem silent_witness : zpoS708Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary at the Hauptsache threshold: 125000 cents (Holds) versus 125001 cents
    (Negated). Only the Hauptsache value differs between the two inputs. -/
theorem boundary_witness :
    zpoS708Verdict factsHauptsacheBase = StatutoryVerdict.holds ∧
    zpoS708Verdict factsHauptsacheOver = StatutoryVerdict.negated ∧
    factsHauptsacheOver.hauptsacheCents = factsHauptsacheBase.hauptsacheCents + 1 := by
  decide

/-- Holds requires the engagement condition (vermögensrechtliche Streitigkeit). -/
theorem holds_requires_engagement (f : Facts)
    (h : zpoS708Verdict f = StatutoryVerdict.holds) :
    f.vermoegensrechtlich = true := by
  unfold zpoS708Verdict at h
  split at h
  · assumption
  · cases h

/-- Holds requires the "andere Urteile" condition (not covered by Nr. 1 bis 10). -/
theorem holds_requires_nicht_nr (f : Facts)
    (h : zpoS708Verdict f = StatutoryVerdict.holds) :
    f.nichtNr1bis10 = true := by
  unfold zpoS708Verdict at h
  split at h
  · split at h
    · assumption
    · cases h
  · cases h

end NormVM.Clusters.ZpoS708
