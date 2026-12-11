# VwVfG § 45 — Heilung von Verfahrens- und Formfehlern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 45, 123662, 125185, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Eine Verletzung von Verfahrens- oder Formvorschriften, die nicht den Verwaltungsakt nach § 44 nichtig macht, ist unbeachtlich, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der für den Erlass des Verwaltungsaktes erforderliche Antrag nachträglich gestellt wird;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die erforderliche Begründung nachträglich gegeben wird;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die erforderliche Anhörung eines Beteiligten nachgeholt wird;</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">der Beschluss eines Ausschusses, dessen Mitwirkung für den Erlass des Verwaltungsaktes erforderlich ist, nachträglich gefasst wird;</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">die erforderliche Mitwirkung einer anderen Behörde nachgeholt wird.</LA></DD> </DL> </P><P>(2) Handlungen nach Absatz 1 können bis zum Abschluss der letzten Tatsacheninstanz eines verwaltungsgerichtlichen Verfahrens nachgeholt werden.</P><P>(3) Fehlt einem Verwaltungsakt die erforderliche Begründung oder ist die erforderliche Anhörung eines Beteiligten vor Erlass des Verwaltungsaktes unterblieben und ist dadurch die rechtzeitige Anfechtung des Verwaltungsaktes versäumt worden, so gilt die Versäumung der Rechtsbehelfsfrist als nicht verschuldet. Das für die Wiedereinsetzungsfrist nach § 32 Abs. 2 maßgebende Ereignis tritt im Zeitpunkt der Nachholung der unterlassenen Verfahrenshandlung ein.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 45 Abs. 1** (Verletzung von Verfahrens- oder Formvorschriften, die nicht nach § 44 nichtig macht, wird unbeachtlich, wenn eine der Handlungen Nr. 1 bis 5 nachgeholt wird). Abs. 2 (Nachholung bis zum Abschluss der letzten Tatsacheninstanz) und Abs. 3 (Wiedereinsetzung bei versäumter Anfechtungsfrist) sind out of scope and not modelled.

| Element id | Kind | Statutory words in Abs. 1 |
|---|---|---|
| `procedural_defect` (trigger) | BOOL | „Eine Verletzung von Verfahrens- oder Formvorschriften“ |
| `not_nullity_s44` | BOOL | „die nicht den Verwaltungsakt nach § 44 nichtig macht“ |
| `curative_act` | BOOL | „wenn … (1.) der … Antrag nachträglich gestellt wird; (2.) die erforderliche Begründung nachträglich gegeben wird; (3.) die erforderliche Anhörung eines Beteiligten nachgeholt wird; (4.) der Beschluss eines Ausschusses … nachträglich gefasst wird; (5.) die erforderliche Mitwirkung einer anderen Behörde nachgeholt wird“ |

The three elements are conditions only. The consequence („ist unbeachtlich“) is not an input; `Holds` already means that the consequence applies.

`curative_act` is one element that stands for the five alternatives Nr. 1 to 5. The seat questions in `seats/behoerde.json` and `seats/adressat.json` cover all five alternatives.

## Verdict rule

- **`Holds`:** `procedural_defect` and `not_nullity_s44` and `curative_act` all hold.
- **`Negated`:** `procedural_defect` holds, but `not_nullity_s44` or `curative_act` fails.
- **`Silent`:** `procedural_defect` fails. No defect is present, so § 45 Abs. 1 is not engaged.

The manifest encodes this as `trigger = procedural_defect` and `holds = all(procedural_defect, not_nullity_s44, curative_act)`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the same defect, not void under § 44, with and without a curative act (`Holds` versus `Negated`).
- `holds_requires_all_elements` and `silent_requires_no_defect` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six distinct input vectors: one `Holds`, one `Silent` (no defect), and `Negated` vectors for each of the isolated flips (`not_nullity_s44` false, `curative_act` false) and for the uncured base case.

## Scope and limits

- Only § 45 Abs. 1 is modelled. The integer thresholds of the statute are not used, because the slice states no numbers that bear on the verdict.
- The § 44 nullity test is taken as a Boolean input (`not_nullity_s44`). This cluster does not decide when a defect makes an act void.
- The seat questions are paraphrases for the parties. They are not statutory text.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
