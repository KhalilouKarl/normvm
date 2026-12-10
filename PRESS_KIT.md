# NormVM Press Kit & Media Briefing (`DE` / `EN`)
### *Das Betriebssystem der Republik* — Whole-Corpus Verification & Forensic Audit of German Federal Law

- **Live Interactive Showcase:** [https://khaliloukarl.github.io/normvm/](https://khaliloukarl.github.io/normvm/)
- **Open-Source Repository:** [https://github.com/KhalilouKarl/normvm](https://github.com/KhalilouKarl/normvm)
- **Founder & Media Contact:** **Khalil Ounzarni** (Frankfurt am Main) — [https://www.linkedin.com/in/khalil-ounzarni/](https://www.linkedin.com/in/khalil-ounzarni/)

> **Mandatory Legal Disclosure (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is an open-source **research artifact** (*Forschungsartefakt*) for deterministic formal verification and whole-corpus statutory analysis. It provides **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice**), constitutes neither legal services under `§ 2 RDG` nor tax counseling under `§§ 2, 5 StBerG`, creates no privileged attorney-client confidentiality under `§ 203 StGB`, and never replaces qualified *Rechtsanwälte*, *Notare*, *Steuerberater*, or *Insolvenzverwalter*.

---

## 1. Executive Summary (`EN` / `DE`)

### English Summary
**NormVM** compiles and audits the entire active German federal statutory corpus—**`6,153` federal statutes, `102,333` active norms, `130,448` `<norm>` nodes, `20,515,364` words, `304,929` cross-references, `6,934` inter-statute dependencies, and a `148`-statute strongly connected component**—pinned cryptographically to `QuantLaw/gesetze-im-internet@72ad895b8df33128a010d7944a254a636f4a2320`.

Naive numeric and calendar modeling covers only **`10.19%`** (`10,428` active norms; `11.98%` including penumbra). NormVM's stratified **deontic + precedent** kernel lifts the verifiable frontier to **`71.13%` (`72,792` active norms)** while explicitly abstaining on the remaining **`28.87%` (`29,541` norms)** reserved for judicial discretion and constitutional balancing. High-stakes corporate, insolvency, tax, transformation, and deadline rules across **`8` Depth-4 closed-loop codes** (`InsO`, `GmbHG`, `StGB`, `AO 1977`, `BGB`, `HGB`, `UmwG`, `AktG`), **`8` Depth-3 fiscal/social codes**, and **`16` state holiday statutes** are proved in **Lean 4** (`19` `.lean` files, `19,784` LOC, `352` public theorems/lemmas, `414` total statements, `0 sorry`, `0 Float`, `0 native_decide`) and execute in `#![no_std]` Rust and client-side WebAssembly (`connect-src 'none'`).

### Kurzfassung für Redaktionen (`DE`)
**NormVM** (*Das Betriebssystem der Republik*) vermisst erstmals den gesamten XML-Bestand aller **`6.153` deutschen Bundesgesetze** (`102.333` aktive Normen, `20.515.364` Wörter, `304.929` Querverweise, `6.934` Gesetzesabhängigkeiten, `148`-Gesetze-Zykluskomponente) und hebt die formalisierbare Grenze des Bundesrechts von **`10,19 %`** (reine Arithmetik/Fristen) auf **`71,13 %` (`72.792` Normen)** an — bei bewusstem Verzicht (*Abstention*) auf **`28,87 %` (`29.541` Abwägungs- und Generalklauseln)**. Zentrale Normkomplexe aus Insolvenz-, Straf-, Steuer-, Gesellschafts-, Umwandlungs- und Erbschaftsteuerrecht sind mathematisch in **Lean 4** (`19` Module, `19.784` Zeilen, `352` öffentliche Theoreme, `0 sorry`, `0 Float`, `0 native_decide`) bewiesen und laufen ohne Serverübertragung direkt im Browser (`Content-Security-Policy: connect-src 'none'`).

---

## 2. Verified Corpus & Discovery Fact Sheet

### Whole-Corpus Snapshot (`QuantLaw/gesetze-im-internet@72ad895b8df3`)
- **Scale:** `6,153` federal statutes (`2,992` *Verordnungen* vs. `2,342` *Gesetze*, `819` *sonstige*), `102,333` active norms (`130,448` `<norm>` nodes), `20,515,364` words, `304,929` citations, `6,934` inter-statute dependency edges (`36,867` weighted links), `148`-statute SCC.
- **Frontier:** `10.19%` arithmetic/calendar ceiling (`10,428` norms) → **`71.13%` (`72,792` norms)** (`10.19%` arithmetic/calendar + `58.54%` structured deontic/procedural `59,907` norms + `2.40%` precedent-bounded penumbra `2,457` norms), with explicit abstention on `28.87%` (`29,541` discretionary norms).
- **Lean 4 Kernel:** `19` files in `lean/NormVM/` (`19,784` LOC), `352` public theorems/lemmas (`414` total incl. private), `0 sorry`, `0 Float`, `0 native_decide`, `0 axiom`, `0 admit`, `177` typed statute-scoped morphisms.
- **Constitutional & Court Footprint:** `201` *Grundgesetz* ring articles/entries (`136` untouched since 1949, `65` amended; `Art. 1` and `Art. 20` sealed by `Art. 79 Abs. 3`), plus `241` *BVerfG* norm annotations across `102` federal statutes.

### Headline Empirical Findings
1. **Fax vs. AI in German Federal Law:** Exact word-boundary audit finds **`49` active statutes** matching `\bTelefax\b`, **`152`** requiring `Schriftform`, and **`13`** mentioning `Telegramm` vs. only **`12`** mentioning `Künstliche Intelligenz` — while **`32`** active statutes still mention `Reichsmark` (`1` contains `Fräulein`).
2. **Active D-Mark Ghosts (`365` non-historical occurrences):** `165` post-2001 and `200` unamended pre-euro DM residues remain in federal XMLs: `SachenR-DV § 12` still prices `1 US-Dollar = 1.70 Deutsche Mark`, `BMinG § 11` retains `24,000 DM` chancellor / `7,200 DM` ministerial expense caps, and `ÜZV § 2` retains `5.11 EUR` (`10 DM`) conversions.
3. **Broken Internal Citations (`519` audited defects) & `-15.10 pp` Noise Reduction:** Raw-XML cross-checking cuts audit false positives by **`-15.10 pp`** (`48/97 → 62/96` precision) while proving live drafting bugs (`348` missing target norms + `171` citations to repealed norms): `GwG § 55 Abs. 3b → § 50c` (non-existent), `BörsG § 50 Abs. 2 Nr. 22 → § 26e` (repealed), and the sole corpus-wide definitional cycle `InvZulG 1991 § 3 ↔ § 5(2), § 5(3)`.
4. **Zombie Sunset Clauses (`57`) & Ghost Code (`40` statutes):** `57` active provisions remain unrepealed years past statutory expiry (`InVorG § 27` `1998-12-31`; `SchuldRAnpG §§ 23, 38, 49, 52` `1999–2000`), while **`40` verified Ghost Code statutes** (`778,767` words, led by `StrlSchV 2018` at `71,128` words) have zero incoming or outgoing citations.
5. **Readability Extremes (*Wiener Sachtextformel*):** Across `191` notable statutes, readability spans `4.00` (`PfändfreiGrBek 2024`) to `15.38` (`MedienKfmAusbV`), while `EStG` (`13.02`) contains a **`370`-word single sentence** in `EStG § 39b`.
6. **Day-22 Corporate Insolvency Catch-22 (`InsO § 15b × StGB § 266a × AO § 69`):** *SanInsFoG* (`InsO § 15b(8)`) shields personal tax liability (`AO § 69`) while leaving criminal social-security withholding (`StGB § 266a`) exposed. From Day 22 onward, paying triggers civil mass-reimbursement liability and non-paying risks prison (`32/32` contested corners). Exact minimal-cost cure across all `32/32` corners: `€6,000` (Day 10) / `€8,000` (Day 22 adding `§ 15b(2) S. 3` provisional-administrator consent).
7. **`+1 Cent` Illiquidity Cliff (`InsO § 17`):** Against `€100,000.00` due liabilities, `€90,000.01` cash = `9.9999%` (`32/32` safe). Removing **`1 Cent`** (`€90,000.00` = `10.0000%`, `>21` days) flips immediately into `24/32` double-bind corners.
8. **Federalism Regional Divergence (`BGB § 193` × `16` States):** A deadline landing on *Fronleichnam* (`2026-06-04`) shifts `+1` day in Bavaria (`BayFTG`) and `5` other observing states while Berlin (`DE-BE`) expires unshifted; *Buß- und Bettag* (`2026-11-18`) shifts only in Saxony (`DE-SN`).
9. **M&A Agency & Voting Traps (`GmbHG § 37`, `HGB § 49(2)`, `GmbHG § 47(4)`):** Unauthorized managing-director sign-offs bind externally (`32/32`) while triggering internal liability under `GmbHG § 37(2)` vs. `§§ 37(1), 43(2)` (contrasting with external voidness under `HGB § 49(2)`), while `GmbHG § 47(4)` subtracts conflicted shares from both numerator and denominator (`7,500 bps` = `75.00%` cliff).
10. **`+€4,050,030` Inheritance Tax Jump (`ErbStG § 13c` / *Karlsruhe-2027*):** Crossing `€89,999,999 → €90,000,000` (`+€1`) drops *Optionsverschonung* from `15%` to `0%`, jumping tax by **`+€4,050,030`**, modeled alongside `4` post-`BVerfG 1 BvR 804/22` reform scenarios.
11. **`-€99.64` Household Transfer Cliff (`BKGG § 6a`):** Earning `+€1` gross (`€2,007 → €2,008`/mo for a couple with 1 child) reduces net household income from `€2,750.00` to `€2,650.36` (`-€99.64`, `10,064%` marginal rate).
12. **`-€2.20M` Startup VC Waterfall Paradox:** Discrete `2.0x` VSOP hurdles cut founder/common exit proceeds by **`-€2,200,000`** (`€32.80M → €30.60M`) as exit valuation rises from `€41M` to `€45M`, solved in `< 25 µs` in `#![no_std]` Rust/WASM.

---

## 3. Tailored Story Hooks by Editorial Beat

- ***FAZ* & *Handelsblatt* (Business, Tax & Corporate Governance):**
  - How `+€1` under `ErbStG § 13c` creates a **`+€4,050,030`** inheritance tax cliff ahead of Karlsruhe (`BVerfG 1 BvR 804/22`), why `+€1` gross triggers a **`-€99.64`** family income loss (`BKGG § 6a`), why VC exit growth from `€41M` to `€45M` can cost founders **`-€2.20M`**, and why `365` D-Mark values—including `24,000 DM` ministerial allowances (`BMinG § 11`) and `1.70 DM/USD` (`SachenR-DV § 12`)—remain legally active.
- ***Der Spiegel* (*Das Betriebssystem der Republik*):**
  - An X-ray of Germany's statutory codebase: **`49` active `Telefax` laws** and **`13` `Telegramm` rules** vs. **`12` `Künstliche Intelligenz`** mentions, **`32` `Reichsmark` leftovers**, **`2,992` executive *Verordnungen* outnumbering `2,342` parliamentary *Gesetze***, **`57` expired sunset laws from the 1990s**, **`40` orphaned Ghost Code statutes (`778,767` words)**, and **`136` untouched *Grundgesetz* articles** locked behind `Art. 79 Abs. 3`.
- ***Heise* & *c't* (Software Engineering, GovTech & Formal Methods):**
  - Why naive arithmetic only formalizes `10.19%` of German statutes while deontic-precedent compilation reaches **`71.13%`** (with honest `28.87%` abstention); how `19` Lean 4 files (`352` theorems, `0 sorry`, `0 Float`) and `#![no_std]` Rust/WASM run zero-telemetry statutory verification inside a static browser page (`https://khaliloukarl.github.io/normvm/`); and how XML graph analysis catches **`519` dangling cross-references** (`GwG § 55(3b) → § 50c`).
- ***LTO* & *NJW* (Legal Practice, Insolvency & Constitutional Law):**
  - The *SanInsFoG* Day-22 collision (`InsO § 15b × StGB § 266a × AO § 69`) across all `32/32` contested doctrinal corners, the `+1 Cent` `InsO § 17` boundary, `BGB § 193` regional holiday traps (`DE-BY` vs. `DE-BE` on *Fronleichnam* `2026-06-04`), Hohfeldian `GmbHG § 37(2)` *valid-yet-forbidden* corporate agency vs. `HGB § 49(2)`, dual *Stimmverbot* (`GmbHG § 47(4)`), and `241` *BVerfG* annotations across `102` statutes.
- ***Hacker News* (Systems & Formal Verification):**
  - Compiling a G7 country's entire federal statutory corpus (`6,153` statutes, `20.5M` words, `304,929` citations, `148`-statute SCC) with zero floats, a `370`-word sentence in `EStG § 39b`, deterministic Lean 4 ↔ Rust/WASM differential checks, and one-command local verification (`bash scripts/verify_public.sh`).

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
- **Licensing:** Smart Open-Core — [`AGPL-3.0-or-later`](LICENSE) · [`Apache-2.0` PCC Spec](LICENSE-APACHE-PCC) · [Commercial License](COMMERCIAL_LICENSE.md)
