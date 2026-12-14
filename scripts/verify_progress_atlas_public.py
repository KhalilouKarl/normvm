#!/usr/bin/env python3
"""Verify public progress_atlas artifacts, Markdown metrics, and local repo paths."""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
ATLAS_JSON = ROOT / "site" / "data" / "progress_atlas.json"
ATLAS_JS = ROOT / "site" / "data" / "progress_atlas.js"
FORENSICS_JSON = ROOT / "site" / "data" / "forensics_v2.json"
FORENSICS_JS = ROOT / "site" / "data" / "forensics_v2.js"
INDEX_EN = ROOT / "site" / "index.html"
INDEX_DE = ROOT / "site" / "de" / "index.html"
ABOUT_EN = ROOT / "site" / "about.html"
ABOUT_DE = ROOT / "site" / "de" / "about.html"
PROGRESS_EXPLORER_JS = ROOT / "site" / "progress_explorer.js"
STYLE_CSS = ROOT / "site" / "style.css"
BOUNTIES_JSON = ROOT / "bounties" / "BOUNTY_PACKS.json"
FORKS_JSON = ROOT / "registers" / "forks.json"
LEAN_THM_RX = re.compile(r"^(?:theorem|lemma)\s+", re.M)

REPO_PATH_PREFIXES: tuple[str, ...] = (
    "NormCore/",
    "bounties/",
    "clusters/",
    "crates/",
    "data/",
    "fixtures/",
    "lean/",
    "registers/",
    "schemas/",
    "scripts/",
    "site/",
    ".github/",
)

MD_LINK_RX = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
INLINE_CODE_RX = re.compile(r"`([^`\n]+)`")
FENCED_BLOCK_RX = re.compile(r"```[^\n]*\n(.*?)```", re.S)
NORMVM_ROOT_PATH_RX = re.compile(r'"?\$ROOT/([A-Za-z0-9._/\-]+)"?')


def fmt_en(n: int) -> str:
    return f"{n:,}"


def fmt_de(n: int) -> str:
    return f"{n:,}".replace(",", ".")


def parse_grouped_int(token: str) -> int:
    return int(token.replace(",", "").replace(".", ""))


def scan_lean_stats(root: pathlib.Path) -> dict[str, int]:
    normvm_files = sorted((root / "lean" / "NormVM").rglob("*.lean"))
    cluster_files = sorted((root / "clusters").rglob("*.lean"))
    all_files = normvm_files + cluster_files

    def _measure(files: list[pathlib.Path]) -> tuple[int, int, int]:
        loc = 0
        thms = 0
        for p in files:
            txt = p.read_text(encoding="utf-8")
            loc += len(txt.splitlines())
            thms += len(LEAN_THM_RX.findall(txt))
        return len(files), loc, thms

    n_files, n_loc, n_thms = _measure(normvm_files)
    c_files, c_loc, c_thms = _measure(cluster_files)
    a_files, a_loc, a_thms = _measure(all_files)
    return {
        "normvm_files": n_files,
        "normvm_loc": n_loc,
        "normvm_theorems": n_thms,
        "cluster_files": c_files,
        "cluster_loc": c_loc,
        "cluster_theorems": c_thms,
        "all_files": a_files,
        "all_loc": a_loc,
        "all_theorems": a_thms,
    }


def reconcile_lean_stats(
    lean_stats: dict[str, int],
    bund: dict,
    allow_pending_clusters: bool = False,
) -> tuple[dict[str, int], str | None]:
    required_keys = (
        "lean_normvm_files",
        "lean_normvm_loc",
        "lean_normvm_theorems",
        "lean_files_total",
        "lean_total_loc",
        "lean_public_theorems",
    )
    missing = [k for k in required_keys if k not in bund]
    assert not missing, f"progress_atlas.json pyramid.level_1_bund missing required Lean keys: {missing}"

    atlas_normvm_files = int(bund["lean_normvm_files"])
    atlas_normvm_loc = int(bund["lean_normvm_loc"])
    atlas_normvm_thms = int(bund["lean_normvm_theorems"])
    atlas_files = int(bund["lean_files_total"])
    atlas_loc = int(bund["lean_total_loc"])
    atlas_thms = int(bund["lean_public_theorems"])

    if (
        lean_stats["normvm_files"] != atlas_normvm_files
        or lean_stats["normvm_loc"] != atlas_normvm_loc
        or lean_stats["normvm_theorems"] != atlas_normvm_thms
    ):
        raise AssertionError(
            "Core lean/NormVM/ drift detected: "
            f"live=({lean_stats['normvm_files']} files, {lean_stats['normvm_loc']} LOC, "
            f"{lean_stats['normvm_theorems']} theorems) != "
            f"atlas=({atlas_normvm_files} files, {atlas_normvm_loc} LOC, {atlas_normvm_thms} theorems)"
        )

    delta_files = lean_stats["all_files"] - atlas_files
    delta_loc = lean_stats["all_loc"] - atlas_loc
    delta_thms = lean_stats["all_theorems"] - atlas_thms

    if delta_files < 0 or delta_loc < 0 or delta_thms < 0:
        raise AssertionError(
            "Atlas Lean totals exceed live scanned counts: "
            f"live=({lean_stats['all_files']} files, {lean_stats['all_loc']} LOC, "
            f"{lean_stats['all_theorems']} theorems) < "
            f"atlas=({atlas_files} files, {atlas_loc} LOC, {atlas_thms} theorems)"
        )

    if delta_files == 0 and delta_loc == 0 and delta_thms == 0:
        return {**lean_stats, "pending_cluster_files": 0}, None

    if not allow_pending_clusters:
        raise AssertionError(
            "Overall Lean metrics drift detected in clusters/ "
            f"(+{delta_files} files, +{delta_loc} LOC, +{delta_thms} theorems): "
            f"live=({lean_stats['all_files']} files, {lean_stats['all_loc']} LOC, "
            f"{lean_stats['all_theorems']} theorems) != "
            f"atlas=({atlas_files} files, {atlas_loc} LOC, {atlas_thms} theorems). "
            "Sync public artifacts or pass --allow-pending-clusters for unsynced contributor cluster PRs."
        )

    cluster_files = int(lean_stats.get("cluster_files", 0))
    cluster_loc = int(lean_stats.get("cluster_loc", 0))
    cluster_thms = int(lean_stats.get("cluster_theorems", 0))
    assert delta_files <= cluster_files and delta_loc <= cluster_loc and delta_thms <= cluster_thms, (
        "Pending cluster delta exceeds actual clusters/ totals: "
        f"delta=({delta_files} files, {delta_loc} LOC, {delta_thms} theorems) > "
        f"clusters=({cluster_files} files, {cluster_loc} LOC, {cluster_thms} theorems)"
    )

    reconciled = {
        **lean_stats,
        "all_loc": atlas_loc,
        "all_theorems": atlas_thms,
        "pending_cluster_files": delta_files,
    }
    note = (
        f"NOTE: {delta_files} files / {delta_thms} theorems / {delta_loc} LOC in clusters/ pending atlas sync "
        "(permitted by --allow-pending-clusters; maintainer sync updates the atlas after merge)"
    )
    return reconciled, note


def _check_german_separator(raw: str, expected: int, label: str, errors: list[str]) -> None:
    if expected >= 1000 and raw != fmt_de(expected):
        errors.append(f"PRESS_KIT.md: {label} expected German-formatted '{fmt_de(expected)}', got '{raw}'")
    elif expected < 1000 and parse_grouped_int(raw) != expected:
        errors.append(f"PRESS_KIT.md: {label} expected {expected}, got '{raw}'")


