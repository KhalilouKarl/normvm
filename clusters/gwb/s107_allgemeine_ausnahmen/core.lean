import NormVM.DeonticCore

-- GWB § 107 Abs. 1 Nr. 4: Ausnahme für Dienstleistungen des Katastrophenschutzes.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GwbS107

open NormVM.DeonticCore

/-- The five modelled conditions of GWB § 107 Abs. 1 Nr. 4 as Boolean facts about one contract. -/
structure Section107Facts where
  /-- E1: Vergabe von öffentlichen Aufträgen oder Konzessionen (Abs. 1 Eingangssatz). -/
  publicContractOrConcession : Bool
  /-- E2: Dienstleistung des Katastrophenschutzes, Zivilschutzes oder der Gefahrenabwehr. -/
  civilProtectionService : Bool
  /-- E3: erbracht von gemeinnützigen Organisationen oder Vereinigungen. -/
  nonprofitProvider : Bool
  /-- E4: fällt unter die genannten Referenznummern des Common Procurement Vocabulary. -/
  cpvListed : Bool
  /-- E5: Einsatz von Krankenwagen zur Patientenbeförderung (Ausnahme vom Anwendungsbereich). -/
  ambulancePatientTransport : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E1 to E4 hold and E5 does not;
    otherwise Negated. -/
def section107Verdict (f : Section107Facts) : StatutoryVerdict :=
  if f.publicContractOrConcession then
    (if f.civilProtectionService && f.nonprofitProvider && f.cpvListed && !f.ambulancePatientTransport
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No public contract or concession: § 107 Abs. 1 Nr. 4 is not engaged. -/
def factsSilent : Section107Facts :=
  { publicContractOrConcession := false, civilProtectionService := false,
    nonprofitProvider := false, cpvListed := false, ambulancePatientTransport := false }

/-- Public contract for civil-protection services by a non-profit provider, listed CPV codes,
    no ambulance patient transport (E1 to E4 hold, E5 does not). -/
def factsHolds : Section107Facts :=
  { publicContractOrConcession := true, civilProtectionService := true,
    nonprofitProvider := true, cpvListed := true, ambulancePatientTransport := false }

/-- Same contract as factsHolds, but with ambulance patient transport (E5 holds). -/
def factsAmbulance : Section107Facts :=
  { publicContractOrConcession := true, civilProtectionService := true,
    nonprofitProvider := true, cpvListed := true, ambulancePatientTransport := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section107Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the ambulance carve-out removes the exemption. -/
theorem negated_witness : section107Verdict factsAmbulance = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section107Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E5, and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    ({ factsHolds with ambulancePatientTransport := true } = factsAmbulance) ∧
    section107Verdict factsHolds = StatutoryVerdict.holds ∧
    section107Verdict factsAmbulance = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1 to E4 and the absence of E5. -/
theorem holds_requires_all_elements (f : Section107Facts)
    (h : section107Verdict f = StatutoryVerdict.holds) :
    f.publicContractOrConcession = true ∧ f.civilProtectionService = true ∧
    f.nonprofitProvider = true ∧ f.cpvListed = true ∧
    f.ambulancePatientTransport = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.GwbS107
