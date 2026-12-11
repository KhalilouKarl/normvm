import NormVM.DeonticCore

-- ZPO § 178 Abs. 1 (Ersatzzustellung in Wohnung, Geschäftsräumen, Gemeinschaftseinrichtungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS178

open NormVM.DeonticCore

/-- Conditions of ZPO § 178 Abs. 1 Satz 1 (Nr. 1 to 3) as Boolean facts about one delivery attempt. -/
structure Section178Facts where
  /-- Trigger: die Person ist in Wohnung, Geschäftsraum oder Gemeinschaftseinrichtung nicht angetroffen. -/
  notFoundAtPlace : Bool
  /-- Nr. 1: in der Wohnung an erwachsenen Familienangehörigen, in der Familie beschäftigte Person
      oder erwachsenen ständigen Mitbewohner. -/
  handedToHomeAdult : Bool
  /-- Nr. 2: in Geschäftsräumen an eine dort beschäftigte Person. -/
  handedToBusinessEmployee : Bool
  /-- Nr. 3: in Gemeinschaftseinrichtungen an den Leiter oder einen dazu ermächtigten Vertreter. -/
  handedToCommunityHead : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person was found (Ersatzzustellung not engaged);
    Holds when the person was not found and the delivery falls under one of Nr. 1 to 3;
    otherwise Negated. -/
def zpo178Verdict (f : Section178Facts) : StatutoryVerdict :=
  if f.notFoundAtPlace then
    (if f.handedToHomeAdult || f.handedToBusinessEmployee || f.handedToCommunityHead
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Person found at the place: Abs. 1 is not engaged. -/
def factsSilent : Section178Facts :=
  { notFoundAtPlace := false, handedToHomeAdult := false, handedToBusinessEmployee := false,
    handedToCommunityHead := false }

/-- Person not found at home; delivered in the home to an adult household member (Nr. 1). -/
def factsHolds : Section178Facts :=
  { notFoundAtPlace := true, handedToHomeAdult := true, handedToBusinessEmployee := false,
    handedToCommunityHead := false }

/-- Person not found; no delivery under Nr. 1 to 3 applies (e.g. delivered to no listed recipient). -/
def factsNegated : Section178Facts :=
  { notFoundAtPlace := true, handedToHomeAdult := false, handedToBusinessEmployee := false,
    handedToCommunityHead := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : zpo178Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : zpo178Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : zpo178Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    zpo178Verdict factsHolds = StatutoryVerdict.holds ∧
    zpo178Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the Nr. 1 to 3 recipient alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section178Facts)
    (h : zpo178Verdict f = StatutoryVerdict.holds) :
    f.notFoundAtPlace = true ∧
    (f.handedToHomeAdult = true ∨ f.handedToBusinessEmployee = true ∨
     f.handedToCommunityHead = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the person was found, i.e. the trigger fails. -/
theorem silent_requires_found (f : Section178Facts)
    (h : zpo178Verdict f = StatutoryVerdict.silent) :
    f.notFoundAtPlace = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS178
