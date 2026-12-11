# NormVM Media & Technical Briefing (`DE` / `EN`)
### Whole-Corpus Empirical Audit & Formal Verification of German Federal Law

- **Live Articles (`EN` / `DE`):** [https://khaliloukarl.github.io/normvm/](https://khaliloukarl.github.io/normvm/) · [https://khaliloukarl.github.io/normvm/de/](https://khaliloukarl.github.io/normvm/de/)
- **Open-Source Repository:** [https://github.com/KhalilouKarl/normvm](https://github.com/KhalilouKarl/normvm)
- **Author & Media Contact:** **Khalil Ounzarni** (Frankfurt am Main) — [https://www.linkedin.com/in/khalil-ounzarni/](https://www.linkedin.com/in/khalil-ounzarni/)

> **Mandatory Legal Disclosure (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is an open-source **research artifact** (*Forschungsartefakt*) for deterministic formal verification and whole-corpus statutory analysis. It provides **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice**), constitutes neither legal services under `§ 2 RDG` nor tax counseling under `§§ 2, 5 StBerG`, creates no privileged attorney-client confidentiality under `§ 203 StGB`, and never replaces qualified *Rechtsanwälte*, *Notare*, *Steuerberater*, or *Insolvenzverwalter*.

---

## 1. Executive Summary (`EN` / `DE`)

### English Summary
**NormVM** audits the XML graph of all **`6,153` active German federal statutes** (`102,333` active norms, `130,448` `<norm>` nodes, `20,515,364` words, `304,929` cross-references, `6,934` inter-statute dependencies, and a `148`-statute strongly connected component) pinned cryptographically to `QuantLaw/gesetze-im-internet@72ad895b8df33128a010d7944a254a636f4a2320`.

Naive arithmetic covers only **`10.19%`** (`10,428` active norms). NormVM's structural classification identifies **`71.13%` (`72,792` active norms)** as formally modelable in principle while abstaining on **`28.87%` (`29,541` norms)** reserved for judicial discretion. Within that formalizable frontier, **`33` federal statutes** (`187` proved norms), **`6 / 6` tracked EU acts** (`EuGH`, `GDPR`, `EU AI Act`, `DORA`, `CRR III`, Directives overlay), and **`16` state holiday acts** (`16 / 64` tracked state codes) currently carry machine-checked **Lean 4** proofs (`37` `.lean` files overall across `lean/NormVM/` and `clusters/`, `29,777` LOC, `597` public theorems/lemmas, `265` verified rules, `0 sorry`, `0 Float`, `0 native_decide`, `0 axiom`, `0 admit`), leaving **`6,120` federal statutes** openly tracked alongside a complete **990-finding defect ledger**.

### Kurzfassung für Redaktionen (`DE`)
**NormVM** untersucht den gesamten XML-Bestand aller **`6.153` deutschen Bundesgesetze** (`102.333` aktive Normen, `20.515.364` Wörter, `304.929` Querverweise, `6.934` Gesetzesabhängigkeiten) und unterscheidet dabei strikt zwischen struktureller Formalisierbarkeit (**`71,13 %`** gegenüber **`10,19 %`** reiner Arithmetik — bei bewusstem Verzicht auf **`28,87 %`** richterliche Abwägung) und tatsächlichen Beweisen: Bislang sind **`33` von `6.153` Kerngesetzen** (`187` bewiesene Normen, `597` öffentliche Theoreme in **Lean 4** über `29.777` Zeilen insgesamt — davon `29.533` Zeilen in `lean/NormVM/`, `265` verifizierte Regeln, `0 sorry`, `0 Float`), **`6 / 6` EU-Rechtsakte** sowie alle `16` Landesfeiertagsgesetze verifiziert; **`6.120` Gesetze** bleiben offen dokumentiert, ergänzt um ein vollständiges Register aller **`990` gefundenen Defekte, D-Mark-Reste und Kollisionen**.

---

## 2. Verified Corpus & Discovery Fact Sheet

### Whole-Corpus Snapshot (`QuantLaw/gesetze-im-internet@72ad895b8df3`)
- **Scale:** `6,153` federal statutes (`2,992` *Verordnungen* vs. `2,342` *Gesetze*, `819` *sonstige*), `102,333` active norms (`130,448` `<norm>` nodes), `20,515,364` words, `304,929` citations, `6,934` inter-statute dependency edges (`36,867` weighted links), `148`-statute SCC.
- **Progress View:** `33 / 6,153` federal statutes verified across `187` proved norms in Lean 4 (`6,120` federal statutes open); `6 / 6` tracked EU acts proved; `16 / 16` *Bundesländer* holiday calendars (`16 / 64` tracked state codes) verified; `10.19%` arithmetic ceiling vs. `71.13%` (`72,792` norms) structural frontier, with explicit `28.87%` abstention.
- **Lean 4 Kernel:** `31` files in `lean/NormVM/` (`29,533` LOC, `585` public theorems/lemmas) and `37` `.lean` files overall including `clusters/` (`29,777` LOC, `597` public theorems/lemmas), `0 sorry`, `0 Float`, `0 native_decide`, `0 axiom`, `0 admit`, `265` verified rules.
- **Constitutional & Court Footprint:** `201` *Grundgesetz* entries against the post-`1976-12-14` XML baseline (`103` original articles unchanged in post-1976 XML, `41` amended, `54` inserted post-1949, `3` repealed: `Art. 49`, `Art. 59a`, `Art. 142a`; `Art. 1` and `Art. 20` sealed by `Art. 79 Abs. 3`), plus `241` *BVerfG* norm annotations across `102` federal statutes.

### Headline Empirical Findings
1. **Fax vs. AI in German Federal Law:** Exact word-boundary audit finds **`49` active statutes** matching `\bTelefax\b`, **`152`** requiring `Schriftform`, and **`13`** mentioning `Telegramm` vs. only **`12`** mentioning `Künstliche Intelligenz` — while **`32`** active statutes still mention `Reichsmark` (`1` contains `Fräulein`).
2. **Active D-Mark Ghosts (`365` non-historical occurrences):** `165` post-2001 and `200` unamended pre-euro DM residues remain in federal XMLs: `SachenR-DV § 12` still prices `1 US-Dollar = 1.70 Deutsche Mark`, `BMinG § 11` retains `24,000 DM` chancellor / `7,200 DM` ministerial expense caps, and `ÜZV § 2` retains `5.11 EUR` (`10 DM`) conversions.
3. **Broken Internal Citations (`519` audited defects) & `15.10 pp` Noise Reduction:** Raw-XML cross-checking cuts audit false positives by **`15.10 pp`** (`48/97 → 62/96` precision) while proving live drafting bugs (`348` missing target norms + `171` citations to repealed norms): `GwG § 55 Abs. 3b → § 50c` (non-existent), `BörsG § 50 Abs. 2 Nr. 22 → § 26e` (repealed), and the sole corpus-wide definitional cycle `InvZulG 1991 § 3 ↔ § 5(2), § 5(3)`.
4. **Past-Date Clauses (`57`) & Unreferenced Leaf Ordinances (`40` statutes):** `57` active provisions remain unrepealed years past statutory cutoffs (`50` obsolete sunsets + `7` reunification cutoffs, e.g., `InVorG § 27` `1998-12-31`, `SchuldRAnpG §§ 23, 38, 49, 52` `1999–2000`), while **`40` unreferenced leaf ordinances** totaling **`342,930` words** (led by `BStrMKnotV 2018` at `21,562` words, `MTAPrV`, and `BEGDV 3`, after filtering delegated valuation/technical decrees such as `StrlSchV 2018`, `MietNEinV`, and `BodSchTZDV`) carry zero incoming citations or title matches.
5. **Readability Extremes (*Wiener Sachtextformel*):** Across `191` notable statutes, readability spans `4.00` (`PfändfreiGrBek 2024`) to `15.38` (`MedienKfmAusbV`), while `EStG` (`13.02`) contains a **`370`-word single sentence** in `EStG § 39b`.
6. **Day-22 Corporate Insolvency Catch-22 (`InsO § 15b × StGB § 266a × AO § 69`):** *SanInsFoG* (`InsO § 15b(8)`) shields personal tax liability (`AO § 69`) while leaving criminal social-security withholding (`StGB § 266a`) exposed. From Day 22 onward, paying triggers civil mass-reimbursement liability and non-paying risks prison (`32/32` contested corners). Exact minimal-cost cure across all `32/32` corners: `€6,000` (Day 10) / `€8,000` (Day 22 adding `§ 15b(2) S. 3` provisional-administrator consent).
7. **`+1 Cent` Illiquidity Cliff (`InsO § 17`):** Against `€100,000.00` due liabilities, `€90,000.01` cash = `9.9999%` (`32/32` safe). Removing **`1 Cent`** (`€90,000.00` = `10.0000%`, `>21` days) flips immediately into `24/32` double-bind corners.
8. **Federalism Regional Divergence (`BGB § 193` × `16` States):** A deadline landing on *Fronleichnam* (`2026-06-04`) shifts `+1` day in Bavaria (`BayFTG`) and `5` other observing states while Berlin (`DE-BE`) expires unshifted; *Buß- und Bettag* (`2026-11-18`) shifts only in Saxony (`DE-SN`).
9. **M&A Agency & Voting Traps (`GmbHG § 37`, `HGB § 49(2)`, `GmbHG § 47(4)`):** Unauthorized managing-director sign-offs bind externally (`32/32`) while triggering internal liability under `GmbHG § 37(2)` vs. `§§ 37(1), 43(2)` (contrasting with external voidness under `HGB § 49(2)`), while `GmbHG § 47(4)` subtracts conflicted shares from both numerator and denominator (`7,500 bps` = `75.00%` cliff).
10. **`+€4,050,030` Inheritance Tax Jump (`ErbStG § 13c`):** Crossing `€89,999,999 → €90,000,000` (`+€1`) drops *Optionsverschonung* from `15%` to `0%`, jumping tax by **`+€4,050,030`**, modeled alongside `4` post-`BVerfG 1 BvR 804/22` reform scenarios.
11. **`-€99.64` Household Transfer Cliff (`BKGG § 6a`):** Earning `+€1` gross (`€2,007 → €2,008`/mo for a couple with 1 child) reduces net household income from `€2,750.00` to `€2,650.36` (`-€99.64`, `10,064%` marginal rate).
12. **`-€2.20M` Startup VC Waterfall Paradox:** Discrete `2.0x` VSOP hurdles cut founder/common exit proceeds by **`-€2,200,000`** (`€32.80M → €30.60M`) as exit valuation rises from `€41M` to `€45M`, solved in `< 25 µs` in `#![no_std]` Rust/WASM.

---

## 3. Tailored Story Hooks by Editorial Beat

- ***FAZ* & *Handelsblatt* (Business, Tax & Corporate Governance):**
  - How `+€1` under `ErbStG § 13c` creates a **`+€4,050,030`** inheritance tax cliff ahead of Karlsruhe (`BVerfG 1 BvR 804/22`), why `+€1` gross triggers a **`-€99.64`** family income loss (`BKGG § 6a`), why VC exit growth from `€41M` to `€45M` can cost founders **`-€2.20M`**, and why `365` D-Mark values—including `24,000 DM` ministerial allowances (`BMinG § 11`) and `1.70 DM/USD` (`SachenR-DV § 12`)—remain legally active.
- ***Der Spiegel* & *DIE ZEIT* (Röntgenblick ins Bundesrecht):**
  - **`49` active `Telefax` laws** and **`13` `Telegramm` rules** vs. **`12` `Künstliche Intelligenz`** mentions, **`32` `Reichsmark` leftovers**, **`2,992` executive *Verordnungen* outnumbering `2,342` parliamentary *Gesetze***, **`57` past-date cutoff clauses (`50` obsolete sunsets + `7` reunification cutoffs)**, **`40` unreferenced leaf ordinances (`342,930` words)**, **`103` *Grundgesetz* articles unchanged since `1976-12-14`**, and an honest **Progress Ledger (`33 / 6,153` federal statutes + `6 / 6` EU acts proved)**.
- ***Heise* & *c't* (Software Engineering, GovTech & Formal Methods):**
  - Why naive arithmetic only formalizes `10.19%` of German statutes while deontic-precedent structure reaches **`71.13%`** (with honest `28.87%` abstention); how `37` Lean 4 files (`597` theorems, `29,777` LOC; `31` files / `585` theorems / `29,533` LOC in `lean/NormVM/`, `0 sorry`, `0 Float`) and `#![no_std]` Rust/WASM verify the first `33` federal laws client-side (`https://khaliloukarl.github.io/normvm/`); and how XML graph analysis catches **`519` dangling cross-references** (`GwG § 55(3b) → § 50c`).
- ***LTO* & *NJW* (Legal Practice, Insolvency & Constitutional Law):**
  - The *SanInsFoG* Day-22 collision (`InsO § 15b × StGB § 266a × AO § 69`) across all `32/32` contested doctrinal corners, the `+1 Cent` `InsO § 17` boundary, `BGB § 193` regional holiday traps (`DE-BY` vs. `DE-BE` on *Fronleichnam* `2026-06-04`), Hohfeldian `GmbHG § 37(2)` *valid-yet-forbidden* corporate agency vs. `HGB § 49(2)`, dual *Stimmverbot* (`GmbHG § 47(4)`), and `241` *BVerfG* annotations across `102` statutes.
- ***Hacker News* (Systems & Formal Verification):**
  - Empirical audit of a G7 federal statutory corpus (`6,153` statutes, `20.5M` words, `304,929` citations, `148`-statute SCC) paired with zero-float Lean 4 ↔ Rust/WASM formal verification (`33/6,153` federal statutes, `6/6` EU instruments, `597` Lean 4 theorems), `990` exposed bugs/relics, and one-command local verification (`bash scripts/verify_public.sh`).

---

## 4. Reproducibility & Media Contact

Journalists, researchers, and engineers can reproduce all public checks locally:

```bash
git clone https://github.com/KhalilouKarl/normvm.git
cd normvm
bash scripts/verify_public.sh
```

- **Contact:** **Khalil Ounzarni** (Frankfurt am Main)
- **LinkedIn:** [https://www.linkedin.com/in/khalil-ounzarni/](https://www.linkedin.com/in/khalil-ounzarni/)
- **Live Interactive Showcase:** [https://khaliloukarl.github.io/normvm/](https://khaliloukarl.github.io/normvm/)
- **Repository:** [https://github.com/KhalilouKarl/normvm](https://github.com/KhalilouKarl/normvm)
- **License:** Open Source & Public-Sector Native — Code under [`EUPL-1.2`](LICENSE) · Datasets & Showcase under [`CC-BY-4.0`](LICENSE-DATA) · [`NOTICE`](NOTICE) · [`CITATION.cff`](CITATION.cff) (mandatory attribution + network/SaaS reciprocity for public agencies, courts, academia, and commercial use)
