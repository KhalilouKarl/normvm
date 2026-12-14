#!/usr/bin/env python3
"""Gate 1 Path, DCO, Prose-Accretion, and Cluster Directory Guard for ci-judge.yml.

On `pull_request` events:
  - Determines `trusted_same_repo` (`1` only when head repo == repository and PR author is
    in TRUSTED_SAME_REPO_USERS).
  - For non-trusted PRs, enforces strict external path allowlist:
      ^(clusters/[a-z0-9][a-z0-9_-]*/[a-z0-9][a-z0-9_-]*/|
        packs/[a-z0-9_.-]+/[a-z0-9_.-]+\\.pack\\.json$|
        registers/forks\\.json$)
  - Enforces non-empty non-merge commits and DCO `Signed-off-by:` trailer on every commit.
  - Runs `scripts/check_prose_accretion.py --self-test` and `--base <base> --head <head>`.
  - Extracts unique sorted `cluster_dirs` (strict regex) and `pack_files`, writing
    `cluster_dirs` with multiline `EOF_CLUSTER_DIRS`, `pack_files`, and `trusted_same_repo`
    to `$GITHUB_OUTPUT`.

On `push` events to `refs/heads/main`:
  - Runs `scripts/check_prose_accretion.py --self-test` and `--base <before> --head <head>`.
  - Writes empty `cluster_dirs` (`EOF_CLUSTER_DIRS`), empty `pack_files`, and
    `trusted_same_repo=0` to `$GITHUB_OUTPUT`.

Usage:
  python3 scripts/ci_gate1_guard.py --self-test
  python3 scripts/ci_gate1_guard.py --event-name pull_request --base-sha ... --head-sha ... \
      --pr-user ... --head-repo ... --repository ...
  python3 scripts/ci_gate1_guard.py --event-name push --ref refs/heads/main \
      --before-sha ... --head-sha ...
"""
from __future__ import annotations

import argparse
import os
import pathlib
import re
import subprocess
import sys
import tempfile

SCRIPT_DIR = pathlib.Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parent

TRUSTED_SAME_REPO_USERS: frozenset[str] = frozenset(
    {
        "KhalilouKarl",
        "google-labs-stitch[bot]",
        "dependabot[bot]",
    }
)

STRICT_CLUSTER_PREFIX_RE = re.compile(r"^clusters/[a-z0-9][a-z0-9_-]*/[a-z0-9][a-z0-9_-]*/")
PACK_FILE_RE = re.compile(r"^packs/[a-z0-9_.-]+/[a-z0-9_.-]+\.pack\.json$")
ALLOWED_EXTERNAL_PATH_RE = re.compile(
    r"^(clusters/[a-z0-9][a-z0-9_-]*/[a-z0-9][a-z0-9_-]*/|packs/[a-z0-9_.-]+/[a-z0-9_.-]+\.pack\.json$|registers/forks\.json$)"
)
SIGNED_OFF_BY_RE = re.compile(r"^Signed-off-by: ", re.MULTILINE)


