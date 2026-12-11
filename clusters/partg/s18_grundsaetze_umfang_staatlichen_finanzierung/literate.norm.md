# PartG § 18 — Grundsätze und Umfang der staatlichen Finanzierung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(partg, § 18, 28739, 32700, 0edcb7901b0d8d389193f4739465a9b1f605efe5d6f6f93026fb1fcb1e18d326) -->
```xml-slice
<Content><P>(1) Die Parteien erhalten Mittel als Teilfinanzierung der allgemein ihnen nach dem Grundgesetz obliegenden Tätigkeit. Maßstäbe für die Verteilung der staatlichen Mittel bilden der Erfolg, den eine Partei bei den Wählern bei Europa-, Bundestags- und Landtagswahlen erzielt, die Summe ihrer Mitglieds- und Mandatsträgerbeiträge sowie der Umfang der von ihr eingeworbenen Spenden.</P><P>(2) Das jährliche Gesamtvolumen staatlicher Mittel, das allen Parteien höchstens ausgezahlt werden darf, beträgt für die für das Jahr 2018 vorzunehmende Festsetzung 184 793 822 Euro (absolute Obergrenze). Die absolute Obergrenze erhöht sich jährlich um den Prozentsatz, abgerundet auf ein Zehntel Prozent, um den sich der Preisindex der für eine Partei typischen Ausgaben im dem Anspruchsjahr vorangegangenen Jahr erhöht hat. Grundlage des Preisindexes ist zu einem Wägungsanteil von 70 Prozent der allgemeine Verbraucherpreisindex und von 30 Prozent der Index der tariflichen Monatsgehälter der Arbeiter und Angestellten bei Gebietskörperschaften. Der Präsident des Statistischen Bundesamtes legt dem Deutschen Bundestag hierzu bis spätestens 30. April jedes Jahres einen Bericht über die Entwicklung des Preisindexes bezogen auf das vorangegangene Jahr vor. Der Bundestagspräsident veröffentlicht bis spätestens 31. Mai jedes Jahres die sich aus der Steigerung ergebende Summe der absoluten Obergrenze, abgerundet auf volle Eurobeträge, als Bundestagsdrucksache.</P><P>(3) Die Parteien erhalten jährlich im Rahmen der staatlichen Teilfinanzierung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">0,83 Euro für jede für ihre jeweilige Liste abgegebene gültige Stimme oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">0,83 Euro für jede für sie in einem Wahl- oder Stimmkreis abgegebene gültige Stimme, wenn in einem Land eine Liste für diese Partei nicht zugelassen war, und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">0,45 Euro für jeden Euro, den sie als Zuwendung (eingezahlter Mitglieds- oder Mandatsträgerbeitrag oder rechtmäßig erlangte Spende) erhalten haben; dabei werden nur Zuwendungen bis zu 3 300 Euro je natürliche Person berücksichtigt.</LA></DD></DL>Die Parteien erhalten abweichend von den Nummern 1 und 2 für die von ihnen jeweils erzielten bis zu vier Millionen gültigen Stimmen 1 Euro je Stimme. Die in Satz 1 Nummer 1 und 2 sowie in Satz 2 genannten Beträge erhöhen sich ab dem Jahr 2017 entsprechend Absatz 2 Satz 2 bis 5.</P><P>(4) Anspruch auf staatliche Mittel gemäß Absatz 3 Nr. 1 und 3 haben Parteien, die nach dem endgültigen Wahlergebnis der jeweils letzten Europa- oder Bundestagswahl mindestens 0,5 vom Hundert oder einer Landtagswahl 1,0 vom Hundert der für die Listen abgegebenen gültigen Stimmen erreicht haben; für Zahlungen nach Absatz 3 Satz 1 Nr. 1 und Satz 2 muss die Partei diese Voraussetzungen bei der jeweiligen Wahl erfüllen. Anspruch auf die staatlichen Mittel gemäß Absatz 3 Nr. 2 haben Parteien, die nach dem endgültigen Wahlergebnis 10 vom Hundert der in einem Wahl- oder Stimmkreis abgegebenen gültigen Stimmen erreicht haben. Die Sätze 1 und 2 gelten nicht für Parteien nationaler Minderheiten.</P><P>(5) Die Höhe der staatlichen Teilfinanzierung darf bei einer Partei die Summe der Einnahmen nach § 24 Abs. 4 Nr. 1 bis 7 nicht überschreiten (relative Obergrenze). Die Summe der Finanzierung aller Parteien darf die absolute Obergrenze nicht überschreiten.</P><P>(6) Der Bundespräsident kann eine Kommission unabhängiger Sachverständiger zu Fragen der Parteienfinanzierung berufen.</P><P>(7) Löst sich eine Partei auf oder wird sie verboten, scheidet sie ab dem Zeitpunkt der Auflösung aus der staatlichen Teilfinanzierung aus. Gleiches gilt bei einer Feststellung des Bundesverfassungsgerichts nach § 46a des Bundesverfassungsgerichtsgesetzes ab dem Zeitpunkt der Entscheidung.</P></Content>
```

## Modelled subsection

This cluster models **§ 18 Abs. 4 Satz 2** with the exception of Satz 3: where no list of the party was admitted in a Land (Abs. 3 Nr. 2), a party is entitled to the funds if it reached 10 percent of the valid votes in a constituency, except that the threshold does not apply to parties of national minorities. Satz 1 and the amounts are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("Anspruch auf die staatlichen Mittel gemäß Absatz 3 Nr. 2 haben Parteien") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `liste_nicht_zugelassen` (trigger) | BOOL | "wenn in einem Land eine Liste für diese Partei nicht zugelassen war" | No list of the party was admitted in a Land (Abs. 3 Nr. 2). If false the verdict is `Silent`. |
| `stimmenanteil_bps` | BPS (0 to 10000) | "10 vom Hundert der in einem Wahl- oder Stimmkreis abgegebenen gültigen Stimmen erreicht haben" | Vote share in the constituency per final result, percent x 100. Threshold `ge 1000`. |
| `nationale_minderheit` | BOOL | "Die Sätze 1 und 2 gelten nicht für Parteien nationaler Minderheiten" | The party is a party of a national minority; the vote threshold then does not apply. |

## Verdict rule

- **`Silent`:** the trigger `liste_nicht_zugelassen` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`nationale_minderheit` or `stimmenanteil_bps` ≥ 1000) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 9 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/partei.json` (Party) and `seats/bundestagspraesident.json` (President of the Bundestag) map the same 3 core fields.

## Scope limits

- Only Abs. 4 Satz 2 with the exception of Satz 3 is modelled.
- Amounts and ceilings are out of scope.
- The exclusion under Abs. 7 (parties found unconstitutional, banned, or excluded under § 46a BVerfGG) is out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
