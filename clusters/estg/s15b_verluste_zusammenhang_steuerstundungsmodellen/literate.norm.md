# EStG § 15b — Verluste im Zusammenhang mit Steuerstundungsmodellen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 15b, 511290, 514785, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Verluste im Zusammenhang mit einem Steuerstundungsmodell dürfen weder mit Einkünften aus Gewerbebetrieb noch mit Einkünften aus anderen Einkunftsarten ausgeglichen werden; sie dürfen auch nicht nach § 10d abgezogen werden. <SUP class="Rec">2</SUP>Die Verluste mindern jedoch die Einkünfte, die der Steuerpflichtige in den folgenden Wirtschaftsjahren aus derselben Einkunftsquelle erzielt. <SUP class="Rec">3</SUP>§ 15a ist insoweit nicht anzuwenden.</P><P>(2) <SUP class="Rec">1</SUP>Ein Steuerstundungsmodell im Sinne des Absatzes 1 liegt vor, wenn auf Grund einer modellhaften Gestaltung steuerliche Vorteile in Form negativer Einkünfte erzielt werden sollen. <SUP class="Rec">2</SUP>Dies ist der Fall, wenn dem Steuerpflichtigen auf Grund eines vorgefertigten Konzepts die Möglichkeit geboten werden soll, zumindest in der Anfangsphase der Investition Verluste mit übrigen Einkünften zu verrechnen. <SUP class="Rec">3</SUP>Dabei ist es ohne Belang, auf welchen Vorschriften die negativen Einkünfte beruhen.</P><P>(3) Absatz 1 ist nur anzuwenden, wenn innerhalb der Anfangsphase das Verhältnis der Summe der prognostizierten Verluste zur Höhe des gezeichneten und nach dem Konzept auch aufzubringenden Kapitals oder bei Einzelinvestoren des eingesetzten Eigenkapitals 10 Prozent übersteigt.</P><P>(3a) Unabhängig von den Voraussetzungen nach den Absätzen 2 und 3 liegt ein Steuerstundungsmodell im Sinne des Absatzes 1 insbesondere vor, wenn ein Verlust aus Gewerbebetrieb entsteht oder sich erhöht, indem ein Steuerpflichtiger, der nicht auf Grund gesetzlicher Vorschriften verpflichtet ist, Bücher zu führen und regelmäßig Abschlüsse zu machen, auf Grund des Erwerbs von Wirtschaftsgütern des Umlaufvermögens sofort abziehbare Betriebsausgaben tätigt, wenn deren Übereignung ohne körperliche Übergabe durch Besitzkonstitut nach § 930 des Bürgerlichen Gesetzbuchs oder durch Abtretung des Herausgabeanspruchs nach § 931 des Bürgerlichen Gesetzbuchs erfolgt.</P><P>(4) <SUP class="Rec">1</SUP>Der nach Absatz 1 nicht ausgleichsfähige Verlust ist jährlich gesondert festzustellen. <SUP class="Rec">2</SUP>Dabei ist von dem verrechenbaren Verlust des Vorjahres auszugehen. <SUP class="Rec">3</SUP>Der Feststellungsbescheid kann nur insoweit angegriffen werden, als der verrechenbare Verlust gegenüber dem verrechenbaren Verlust des Vorjahres sich verändert hat. <SUP class="Rec">4</SUP>Handelt es sich bei dem Steuerstundungsmodell um eine Gesellschaft oder Gemeinschaft im Sinne des § 180 Absatz 1 Satz 1 Nummer 2 Buchstabe a der Abgabenordnung, ist das für die gesonderte und einheitliche Feststellung der einkommensteuerpflichtigen und körperschaftsteuerpflichtigen Einkünfte aus dem Steuerstundungsmodell zuständige Finanzamt für den Erlass des Feststellungsbescheids nach Satz 1 zuständig; anderenfalls ist das Betriebsfinanzamt (§ 18 Absatz 1 Nummer 2 der Abgabenordnung) zuständig. <SUP class="Rec">5</SUP>Handelt es sich bei dem Steuerstundungsmodell um eine Gesellschaft oder Gemeinschaft im Sinne des § 180 Absatz 1 Satz 1 Nummer 2 Buchstabe a der Abgabenordnung, können die gesonderten Feststellungen nach Satz 1 mit der gesonderten und einheitlichen Feststellung der einkommensteuerpflichtigen und körperschaftsteuerpflichtigen Einkünfte aus dem Steuerstundungsmodell verbunden werden; in diesen Fällen sind die gesonderten Feststellungen nach Satz 1 einheitlich durchzuführen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 15b Abs. 3** (Anwendungsschwelle für Abs. 1). Abs. 3 Satz 1 states that Abs. 1 is applied only if, within the Anfangsphase, the ratio of the summed forecast losses to the subscribed capital (or, for individual investors, the equity used) exceeds 10 Prozent. The consequence of Abs. 1 (no offset against other income, no Verlustabzug nach § 10d) is not an input element; `Holds` means that Abs. 1 applies.

