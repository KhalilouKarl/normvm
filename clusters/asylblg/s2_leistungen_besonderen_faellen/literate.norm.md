# AsylbLG § 2 — Leistungen in besonderen Fällen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(asylblg, § 2, 17517, 21052, 942669b883762001bc835d73d8c2b07430f0bb70ea13d9156dab9f6a2463b1e3) -->
```xml-slice
<Content><P>(1) Abweichend von den §§ 3 und 4 sowie 6 bis 7 sind das Zwölfte Buch Sozialgesetzbuch und Teil 2 des Neunten Buches Sozialgesetzbuch auf diejenigen Leistungsberechtigten entsprechend anzuwenden, die sich seit 36 Monaten ohne wesentliche Unterbrechung im Bundesgebiet aufhalten und die Dauer des Aufenthalts nicht rechtsmissbräuchlich selbst beeinflusst haben. Die Sonderregelungen für Auszubildende nach § 22 des Zwölften Buches Sozialgesetzbuch finden dabei jedoch keine Anwendung auf <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Leistungsberechtigte nach § 1 Absatz 1 Nummer 1, 3 und 4 in einer nach den §§ 51, 57 und 58 des Dritten Buches Sozialgesetzbuch dem Grunde nach förderungsfähigen Ausbildung sowie</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Leistungsberechtigte nach § 1 Absatz 1 Nummer 3 und 4 in einer nach dem Bundesausbildungsförderungsgesetz dem Grunde nach förderungsfähigen Ausbildung, deren Bedarf sich nach den §§ 12, 13 Absatz 1 in Verbindung mit Absatz 2 Nummer 1 oder nach § 13 Absatz 1 Nummer 1 in Verbindung mit Absatz 2 Nummer 2 des Bundesausbildungsförderungsgesetzes bemisst und die Leistungen nach dem Bundesausbildungsförderungsgesetz erhalten.</LA></DD></DL>Bei Leistungsberechtigten nach § 1 Absatz 1 Nummer 1 in einer nach dem Bundesausbildungsförderungsgesetz dem Grunde nach förderungsfähigen Ausbildung gilt anstelle des § 22 Absatz 1 des Zwölften Buches Sozialgesetzbuch, dass die zuständige Behörde Leistungen nach dem Dritten oder Vierten Kapitel des Zwölften Buches Sozialgesetzbuch als Beihilfe oder als Darlehen gewährt. § 28 des Zwölften Buches Sozialgesetzbuch in Verbindung mit dem Regelbedarfs-Ermittlungsgesetz und den §§ 28a, 40 des Zwölften Buches Sozialgesetzbuch findet auf Leistungsberechtigte nach Satz 1 mit den Maßgaben entsprechende Anwendung, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei der Unterbringung in einer Gemeinschaftsunterkunft im Sinne von § 53 Absatz 1 des Asylgesetzes oder in einer Aufnahmeeinrichtung nach § 44 Absatz 1 des Asylgesetzes für jede erwachsene Person ein Regelbedarf in Höhe der Regelbedarfsstufe 2 anerkannt wird;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">für jede erwachsene Person, die das 25. Lebensjahr noch nicht vollendet hat, unverheiratet ist und mit mindestens einem Elternteil in einer Wohnung im Sinne von § 8 Absatz 1 Satz 2 des Regelbedarfs-Ermittlungsgesetzes zusammenlebt, ein Regelbedarf in Höhe der Regelbedarfsstufe 3 anerkannt wird.</LA></DD></DL></P><P>(2) Bei der Unterbringung von Leistungsberechtigten nach Absatz 1 in einer Gemeinschaftsunterkunft im Sinne des § 53 Absatz 1 des Asylgesetzes oder in einer Aufnahmeeinrichtung im Sinne des § 44 Absatz 1 des Asylgesetzes bestimmt die zuständige Behörde die Form der Leistung auf Grund der örtlichen Umstände. Unabhängig von der Art der Unterbringung ist die Leistungserbringung auch in Form der Bezahlkarte möglich. Soweit einzelne Bedarfe des monatlichen Regelbedarfs entsprechend § 27a Absatz 2 Satz 1 des Zwölften Buches Sozialgesetzbuch nicht mittels der Bezahlkarte gedeckt werden können, sind diese als Geldleistung zu erbringen.</P><P>(3) Minderjährige Kinder, die mit ihren Eltern oder einem Elternteil in einer Haushaltsgemeinschaft leben, erhalten Leistungen nach Absatz 1 auch dann, wenn mindestens ein Elternteil in der Haushaltsgemeinschaft Leistungen nach Absatz 1 erhält.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 2 Absatz 1 Satz 1** (the sentence beginning "Abweichend von den §§ 3 und 4 sowie 6 bis 7"). Out of scope: § 2 Absatz 1 Satz 2 and Satz 3 (Auszubildende exceptions and Regelbedarfsstufen), § 2 Absatz 2 (Form der Leistung, Bezahlkarte) and § 2 Absatz 3 (minderjährige Kinder in Haushaltsgemeinschaft).

In the modelled sentence the only number is the period of 36 Monate. It is a period in months, so it is modelled as the Boolean element E2 and not as an integer.

### Element mapping (element id → words of the slice)

| Element id (`tatbestand.elements[]`) | Kind | Words of the slice | Role |
|---|---|---|---|
| `leistungsberechtigt` (E1) | BOOL | "auf diejenigen Leistungsberechtigten" | condition (must hold) |
| `aufenthalt_36_monate` (E2) | BOOL | "die sich seit 36 Monaten … im Bundesgebiet aufhalten" | **trigger** (false → Silent) and condition |
| `ohne_wesentliche_unterbrechung` (E3) | BOOL | "ohne wesentliche Unterbrechung" | condition (must hold) |
| `aufenthalt_rechtsmissbraeuchlich_beeinflusst` (E4) | BOOL | "und die Dauer des Aufenthalts nicht rechtsmissbräuchlich selbst beeinflusst haben" | condition in negated form (must **not** hold; `holds` uses `not`) |

E1 is taken only from the words "diejenigen Leistungsberechtigten" in the slice. The definition of Leistungsberechtigte in § 1 AsylbLG is not part of the slice and is not modelled.

### Verdict rule

- **Silent:** E2 is false. The norm is not engaged (`trigger` false).
- **Holds:** E2 is true and `all [E1, E2, E3, not E4]` is true. The consequence named in the slice ("sind … entsprechend anzuwenden") applies.
- **Negated:** E2 is true and at least one of E1, E3 or E4 fails in the required direction.

The Lean export `NormVM.Clusters.AsylblgS2.Export.evalVerdict` takes the four Booleans in element order and implements this rule.

### Witnesses (`core.lean`)

- `holds_witness`: E1, E2, E3 true, E4 false → Holds.
- `negated_witness`: the same facts with E4 true → Negated.
- `silent_witness`: E2 false → Silent.
- `boundary_witness`: the two facts that differ only in E4 give Holds versus Negated.
- `holds_requires_all_elements` and `silent_requires_no_stay`: structural lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Test vectors (`tests/mirror_cases.json`)

Case 1 is the Holds vector. Cases 2 to 4 flip E1, E3 and E4 one at a time (Negated). Case 5 flips E2 alone (Silent). Case 6 is an additional all-false Silent vector.

### Opposing seats

- `seats/leistungsberechtigte.json`: the person concerned.
- `seats/behoerde.json`: the competent authority.

Both seats map the four core fields. Each seat question covers the whole statutory wording of its element (for E2 and E3 the words "seit 36 Monaten … aufhalten" and "ohne wesentliche Unterbrechung"; for E4 the words "rechtsmissbräuchlich selbst beeinflusst").

### Scope and context

This cluster models one Boolean verdict. It does not decide which benefit amounts apply, how the form of benefit is chosen, or how the Auszubildende exceptions of § 2 Absatz 1 Satz 2 work. The Regelbedarfs-Ermittlungsgesetz is referred to in the slice but not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