def verify_markdown_metrics(
    readme_text: str,
    press_kit_text: str,
    expected: dict[str, int],
) -> list[str]:
    errors: list[str] = []

    sv = expected["statutes_verified"]
    st = expected["statutes_total"]
    so = expected["statutes_open"]
    np_ = expected["norms_proved"]
    vr = expected["verified_rules"]
    euv = expected["eu_verified"]
    eut = expected["eu_total"]
    nf = expected["normvm_files"]
    nl = expected["normvm_loc"]
    nt = expected["normvm_theorems"]
    af = expected["all_files"]
    al = expected["all_loc"]
    at = expected["all_theorems"]

    # --- README.md checks ---
    readme_statute_matches = re.findall(r"`(\d+)\s*/\s*([\d,]+)`\s+federal\s+statutes", readme_text)
    if not readme_statute_matches:
        errors.append("README.md: missing verified/total federal statutes ratio")
    for got_v, got_t in readme_statute_matches:
        if int(got_v) != sv or parse_grouped_int(got_t) != st:
            errors.append(f"README.md: federal statutes '{got_v} / {got_t}' != '{sv} / {fmt_en(st)}'")

    readme_open_matches = re.findall(r"`([\d,]+)`\s+open\s+statutes", readme_text)
    if not readme_open_matches:
        errors.append("README.md: missing open statutes count")
    for got in readme_open_matches:
        if parse_grouped_int(got) != so:
            errors.append(f"README.md: open statutes '{got}' != '{fmt_en(so)}'")

    readme_norms_matches = re.findall(r"`(\d+)`\s+(?:proved\s+norms|provisions)", readme_text)
    if not readme_norms_matches:
        errors.append("README.md: missing proved norms count")
    for got in readme_norms_matches:
        if int(got) != np_:
            errors.append(f"README.md: proved norms '{got}' != {np_}")

    readme_thm_matches = re.findall(r"`(\d+)`\s+public\s+Lean\s+4\s+theorems", readme_text)
    if not readme_thm_matches:
        errors.append("README.md: missing public Lean 4 theorems count")
    for got in readme_thm_matches:
        if int(got) != at:
            errors.append(f"README.md: public Lean 4 theorems '{got}' != {at}")

    readme_rules_matches = re.findall(r"`(\d+)`\s+verified\s+rules", readme_text)
    if not readme_rules_matches:
        errors.append("README.md: missing verified rules count")
    for got in readme_rules_matches:
        if int(got) != vr:
            errors.append(f"README.md: verified rules '{got}' != {vr}")

    readme_eu_matches = re.findall(r"`(\d+)\s*/\s*(\d+)`\s+tracked\s+EU\s+instruments", readme_text)
    if not readme_eu_matches:
        errors.append("README.md: missing tracked EU instruments ratio")
    for got_v, got_t in readme_eu_matches:
        if int(got_v) != euv or int(got_t) != eut:
            errors.append(f"README.md: tracked EU instruments '{got_v}/{got_t}' != '{euv}/{eut}'")

    # --- PRESS_KIT.md checks (English + German) ---
    pk_ratio_en = re.findall(r"`(\d+)\s*/\s*([\d,]+)`\s+federal\s+statutes", press_kit_text)
    if not pk_ratio_en:
        errors.append("PRESS_KIT.md: missing English verified/total federal statutes ratio")
    for got_v, got_t in pk_ratio_en:
        if int(got_v) != sv or parse_grouped_int(got_t) != st:
            errors.append(f"PRESS_KIT.md: federal statutes '{got_v}/{got_t}' != '{sv}/{fmt_en(st)}'")

    pk_bold_verified = re.findall(r"frontier,\s+\*\*`(\d+)`\s+federal\s+statutes\*\*", press_kit_text)
    if not pk_bold_verified:
        errors.append("PRESS_KIT.md: missing English summary verified federal statutes count")
    for got in pk_bold_verified:
        if int(got) != sv:
            errors.append(f"PRESS_KIT.md: summary verified statutes '{got}' != {sv}")

    for got in re.findall(r"first\s+`(\d+)`\s+federal\s+laws", press_kit_text):
        if int(got) != sv:
            errors.append(f"PRESS_KIT.md: 'first {got} federal laws' != {sv}")

    pk_ratio_de = re.findall(r"`(\d+)`\s+von\s+`([\d.,]+)`\s+Kerngesetzen", press_kit_text)
    if not pk_ratio_de:
        errors.append("PRESS_KIT.md: missing German verified/total statutes ratio")
    for got_v, got_t in pk_ratio_de:
        if int(got_v) != sv:
            errors.append(f"PRESS_KIT.md: German verified statutes '{got_v}' != {sv}")
        _check_german_separator(got_t, st, "German total statutes", errors)

    pk_open_en = re.findall(r"leaving\s+\*\*`([\d,]+)`\s+federal\s+statutes\*\*", press_kit_text) + re.findall(
        r"`([\d,]+)`\s+federal\s+statutes\s+open", press_kit_text
    )
    if not pk_open_en:
        errors.append("PRESS_KIT.md: missing English open statutes count")
    for got in pk_open_en:
        if parse_grouped_int(got) != so:
            errors.append(f"PRESS_KIT.md: open statutes '{got}' != '{fmt_en(so)}'")

    pk_open_de = re.findall(r"\*\*`([\d.,]+)`\s+Gesetze\*\*\s+bleiben\s+offen", press_kit_text)
    if not pk_open_de:
        errors.append("PRESS_KIT.md: missing German open statutes count")
    for got in pk_open_de:
        _check_german_separator(got, so, "German open statutes", errors)

    pk_norms = re.findall(
        r"`(\d+)`\s+(?:proved\s+norms|concrete\s+high-stakes\s+provisions|provisions\s+in\s+Lean\s+4|bewiesene\s+Normen|Einzelnormen)",
        press_kit_text,
    )
    if not pk_norms:
        errors.append("PRESS_KIT.md: missing proved norms count")
    for got in pk_norms:
        if int(got) != np_:
            errors.append(f"PRESS_KIT.md: proved norms '{got}' != {np_}")

    pk_eu = re.findall(r"`(\d+)\s*/\s*(\d+)`\s+(?:tracked\s+)?EU\s+(?:acts|instruments|Rechtsakte)", press_kit_text)
    if not pk_eu:
        errors.append("PRESS_KIT.md: missing EU acts/instruments ratio")
    for got_v, got_t in pk_eu:
        if int(got_v) != euv or int(got_t) != eut:
            errors.append(f"PRESS_KIT.md: EU acts '{got_v}/{got_t}' != '{euv}/{eut}'")
    if euv == eut and re.search(r"`?CRR\s+III`?\s+open", press_kit_text):
        errors.append("PRESS_KIT.md: claims 'CRR III open' although all EU acts are verified")

    pk_rules = re.findall(r"`(\d+)`\s+(?:verified\s+rules|verifizierte\s+Regeln)", press_kit_text)
    if not pk_rules:
        errors.append("PRESS_KIT.md: missing verified rules count")
    for got in pk_rules:
        if int(got) != vr:
            errors.append(f"PRESS_KIT.md: verified rules '{got}' != {vr}")

    # Scoped lean/NormVM/ checks in PRESS_KIT.md
    normvm_kernel_rx = re.compile(
        r"`(\d+)`\s+files\s+in\s+`lean/NormVM/`\s*\(`([\d,]+)`\s+LOC,\s*`(\d+)`\s+public\s+theorems/lemmas\)"
    )
    normvm_heise_rx = re.compile(
        r"`(\d+)`\s+files\s*/\s*`(\d+)`\s+theorems\s*/\s*`([\d,]+)`\s+LOC\s+in\s+`lean/NormVM/`"
    )
    normvm_de_rx = re.compile(r"`([\d.,]+)`\s+Zeilen\s+in\s+`lean/NormVM/`")

    nk_matches = normvm_kernel_rx.findall(press_kit_text)
    if not nk_matches:
        errors.append("PRESS_KIT.md: missing lean/NormVM/ file/LOC/theorem breakdown")
    for got_f, got_l, got_t in nk_matches:
        if int(got_f) != nf or parse_grouped_int(got_l) != nl or int(got_t) != nt:
            errors.append(
                f"PRESS_KIT.md: lean/NormVM/ stats ({got_f} files, {got_l} LOC, {got_t} theorems) "
                f"!= ({nf} files, {fmt_en(nl)} LOC, {nt} theorems)"
            )

    for got_f, got_t, got_l in normvm_heise_rx.findall(press_kit_text):
        if int(got_f) != nf or int(got_t) != nt or parse_grouped_int(got_l) != nl:
            errors.append(
                f"PRESS_KIT.md: Heise lean/NormVM/ stats ({got_f}/{got_t}/{got_l}) "
                f"!= ({nf}/{nt}/{fmt_en(nl)})"
            )

    de_normvm_matches = normvm_de_rx.findall(press_kit_text)
    if not de_normvm_matches:
        errors.append("PRESS_KIT.md: missing German lean/NormVM/ LOC count")
    for got_l in de_normvm_matches:
        _check_german_separator(got_l, nl, "German lean/NormVM/ LOC", errors)

    # Strip lean/NormVM/-scoped clauses before checking overall Lean counts
    pk_overall = normvm_kernel_rx.sub("", press_kit_text)
    pk_overall = normvm_heise_rx.sub("", pk_overall)
    pk_overall = normvm_de_rx.sub("", pk_overall)

    pk_files = re.findall(r"`(\d+)`\s+(?:`\.lean`\s+|Lean\s+4\s+)files", pk_overall)
    if not pk_files:
        errors.append("PRESS_KIT.md: missing overall Lean file count")
    pending_files = int(expected.get("pending_cluster_files", 0))
    expected_pk_files = af - pending_files if pending_files else af
    for got in pk_files:
        if int(got) != expected_pk_files:
            if pending_files:
                errors.append(
                    f"PRESS_KIT.md: overall Lean files '{got}' != {expected_pk_files} "
                    f"(live {af} minus {pending_files} pending cluster files)"
                )
            else:
                errors.append(f"PRESS_KIT.md: overall Lean files '{got}' != {af}")

    pk_loc_en = re.findall(r"`([\d,]+)`\s+LOC", pk_overall)
    if not pk_loc_en:
        errors.append("PRESS_KIT.md: missing overall English LOC count")
    for got in pk_loc_en:
        if parse_grouped_int(got) != al:
            errors.append(f"PRESS_KIT.md: overall LOC '{got}' != '{fmt_en(al)}'")

    pk_loc_de = re.findall(r"`([\d.,]+)`\s+Zeilen", pk_overall)
    if not pk_loc_de:
        errors.append("PRESS_KIT.md: missing overall German Zeilen count")
    for got in pk_loc_de:
        _check_german_separator(got, al, "German overall LOC", errors)

    pk_thms = re.findall(r"`(\d+)`\s+(?:public\s+|Lean\s+4\s+)?theorems(?:/lemmas)?", pk_overall) + re.findall(
        r"`(\d+)`\s+öffentliche\s+Theoreme", pk_overall
    )
    if not pk_thms:
        errors.append("PRESS_KIT.md: missing overall Lean theorem count")
    for got in pk_thms:
        if int(got) != at:
            errors.append(f"PRESS_KIT.md: overall Lean theorems '{got}' != {at}")

    return errors


