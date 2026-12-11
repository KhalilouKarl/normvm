# StGB § 224 — Gefährliche Körperverletzung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 224, 587010, 587867, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Wer die Körperverletzung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">durch Beibringung von Gift oder anderen gesundheitsschädlichen Stoffen,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">mittels einer Waffe oder eines anderen gefährlichen Werkzeugs,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">mittels eines hinterlistigen Überfalls,</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">mit einem anderen Beteiligten gemeinschaftlich oder</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">mittels einer das Leben gefährdenden Behandlung</LA></DD> </DL>begeht, wird mit Freiheitsstrafe von sechs Monaten bis zu zehn Jahren, in minder schweren Fällen mit Freiheitsstrafe von drei Monaten bis zu fünf Jahren bestraft.</P><P>(2) Der Versuch ist strafbar.</P></Content>
```

## Tatbestand → elements

This cluster models **Abs. 1** only. Abs. 2 (Versuch, "Der Versuch ist strafbar.") is out of scope. The penalty sentence of Abs. 1 (Freiheitsstrafe, minder schwere Fälle) is a legal consequence and is out of scope as well, so no element encodes it.

The Körperverletzung itself is taken as a Boolean fact (trigger). The slice does not define it, and this cluster does not model § 223.

| Element id | Statutory words (slice) | Role |
|---|---|---|
| `koerperverletzung_begangen` | "Wer die Körperverletzung … begeht" | trigger |
| `mittel_gift` | "durch Beibringung von Gift oder anderen gesundheitsschädlichen Stoffen" (Nr. 1) | alternative |
| `mittel_waffe` | "mittels einer Waffe oder eines anderen gefährlichen Werkzeugs" (Nr. 2) | alternative |
| `mittel_hinterlist` | "mittels eines hinterlistigen Überfalls" (Nr. 3) | alternative |
| `gemeinschaftlich` | "mit einem anderen Beteiligten gemeinschaftlich" (Nr. 4) | alternative |
| `mittel_lebensgefaehrdend` | "mittels einer das Leben gefährdenden Behandlung" (Nr. 5) | alternative |

The five alternatives are joined by "oder" in the slice and are modelled as `any`.

## Verdict rule

- **`Silent`:** `koerperverletzung_begangen` is false. § 224 is not engaged.
- **`Holds`:** `koerperverletzung_begangen` is true and at least one of Nr. 1 to Nr. 5 is true.
- **`Negated`:** `koerperverletzung_begangen` is true and none of Nr. 1 to Nr. 5 is true.

The manifest encodes this as `trigger = koerperverletzung_begangen` and `holds = all[koerperverletzung_begangen, any[Nr. 1 … Nr. 5]]`.

## Witnesses

`core.lean`:
- `silent_witness`: trigger absent.
- `negated_witness`: trigger present, no qualifying means.
- `holds_witness`: trigger present, Nr. 1 (poison).
- `boundary_witness`: `factsGift` (Holds) and `factsGiftOff` (Negated) differ only in Nr. 1.
- `holds_requires_trigger_and_means` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Scope limits

- Abs. 2 (Versuch) and the penalty sentence of Abs. 1 are not modelled.
- Only the trigger and the five listed means of Abs. 1 are inputs. Other elements of the offence and of the penalty range are not inputs.
- The verdict does not decide whether a particular act satisfies a means. Each means is a Boolean input.

## Opposing seats

`seats/staatsanwaltschaft.json` (prosecuting authority) and `seats/beschuldigte_person.json` (accused person) map the same six core fields. Each statutory alternative (Nr. 1 to Nr. 5) has its own seat question.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