Out of scope: Abs. 1 (the offset restriction itself, modelled only as the trigger concept), Abs. 2 (definition of a Steuerstundungsmodell), Abs. 3a (the deemed model for sofortige Betriebsausgaben with Umlaufvermögen), Abs. 4 and Abs. 5 (annual determination and competent tax office). The term Steuerstundungsmodell is taken as given through the trigger; its definition in Abs. 2 is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `loss_in_tax_shelter_model` (trigger) | BOOL | `Verluste im Zusammenhang mit einem Steuerstundungsmodell` (Abs. 1 Satz 1, referenced in Abs. 3) | `lossInTaxShelterModel` |
| `within_initial_phase` | BOOL | `innerhalb der Anfangsphase` (Abs. 3) | `withinInitialPhase` |
| `loss_to_capital_ratio_bps` | BPS | `das Verhältnis der Summe der prognostizierten Verluste zur Höhe des gezeichneten und nach dem Konzept auch aufzubringenden Kapitals oder bei Einzelinvestoren des eingesetzten Eigenkapitals 10 Prozent übersteigt` (Abs. 3) | `lossToCapitalRatioBps` |

The ratio element is expressed in basis points, so that the threshold `10 Prozent` is the integer `1000`. The threshold is `gt` (übersteigt): exactly 1000 bps does not satisfy it. The denominator has two statutory alternatives (Kapital for a Gesellschaft or Gemeinschaft, eingesetztes Eigenkapital for Einzelinvestoren); the element is the ratio to whichever base applies and both alternatives are covered by the seat questions.

No element is a legal consequence: `Holds` means that Abs. 1 is applicable to the losses.

## Verdict rule

- **`Holds`:** the trigger holds, `within_initial_phase` holds, and `loss_to_capital_ratio_bps` is greater than 1000 (`holds` = `all` of the trigger, the initial-phase flag and `gt(ratio, 1000)`).
- **`Negated`:** the trigger holds but the initial-phase flag is absent, or the ratio does not exceed 10 Prozent (including exactly 1000 bps).
- **`Silent`:** the trigger fails. No loss is connected with a Steuerstundungsmodell, so Abs. 3 does not engage.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS15b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same loss position with the ratio at 1001 bps gives `Holds`, at 1000 bps gives `Negated`. Only the ratio differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the initial-phase flag and a ratio above 1000 bps.
- `silent_requires_no_tax_shelter_model`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (ratio below threshold, initial-phase flag absent), `Silent` (all false), a `Silent` trigger flip, and one isolated flip per element from the `Holds` vector (initial-phase flip gives `Negated`, ratio at 1000 bps gives `Negated`).

## Scope and limits

The verdict only states whether the Abs. 3 application threshold is met for the facts given. It does not establish the facts, the forecast of losses, the amount of capital, or whether a model is a Steuerstundungsmodell under Abs. 2. It does not state any tax consequence for a specific taxpayer.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