def _is_excluded_path(candidate: str) -> bool:
    if not candidate:
        return True
    if candidate.startswith(("http://", "https://", "mailto:", "#")):
        return True
    if any(ch in candidate for ch in ("<", ">", "*", "$", "{", "}")):
        return True
    if "://" in candidate:
        return True
    # Build outputs are gitignored and never present in a fresh checkout.
    if candidate.startswith(("crates/target/", "lean/.lake/")):
        return True
    return False


def _clean_path_token(raw: str) -> str:
    token = raw.strip().strip("\"'()[]{}.,;:")
    if token.startswith("./"):
        token = token[2:]
    return token


def extract_repo_paths_from_markdown(text: str) -> list[str]:
    found: list[str] = []
    seen: set[str] = set()

    def _add(candidate: str) -> None:
        cleaned = _clean_path_token(candidate).split("#", 1)[0]
        if _is_excluded_path(cleaned):
            return
        if cleaned not in seen:
            seen.add(cleaned)
            found.append(cleaned)

    for m in MD_LINK_RX.finditer(text):
        target = m.group(1).strip()
        if not _is_excluded_path(target):
            _add(target)

    code_chunks = [m.group(1) for m in INLINE_CODE_RX.finditer(text)]
    code_chunks.extend(m.group(1) for m in FENCED_BLOCK_RX.finditer(text))
    for chunk in code_chunks:
        for raw_tok in re.split(r"[\s,;|]+", chunk):
            tok = _clean_path_token(raw_tok)
            if _is_excluded_path(tok):
                continue
            if tok.startswith(REPO_PATH_PREFIXES):
                _add(tok)

    return found


def extract_repo_paths_from_codeowners(text: str) -> list[str]:
    found: list[str] = []
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        pattern = line.split()[0].lstrip("/")
        if _is_excluded_path(pattern) or "?" in pattern:
            continue
        found.append(pattern)
    return found


def extract_repo_paths_from_normvm(text: str) -> list[str]:
    found: list[str] = []
    seen: set[str] = set()
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        for m in NORMVM_ROOT_PATH_RX.finditer(line):
            cand = m.group(1).rstrip("/")
            if not _is_excluded_path(cand) and cand not in seen:
                seen.add(cand)
                found.append(cand)
        for raw_tok in re.split(r"[\s\"'();]+", line):
            tok = _clean_path_token(raw_tok)
            if _is_excluded_path(tok):
                continue
            if tok.startswith(REPO_PATH_PREFIXES) and tok not in seen:
                seen.add(tok)
                found.append(tok)
    return found


def extract_repo_paths_from_text(text: str) -> list[str]:
    found = extract_repo_paths_from_markdown(text)
    seen = set(found)
    for raw_line in text.splitlines():
        for raw_tok in re.split(r"[\s,;|()\[\]\"']+", raw_line):
            tok = _clean_path_token(raw_tok).split("#", 1)[0]
            if _is_excluded_path(tok):
                continue
            if tok.startswith(REPO_PATH_PREFIXES) and tok not in seen:
                seen.add(tok)
                found.append(tok)
    return found


def verify_repo_paths(
    root: pathlib.Path,
    file_contents: dict[str, str] | None = None,
) -> list[str]:
    errors: list[str] = []
    overrides = file_contents or {}

    def _read(rel: str) -> str:
        if rel in overrides:
            return overrides[rel]
        return (root / rel).read_text(encoding="utf-8")

    targets: list[tuple[str, list[str]]] = [
        ("README.md", extract_repo_paths_from_markdown(_read("README.md"))),
        ("PRESS_KIT.md", extract_repo_paths_from_markdown(_read("PRESS_KIT.md"))),
        ("AGENTS.md", extract_repo_paths_from_markdown(_read("AGENTS.md"))),
        ("site/agent.txt", extract_repo_paths_from_text(_read("site/agent.txt"))),
        ("CODEOWNERS", extract_repo_paths_from_codeowners(_read("CODEOWNERS"))),
        ("normvm", extract_repo_paths_from_normvm(_read("normvm"))),
    ]

    for source, paths in targets:
        for rel_path in paths:
            if not (root / rel_path).exists():
                errors.append(f"{source}: missing repo path '{rel_path}'")

    return errors


