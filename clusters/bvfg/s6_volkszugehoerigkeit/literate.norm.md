# BVFG § 6 — Volkszugehörigkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 6, 14612, 16785, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>(1) Deutscher Volkszugehöriger im Sinne dieses Gesetzes ist, wer sich in seiner Heimat zum deutschen Volkstum bekannt hat, sofern dieses Bekenntnis durch bestimmte Merkmale wie Abstammung, Sprache, Erziehung, Kultur bestätigt wird.</P><P>(2) Wer nach dem 31. Dezember 1923 geboren worden ist, ist deutscher Volkszugehöriger, wenn er von einem deutschen Staatsangehörigen oder deutschen Volkszugehörigen abstammt und sich bis zum Verlassen der Aussiedlungsgebiete durch eine entsprechende Nationalitätenerklärung oder auf andere Weise zum deutschen Volkstum bekannt oder nach dem Recht des Herkunftsstaates zur deutschen Nationalität gehört hat. Vor Verlassen des Aussiedlungsgebietes geänderte Nationalitätenerklärungen nur zum deutschen Volkstum gehen früheren Bekenntnissen zu einem nichtdeutschen Volkstum vor. Ernsthafte Bemühungen zur Änderung einer Nationalitätenerklärung können im Sinne von Satz 2 genügen. Das Bekenntnis auf andere Weise kann insbesondere durch den Nachweis ausreichender deutscher Sprachkenntnisse entsprechend dem Niveau B 1 des Gemeinsamen Europäischen Referenzrahmens für Sprachen oder durch den Nachweis familiär vermittelter Deutschkenntnisse erbracht werden. Das Bekenntnis zum deutschen Volkstum muss bestätigt werden durch den Nachweis der Fähigkeit, zum Zeitpunkt der verwaltungsbehördlichen Entscheidung über den Aufnahmeantrag, in Fällen des § 27 Absatz 1 Satz 2 im Zeitpunkt der Begründung des ständigen Aufenthalts im Geltungsbereich dieses Gesetzes, zumindest ein einfaches Gespräch auf Deutsch führen zu können, es sei denn, der Aufnahmebewerber kann diese Fähigkeit wegen einer körperlichen, geistigen oder seelischen Krankheit oder wegen einer Behinderung im Sinne des § 2 Absatz 1 Satz 1 des Neunten Buches Sozialgesetzbuch nicht besitzen. Ein Bekenntnis zum deutschen Volkstum wird unterstellt, wenn es unterblieben ist, weil es mit Gefahr für Leib und Leben oder schwerwiegenden beruflichen oder wirtschaftlichen Nachteilen verbunden war, jedoch auf Grund der Gesamtumstände der Wille unzweifelhaft ist, der deutschen Volksgruppe und keiner anderen anzugehören.</P></Content>
```

## Modelled subsection

This cluster models **§ 6 Abs. 2 Satz 1** only. Abs. 1, the Satz 2 to Satz 5 detail (changed declarations, the B 1 language level and family-transmitted German, the § 27 Abs. 1 Satz 2 timing rule), and the deeming sentence in Satz 6 are out of scope. Abs. 1 is not modelled because it has only two conditions, which cannot give six distinct test vectors.

## Tatbestand → elements

| Element id | Statutory words (verbatim fragment of the slice) | Type |
|---|---|---|
| `geboren_nach_stichtag` (E1, trigger) | "Wer nach dem 31. Dezember 1923 geboren worden ist" | BOOL |
| `abstammung_deutsch` (E2) | "von einem deutschen Staatsangehörigen oder deutschen Volkszugehörigen abstammt" | BOOL |
| `bekenntnis_oder_nationalitaet` (E3) | "sich bis zum Verlassen der Aussiedlungsgebiete durch eine entsprechende Nationalitätenerklärung oder auf andere Weise zum deutschen Volkstum bekannt" / "nach dem Recht des Herkunftsstaates zur deutschen Nationalität gehört hat" | BOOL |
| `gespraech_faehigkeit_bestaetigt` (E4) | "Das Bekenntnis zum deutschen Volkstum muss bestätigt werden durch den Nachweis der Fähigkeit … zumindest ein einfaches Gespräch auf Deutsch führen zu können, es sei denn, … nicht besitzen." | BOOL |

The element ids are conditions only. The consequence "ist deutscher Volkszugehöriger" is not an element. `Holds` means that the consequence applies.

Element E3 combines two statutory alternatives joined by "oder" (the Bekenntnis route and the Herkunftsstaat route). Element E4 combines the proof of the conversation ability with the statutory exception for illness or disability. Both alternatives are carried into the seat questions.

## Integer elements

None. The slice contains one date (31. Dezember 1923), which is modelled as the BOOL `geboren_nach_stichtag`. The slice also contains the CEFR level B 1, the § 27 Absatz 1 Satz 2 reference and the § 2 Absatz 1 Satz 1 SGB IX reference. None of these is a count, day, amount or rate, so no integer element is used.

## Verdict rule

- **`Silent`:** E1 (`geboren_nach_stichtag`) is false. The Abs. 2 rule is not engaged.
- **`Holds`:** E1, E2, E3 and E4 all hold.
- **`Negated`:** E1 holds and at least one of E2 to E4 fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 3 of 4 elements (`conversationProven` false, `Negated`) versus 4 of 4 elements (`conversationProven` true, `Holds`).
- `holds_requires_all_elements` and `silent_requires_not_born_after` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (Aufnahmebehörde) and `seats/antragsteller.json` (Aufnahmebewerber) map the same four core fields. Both seats cover every alternative of E3 and E4.

## Test cases

`tests/mirror_cases.json` holds seven fixtures: one Holds (C1), four Negated (C2 to C4, C6) and two Silent (C5, C7). Each single-element flip of the Holds vector appears as its own case: E2 (C2), E3 (C3), E4 (C4) and E1 (C5, Silent because E1 is the trigger). No input vector appears twice.

## Scope and limits

- Only § 6 Abs. 2 Satz 1 is modelled. Abs. 1 and the other Satz 2 to Satz 6 provisions are not modelled.
- The deeming sentence (Satz 6, "wird unterstellt") is not modelled. A Negated verdict on E3 or E4 therefore does not account for a deemed Bekenntnis.
- The timing rules (Zeitpunkt der verwaltungsbehördlichen Entscheidung, § 27 Absatz 1 Satz 2) are not modelled. The elements are evaluated at a single unspecified point.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
