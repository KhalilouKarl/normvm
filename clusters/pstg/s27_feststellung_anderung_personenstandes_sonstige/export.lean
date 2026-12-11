import NormVM.DeonticCore

-- Public verified interface for the PStG § 27 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PstgS27.Export

open NormVM.DeonticCore

def clusterId : String := "pstg_s27_feststellung_anderung_personenstandes_sonstige"
def statutoryCitation : String := "PStG § 27 Abs. 2"

/-- Verdict from the four PStG § 27 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (mutterschaftAnerkannt antragMutterOderKind
    auslaendischeStaatsangehoerigkeitGeltend heimatrechtAnerkennungVorgesehen : Bool) :
    StatutoryVerdict :=
  if mutterschaftAnerkannt then
    (if antragMutterOderKind && auslaendischeStaatsangehoerigkeitGeltend
        && heimatrechtAnerkennungVorgesehen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PstgS27.Export