def run_self_test() -> int:
    expected = {
        "statutes_verified": 32,
        "statutes_total": 6153,
        "statutes_open": 6121,
        "norms_proved": 182,
        "verified_rules": 265,
        "eu_verified": 6,
        "eu_total": 6,
        "normvm_files": 30,
        "normvm_loc": 29179,
        "normvm_theorems": 576,
        "all_files": 36,
        "all_loc": 29423,
        "all_theorems": 588,
    }

    clean_readme = (
        "All `6/6` tracked EU instruments and `32 / 6,153` federal statutes "
        "(`182` proved norms, `588` public Lean 4 theorems, `265` verified rules) "
        "with `6,121` open statutes.\n"
        "Templates: `clusters/<law>/<sinneinheit>` and `seats/*.json` and "
        "[site](https://khaliloukarl.github.io/normvm/).\n"
    )
    clean_press = (
        "Within that formalizable frontier, **`32` federal statutes** (`182` proved norms), "
        "**`6 / 6` tracked EU acts**, (`36` `.lean` files, `29,423` LOC, `588` public theorems/lemmas, "
        "`265` verified rules), leaving **`6,121` federal statutes**.\n"
        "Bislang sind **`32` von `6.153` Kerngesetzen** (`182` bewiesene Normen, `588` öffentliche Theoreme "
        "über `29.423` Zeilen insgesamt — davon `29.179` Zeilen in `lean/NormVM/`, `265` verifizierte Regeln), "
        "**`6 / 6` EU-Rechtsakte**; **`6.121` Gesetze** bleiben offen.\n"
        "- **Progress View:** `32 / 6,153` federal statutes verified across `182` proved norms in Lean 4 "
        "(`6,121` federal statutes open); `6 / 6` tracked EU acts proved.\n"
        "- **Lean 4 Kernel:** `30` files in `lean/NormVM/` (`29,179` LOC, `576` public theorems/lemmas) "
        "and `36` `.lean` files overall (`29,423` LOC, `588` public theorems/lemmas), `265` verified rules.\n"
    )

    clean_errs = verify_markdown_metrics(clean_readme, clean_press, expected)
    assert not clean_errs, f"Expected 0 errors on clean docs, got {clean_errs}"

    # Stale counts check
    stale_readme = clean_readme.replace("32 / 6,153", "23 / 6,153").replace("482", "482")
    stale_errs = verify_markdown_metrics(stale_readme, clean_press, expected)
    assert any("README.md: federal statutes" in e for e in stale_errs), f"Expected stale README error, got {stale_errs}"

    stale_press = clean_press.replace("`588` public theorems/lemmas", "`482` public theorems/lemmas")
    stale_press_errs = verify_markdown_metrics(clean_readme, stale_press, expected)
    assert any("overall Lean theorems" in e for e in stale_press_errs), (
        f"Expected stale theorem error, got {stale_press_errs}"
    )

    # German separator check (English comma in German text must fail; stale German count must fail)
    bad_de_sep = clean_press.replace("`29.179` Zeilen in `lean/NormVM/`", "`29,179` Zeilen in `lean/NormVM/`")
    de_sep_errs = verify_markdown_metrics(clean_readme, bad_de_sep, expected)
    assert any("German lean/NormVM/ LOC" in e for e in de_sep_errs), (
        f"Expected German separator error, got {de_sep_errs}"
    )

    stale_de_open = clean_press.replace("**`6.121` Gesetze**", "**`6.130` Gesetze**")
    de_open_errs = verify_markdown_metrics(clean_readme, stale_de_open, expected)
    assert any("German open statutes" in e for e in de_open_errs), (
        f"Expected stale German open statutes error, got {de_open_errs}"
    )

    # Strict file count check in default mode and exact pending delta check under --allow-pending-clusters
    stale_files_press = clean_press.replace("`36` `.lean` files", "`35` `.lean` files")
    stale_files_errs = verify_markdown_metrics(clean_readme, stale_files_press, expected)
    assert any("overall Lean files" in e for e in stale_files_errs), (
        f"Expected stale overall Lean files error in default mode, got {stale_files_errs}"
    )

    pending_expected = {**expected, "all_files": 38, "pending_cluster_files": 2}
    pending_ok_errs = verify_markdown_metrics(clean_readme, clean_press, pending_expected)
    assert not pending_ok_errs, f"Expected 0 errors for exact pending cluster file delta, got {pending_ok_errs}"
    pending_bad_errs = verify_markdown_metrics(clean_readme, stale_files_press, pending_expected)
    assert any("overall Lean files" in e for e in pending_bad_errs), (
        f"Expected error when file count deviates from exact pending delta, got {pending_bad_errs}"
    )

    # Core lean/NormVM/ vs clusters/ drift reconciliation checks
    baseline_bund = {
        "lean_normvm_files": 30,
        "lean_normvm_loc": 29179,
        "lean_normvm_theorems": 576,
        "lean_files_total": 36,
        "lean_total_loc": 29423,
        "lean_public_theorems": 588,
    }
    synced_stats = {
        "normvm_files": 30,
        "normvm_loc": 29179,
        "normvm_theorems": 576,
        "cluster_files": 6,
        "cluster_loc": 244,
        "cluster_theorems": 12,
        "all_files": 36,
        "all_loc": 29423,
        "all_theorems": 588,
    }
    rec_ok, note_ok = reconcile_lean_stats(synced_stats, baseline_bund, allow_pending_clusters=False)
    assert note_ok is None and rec_ok["pending_cluster_files"] == 0, f"Expected clean reconcile, got {rec_ok}, {note_ok}"

    # Core lean/NormVM/ drift must fail in both default and --allow-pending-clusters modes even when clusters/ has files
    core_drift_stats = {
        **synced_stats,
        "normvm_files": 31,
        "normvm_loc": 29508,
        "normvm_theorems": 587,
        "all_files": 37,
        "all_loc": 29752,
        "all_theorems": 599,
    }
    for allow_flag in (False, True):
        try:
            reconcile_lean_stats(core_drift_stats, baseline_bund, allow_pending_clusters=allow_flag)
        except AssertionError as exc:
            assert "Core lean/NormVM/ drift" in str(exc), f"Unexpected error: {exc}"
        else:
            raise AssertionError(f"Expected core lean/NormVM/ drift failure with allow_pending_clusters={allow_flag}")

    # Genuine cluster-only delta must fail in default mode and pass under --allow-pending-clusters
    cluster_drift_stats = {
        **synced_stats,
        "cluster_files": 8,
        "cluster_loc": 324,
        "cluster_theorems": 16,
        "all_files": 38,
        "all_loc": 29503,
        "all_theorems": 592,
    }
    try:
        reconcile_lean_stats(cluster_drift_stats, baseline_bund, allow_pending_clusters=False)
    except AssertionError as exc:
        assert "--allow-pending-clusters" in str(exc), f"Unexpected default-mode cluster drift error: {exc}"
    else:
        raise AssertionError("Expected cluster-only delta to fail in default strict mode")

    rec_cluster, note_cluster = reconcile_lean_stats(cluster_drift_stats, baseline_bund, allow_pending_clusters=True)
    assert rec_cluster["pending_cluster_files"] == 2, f"Expected exact pending delta 2, got {rec_cluster}"
    assert rec_cluster["all_theorems"] == 588 and rec_cluster["all_loc"] == 29423, f"Unexpected reconciled stats: {rec_cluster}"
    assert note_cluster is not None and "2 files / 4 theorems / 80 LOC" in note_cluster, f"Unexpected note: {note_cluster}"

    # scan_lean_stats separation check in a temporary directory
    with tempfile.TemporaryDirectory() as tmp:
        tmp_root = pathlib.Path(tmp)
        (tmp_root / "lean" / "NormVM").mkdir(parents=True)
        (tmp_root / "clusters" / "bgb" / "s1").mkdir(parents=True)
        (tmp_root / "lean" / "NormVM" / "Core.lean").write_text("theorem core_ok : True := trivial\n", encoding="utf-8")
        (tmp_root / "clusters" / "bgb" / "s1" / "core.lean").write_text(
            "theorem c1 : True := trivial\nlemma c2 : True := trivial\n", encoding="utf-8"
        )
        scanned = scan_lean_stats(tmp_root)
        assert scanned == {
            "normvm_files": 1,
            "normvm_loc": 1,
            "normvm_theorems": 1,
            "cluster_files": 1,
            "cluster_loc": 2,
            "cluster_theorems": 2,
            "all_files": 2,
            "all_loc": 3,
            "all_theorems": 3,
        }, f"Unexpected scan_lean_stats output: {scanned}"

    # Path checks (valid + excluded templates/URLs vs missing files)
    with tempfile.TemporaryDirectory() as tmp:
        tmp_root = pathlib.Path(tmp)
        (tmp_root / "scripts").mkdir(parents=True)
        (tmp_root / "scripts" / "verify_progress_atlas_public.py").write_text("", encoding="utf-8")
        (tmp_root / "NormCore").mkdir(parents=True)
        (tmp_root / "registers").mkdir(parents=True)
        (tmp_root / "registers" / "forks.json").write_text("{}", encoding="utf-8")

        clean_files = {
            "README.md": (
                "Use `scripts/verify_progress_atlas_public.py`, `clusters/<law>/<sinneinheit>`, "
                "`seats/*.json`, and [web](https://example.org/foo).\n"
            ),
            "PRESS_KIT.md": "See [NormCore](NormCore/).\n",
            "AGENTS.md": "Edit `clusters/<law>/<sinneinheit>/` only; do not touch `NormCore/`.\n",
            "site/agent.txt": (
                "Edit packs/<law>/<batch_id>.pack.json (plus optional registers/forks.json); "
                "verify with `scripts/verify_progress_atlas_public.py`.\n"
            ),
            "CODEOWNERS": "# owners\n/NormCore/ @owner\n",
            "normvm": '#!/usr/bin/env bash\nexec python3 "$ROOT/scripts/verify_progress_atlas_public.py"\n',
        }
        path_ok = verify_repo_paths(tmp_root, clean_files)
        assert not path_ok, f"Expected 0 path errors on clean temp repo, got {path_ok}"

        broken_files = dict(clean_files)
        broken_files["README.md"] += "Run `scripts/normir_codegen.py --verify`.\n"
        broken_files["site/agent.txt"] += "Run scripts/missing_agent_helper.py\n"
        broken_files["CODEOWNERS"] += "/data/verified_statutes_registry.json @owner\n"
        broken_files["normvm"] += 'if [ -f "$ROOT/scripts/sync_progress_atlas.py" ]; then :; fi\n'
        path_errs = verify_repo_paths(tmp_root, broken_files)
        assert any("scripts/normir_codegen.py" in e for e in path_errs), f"Expected missing codegen error, got {path_errs}"
        assert any("site/agent.txt: missing repo path 'scripts/missing_agent_helper.py'" in e for e in path_errs), (
            f"Expected missing site/agent.txt path error, got {path_errs}"
        )
        assert any("data/verified_statutes_registry.json" in e for e in path_errs), (
            f"Expected missing registry error, got {path_errs}"
        )
        assert any("scripts/sync_progress_atlas.py" in e for e in path_errs), (
            f"Expected missing sync script error, got {path_errs}"
        )

    print(
        json.dumps(
            {
                "status": "PUBLIC_PROGRESS_ATLAS_SELFTEST_PASS",
                "metric_checks": 8,
                "core_vs_cluster_checks": 4,
                "path_checks": 2,
            }
        )
    )
    return 0


