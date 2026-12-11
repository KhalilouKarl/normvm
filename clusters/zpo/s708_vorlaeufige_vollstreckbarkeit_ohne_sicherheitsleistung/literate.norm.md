# ZPO § 708 — Vorläufige Vollstreckbarkeit ohne Sicherheitsleistung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 708, 756996, 759731, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Für vorläufig vollstreckbar ohne Sicherheitsleistung sind zu erklären: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Urteile, die auf Grund eines Anerkenntnisses oder eines Verzichts ergehen;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Versäumnisurteile und Urteile nach Lage der Akten gegen die säumige Partei gemäß § 331a;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Urteile, durch die gemäß § 341 der Einspruch als unzulässig verworfen wird;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Urteile, die im Urkunden-, Wechsel- oder Scheckprozess erlassen werden;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Urteile, die ein Vorbehaltsurteil, das im Urkunden-, Wechsel- oder Scheckprozess erlassen wurde, für vorbehaltlos erklären;</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">Urteile, durch die Arreste oder einstweilige Verfügungen abgelehnt oder aufgehoben werden;</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">Urteile in Streitigkeiten zwischen dem Vermieter und dem Mieter oder Untermieter von Wohnräumen oder anderen Räumen oder zwischen dem Mieter und dem Untermieter solcher Räume wegen Überlassung, Benutzung oder Räumung, wegen Fortsetzung des Mietverhältnisses über Wohnraum auf Grund der §§ 574 bis 574b des Bürgerlichen Gesetzbuchs sowie wegen Zurückhaltung der von dem Mieter oder dem Untermieter in die Mieträume eingebrachten Sachen;</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">Urteile, die die Verpflichtung aussprechen, Unterhalt, Renten wegen Entziehung einer Unterhaltsforderung oder Renten wegen einer Verletzung des Körpers oder der Gesundheit zu entrichten, soweit sich die Verpflichtung auf die Zeit nach der Klageerhebung und auf das ihr vorausgehende letzte Vierteljahr bezieht;</LA></DD><DT>9.</DT><DD Font="normal"><LA Size="normal">Urteile nach §§ 861, 862 des Bürgerlichen Gesetzbuchs auf Wiedereinräumung des Besitzes oder auf Beseitigung oder Unterlassung einer Besitzstörung;</LA></DD><DT>10.</DT><DD Font="normal"><LA Size="normal">Berufungsurteile in vermögensrechtlichen Streitigkeiten. Wird die Berufung durch Urteil oder Beschluss gemäß § 522 Absatz 2 zurückgewiesen, ist auszusprechen, dass das angefochtene Urteil ohne Sicherheitsleistung vorläufig vollstreckbar ist;</LA></DD><DT>11.</DT><DD Font="normal"><LA Size="normal">andere Urteile in vermögensrechtlichen Streitigkeiten, wenn der Gegenstand der Verurteilung in der Hauptsache 1.250 Euro nicht übersteigt oder wenn nur die Entscheidung über die Kosten vollstreckbar ist und eine Vollstreckung im Wert von nicht mehr als 1.500 Euro ermöglicht.</LA></DD></DL></P></Content>
```

## Modelled subsection

Modelled: **§ 708 Nr. 11** (the sentence "andere Urteile in vermögensrechtlichen Streitigkeiten" with its two alternatives). Nr. 1 bis 10 are out of scope and are not modelled. Nr. 11 is the only numbered item of the slice that states euro thresholds (1.250 Euro and 1.500 Euro). The introductory words of § 708 ("Für vorläufig vollstreckbar ohne Sicherheitsleistung sind zu erklären") are the consequence and are not an input element.

## Tatbestand → elements

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `vermoegensrechtlich` | BOOL | "andere Urteile in vermögensrechtlichen Streitigkeiten" | trigger |
| `nicht_nr_1_bis_10` | BOOL | "andere Urteile" (judgment not covered by Nr. 1 bis 10) | condition |
| `hauptsache_cents` | EUR_CENTS | "wenn der Gegenstand der Verurteilung in der Hauptsache 1.250 Euro nicht übersteigt" (stored as 125000 cents) | condition, alternative 1 |
| `nur_kosten_vollstreckbar` | BOOL | "wenn nur die Entscheidung über die Kosten vollstreckbar ist" | condition, alternative 2 |
| `vollstreckungswert_cents` | EUR_CENTS | "eine Vollstreckung im Wert von nicht mehr als 1.500 Euro ermöglicht" (stored as 150000 cents) | condition, alternative 2 |

Amounts are in euro cents (`EUR_CENTS`), so 1.250 Euro is the integer 125000 and 1.500 Euro is the integer 150000. The integer limits are stated in the slice; the element domains `min 0` and `max 100000000000` are only the kernel's input range and carry no statutory meaning.

## Verdict rule

- **`trigger`** = `vermoegensrechtlich`. When it is false the verdict is **Silent**: Nr. 11 is not engaged.
- **`holds`** = `nicht_nr_1_bis_10` AND (`hauptsache_cents` ≤ 125000 OR (`nur_kosten_vollstreckbar` AND `vollstreckungswert_cents` ≤ 150000)).
- Otherwise, with the trigger true, the verdict is **Negated**.

The rule is encoded identically in `tatbestand.holds` (`all` / `any` / `le` / `all`), in `core.lean` (`zpoS708Verdict`) and in `export.lean` (`evalVerdict`).

## Two Holds bases

Nr. 11 has two alternatives joined by "oder". One Holds vector cannot make every element decisive, because a satisfied alternative hides the other. The test set therefore has two Holds bases:

- Base A (Hauptsache alternative): 125000 cents, `nur_kosten_vollstreckbar` false.
- Base B (cost alternative): 200000 cents, `nur_kosten_vollstreckbar` true, enforcement value 150000 cents.

Isolated flips are taken from the base in which the flipped element decides the verdict.

## Witnesses

`core.lean`:
- `holds_witness`: Hauptsache alternative (125000 cents) gives Holds. `holds_cost_witness` gives Holds through the cost alternative.
- `negated_witness`: 125001 cents with no cost alternative gives Negated.
- `silent_witness`: `vermoegensrechtlich` false gives Silent.
- `boundary_witness`: 125000 cents (Holds) versus 125001 cents (Negated), differing only in `hauptsacheCents`.
- `holds_requires_engagement` and `holds_requires_nicht_nr`: Holds requires the trigger and the "andere Urteile" condition.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`, all by `decide`.

`tests/mirror_cases.json` holds eight cases. Case H is the lower side of the threshold (124999 cents, Holds). The cost-alternative boundary is covered by case B (150000 cents, Holds) and case G (150001 cents, Negated).

## Opposing seats

- `seats/klaeger.json` (Klägerseite, creditor of the judgment) and `seats/beklagter.json` (Beklagtenseite, debtor of the judgment) map the same five core fields. Each seat asks about both alternatives of Nr. 11: the 1.250 Euro test and the costs-only test with the 1.500 Euro enforcement value.

## Scope and limits

- Nr. 1 bis 10 are out of scope. This cluster does not decide whether a judgment falls under them; that fact enters only as the Boolean `nicht_nr_1_bis_10`.
- The amount of the Hauptsache and the enforcement value are taken as given inputs. The cluster does not assess how the value is determined.
- The consequence of Holds (vorläufige Vollstreckbarkeit ohne Sicherheitsleistung) is not an element and is not decided by the cluster beyond the verdict label.
- Only the euro thresholds that the slice states are used.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