def _git(repo_dir: pathlib.Path, args: list[str]) -> str:
    proc = subprocess.run(
        ["git", *args],
        cwd=repo_dir,
        text=True,
        capture_output=True,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed (rc={proc.returncode}): {proc.stderr.strip()}")
    return proc.stdout


def _run_prose_guard(repo_dir: pathlib.Path, base_sha: str, head_sha: str) -> None:
    prose_script = SCRIPT_DIR / "check_prose_accretion.py"
    for cmd in (
        [sys.executable, str(prose_script), "--self-test"],
        [sys.executable, str(prose_script), "--repo-dir", str(repo_dir), "--base", base_sha, "--head", head_sha],
    ):
        proc = subprocess.run(cmd, cwd=repo_dir, text=True, capture_output=True)
        if proc.stdout:
            print(proc.stdout, end="")
        if proc.stderr:
            print(proc.stderr, end="", file=sys.stderr)
        if proc.returncode != 0:
            raise RuntimeError(f"prose-accretion guard failed (rc={proc.returncode})")


def write_github_outputs(
    output_path: pathlib.Path | None,
    cluster_dirs: list[str],
    pack_files: list[str],
    trusted_same_repo: int,
) -> None:
    if output_path is None:
        return
    lines = ["cluster_dirs<<EOF_CLUSTER_DIRS"]
    lines.extend(cluster_dirs)
    lines.append("EOF_CLUSTER_DIRS")
    lines.append(f"pack_files={' '.join(pack_files)}")
    lines.append(f"trusted_same_repo={trusted_same_repo}")
    with output_path.open("a", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")


def run_pull_request_guard(
    *,
    repo_dir: pathlib.Path,
    base_sha: str,
    head_sha: str,
    pr_user: str,
    head_repo: str,
    repository: str,
    github_output: pathlib.Path | None,
) -> int:
    changed = [line for line in _git(repo_dir, ["diff", "--name-only", f"{base_sha}...{head_sha}"]).splitlines() if line]
    if changed:
        print("\n".join(changed))

    trusted_same_repo = 1 if (head_repo == repository and pr_user in TRUSTED_SAME_REPO_USERS) else 0
    if trusted_same_repo == 0:
        bad = [p for p in changed if not ALLOWED_EXTERNAL_PATH_RE.match(p)]
        if bad:
            print(
                "Path guard violation: external PRs may only modify packs/<law>/<batch>.pack.json or clusters/<law>/<unit>/:",
                file=sys.stderr,
            )
            print("\n".join(bad), file=sys.stderr)
            return 1

    commits = [sha for sha in _git(repo_dir, ["rev-list", "--no-merges", f"{base_sha}..{head_sha}"]).splitlines() if sha]
    if not commits:
        print(f"No non-merge commits found in range {base_sha}..{head_sha}", file=sys.stderr)
        return 1

    missing_dco = False
    for sha in commits:
        body = _git(repo_dir, ["log", "-1", "--format=%B", sha])
        if not SIGNED_OFF_BY_RE.search(body):
            print(f"Missing DCO Signed-off-by trailer in commit {sha}", file=sys.stderr)
            missing_dco = True
    if missing_dco:
        return 1

    try:
        _run_prose_guard(repo_dir, base_sha, head_sha)
    except RuntimeError as exc:
        print(str(exc), file=sys.stderr)
        return 1

    cluster_dirs = sorted(
        {"/".join(p.split("/")[:3]) for p in changed if STRICT_CLUSTER_PREFIX_RE.match(p)}
    )
    pack_files = sorted({p for p in changed if PACK_FILE_RE.match(p)})
    write_github_outputs(github_output, cluster_dirs, pack_files, trusted_same_repo)
    return 0


def run_push_guard(
    *,
    repo_dir: pathlib.Path,
    ref: str,
    before_sha: str,
    head_sha: str,
    github_output: pathlib.Path | None,
) -> int:
    if ref and ref != "refs/heads/main":
        print(f"Unsupported push ref for Gate 1 guard: {ref}", file=sys.stderr)
        return 1

    try:
        _run_prose_guard(repo_dir, before_sha, head_sha)
    except RuntimeError as exc:
        print(str(exc), file=sys.stderr)
        return 1

    write_github_outputs(github_output, [], [], 0)
    return 0


def _init_temp_repo(repo_dir: pathlib.Path) -> str:
    _git(repo_dir, ["init", "-q", "-b", "main"])
    _git(repo_dir, ["config", "user.name", "Test Bot"])
    _git(repo_dir, ["config", "user.email", "test@example.com"])
    (repo_dir / "AGENTS.md").write_text("# Agents\n1. Baseline rule.\n", encoding="utf-8")
    _git(repo_dir, ["add", "AGENTS.md"])
    _git(repo_dir, ["commit", "-q", "-m", "initial\n\nSigned-off-by: Test Bot <test@example.com>"])
    return _git(repo_dir, ["rev-parse", "HEAD"]).strip()


def run_self_test() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = pathlib.Path(tmp)
        repo = tmp_path / "repo"
        repo.mkdir()
        base_sha = _init_temp_repo(repo)

        # Case 1: External PR with valid strict cluster path + pack file + DCO -> PASS
        _git(repo, ["checkout", "-q", "-b", "pr-valid", base_sha])
        (repo / "clusters" / "bgb" / "s123").mkdir(parents=True)
        (repo / "clusters" / "bgb" / "s123" / "core.lean").write_text("-- ok\n", encoding="utf-8")
        (repo / "packs" / "bgb").mkdir(parents=True)
        (repo / "packs" / "bgb" / "bgb_w1_p01.pack.json").write_text("{}\n", encoding="utf-8")
        _git(repo, ["add", "."])
        _git(repo, ["commit", "-q", "-m", "feat: valid cluster and pack\n\nSigned-off-by: Ext <ext@example.com>"])
        valid_sha = _git(repo, ["rev-parse", "HEAD"]).strip()
        out1 = tmp_path / "out1.txt"
        rc1 = run_pull_request_guard(
            repo_dir=repo,
            base_sha=base_sha,
            head_sha=valid_sha,
            pr_user="external-contributor",
            head_repo="external-contributor/normvm",
            repository="KhalilouKarl/normvm",
            github_output=out1,
        )
        assert rc1 == 0, "Case 1 failed: valid external PR rejected"
        out1_txt = out1.read_text(encoding="utf-8")
        assert "cluster_dirs<<EOF_CLUSTER_DIRS\nclusters/bgb/s123\nEOF_CLUSTER_DIRS\n" in out1_txt, out1_txt
        assert "pack_files=packs/bgb/bgb_w1_p01.pack.json\n" in out1_txt, out1_txt
        assert "trusted_same_repo=0\n" in out1_txt, out1_txt

        # Case 2: External PR with malicious cluster path (`--tamper-test`) -> FAIL
        _git(repo, ["checkout", "-q", "-b", "pr-bad-cluster", base_sha])
        (repo / "clusters" / "bgb" / "--tamper-test").mkdir(parents=True)
        (repo / "clusters" / "bgb" / "--tamper-test" / "core.lean").write_text("-- bad\n", encoding="utf-8")
        _git(repo, ["add", "."])
        _git(repo, ["commit", "-q", "-m", "bad cluster path\n\nSigned-off-by: Ext <ext@example.com>"])
        bad_cluster_sha = _git(repo, ["rev-parse", "HEAD"]).strip()
        rc2 = run_pull_request_guard(
            repo_dir=repo,
            base_sha=base_sha,
            head_sha=bad_cluster_sha,
            pr_user="external-contributor",
            head_repo="external-contributor/normvm",
            repository="KhalilouKarl/normvm",
            github_output=None,
        )
        assert rc2 == 1, "Case 2 failed: malicious cluster path was not blocked"

        # Case 3: Trusted same-repo PR modifying scripts/ -> PASS with trusted_same_repo=1
        _git(repo, ["checkout", "-q", "-b", "pr-trusted", base_sha])
        (repo / "scripts").mkdir(parents=True)
        (repo / "scripts" / "verify_dummy.py").write_text("print('ok')\n", encoding="utf-8")
        _git(repo, ["add", "."])
        _git(repo, ["commit", "-q", "-m", "chore: infra script\n\nSigned-off-by: Bot <bot@example.com>"])
        trusted_sha = _git(repo, ["rev-parse", "HEAD"]).strip()
        out3 = tmp_path / "out3.txt"
        rc3 = run_pull_request_guard(
            repo_dir=repo,
            base_sha=base_sha,
            head_sha=trusted_sha,
            pr_user="google-labs-stitch[bot]",
            head_repo="KhalilouKarl/normvm",
            repository="KhalilouKarl/normvm",
            github_output=out3,
        )
        assert rc3 == 0, "Case 3 failed: trusted same-repo PR rejected"
        assert "trusted_same_repo=1\n" in out3.read_text(encoding="utf-8")

        # Case 4: Missing DCO trailer -> FAIL
        _git(repo, ["checkout", "-q", "-b", "pr-no-dco", base_sha])
        (repo / "registers").mkdir(parents=True)
        (repo / "registers" / "forks.json").write_text("{}\n", encoding="utf-8")
        _git(repo, ["add", "."])
        _git(repo, ["commit", "-q", "-m", "missing signoff"])
        no_dco_sha = _git(repo, ["rev-parse", "HEAD"]).strip()
        rc4 = run_pull_request_guard(
            repo_dir=repo,
            base_sha=base_sha,
            head_sha=no_dco_sha,
            pr_user="KhalilouKarl",
            head_repo="KhalilouKarl/normvm",
            repository="KhalilouKarl/normvm",
            github_output=None,
        )
        assert rc4 == 1, "Case 4 failed: missing DCO was not blocked"

        # Case 5: Direct push to refs/heads/main with unbacked prose -> FAIL
        _git(repo, ["checkout", "-q", "-b", "push-unbacked", base_sha])
        (repo / "AGENTS.md").write_text("# Agents\n1. Baseline rule.\n2. Unbacked direct push rule.\n", encoding="utf-8")
        _git(repo, ["add", "AGENTS.md"])
        _git(repo, ["commit", "-q", "-m", "direct push prose\n\nSigned-off-by: Maint <m@example.com>"])
        push_bad_sha = _git(repo, ["rev-parse", "HEAD"]).strip()
        rc5 = run_push_guard(
            repo_dir=repo,
            ref="refs/heads/main",
            before_sha=base_sha,
            head_sha=push_bad_sha,
            github_output=None,
        )
        assert rc5 == 1, "Case 5 failed: direct push unbacked prose was not blocked"

        # Case 6: Direct push to refs/heads/main with clean non-prose change -> PASS
        _git(repo, ["checkout", "-q", "-b", "push-clean", base_sha])
        (repo / "README.md").write_text("# Clean\n", encoding="utf-8")
        _git(repo, ["add", "README.md"])
        _git(repo, ["commit", "-q", "-m", "docs: readme\n\nSigned-off-by: Maint <m@example.com>"])
        push_ok_sha = _git(repo, ["rev-parse", "HEAD"]).strip()
        out6 = tmp_path / "out6.txt"
        rc6 = run_push_guard(
            repo_dir=repo,
            ref="refs/heads/main",
            before_sha=base_sha,
            head_sha=push_ok_sha,
            github_output=out6,
        )
        assert rc6 == 0, "Case 6 failed: clean direct push rejected"
        out6_txt = out6.read_text(encoding="utf-8")
        assert "cluster_dirs<<EOF_CLUSTER_DIRS\nEOF_CLUSTER_DIRS\n" in out6_txt, out6_txt
        assert "pack_files=\n" in out6_txt, out6_txt

    print("CI_GATE1_GUARD_SELFTEST_PASS")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Gate 1 Path, DCO, Prose-Accretion & Cluster Guard.")
    parser.add_argument("--self-test", action="store_true", help="Run isolated self-tests")
    parser.add_argument("--repo-dir", type=pathlib.Path, default=ROOT, help="Repository root directory")
    parser.add_argument("--event-name", choices=("pull_request", "push"), help="GitHub Actions event name")
    parser.add_argument("--base-sha", default="", help="PR base SHA")
    parser.add_argument("--before-sha", default="", help="Push before SHA")
    parser.add_argument("--head-sha", default="", help="PR head SHA or push SHA")
    parser.add_argument("--pr-user", default="", help="PR author login")
    parser.add_argument("--head-repo", default="", help="PR head repository full_name")
    parser.add_argument("--repository", default="", help="Target repository full_name")
    parser.add_argument("--ref", default="", help="Push ref (expected refs/heads/main)")
    parser.add_argument(
        "--github-output",
        type=pathlib.Path,
        default=pathlib.Path(os.environ["GITHUB_OUTPUT"]) if os.environ.get("GITHUB_OUTPUT") else None,
        help="Path to GITHUB_OUTPUT file",
    )
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    if args.event_name == "pull_request":
        return run_pull_request_guard(
            repo_dir=args.repo_dir.resolve(),
            base_sha=args.base_sha,
            head_sha=args.head_sha,
            pr_user=args.pr_user,
            head_repo=args.head_repo,
            repository=args.repository,
            github_output=args.github_output,
        )
    if args.event_name == "push":
        return run_push_guard(
            repo_dir=args.repo_dir.resolve(),
            ref=args.ref,
            before_sha=args.before_sha,
            head_sha=args.head_sha,
            github_output=args.github_output,
        )

    parser.error("--event-name is required unless --self-test is passed")
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