def verify_html_parity(bund: dict, eu: dict, laender: dict) -> None:
    v_stat = int(bund["statutes_verified"])
    tot_stat = int(bund["statutes_total"])
    o_stat = int(bund["statutes_open"])
    ir_drafts = int(bund["ir_draft_quarantined_count"])
    norms_tot = int(bund["norms_total"])
    prov = int(bund["norms_proved"])
    form_open = int(bund["norms_formalizable_open"])
    thms = int(bund["lean_public_theorems"])
    lean_loc = int(bund["lean_total_loc"])
    loc = lean_loc
    eu_ver = int(eu["verified"])
    eu_tot = int(eu["total"])
    eu_open = int(eu["open"])
    la_ver = int(laender["laws_verified"])
    la_tot = int(laender["states_total"])

    en_index = INDEX_EN.read_text(encoding="utf-8")
    for snippet in (
        f"<strong>{v_stat} core statutes</strong> ({prov} specific provisions, {thms} Lean 4 theorems) alongside <strong>{eu_ver}/{eu_tot} EU acts</strong>",
        f"<strong>{fmt_en(o_stat)} statutes</strong> transparently open",
        f'id="heroVerifiedStatutes">{v_stat}<span class="mute" style="font-size:1.05rem;font-weight:400"> / {fmt_en(tot_stat)}</span>',
        f"Statutes with Lean 4 proofs ({prov} provisions, {thms} theorems)",
        f'id="tickerStatusPill">{v_stat} Verified Core · {fmt_en(ir_drafts)} Quarantined Drafts</span>',
        f"<strong>{v_stat} / {fmt_en(tot_stat)} Bund laws</strong> · {prov} provisions",
        f"· {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} states",
        f"({fmt_en(form_open)} open across {fmt_en(o_stat)} laws)",
        f"EU ({eu_ver}/{eu_tot})",
        f"Verified Core Clauses ({v_stat} Statutes) vs. Open Statutory Backlog ({fmt_en(o_stat)} Statutes)",
        f"Verified Core ({v_stat} Laws · {prov} Provisions)",
        f"EU Regulations ({eu_ver} Verified · {eu_open} Open)",
        f"Verification Progress ({v_stat} Proved Core)",
        f"<strong>{fmt_en(lean_loc)} lines of Lean 4</strong> ({thms} public theorems,",
    ):
        assert snippet in en_index, f"site/index.html missing expected synced snippet: {snippet!r}"

    de_index = INDEX_DE.read_text(encoding="utf-8")
    for snippet in (
        f"<strong>{v_stat} Kerngesetze</strong> ({prov} geprüfte Einzelvorschriften, {thms} Theoreme in Lean 4) sowie <strong>{eu_ver}/{eu_tot} EU-Rechtsakte</strong>",
        f"<strong>{fmt_de(o_stat)} Gesetze</strong> noch offen stehen",
        f'id="heroVerifiedStatutes">{v_stat}<span class="mute" style="font-size:1.05rem;font-weight:400"> / {fmt_de(tot_stat)}</span>',
        f"Gesetze mit Lean-4-Beweisen ({prov} Normen, {thms} Theoreme)",
        f'id="tickerStatusPill">{v_stat} Verifizierter Kern · {fmt_de(ir_drafts)} Quarantäne-Entwürfe</span>',
        f"<strong>{v_stat} / {fmt_de(tot_stat)} Bundesgesetze</strong> · {prov} Normen",
        f"· {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} Länder",
        f"({fmt_de(form_open)} noch offen in {fmt_de(o_stat)} Gesetzen)",
        f"EU ({eu_ver}/{eu_tot})",
        f"Geprüfte Kernnormen ({v_stat} Gesetze) im Vergleich zum offenen Bestand ({fmt_de(o_stat)} Gesetze)",
        f"Verifizierter Kern ({v_stat} Gesetze · {prov} Normen)",
        f"EU-Verordnungen ({eu_ver} geprüft · {eu_open} offen)",
        f"Beweisstand ({v_stat} Kerngesetze)",
        '<span class="mute" data-i18n="share_lbl">Grafik exportieren:</span>',
        'data-i18n="print_brief_btn">Druckbericht</button>',
        'id="l1LiqVal">90.000,00 €</strong>',
        'id="l2VoteYesVal">8.500 bps</strong>',
        'id="l2ConflictedVal">4.000 bps</strong>',
        f'data-i18n="era_t1" aria-pressed="true">Gesetzesanzahl ({fmt_de(tot_stat)})</button>',
        f'data-i18n="era_t2" aria-pressed="false">Aktive Normen ({fmt_de(norms_tot)})</button>',
        f"<strong>{fmt_de(lean_loc)} Zeilen Lean 4</strong> ({thms} Theoreme,",
    ):
        assert snippet in de_index, f"site/de/index.html missing expected synced snippet: {snippet!r}"

    for forbidden in ("Export chart card:", ">Print Brief</button>"):
        assert forbidden not in de_index, f"site/de/index.html contains untranslated English snippet: {forbidden!r}"

    en_about = ABOUT_EN.read_text(encoding="utf-8")
    for snippet in (
        f"Current Verified Snapshot ({v_stat} / {fmt_en(tot_stat)} Bund · {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} states",
        f"{thms} public Lean 4 theorems ({fmt_en(loc)} LOC,",
        f"{prov} verified federal provisions, {eu_ver} of {eu_tot} tracked EU acts",
        f"Only {v_stat} of {fmt_en(tot_stat)} federal statutes currently have machine-checked Lean 4 proofs, leaving {fmt_en(o_stat)} open.",
    ):
        assert snippet in en_about, f"site/about.html missing expected synced snippet: {snippet!r}"

    de_about = ABOUT_DE.read_text(encoding="utf-8")
    for snippet in (
        f"Aktueller Projektstand ({v_stat} / {fmt_de(tot_stat)} Bund · {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} Länder",
        f"{thms} öffentliche Lean-4-Theoreme ({fmt_de(loc)} Zeilen,",
        f"{prov} geprüfte Bundesvorschriften, {eu_ver} von {eu_tot} EU-Rechtsakten",
        f"Von {fmt_de(tot_stat)} Bundesgesetzen verfügen derzeit erst {v_stat} über maschinengeprüfte Lean-4-Beweise.",
    ):
        assert snippet in de_about, f"site/de/about.html missing expected synced snippet: {snippet!r}"


