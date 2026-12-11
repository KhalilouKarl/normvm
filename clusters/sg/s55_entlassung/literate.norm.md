# SG § 55 — Entlassung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sg, § 55, 175408, 178662, 756c1a50bd1021b51f5e3e072ed724a05ae7df8f5a909fd8142fc7330d885341) -->
```xml-slice
<Content><P>(1) Für den Soldaten auf Zeit gilt § 46 Absatz 1, Absatz 2 Satz 1 Nummer 1 bis 5 sowie 7 und 8 und Satz 2 und 3 sowie Absatz 2a entsprechend. § 46 Abs. 3a gilt mit Ausnahme des Satzes 5 mit der Maßgabe entsprechend, dass ein Soldat auf Zeit auch nicht entlassen ist, wenn er zum Beamten auf Widerruf im Vorbereitungsdienst oder zum Zwecke der Ausbildung zum Polizeivollzugsbeamten oder zum Beamten des Einsatzdienstes der Berufsfeuerwehr ernannt wird. Für einen Soldaten auf Zeit, der auf Grund eines Eingliederungsscheines zum Beamten ernannt wird, gilt § 46 Absatz 3a Satz 1 entsprechend.</P><P>(2) Ein Soldat auf Zeit ist zu entlassen, wenn er dienstunfähig ist. § 44 Abs. 3 Satz 2 und Abs. 4 gilt entsprechend.</P><P>(3) Ein Soldat auf Zeit ist auf seinen Antrag zu entlassen, wenn das Verbleiben im Dienst für ihn wegen persönlicher, insbesondere häuslicher, beruflicher oder wirtschaftlicher Gründe eine besondere Härte bedeuten würde.</P><P>(4) Ein Soldat auf Zeit kann in den ersten vier Jahren seiner Dienstzeit entlassen werden, wenn er die Anforderungen, die an ihn in seiner Laufbahn zu stellen sind, nicht mehr erfüllt. Unbeschadet des Satzes 1 soll entlassen werden: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein Offizieranwärter, der sich nicht zum Offizier eignet,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">ein Sanitätsoffizieranwärter, der sich nicht zum Sanitätsoffizier eignet,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein Militärmusikoffizieranwärter, der sich nicht zum <I>Militärmusikoffizier</I> eignet,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">ein Geoinformationsoffizieranwärter, der sich nicht zum Geoinformationsoffizier eignet,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">ein Feldwebelanwärter, der sich nicht zum Feldwebel eignet, und</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">ein Unteroffizieranwärter, der sich nicht zum Unteroffizier eignet.</LA></DD></DL>Ist er zuvor in einer anderen Laufbahn verwendet worden, soll er nicht entlassen, sondern in diese zurückgeführt werden, soweit er noch einen dieser Laufbahn entsprechenden Dienstgrad führt.</P><P>(5) Ein Soldat auf Zeit kann während der ersten vier Dienstjahre fristlos entlassen werden, wenn er seine Dienstpflichten schuldhaft verletzt hat und sein Verbleiben in seinem Dienstverhältnis die militärische Ordnung oder das Ansehen der Bundeswehr ernstlich gefährden würde.</P><P>(6) Für die Zuständigkeit, die Anhörungspflicht und die Fristen bei der Entlassung gilt § 47 Abs. 1 bis 3 entsprechend. Für das Verfahren bei der Entlassung nach § 46 Absatz 2a gilt § 47a entsprechend. Die Entlassungsverfügung muss dem Soldaten in den Fällen des Absatzes 2 wenigstens drei Monate und in den Fällen des Absatzes 4 wenigstens einen Monat vor dem Entlassungstag unter schriftlicher Angabe der Gründe zugestellt werden. Für Soldaten, die einen Eingliederungsschein (§ 13 Absatz 1 Nummer 2 des Soldatenversorgungsgesetzes) erhalten können und die Erteilung beantragt haben, beträgt die Frist in den Fällen des Absatzes 2 ein Jahr. In den Fällen des Absatzes 3 gilt § 46 Abs. 7 entsprechend.</P></Content>
```

## Tatbestand → elements

This cluster models **Abs. 3** only: "Ein Soldat auf Zeit ist auf seinen Antrag zu entlassen, wenn das Verbleiben im Dienst für ihn wegen persönlicher, insbesondere häuslicher, beruflicher oder wirtschaftlicher Gründe eine besondere Härte bedeuten würde." Abs. 1 (cross-reference to § 46), Abs. 2 (dienstunfähig), Abs. 4 (Dienstzeit and Laufbahn), Abs. 5 (fristlose Entlassung) and Abs. 6 (Fristen and Verfahren) are out of scope and are not modelled here.

| Element id | Statutory words (Abs. 3) | Kind |
|---|---|---|
| `antrag_gestellt` | "auf seinen Antrag" | BOOL (trigger) |
| `besondere_haerte` | "das Verbleiben im Dienst für ihn ... eine besondere Härte bedeuten würde" | BOOL |
| `persoenliche_gruende` | "wegen persönlicher, insbesondere häuslicher, beruflicher oder wirtschaftlicher Gründe" | BOOL |

## Verdict rule

- `trigger` = `antrag_gestellt`. Without an application § 55 Abs. 3 is not engaged: **Silent**.
- `holds` = all three elements. With an application, the hardship and its grounds: **Holds**.
- Otherwise (application present, but hardship or grounds missing): **Negated**.

The consequence ("ist ... zu entlassen") is not an element; `Holds` already means that the consequence of Abs. 3 applies. No integer element is used because Abs. 3 states no number.

## Witnesses

- `core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (Holds versus Negated differing only in `besondere_haerte`), plus `holds_requires_all_elements` and `silent_requires_no_application`.
- `export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.
- `tests/mirror_cases.json`: six fixtures covering Holds, Negated (one isolated flip per condition), Silent (trigger flipped) and two further distinct vectors.

## Scope limits

Only the three conditions of Abs. 3 are formalised. Whether a hardship exists in fact, and how the Dienstherr weighs it, is not decided by this model; the seats ask those questions as inputs only.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
