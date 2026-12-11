import NormVM.DeonticCore

-- Public verified interface for the JGG § 47 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JggS47.Export

open NormVM.DeonticCore

def clusterId : String := "jgg_s47_einstellung_verfahrens_durch_den"
def statutoryCitation : String := "JGG § 47 Abs. 1 Satz 1"

/-- Verdict from the JGG § 47 Abs. 1 Satz 1 elements, in the same order as the manifest elements. -/
def evalVerdict (anklageEingereicht grund153StpoVoraussetzungen grundErzieherischeMassnahme
    grundEntbehrlichUndMassnahme45_3 grundMangelndeReife : Bool) : StatutoryVerdict :=
  if anklageEingereicht then
    (if grund153StpoVoraussetzungen || grundErzieherischeMassnahme
        || grundEntbehrlichUndMassnahme45_3 || grundMangelndeReife
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JggS47.Export