def verify_forensics_parity(atlas: dict, bund: dict, eu: dict) -> None:
    fv2 = json.loads(FORENSICS_JSON.read_text(encoding="utf-8"))
    fv2_js = FORENSICS_JS.read_text(encoding="utf-8")
    assert fv2_js.startswith("window.NORMVM_FORENSICS = "), "forensics_v2.js prefix mismatch"
    fv2_js_obj = json.loads(fv2_js[len("window.NORMVM_FORENSICS = "):].rstrip(";\n\r "))
    assert fv2_js_obj["progress_ledger"] == fv2["progress_ledger"], (
        "forensics_v2.js progress_ledger out of sync with forensics_v2.json"
    )

    pl = fv2["progress_ledger"]
    summary = pl["summary"]
    assert int(summary["verified_statutes"]) == int(bund["statutes_verified"]), "forensics verified_statutes mismatch"
    assert int(summary["open_statutes"]) == int(bund["statutes_open"]), "forensics open_statutes mismatch"
    assert int(summary["proved_sections_total"]) == int(bund["norms_proved"]), "forensics proved_sections_total mismatch"
    assert int(summary["formalizable_norms_open"]) == int(bund["norms_formalizable_open"]), (
        "forensics formalizable_norms_open mismatch"
    )
    assert int(summary["lean_public_theorems"]) == int(bund["lean_public_theorems"]), (
        "forensics lean_public_theorems mismatch"
    )
    assert int(summary["lean_total_loc"]) == int(bund["lean_total_loc"]), (
        "forensics lean_total_loc mismatch"
    )
    assert int(summary["eu_tracked_open"]) == int(eu["open"]), "forensics eu_tracked_open mismatch"

    atlas_slugs = {
        vs["slug"]
        for d in atlas.get("domains", [])
        for vs in d.get("verified_statutes", [])
    }
    fv2_rows = pl.get("verified_statutes", [])
    fv2_slugs = {x["slug"] for x in fv2_rows}
    assert len(fv2_rows) == int(bund["statutes_verified"]), (
        f"forensics verified_statutes row count {len(fv2_rows)} != {bund['statutes_verified']}"
    )
    assert fv2_slugs == atlas_slugs, (
        f"forensics verified_statutes slugs mismatch: diff={atlas_slugs ^ fv2_slugs}"
    )
    assert sum(int(x["proved_sections_count"]) for x in fv2_rows) == int(bund["norms_proved"]), (
        "forensics proved_sections_count sum mismatch"
    )

    eu_tracked = pl.get("eu_tracked", [])
    fv2_eu_ver = sum(1 for x in eu_tracked if x.get("status") == "verified")
    assert fv2_eu_ver == int(eu["verified"]), f"forensics eu_tracked verified {fv2_eu_ver} != {eu['verified']}"
    crr3 = next((x for x in eu_tracked if x.get("id") == "eu_crr3"), None)
    assert crr3 is not None and crr3.get("status") == "verified", "forensics eu_crr3 must be marked verified"


def verify_progress_explorer_a11y_static() -> None:
    """Static verification of Progress Atlas pan controls, labels, live-region routing, focus retention, and CSP."""
    js = PROGRESS_EXPLORER_JS.read_text(encoding="utf-8")
    css = STYLE_CSS.read_text(encoding="utf-8")

    required_js_tokens = (
        "function panByFraction(",
        "zoomPanGroup",
        "zoomPanLeftBtn",
        "zoomPanUpBtn",
        "zoomPanDownBtn",
        "zoomPanRightBtn",
        'role="group"',
        'for="zoomTreemapSearch"',
        "zoomCanvasHint",
        'aria-describedby="zoomCanvasHint"',
        "aria-roledescription",
        "updateCanvasFallback",
        'id="zoomInspector" class="inset-note zoom-inspector" role="region"',
        "NORMVM_A11Y?.announcePolite",
        "restoreFocusIn",
        "ensureSelectedVisible",
        'data-tl-flt="all" aria-pressed=',
        'id="zoomPrevPage" aria-label=',
        'id="zoomNextPage" aria-label=',
    )
    for tok in required_js_tokens:
        assert tok in js, f"site/progress_explorer.js missing expected accessibility token: {tok!r}"

    assert 'id="zoomInspector" class="inset-note zoom-inspector" role="status"' not in js, (
        "site/progress_explorer.js must not leave #zoomInspector as role='status'"
    )

    for css_tok in (".zoom-pan-group", ".zoom-pan-btn", ".zoom-canvas-hint"):
        assert css_tok in css, f"site/style.css missing expected selector: {css_tok!r}"

    # Verify strict CSP (connect-src 'none') on both EN and DE index pages.
    sys.path.insert(0, str(ROOT / "scripts"))
    import verify_site_csp  # noqa: PLC0415

    for html_path in (INDEX_EN, INDEX_DE):
        ok, reason = verify_site_csp.check_html_csp(html_path.read_text(encoding="utf-8"))
        assert ok, f"CSP check failed for {html_path}: {reason}"


