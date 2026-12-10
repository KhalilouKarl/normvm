import NormVM.DeonticCore
import NormVM.DirectorInsolvency2026

-- Public verified interface for InsO § 15b x StGB § 266a x AO § 69 bridge cluster.
namespace NormVM.Clusters.Inso15bStgb266a.Export

def clusterId : String := "inso_15b_x_stgb_266a"
def statutoryCitation : String := "InsO §§ 15a, 15b × StGB § 266a × AO § 69"

def evalVerdict (inp : NormVM.DirectorInsolvency2026.DirectorInsolvencyInput) :
    NormVM.DeonticCore.StatutoryVerdict :=
  let out := NormVM.DirectorInsolvency2026.evalDirectorInsolvency2026 inp
  if !out.insolvency_occurred then .silent
  else if out.universally_safe_all_32_corners then .holds
  else .negated

end NormVM.Clusters.Inso15bStgb266a.Export
