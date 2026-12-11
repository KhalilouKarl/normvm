# BauNVO § 3 — Reine Wohngebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 3, 17746, 18721, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Reine Wohngebiete dienen dem Wohnen.</P><P>(2) Zulässig sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Wohngebäude,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Anlagen zur Kinderbetreuung, die den Bedürfnissen der Bewohner des Gebiets dienen.</LA></DD></DL></P><P>(3) Ausnahmsweise können zugelassen werden <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Läden und nicht störende Handwerksbetriebe, die zur Deckung des täglichen Bedarfs für die Bewohner des Gebiets dienen, sowie kleine Betriebe des Beherbergungsgewerbes,</LA></DD><DT>2.</DT><DD Font="normal"><LA>sonstige Anlagen für soziale Zwecke sowie den Bedürfnissen der Bewohner des Gebiets dienende Anlagen für kirchliche, kulturelle, gesundheitliche und sportliche Zwecke.</LA></DD></DL></P><P>(4) Zu den nach Absatz 2 sowie den §§ 2, 4 bis 7 zulässigen Wohngebäuden gehören auch solche, die ganz oder teilweise der Betreuung und Pflege ihrer Bewohner dienen.</P></Content>
```

## Modelled subsection and scope

Modelled: **Absatz 2** (Zulässig sind Nr. 1 Wohngebäude und Nr. 2 Anlagen zur Kinderbetreuung), together with the area condition of **Absatz 1 Satz 1** (Reine Wohngebiete).
Out of scope: Absatz 3 (Ausnahmsweise zulässige Nutzungen, Nr. 1 and Nr. 2), Absatz 4 (Betreuung und Pflege als Teil zulässiger Wohngebäude), and the cross-references to §§ 2, 4 bis 7. The verdict here does not decide Ausnahmen under Absatz 3 or the Zulässigkeit under Absatz 4.

## Tatbestand → elements

| Element id | Statutory words (verbatim from the slice) | Kind | Role |
|---|---|---|---|
| `reine_wohngebiet` (E1) | "Reine Wohngebiete dienen dem Wohnen" (Abs. 1) | BOOL | trigger |
| `wohngebaeude` (E2) | "Wohngebäude," (Abs. 2 Nr. 1) | BOOL | holds, alternative A |
| `kinderbetreuung` (E3) | "Anlagen zur Kinderbetreuung," (Abs. 2 Nr. 2) | BOOL | holds, alternative B (with E4) |
| `dient_bewohnern` (E4) | "die den Bedürfnissen der Bewohner des Gebiets dienen" (Abs. 2 Nr. 2) | BOOL | holds, alternative B (with E3) |

All four elements are conditions. The legal consequence ("zulässig") is not an element; `Holds` already means that the consequence applies.

No element is an integer: the modelled subsection states no number, amount, period or rate.

## Verdict rule

- `trigger` = E1. If E1 is false, the verdict is **Silent** (§ 3 is not engaged).
- `holds` = E1 AND (E2 OR (E3 AND E4)). If this is true, the verdict is **Holds**.
- Otherwise (E1 true, `holds` false) the verdict is **Negated**.

## Verified witnesses

`core.lean`:
- `silent_witness`: outside a reines Wohngebiet.
- `negated_witness`: E1 true, E3 true, E4 false (child-care facility not serving the residents).
- `holds_witness`: E1 true, E2 true (Wohngebäude).
- `boundary_witness`: the same use flips from Holds to Silent when only E1 changes.
- `boundary_negated_to_holds`: the child-care route flips from Negated to Holds when only E4 changes.
- `holds_requires_reine_wohngebiet` and `silent_requires_outside` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/bauherr.json` (Bauherr, applicant) and `seats/bauaufsicht.json` (Bauaufsichtsbehörde, reviewing body) each map the four core fields. Both cover every alternative: E2 covers Nr. 1; E3 and E4 together cover Nr. 2.

## Test vectors

`tests/mirror_cases.json` holds nine fixtures: Holds, Negated and Silent base cases, plus one isolated flip per element. Each flip starts from a Holds vector in which that element is necessary, so the flip changes the verdict. Where a single element is not necessary in every Holds vector, the flip is taken from the other route.

## Doctrinal open points (Streitstand)

The reach of "Wohngebäude" in Nr. 1 and of "den Bedürfnissen der Bewohner des Gebiets dienen" in Nr. 2 is left to the seat answers. This cluster takes both as Boolean inputs and does not decide them. No split is recorded in `registers/forks.json` by this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