def verify_progress_explorer_browser() -> dict[str, dict[str, object]]:
    """Run live Playwright browser checks on /index.html and /de/index.html."""
    import http.server  # noqa: PLC0415
    import threading  # noqa: PLC0415
    from playwright.sync_api import sync_playwright  # noqa: PLC0415

    class QuietHandler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(ROOT / "site"), **kwargs)

        def log_message(self, format, *args):  # noqa: A002
            return

    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), QuietHandler)
    port = server.server_address[1]
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()

    results: dict[str, dict[str, object]] = {}
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True, args=["--no-sandbox"])
            try:
                for lang_key, route in (("en", "/index.html"), ("de", "/de/index.html")):
                    page = browser.new_page(viewport={"width": 1360, "height": 900})
                    page.emulate_media(reduced_motion="reduce")
                    page.goto(f"http://127.0.0.1:{port}{route}#progress", wait_until="domcontentloaded")
                    page.wait_for_selector("#zoomTreemapCanvas", timeout=15000)
                    page.wait_for_selector("#zoomPanLeftBtn", timeout=15000)

                    # 1. Pan buttons disabled at 1.0x zoom
                    pan_ids = ["#zoomPanLeftBtn", "#zoomPanUpBtn", "#zoomPanDownBtn", "#zoomPanRightBtn"]
                    for pid in pan_ids:
                        assert page.locator(pid).is_disabled(), f"{route}: {pid} should be disabled at 1.0x"
                        aria_lbl = (page.locator(pid).get_attribute("aria-label") or "").strip()
                        assert aria_lbl, f"{route}: {pid} missing aria-label"
                    assert page.locator("#zoomPanGroup").get_attribute("role") == "group", (
                        f"{route}: #zoomPanGroup missing role='group'"
                    )

                    # 2. Visible search label, localized aria-labels, canvas semantics & fallback
                    lbl_el = page.locator('label[for="zoomTreemapSearch"].search-field-label')
                    assert lbl_el.is_visible(), f"{route}: visible label for #zoomTreemapSearch missing"
                    assert (lbl_el.text_content() or "").strip() == ("Gesetz" if lang_key == "de" else "Statute")
                    for sel in ("#zoomOutBtn", "#zoomRangeInput", "#zoomInBtn", "#zoomDomainSelect", "#zoomSizeSelect"):
                        assert (page.locator(sel).get_attribute("aria-label") or "").strip(), (
                            f"{route}: {sel} missing aria-label"
                        )

                    canvas = page.locator("#zoomTreemapCanvas")
                    assert canvas.get_attribute("role") == "group", f"{route}: canvas missing role='group'"
                    assert (canvas.get_attribute("aria-roledescription") or "").strip(), (
                        f"{route}: canvas missing aria-roledescription"
                    )
                    assert canvas.get_attribute("aria-describedby") == "zoomCanvasHint", (
                        f"{route}: canvas missing aria-describedby='zoomCanvasHint'"
                    )
                    assert page.locator("#zoomCanvasHint").is_visible(), f"{route}: #zoomCanvasHint not visible"
                    fallback_before = (canvas.text_content() or "").strip()
                    assert len(fallback_before) > 15, f"{route}: canvas fallback text too short: {fallback_before!r}"

                    # 3. #zoomInspector is region (not status/live) and hover does not flood polite region
                    insp = page.locator("#zoomInspector")
                    assert insp.get_attribute("role") == "region", f"{route}: #zoomInspector role must be 'region'"
                    assert not insp.get_attribute("aria-live"), f"{route}: #zoomInspector must not have aria-live"
                    assert (insp.get_attribute("aria-label") or "").strip(), (
                        f"{route}: #zoomInspector missing aria-label"
                    )
                    page.evaluate("() => { const el = document.getElementById('normvm-a11y-polite'); if (el) el.textContent = ''; }")
                    box = canvas.bounding_box()
                    assert box is not None
                    page.mouse.move(box["x"] + box["width"] * 0.25, box["y"] + box["height"] * 0.25)
                    page.mouse.move(box["x"] + box["width"] * 0.65, box["y"] + box["height"] * 0.65)
                    page.wait_for_timeout(450)
                    polite_after_hover = (page.locator("#normvm-a11y-polite").text_content() or "").strip()
                    assert polite_after_hover == "", (
                        f"{route}: hover flooded #normvm-a11y-polite with {polite_after_hover!r}"
                    )

                    # 4. Zoom in -> pan buttons enable -> click pan -> polite announcement fires
                    page.locator("#zoomInBtn").click()
                    page.locator("#zoomInBtn").click()
                    page.wait_for_timeout(250)
                    assert not page.locator("#zoomPanRightBtn").is_disabled(), (
                        f"{route}: #zoomPanRightBtn should be enabled when zoomed in"
                    )
                    page.locator("#zoomPanRightBtn").click()
                    page.wait_for_timeout(250)
                    polite_after_pan = (page.locator("#normvm-a11y-polite").text_content() or "").strip()
                    assert polite_after_pan != "", f"{route}: pan click did not announce via #normvm-a11y-polite"

                    # 5. Keyboard panning (Shift+Arrow and WASD) + Arrow selection
                    canvas.focus()
                    page.keyboard.press("Shift+ArrowDown")
                    page.wait_for_timeout(200)
                    page.keyboard.press("a")
                    page.wait_for_timeout(200)
                    page.keyboard.press("ArrowRight")
                    page.wait_for_timeout(250)
                    fallback_after = (canvas.text_content() or "").strip()
                    assert fallback_after != fallback_before, (
                        f"{route}: canvas fallback text did not update after zoom/selection"
                    )
                    page.keyboard.press("0")
                    page.wait_for_timeout(150)
                    assert page.locator("#zoomPanLeftBtn").is_disabled(), (
                        f"{route}: pan buttons should re-disable after reset to 1.0x"
                    )

                    # 6. Focus retention across innerHTML updates (filter pills, law pager, timeline)
                    pill = page.locator('#zoomFilterPills [data-zflt="ver_all"]')
                    pill.focus()
                    pill.click()
                    active_flt = page.evaluate("() => document.activeElement?.getAttribute?.('data-zflt')")
                    assert active_flt == "ver_all", f"{route}: focus lost on #zoomFilterPills click (got {active_flt!r})"

                    page.locator("#zoomLawToggleBtn").click()
                    page.wait_for_selector("#zoomNextPage", timeout=5000)
                    assert (page.locator("#zoomPrevPage").get_attribute("aria-label") or "").strip()
                    assert (page.locator("#zoomNextPage").get_attribute("aria-label") or "").strip()
                    # Navigate to page 2, then back to page 1 (where #zoomPrevPage disables -> focus must move to #zoomNextPage)
                    page.locator("#zoomNextPage").focus()
                    page.locator("#zoomNextPage").click()
                    active_after_next = page.evaluate("() => document.activeElement?.id")
                    assert active_after_next in ("zoomNextPage", "zoomPrevPage"), (
                        f"{route}: focus lost on #zoomNextPage click (got {active_after_next!r})"
                    )
                    page.locator("#zoomPrevPage").focus()
                    page.locator("#zoomPrevPage").click()
                    active_after_prev_disable = page.evaluate("() => document.activeElement?.id")
                    assert active_after_prev_disable == "zoomNextPage", (
                        f"{route}: expected focus fallback to zoomNextPage when zoomPrevPage disables, got {active_after_prev_disable!r}"
                    )

                    # Timeline aria-pressed and focus retention
                    page.locator("#timelineToggleSummary").click()
                    tl_btn = page.locator('#proofTimelineMount [data-tl-flt="verified_core"]')
                    assert tl_btn.get_attribute("aria-pressed") == "false"
                    tl_btn.focus()
                    tl_btn.click()
                    assert page.locator('#proofTimelineMount [data-tl-flt="verified_core"]').get_attribute("aria-pressed") == "true"
                    active_tl = page.evaluate("() => document.activeElement?.getAttribute?.('data-tl-flt')")
                    assert active_tl == "verified_core", f"{route}: focus lost on timeline filter (got {active_tl!r})"

                    results[lang_key] = {
                        "route": route,
                        "pan_verified": True,
                        "labels_verified": True,
                        "fallback_updated": True,
                        "no_hover_flood": True,
                        "focus_retained": True,
                    }
                    page.close()
            finally:
                browser.close()
    finally:
        server.shutdown()
        server.server_close()

    return results


def _parse_assign_chunk(path: pathlib.Path, global_name: str) -> dict:
    txt = path.read_text(encoding="utf-8")
    prefix = f"window.{global_name}=Object.assign(window.{global_name}||{{}},"
    assert txt.startswith(prefix), f"{path.name} prefix mismatch"
    body = txt[len(prefix):].strip()
    assert body.endswith(");"), f"{path.name} suffix mismatch"
    return json.loads(body[:-2])


def _strip_locale_keys(obj, lang: str):
    drop_suffix = "_de" if lang == "en" else "_en"
    drop_exact = "de" if lang == "en" else "en"
    if isinstance(obj, dict):
        return {
            k: _strip_locale_keys(v, lang)
            for k, v in obj.items()
            if k != drop_exact and not k.endswith(drop_suffix)
        }
    if isinstance(obj, list):
        return [_strip_locale_keys(v, lang) for v in obj]
    return obj


