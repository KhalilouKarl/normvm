# NormCore — Protected Verification Kernel Contracts

`NormCore/` defines the maintainer-locked schema contracts, unit invariants, and legal safety rules shared by every atomic cluster in `clusters/<law>/<sinneinheit>/`.

## Locked Invariants (Maintainer-Reviewed via `CODEOWNERS`)

1. **Integer-Only Accounting & ISO-8601 Time:** Monetary amounts are strictly `i64` euro-cents (`EUR_CENTS`), ratios are basis points (`BPS`, 1/10,000), durations are integer `DAYS`, and dates are `YYYY-MM-DD` / integer `YYYYMMDD`. Floating-point types (`Float`, `f32`, `f64`) are prohibited.
2. **Three-Valued Kleene Deontic Verdicts (`StatutoryVerdict`):** Every formalized provision separates `Holds` (norm explicitly grants/requires), `Negated` (norm explicitly prohibits/bars liability), and `Silent` (statute is silent on the fact pattern), preventing scope laundering.
3. **Verbatim Official Statutory Texts Only (`§ 5 UrhG`):** Every cluster prose rule in `literate.norm.md` MUST cite pinned official XML via `@ref(law, norm, byte_start, byte_end, xml_sha256)` verified byte-for-byte by `scripts/srcrefs.py`. Do NOT paste secondary commentary or paywalled texts.
4. **Party-Neutral Kernel + Mirror Seats:** `core.lean` encodes neutral statutory law; party perspectives live strictly in `seats/<party>.json` and must agree bit-for-bit on all projected scenarios.
5. **Mandatory Research Boundary (`§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`):** NormVM is a scientific *research artifact* providing **no legal or tax advice** and establishing no confidentiality obligation under `§ 203 StGB`. Every generated seat calculator injects `NormCore/rdg_banner.json` automatically and runs offline without telemetry (`connect-src 'none'`).
