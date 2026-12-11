# VwVfG § 49 — Widerruf eines rechtmäßigen Verwaltungsaktes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 49, 130609, 133960, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ein rechtmäßiger nicht begünstigender Verwaltungsakt kann, auch nachdem er unanfechtbar geworden ist, ganz oder teilweise mit Wirkung für die Zukunft widerrufen werden, außer wenn ein Verwaltungsakt gleichen Inhalts erneut erlassen werden müsste oder aus anderen Gründen ein Widerruf unzulässig ist.</P><P>(2) Ein rechtmäßiger begünstigender Verwaltungsakt darf, auch nachdem er unanfechtbar geworden ist, ganz oder teilweise mit Wirkung für die Zukunft nur widerrufen werden, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn der Widerruf durch Rechtsvorschrift zugelassen oder im Verwaltungsakt vorbehalten ist;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn mit dem Verwaltungsakt eine Auflage verbunden ist und der Begünstigte diese nicht oder nicht innerhalb einer ihm gesetzten Frist erfüllt hat;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">wenn die Behörde auf Grund nachträglich eingetretener Tatsachen berechtigt wäre, den Verwaltungsakt nicht zu erlassen, und wenn ohne den Widerruf das öffentliche Interesse gefährdet würde;</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">wenn die Behörde auf Grund einer geänderten Rechtsvorschrift berechtigt wäre, den Verwaltungsakt nicht zu erlassen, soweit der Begünstigte von der Vergünstigung noch keinen Gebrauch gemacht oder auf Grund des Verwaltungsaktes noch keine Leistungen empfangen hat, und wenn ohne den Widerruf das öffentliche Interesse gefährdet würde;</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">um schwere Nachteile für das Gemeinwohl zu verhüten oder zu beseitigen.</LA></DD> </DL>§ 48 Abs. 4 gilt entsprechend.</P><P>(3) Ein rechtmäßiger Verwaltungsakt, der eine einmalige oder laufende Geldleistung oder teilbare Sachleistung zur Erfüllung eines bestimmten Zwecks gewährt oder hierfür Voraussetzung ist, kann, auch nachdem er unanfechtbar geworden ist, ganz oder teilweise auch mit Wirkung für die Vergangenheit widerrufen werden, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn die Leistung nicht, nicht alsbald nach der Erbringung oder nicht mehr für den in dem Verwaltungsakt bestimmten Zweck verwendet wird;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn mit dem Verwaltungsakt eine Auflage verbunden ist und der Begünstigte diese nicht oder nicht innerhalb einer ihm gesetzten Frist erfüllt hat.</LA></DD> </DL>§ 48 Abs. 4 gilt entsprechend.</P><P>(4) Der widerrufene Verwaltungsakt wird mit dem Wirksamwerden des Widerrufs unwirksam, wenn die Behörde keinen anderen Zeitpunkt bestimmt.</P><P>(5) Über den Widerruf entscheidet nach Unanfechtbarkeit des Verwaltungsaktes die nach § 3 zuständige Behörde; dies gilt auch dann, wenn der zu widerrufende Verwaltungsakt von einer anderen Behörde erlassen worden ist.</P><P>(6) Wird ein begünstigender Verwaltungsakt in den Fällen des Absatzes 2 Nr. 3 bis 5 widerrufen, so hat die Behörde den Betroffenen auf Antrag für den Vermögensnachteil zu entschädigen, den dieser dadurch erleidet, dass er auf den Bestand des Verwaltungsaktes vertraut hat, soweit sein Vertrauen schutzwürdig ist. § 48 Abs. 3 Satz 3 bis 5 gilt entsprechend. Für Streitigkeiten über die Entschädigung ist der ordentliche Rechtsweg gegeben.</P></Content>
```

## Modelled subsection

Modelled: **§ 49 Abs. 1 VwVfG** (rechtmäßiger nicht begünstigender Verwaltungsakt). Abs. 2 (begünstigender Verwaltungsakt, Nr. 1 bis 5), Abs. 3 (Geldleistungen), Abs. 4 (Unwirksamkeit), Abs. 5 (Zuständigkeit) und Abs. 6 (Entschädigung) sind out of scope of this cluster. No text of § 48 is modelled.

## Tatbestand → elements

| Element id | Statutory words (Abs. 1, verbatim from the slice) | Role |
|---|---|---|
| `rechtmaessig_nicht_beguenstigend` | "Ein rechtmäßiger nicht begünstigender Verwaltungsakt" | trigger: norm engaged |
| `erneut_erlass_erforderlich` | "außer wenn ein Verwaltungsakt gleichen Inhalts erneut erlassen werden müsste" | exception 1, enters `holds` as `not` |
| `anderen_gruenden_unzulaessig` | "oder aus anderen Gründen ein Widerruf unzulässig ist" | exception 2, enters `holds` as `not` |

All three elements are BOOL. The slice states no number, so no integer element is used.

## Verdict rule

- **Silent:** `rechtmaessig_nicht_beguenstigend` is false (the norm is not engaged).
- **Holds:** the trigger is true, and `erneut_erlass_erforderlich` is false and `anderen_gruenden_unzulaessig` is false.
- **Negated:** the trigger is true, and at least one exception is true.

The consequence "kann ... widerrufen werden" is not an element. `Holds` already means that it applies.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (one flip of `erneut_erlass_erforderlich` turns Holds into Negated), and `holds_requires_all_elements`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

Mirror cases: `tests/mirror_cases.json` holds six vectors. These are the Holds vector, one isolated flip per element from it (trigger flip gives Silent, each exception flip gives Negated), a both-exceptions Negated case, and a Silent case with both exception flags set.

## Opposing seats

- `seats/behoerde.json`: the revoking authority.
- `seats/betroffene_person.json`: the affected person (Adressat).

Each seat asks one question per element, and the exception questions cover both alternatives ("erneut erlassen werden müsste" and "aus anderen Gründen ... unzulässig").

## Scope and open points

- Abs. 1 only. The `§ 48 Abs. 4` cross-reference and the other Absätze are not modelled.
- Whether a re-issued act would have the "same content" is a fact question for the seat; the cluster takes it as a Boolean input and does not decide it.
- No Streitstand entry is recorded: `registers/forks.json` is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
