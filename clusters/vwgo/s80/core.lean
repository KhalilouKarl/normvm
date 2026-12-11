import NormVM.DeonticCore

-- VwGO § 80 Absatz 2 Satz 1: exceptions to the aufschiebende Wirkung of Widerspruch and Anfechtungsklage.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS80

open NormVM.DeonticCore

/-- The six elements of the modelled rule as Boolean facts about one case. -/
structure Section80Facts where
  /-- E0: Widerspruch oder Anfechtungsklage ist erhoben (Trigger). -/
  rechtsbehelfErhoben : Bool
  /-- E1: Anforderung von öffentlichen Abgaben und Kosten (Nr. 1). -/
  abgabenOderKosten : Bool
  /-- E2: unaufschiebbare Anordnungen von Polizeivollzugsbeamten (Nr. 2). -/
  polizeiUnaufschiebbar : Bool
  /-- E3: durch Bundes- oder Landesgesetz vorgeschriebener Fall (Nr. 3). -/
  gesetzlichVorgeschrieben : Bool
  /-- E4: Widerspruch oder Klage Dritter gegen Zulassung von Bundesverkehrswegen oder Mobilfunknetzen (Nr. 3a). -/
  verkehrswegeMobilfunkDritte : Bool
  /-- E5: sofortige Vollziehung von der Behörde besonders angeordnet (Nr. 4). -/
  sofortBesonders : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Rechtsbehelf is erhoben; Holds when one of the
    listed exceptions applies; otherwise Negated. -/
def section80Verdict (f : Section80Facts) : StatutoryVerdict :=
  if f.rechtsbehelfErhoben then
    (if f.abgabenOderKosten || f.polizeiUnaufschiebbar || f.gesetzlichVorgeschrieben
        || f.verkehrswegeMobilfunkDritte || f.sofortBesonders
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Rechtsbehelf erhoben, no exception listed: the aufschiebende Wirkung is not lost. -/
def factsNegated : Section80Facts :=
  { rechtsbehelfErhoben := true, abgabenOderKosten := false, polizeiUnaufschiebbar := false,
    gesetzlichVorgeschrieben := false, verkehrswegeMobilfunkDritte := false,
    sofortBesonders := false }

/-- Rechtsbehelf erhoben and the Nr. 1 exception (Abgaben und Kosten) applies. -/
def factsHolds : Section80Facts :=
  { rechtsbehelfErhoben := true, abgabenOderKosten := true, polizeiUnaufschiebbar := false,
    gesetzlichVorgeschrieben := false, verkehrswegeMobilfunkDritte := false,
    sofortBesonders := false }

/-- No Rechtsbehelf: the norm is not engaged. -/
def factsSilent : Section80Facts :=
  { rechtsbehelfErhoben := false, abgabenOderKosten := false, polizeiUnaufschiebbar := false,
    gesetzlichVorgeschrieben := false, verkehrswegeMobilfunkDritte := false,
    sofortBesonders := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section80Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: Rechtsbehelf erhoben, no listed exception. -/
theorem negated_witness : section80Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: Rechtsbehelf erhoben and the Nr. 1 exception. -/
theorem holds_witness : section80Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in E1 (abgabenOderKosten), and the verdict flips
    from Negated to Holds. -/
theorem boundary_witness :
    factsNegated.abgabenOderKosten = false ∧ factsHolds.abgabenOderKosten = true ∧
    factsNegated.rechtsbehelfErhoben = factsHolds.rechtsbehelfErhoben ∧
    section80Verdict factsNegated = StatutoryVerdict.negated ∧
    section80Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the Rechtsbehelf element. -/
theorem holds_requires_rechtsbehelf (f : Section80Facts)
    (h : section80Verdict f = StatutoryVerdict.holds) :
    f.rechtsbehelfErhoben = true := by
  cases f with
  | mk r a p g v s =>
    cases r <;> cases a <;> cases p <;> cases g <;> cases v <;> cases s <;>
      revert h <;> decide

/-- Holds forces at least one of the five listed exceptions. -/
theorem holds_requires_exception (f : Section80Facts)
    (h : section80Verdict f = StatutoryVerdict.holds) :
    f.abgabenOderKosten = true ∨ f.polizeiUnaufschiebbar = true ∨
    f.gesetzlichVorgeschrieben = true ∨ f.verkehrswegeMobilfunkDritte = true ∨
    f.sofortBesonders = true := by
  cases f with
  | mk r a p g v s =>
    cases r <;> cases a <;> cases p <;> cases g <;> cases v <;> cases s <;>
      revert h <;> decide

end NormVM.Clusters.VwgoS80