def _assert_no_opposite_locale_keys(obj, lang: str, ctx: str) -> None:
    drop_suffix = "_de" if lang == "en" else "_en"
    drop_exact = "de" if lang == "en" else "en"
    if isinstance(obj, dict):
        for k, v in obj.items():
            assert k != drop_exact and not k.endswith(drop_suffix), (
                f"{ctx} contains opposite-locale key {k!r} for lang={lang}"
            )
            _assert_no_opposite_locale_keys(v, lang, f"{ctx}.{k}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _assert_no_opposite_locale_keys(v, lang, f"{ctx}[{i}]")


def verify_progress_atlas_chunks(atlas: dict) -> None:
    """Validate all generated progress_atlas_{core,ir,timeline}.{en,de}.js chunks."""
    fv2 = json.loads(FORENSICS_JSON.read_text(encoding="utf-8"))
    c6153_by_slug = {r[0]: r for r in fv2["compact_6153"]["rows"]}
    expected_catalog = []
    for row in atlas.get("statutes_catalog", []):
        c_row = c6153_by_slug.get(row[0])
        expected_catalog.append([
            row[0], row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8],
            c_row[3] if c_row else "D0",
            c_row[8] if c_row else 0,
            c_row[10] if c_row else 0,
        ])

    expected_core_base = {
        "schema_version": atlas.get("schema_version"),
        "generated_utc": atlas.get("generated_utc"),
        "corpus_pin": atlas.get("corpus_pin"),
        "pyramid": atlas.get("pyramid"),
        "domains": atlas.get("domains"),
        "seeded_clusters": atlas.get("seeded_clusters"),
        "bounties": atlas.get("bounties"),
        "statutes_catalog": expected_catalog,
        "verification_feed_count": len(atlas.get("verification_feed", [])),
    }
    expected_ir_base = {
        "ir_draft_statutes": [
            {k: v for k, v in entry.items() if k != "fuzz_summary"}
            for entry in atlas.get("ir_draft_statutes", [])
        ],
    }
    expected_timeline_base = {
        "verification_feed": atlas.get("verification_feed", []),
        "timeline_series": atlas.get("timeline_series", []),
    }

    data_dir = ATLAS_JSON.parent
    for lang in ("en", "de"):
        core_path = data_dir / f"progress_atlas_core.{lang}.js"
        ir_path = data_dir / f"progress_atlas_ir.{lang}.js"
        tl_path = data_dir / f"progress_atlas_timeline.{lang}.js"
        for p in (core_path, ir_path, tl_path):
            assert p.is_file(), f"Missing generated atlas chunk: {p}"

        core_obj = _parse_assign_chunk(core_path, "NORMVM_PROGRESS_ATLAS")
        assert core_obj == _strip_locale_keys(expected_core_base, lang), (
            f"{core_path.name} is out of sync with progress_atlas.json / forensics_v2.json"
        )
        assert "waves" not in core_obj, f"{core_path.name} must strip dead field 'waves'"
        assert "ir_draft_statutes" not in core_obj, f"{core_path.name} must not bundle ir_draft_statutes"
        assert "verification_feed" not in core_obj, f"{core_path.name} must not bundle verification_feed"
        assert "timeline_series" not in core_obj, f"{core_path.name} must not bundle timeline_series"
        _assert_no_opposite_locale_keys(core_obj, lang, core_path.name)

        ir_obj = _parse_assign_chunk(ir_path, "NORMVM_PROGRESS_ATLAS")
        assert ir_obj == _strip_locale_keys(expected_ir_base, lang), (
            f"{ir_path.name} is out of sync with progress_atlas.json"
        )
        for entry in ir_obj.get("ir_draft_statutes", []):
            assert "fuzz_summary" not in entry, f"{ir_path.name} must strip fuzz_summary"
        _assert_no_opposite_locale_keys(ir_obj, lang, ir_path.name)

        tl_obj = _parse_assign_chunk(tl_path, "NORMVM_PROGRESS_ATLAS")
        assert tl_obj == _strip_locale_keys(expected_timeline_base, lang), (
            f"{tl_path.name} is out of sync with progress_atlas.json"
        )
        _assert_no_opposite_locale_keys(tl_obj, lang, tl_path.name)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Verify public progress_atlas artifacts, Markdown metrics, and local repo paths."
    )
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="Run built-in self-tests for stale metrics, German separators, and missing repo paths",
    )
    parser.add_argument(
        "--allow-pending-clusters",
        action="store_true",
        help="Permit positive clusters/ deltas when lean/NormVM/ counts match the atlas exactly",
    )
    parser.add_argument(
        "--browser",
        action="store_true",
        help="Run live Playwright accessibility and pan-control verification on /index.html and /de/index.html",
    )
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    if args.browser:
        verify_progress_explorer_a11y_static()
        browser_res = verify_progress_explorer_browser()
        print(json.dumps({"status": "PUBLIC_PROGRESS_ATLAS_BROWSER_PASS", "results": browser_res}))
        return 0

    atlas = json.loads(ATLAS_JSON.read_text(encoding="utf-8"))
    if ATLAS_JS.is_file():
        atlas_js = ATLAS_JS.read_text(encoding="utf-8")
        prefix = "window.NORMVM_PROGRESS_ATLAS = "
        assert atlas_js.startswith(prefix), "progress_atlas.js prefix mismatch"
        atlas_js_payload = atlas_js[len(prefix):].strip()
        if atlas_js_payload.endswith(";"):
            atlas_js_payload = atlas_js_payload[:-1].strip()
        atlas_from_js = json.loads(atlas_js_payload)
        assert atlas_from_js == atlas, "progress_atlas.js is out of sync with progress_atlas.json"
    verify_progress_atlas_chunks(atlas)

    bounties = json.loads(BOUNTIES_JSON.read_text(encoding="utf-8"))
    forks_data = json.loads(FORKS_JSON.read_text(encoding="utf-8"))
    manifests = sorted(ROOT.glob("clusters/*/*/manifest.json"))

    domains = atlas.get("domains", [])
    assert len(domains) == 9, f"Expected 9 federal domains, got {len(domains)}"
    tot_stat = sum(int(d["statutes_total"]) for d in domains)
    tot_norms = sum(int(d["active_norms"]) for d in domains)
    assert tot_stat == 6153, f"Domain statute sum {tot_stat} != 6153"
    assert tot_norms == 102333, f"Domain active norm sum {tot_norms} != 102333"

    pyr = atlas.get("pyramid", {})
    eu = pyr.get("level_0_eu", {})
    bund = pyr.get("level_1_bund", {})
    laender = pyr.get("level_2_laender", {})

    lean_stats = scan_lean_stats(ROOT)
    lean_stats, pending_note = reconcile_lean_stats(
        lean_stats,
        bund,
        allow_pending_clusters=args.allow_pending_clusters,
    )
    if pending_note:
        print(pending_note)

    eu_insts = eu.get("instruments", [])
    assert len(eu_insts) == 6, "Expected 6 tracked EU instruments"
    eu_live_verified = sum(1 for x in eu_insts if x.get("status") == "verified")
    assert int(eu.get("verified", -1)) == eu_live_verified and 5 <= eu_live_verified <= 6, (
        f"EU verified mismatch: verified={eu.get('verified')} live={eu_live_verified}"
    )
    for inst in eu_insts:
        for field in ("title_de", "citation_de", "agent_prompt_3line_de"):
            val = inst.get(field)
            assert isinstance(val, str) and val.strip(), (
                f"EU instrument {inst.get('id')} missing non-empty {field}"
            )

    states = laender.get("states", [])
    assert len(states) == 16, "Expected 16 Bundeslaender states"
    for st in states:
        val = st.get("agent_prompt_3line_de")
        assert isinstance(val, str) and val.strip(), (
            f"State {st.get('state_code')} missing non-empty agent_prompt_3line_de"
        )

    bounty_items = atlas.get("bounties", {}).get("items", [])
    assert int(atlas["bounties"]["total"]) == len(bounty_items) == len(bounties.get("bounties", [])) == 25, (
        "Expected 25 bounties"
    )
    bounty_by_id = {}
    for b in bounty_items:
        bid = b.get("bounty_id")
        for field in ("sinneinheit_de", "agent_prompt_3line_de"):
            val = b.get(field)
            assert isinstance(val, str) and val.strip(), (
                f"Bounty {bid} in bounties.items missing non-empty {field}"
            )
        bounty_by_id[bid] = b

    for dom in domains:
        for db in dom.get("bounties", []):
            bid = db.get("bounty_id")
            for field in ("sinneinheit_de", "agent_prompt_3line_de"):
                val = db.get(field)
                assert isinstance(val, str) and val.strip(), (
                    f"Domain {dom.get('id')} bounty {bid} missing non-empty {field}"
                )
                if bid in bounty_by_id:
                    assert val == bounty_by_id[bid][field], (
                        f"Domain {dom.get('id')} bounty {bid} {field} out of sync with bounties.items"
                    )

    assert len(manifests) >= 3, f"Expected >= 3 seeded clusters, found {len(manifests)}"
    assert len(forks_data.get("forks", [])) >= 10, "Expected >= 10 Streitstand forks"

    verify_forensics_parity(atlas, bund, eu)
    verify_html_parity(bund, eu, laender)
    verify_progress_explorer_a11y_static()

    expected_metrics = {
        "statutes_verified": int(bund["statutes_verified"]),
        "statutes_total": tot_stat,
        "statutes_open": int(bund["statutes_open"]),
        "norms_proved": int(bund["norms_proved"]),
        "verified_rules": int(bund["verified_rules_total"]),
        "eu_verified": int(eu["verified"]),
        "eu_total": int(eu["total"]),
        **lean_stats,
    }
    doc_errors = verify_markdown_metrics(
        (ROOT / "README.md").read_text(encoding="utf-8"),
        (ROOT / "PRESS_KIT.md").read_text(encoding="utf-8"),
        expected_metrics,
    )
    path_errors = verify_repo_paths(ROOT)
    all_errors = doc_errors + path_errors
    assert not all_errors, "Doc/path verification failed:\n  - " + "\n  - ".join(all_errors)

    print(
        f"PUBLIC_PROGRESS_ATLAS_VERIFY_PASS bund={bund['statutes_verified']}/{tot_stat} "
        f"norms={bund['norms_proved']}/{tot_norms} theorems={lean_stats['all_theorems']} "
        f"loc={lean_stats['all_loc']} eu={eu['verified']}/{eu['total']} "
        f"laender={laender['laws_verified']}/{laender['laws_total']} "
        f"clusters={len(manifests)} bounties={len(bounties['bounties'])} "
        f"de_bounties={len(bounty_items)}/25 de_eu={len(eu_insts)}/6 de_states={len(states)}/16"
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"PUBLIC_PROGRESS_ATLAS_VERIFY_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
