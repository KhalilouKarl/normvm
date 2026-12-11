# IfSG § 30 — Absonderung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 30, 261759, 265679, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Die zuständige Behörde hat anzuordnen, dass Personen, die an Lungenpest oder an von Mensch zu Mensch übertragbarem hämorrhagischem Fieber erkrankt oder dessen verdächtig sind, unverzüglich in einem Krankenhaus oder einer für diese Krankheiten geeigneten Einrichtung abgesondert werden. Bei sonstigen Kranken sowie Krankheitsverdächtigen, Ansteckungsverdächtigen und Ausscheidern kann angeordnet werden, dass sie in einem geeigneten Krankenhaus oder in sonst geeigneter Weise abgesondert werden, bei Ausscheidern jedoch nur, wenn sie andere Schutzmaßnahmen nicht befolgen, befolgen können oder befolgen würden und dadurch ihre Umgebung gefährden.</P><P>(2) Kommt der Betroffene den seine Absonderung betreffenden Anordnungen nicht nach oder ist nach seinem bisherigen Verhalten anzunehmen, dass er solchen Anordnungen nicht ausreichend Folge leisten wird, so ist er zwangsweise durch Unterbringung in einem abgeschlossenen Krankenhaus oder einem abgeschlossenen Teil eines Krankenhauses abzusondern. Ansteckungsverdächtige und Ausscheider können auch in einer anderen geeigneten abgeschlossenen Einrichtung abgesondert werden. Das Grundrecht der Freiheit der Person (Artikel 2 Abs. 2 Satz 2 Grundgesetz) kann insoweit eingeschränkt werden. Buch 7 des Gesetzes über das Verfahren in Familiensachen und in den Angelegenheiten der freiwilligen Gerichtsbarkeit gilt entsprechend.</P><P>(3) Der Abgesonderte hat die Anordnungen des Krankenhauses oder der sonstigen Absonderungseinrichtung zu befolgen und die Maßnahmen zu dulden, die der Aufrechterhaltung eines ordnungsgemäßen Betriebs der Einrichtung oder der Sicherung des Unterbringungszwecks dienen. Insbesondere dürfen ihm Gegenstände, die unmittelbar oder mittelbar einem Entweichen dienen können, abgenommen und bis zu seiner Entlassung anderweitig verwahrt werden. Für ihn eingehende oder von ihm ausgehende Pakete und schriftliche Mitteilungen können in seinem Beisein geöffnet und zurückgehalten werden, soweit dies zur Sicherung des Unterbringungszwecks erforderlich ist. Die bei der Absonderung erhobenen personenbezogenen Daten sowie die über Pakete und schriftliche Mitteilungen gewonnenen Erkenntnisse dürfen nur für Zwecke dieses Gesetzes verarbeitet werden. Postsendungen von Gerichten, Behörden, gesetzlichen Vertretern, Rechtsanwälten, Notaren oder Seelsorgern dürfen weder geöffnet noch zurückgehalten werden; Postsendungen an solche Stellen oder Personen dürfen nur geöffnet und zurückgehalten werden, soweit dies zum Zwecke der Entseuchung notwendig ist. Die Grundrechte der körperlichen Unversehrtheit (Artikel 2 Abs. 2 Satz 1 Grundgesetz), der Freiheit der Person (Artikel 2 Abs. 2 Satz 2 Grundgesetz) und das Grundrecht des Brief- und Postgeheimnisses (Artikel 10 Grundgesetz) werden insoweit eingeschränkt.</P><P>(4) Der behandelnde Arzt und die zur Pflege bestimmten Personen haben freien Zutritt zu abgesonderten Personen. Dem Seelsorger oder Urkundspersonen muss, anderen Personen kann der behandelnde Arzt den Zutritt unter Auferlegung der erforderlichen Verhaltensmaßregeln gestatten.</P><P>(5) Die Träger der Einrichtungen haben dafür zu sorgen, dass das eingesetzte Personal sowie die weiteren gefährdeten Personen den erforderlichen Impfschutz oder eine spezifische Prophylaxe erhalten.</P><P>(6) Die Länder haben dafür Sorge zu tragen, dass die nach Absatz 1 Satz 1 notwendigen Räume, Einrichtungen und Transportmittel zur Verfügung stehen.</P><P>(7) Die zuständigen Gebietskörperschaften haben dafür zu sorgen, dass die nach Absatz 1 Satz 2 und Absatz 2 notwendigen Räume, Einrichtungen und Transportmittel sowie das erforderliche Personal zur Durchführung von Absonderungsmaßnahmen außerhalb der Wohnung zur Verfügung stehen. Die Räume und Einrichtungen zur Absonderung nach Absatz 2 sind nötigenfalls von den Ländern zu schaffen und zu unterhalten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 30 Abs. 1 Satz 2, zweiter Halbsatz ("bei Ausscheidern jedoch nur, wenn ..."). Out of scope: Abs. 1 Satz 1 (Lungenpest, hämorrhagisches Fieber), Abs. 1 Satz 2 erster Halbsatz (sonstige Kranke, Krankheitsverdächtige, Ansteckungsverdächtige), Abs. 2 bis 7.

| Element id | Statutory words (verbatim slice) | Role |
|---|---|---|
| `ausscheider` | "bei Ausscheidern" | trigger |
| `schutzmassnahmen_nicht_befolgt` | "andere Schutzmaßnahmen nicht befolgen, befolgen können oder befolgen würden" | condition |
| `umgebung_gefaehrdet` | "dadurch ihre Umgebung gefährden" | condition |

The word "Ausscheider" is not defined in § 30; this cluster takes it as a Boolean input and does not decide its scope.

## Verdict rule

- **`Holds`:** `ausscheider`, `schutzmassnahmen_nicht_befolgt` and `umgebung_gefaehrdet` all hold (`holds = all[...]`). The proviso's conditions are met.
- **`Negated`:** `ausscheider` holds, but at least one of the two further conditions fails.
- **`Silent`:** `ausscheider` fails. The proviso is not engaged.

The consequence wording ("kann angeordnet werden") is not an input. `Holds` means only that the proviso's conditions are met.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (removing only `umgebung_gefaehrdet` flips Holds to Negated), `holds_requires_all_elements`, `silent_requires_not_ausscheider`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json`: six distinct vectors (Holds, three Negated, two Silent), including one isolated flip per element from the Holds vector.

## Opposing seats

`seats/behoerde.json` (anordnende Stelle) and `seats/buerger.json` (betroffene Person) map the same three core fields. The question for `schutzmassnahmen_nicht_befolgt` covers all three statutory alternatives: nicht befolgen, nicht befolgen können, befolgen würden.

## Scope limits

Only the Ausscheider proviso of Abs. 1 Satz 2 is formalised. Whether a given person is an Ausscheider, whether a Anordnung was issued, and the choice of Absonderungseinrichtung are not inputs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
