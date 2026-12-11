# FGO § 151 — Vollstreckungstitel (Abs. 2) (Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 151, 167707, 169095, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Soll gegen den Bund, ein Land, einen Gemeindeverband, eine Gemeinde, eine Körperschaft, eine Anstalt oder Stiftung des öffentlichen Rechts vollstreckt werden, so gilt für die Zwangsvollstreckung das Achte Buch der Zivilprozessordnung sinngemäß; § 150 bleibt unberührt. Vollstreckungsgericht ist das Finanzgericht.</P><P>(2) Vollstreckt wird <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">aus rechtskräftigen und aus vorläufig vollstreckbaren gerichtlichen Entscheidungen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">aus einstweiligen Anordnungen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">aus Kostenfestsetzungsbeschlüssen.</LA></DD></DL></P><P>(3) Urteile auf Anfechtungs- und Verpflichtungsklagen können nur wegen der Kosten für vorläufig vollstreckbar erklärt werden.</P><P>(4) Für die Vollstreckung können den Beteiligten auf ihren Antrag Ausfertigungen des Urteils ohne Tatbestand und ohne Entscheidungsgründe erteilt werden, deren Zustellung in den Wirkungen der Zustellung eines vollständigen Urteils gleichsteht.</P><P>(5) Die §§ 752a und 753a der Zivilprozessordnung sind mit der Maßgabe anzuwenden, dass an die Stelle der in § 79 Absatz 2 Satz 1 und 2 Nummer 3 und 4 der Zivilprozessordnung Genannten die in § 62 Absatz 2 Satz 1 und 2 Nummer 3 bis 5 Genannten treten.</P></Content>
```

## Modelled subsection

This cluster models **§ 151 Abs. 2** only (the list of enforcement titles, Nr. 1 to 3). Abs. 1 (enforcement against public bodies, Vollstreckungsgericht), Abs. 3 (provisional enforceability of judgments on Anfechtungs- and Verpflichtungsklagen), Abs. 4 (copies without Tatbestand and Entscheidungsgründe) and Abs. 5 (cross-references to ZPO) are out of scope.

## Tatbestand → elements

| Element (`id`) | Statutory words in Abs. 2 | Role |
|---|---|---|
| `enforcement_proceeds` (E0) | „Vollstreckt wird“ | trigger |
| `title_court_decision` (E1) | „aus rechtskräftigen und aus vorläufig vollstreckbaren gerichtlichen Entscheidungen“ (Nr. 1) | condition |
| `title_interim_order` (E2) | „aus einstweiligen Anordnungen“ (Nr. 2) | condition |
| `title_cost_assessment` (E3) | „aus Kostenfestsetzungsbeschlüssen“ (Nr. 3) | condition |

The list in Nr. 1 to 3 names the permitted sources of enforcement. The words „Vollstreckt wird“ make E0 the element that says the norm is engaged. Elements E1 to E3 are alternative sources, so they combine by `any`.

## Verdict rule

- **Silent:** E0 is false. No enforcement is carried out, so Abs. 2 is not engaged.
- **Holds:** E0 is true and at least one of E1, E2, E3 is true (`all[E0, any[E1, E2, E3]]`).
- **Negated:** E0 is true and none of E1, E2, E3 is true (enforcement without a listed title).

The rule is encoded as `tatbestand.trigger = enforcement_proceeds` and `tatbestand.holds`. The Rust kernel and `export.lean` evaluate the same rule.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (removing the court title flips Holds to Negated; removing enforcement flips Holds to Silent), `holds_requires_enforcement_and_title`, `silent_requires_no_enforcement`.

`tests/mirror_cases.json` has seven fixtures. Isolated flips: removing the only title from `FGO151-C1`, `-C2` or `-C3` gives the same input vector, which is `FGO151-C4` (Negated). It is stored once, under one id, because the three flips coincide. Flipping the trigger in `FGO151-C1` gives `FGO151-C5` (Silent). `FGO151-C6` is the all-false Silent case and `FGO151-C7` the all-titles Holds case.

## Scope limits

- Only the list of titles in Abs. 2 is modelled. Whether a particular judgment is rechtskräftig or vorläufig vollstreckbar is a fact that the seat answers. The norm does not decide it.
- Amounts, deadlines and the Vollstreckungsgericht (Finanzgericht, Abs. 1) are not elements of this cluster.
- The verdict says only whether the listed-title condition of Abs. 2 is met. It says nothing about whether a specific enforcement is lawful under other provisions.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
