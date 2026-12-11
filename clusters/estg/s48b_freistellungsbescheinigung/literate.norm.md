# EStG § 48b — Freistellungsbescheinigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 48b, 1066193, 1068606, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Auf Antrag des Leistenden hat das für ihn zuständige Finanzamt, wenn der zu sichernde Steueranspruch nicht gefährdet erscheint und ein inländischer Empfangsbevollmächtigter bestellt ist, eine Bescheinigung nach amtlich vorgeschriebenem Vordruck zu erteilen, die den Leistungsempfänger von der Pflicht zum Steuerabzug befreit. <SUP class="Rec">2</SUP>Eine Gefährdung kommt insbesondere dann in Betracht, wenn der Leistende <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Anzeigepflichten nach § 138 der Abgabenordnung nicht erfüllt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">seiner Auskunfts- und Mitwirkungspflicht nach § 90 der Abgabenordnung nicht nachkommt,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">den Nachweis der steuerlichen Ansässigkeit durch Bescheinigung der zuständigen ausländischen Steuerbehörde nicht erbringt.</LA></DD></DL></P><P>(2) Eine Bescheinigung soll erteilt werden, wenn der Leistende glaubhaft macht, dass keine zu sichernden Steueransprüche bestehen.</P><P>(3) <SUP class="Rec">1</SUP>In der Bescheinigung sind anzugeben: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Name, Anschrift und Steuernummer des Leistenden,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Geltungsdauer der Bescheinigung,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Umfang der Freistellung sowie der Leistungsempfänger, wenn sie nur für bestimmte Bauleistungen gilt,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">das ausstellende Finanzamt.</LA></DD></DL><SUP class="Rec">2</SUP>Der Antragsteller ist über die Verarbeitung der in Satz 1 genannten Daten durch das Bundeszentralamt für Steuern gemäß Absatz 6 zu informieren.</P><P>(4) Wird eine Freistellungsbescheinigung aufgehoben, die nur für bestimmte Bauleistungen gilt, ist dies den betroffenen Leistungsempfängern mitzuteilen.</P><P>(5) Wenn eine Freistellungsbescheinigung vorliegt, gilt § 48 Absatz 4 entsprechend.</P><P>(6) <SUP class="Rec">1</SUP>Das Bundeszentralamt für Steuern speichert die Daten nach Absatz 3 Satz 1. <SUP class="Rec">2</SUP>Es erteilt dem Leistungsempfänger im Sinne des § 48 Absatz 1 Satz 1 im Wege einer elektronischen Abfrage Auskunft über die beim Bundeszentralamt für Steuern gespeicherten Freistellungsbescheinigungen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48b Abs. 1 Satz 1** (Erteilung einer Freistellungsbescheinigung auf Antrag). Satz 2 (Gefährdung „insbesondere dann in Betracht“, Nummern 1 bis 3), Abs. 2 (Glaubhaftmachung), Abs. 3 (Inhalt der Bescheinigung), Abs. 4 (Aufhebung), Abs. 5 (Verweis auf § 48 Abs. 4) and Abs. 6 (Speicherung beim Bundeszentralamt für Steuern) are out of scope.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `application_filed` (trigger) | BOOL | `Auf Antrag des Leistenden` | `application_filed` |
| `claim_not_endangered` | BOOL | `wenn der zu sichernde Steueranspruch nicht gefährdet erscheint` | `claim_not_endangered` |
| `domestic_agent_appointed` | BOOL | `ein inländischer Empfangsbevollmächtigter bestellt ist` | `domestic_agent_appointed` |

No element is an integer: the slice states no amount, period or count for Satz 1. The consequence (`hat das für ihn zuständige Finanzamt … eine Bescheinigung … zu erteilen`) is not an input element. `Holds` means that the conditions of Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, and `claim_not_endangered` and `domestic_agent_appointed` both hold.
- **`Negated`:** the trigger holds but the claim is endangered or no domestic agent is appointed (or both).
- **`Silent`:** the trigger fails. No application was filed, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS48b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with the claim not endangered, `Holds`, versus the same application without a domestic agent, `Negated`. Only `domestic_agent_appointed` differs.
- `holds_requires_all_elements`: `Holds` forces the application, the non-endangered claim and the appointed agent.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller, Leistender) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases: `Holds`, three `Negated` (one isolated flip for each of the two non-trigger elements, plus both failing together) and two `Silent` (no application, with and without the other conditions). The isolated flip of the trigger from the `Holds` vector gives `Silent`.

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model the Gefährdung examples of Satz 2, the Glaubhaftmachung of Abs. 2, the content of the certificate, or the electronic information procedure of Abs. 6.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
