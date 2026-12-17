# TVG § 4 — Wirkung der Rechtsnormen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tvg, § 4, 3553, 4905, 3fbea7dba027779232f044a844ca78ca427edfbd23a525bc11500fbb36fc9f8f) -->
```xml-slice
<Content><P>(1) Die Rechtsnormen des Tarifvertrags, die den Inhalt, den Abschluß oder die Beendigung von Arbeitsverhältnissen ordnen, gelten unmittelbar und zwingend zwischen den beiderseits Tarifgebundenen, die unter den Geltungsbereich des Tarifvertrags fallen. Diese Vorschrift gilt entsprechend für Rechtsnormen des Tarifvertrags über betriebliche und betriebsverfassungsrechtliche Fragen.</P><P>(2) Sind im Tarifvertrag gemeinsame Einrichtungen der Tarifvertragsparteien vorgesehen und geregelt (Lohnausgleichskassen, Urlaubskassen usw.), so gelten diese Regelungen auch unmittelbar und zwingend für die Satzung dieser Einrichtung und das Verhältnis der Einrichtung zu den tarifgebundenen Arbeitgebern und Arbeitnehmern.</P><P>(3) Abweichende Abmachungen sind nur zulässig, soweit sie durch den Tarifvertrag gestattet sind oder eine Änderung der Regelungen zugunsten des Arbeitnehmers enthalten.</P><P>(4) Ein Verzicht auf entstandene tarifliche Rechte ist nur in einem von den Tarifvertragsparteien gebilligten Vergleich zulässig. Die Verwirkung von tariflichen Rechten ist ausgeschlossen. Ausschlußfristen für die Geltendmachung tariflicher Rechte können nur im Tarifvertrag vereinbart werden.</P><P>(5) Nach Ablauf des Tarifvertrags gelten seine Rechtsnormen weiter, bis sie durch eine andere Abmachung ersetzt werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 4 Abs. 1 Satz 1** only. The second sentence of Abs. 1 (extension to operational and works-constitution norms), Abs. 2 (joint institutions), Abs. 3 (deviating agreements), Abs. 4 (waiver, forfeiture, exclusion periods) and Abs. 5 (continued effect after expiry) are out of scope and are not encoded.

## Tatbestand → elements

Each element is a condition taken from the words of Abs. 1 Satz 1. The legal consequence ("gelten unmittelbar und zwingend") is not an element; `Holds` already means that it applies.

| Element id | Kind | Statutory words (Abs. 1 Satz 1) | Role |
|---|---|---|---|
| `tarifnorm_arbeitsverhaeltnis` | BOOL | "Die Rechtsnormen des Tarifvertrags, die den Inhalt, den Abschluß oder die Beendigung von Arbeitsverhältnissen ordnen" | E1, trigger |
| `beiderseits_tarifgebunden` | BOOL | "zwischen den beiderseits Tarifgebundenen" | E2 |
| `im_geltungsbereich` | BOOL | "die unter den Geltungsbereich des Tarifvertrags fallen" | E3 |

No integer element is used: Abs. 1 Satz 1 states no number, period or amount.

## Verdict rule

- **Silent:** E1 is false. The norm does not order content, conclusion or termination of employment, so Abs. 1 is not engaged (trigger).
- **Holds:** E1, E2 and E3 are all true.
- **Negated:** E1 is true and at least one of E2, E3 is false.

Expressed in `manifest.json` as `trigger = tarifnorm_arbeitsverhaeltnis` and `holds = all(E1, E2, E3)`.

## Verified witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: `factsHolds` and `factsOneSided` differ only in E2 (`beiderseits_tarifgebunden`), with verdicts Holds and Negated.
- `holds_requires_all_elements` and `silent_requires_no_norm` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

- `seats/arbeitnehmer.json` (employee side) and `seats/arbeitgeber.json` (employer side) map the same three core fields under different wording. The E1 questions cover all three alternatives of the statutory phrase (Inhalt, Abschluss, Beendigung).

## Test cases

`tests/mirror_cases.json` holds six cases: one Holds, three Negated and two Silent. Three cases flip a single element from the Holds vector (E2 gives Negated, E3 gives Negated, E1 gives Silent). Two further cases cover both-fail Negated and all-false Silent.

## Scope and limits

- Only the element conditions of Abs. 1 Satz 1 are modelled. Whether a particular collective agreement contains a specific norm, and whether a given person is a member of a union, are facts supplied by the user of the seats and are not checked by the artifact.
- The notion of "Tarifgebundenheit" (E2) and the extent of the "Geltungsbereich" (E3) are taken as Boolean inputs. The artifact does not decide them.
- No contested doctrinal split is recorded for this subsection. `registers/forks.json` is outside this cluster's target directory and was not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
