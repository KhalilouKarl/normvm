# EStG § 48 — Steuerabzug

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 48, 1061216, 1063321, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Erbringt jemand im Inland eine Bauleistung (Leistender) an einen Unternehmer im Sinne des § 2 des Umsatzsteuergesetzes oder an eine juristische Person des öffentlichen Rechts (Leistungsempfänger), ist der Leistungsempfänger verpflichtet, von der Gegenleistung einen Steuerabzug in Höhe von 15 Prozent für Rechnung des Leistenden vorzunehmen. <SUP class="Rec">2</SUP>Vermietet der Leistungsempfänger Wohnungen, so ist Satz 1 nicht auf Bauleistungen für diese Wohnungen anzuwenden, wenn er nicht mehr als zwei Wohnungen vermietet. <SUP class="Rec">3</SUP>Bauleistungen sind alle Leistungen, die der Herstellung, Instandsetzung, Instandhaltung, Änderung oder Beseitigung von Bauwerken dienen. <SUP class="Rec">4</SUP>Als Leistender gilt auch derjenige, der über eine Leistung abrechnet, ohne sie erbracht zu haben.</P><P>(2) <SUP class="Rec">1</SUP>Der Steuerabzug muss nicht vorgenommen werden, wenn der Leistende dem Leistungsempfänger eine im Zeitpunkt der Gegenleistung gültige Freistellungsbescheinigung nach § 48b Absatz 1 Satz 1 vorlegt oder die Gegenleistung im laufenden Kalenderjahr den folgenden Betrag voraussichtlich nicht übersteigen wird: <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>15 000 Euro, wenn der Leistungsempfänger ausschließlich steuerfreie Umsätze nach § 4 Nummer 12 Satz 1 des Umsatzsteuergesetzes ausführt,</LA></DD><DT>2.</DT><DD Font="normal"><LA>5 000 Euro in den übrigen Fällen.</LA></DD></DL> <SUP class="Rec">2</SUP>Für die Ermittlung des Betrags sind die für denselben Leistungsempfänger erbrachten und voraussichtlich zu erbringenden Bauleistungen zusammenzurechnen.</P><P>(3) Gegenleistung im Sinne des Absatzes 1 ist das Entgelt zuzüglich Umsatzsteuer.</P><P>(4) Wenn der Leistungsempfänger den Steuerabzugsbetrag angemeldet und abgeführt hat, <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>ist § 160 Absatz 1 Satz 1 der Abgabenordnung nicht anzuwenden,</LA></DD><DT>2.</DT><DD Font="normal"><LA>sind § 42d Absatz 6 und 8 und § 50a Absatz 7 nicht anzuwenden.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 48 Abs. 1 Satz 1 und Satz 2** (Steuerabzug bei Bauleistungen). The Satz 2 exception is part of Abs. 1 and is modelled as an element. Out of scope: Abs. 1 Satz 3 and Satz 4 (definitions of `Bauleistungen` and of the `Leistender`), Abs. 2 (Freistellungsbescheinigung and the Betragsgrenzen of 5 000 and 15 000 Euro), Abs. 3 (Gegenleistung) and Abs. 4 (Verweise auf andere Vorschriften). The rate of 15 Prozent is the consequence of the rule and is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `domestic_construction_service` (trigger) | BOOL | `Erbringt jemand im Inland eine Bauleistung (Leistender)` | `domesticConstructionService` |
| `recipient_is_entrepreneur_or_jpoer` | BOOL | `an einen Unternehmer im Sinne des § 2 des Umsatzsteuergesetzes oder an eine juristische Person des öffentlichen Rechts (Leistungsempfänger)` | `recipientIsEntrepreneurOrJpoer` |
| `flat_letting_exception` | BOOL | `Vermietet der Leistungsempfänger Wohnungen, so ist Satz 1 nicht auf Bauleistungen für diese Wohnungen anzuwenden, wenn er nicht mehr als zwei Wohnungen vermietet.` (Satz 2) | `flatLettingException` |

Both alternatives of the recipient (Unternehmer im Sinne des § 2 UStG, or juristische Person des öffentlichen Rechts) are kept in one element. The Satz 2 exception is one condition: the recipient rents out flats and no more than two of them. If the recipient rents out no flats, Satz 2 does not apply and the element is false.

The consequence (`ist der Leistungsempfänger verpflichtet, ... einen Steuerabzug ... vorzunehmen`) is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, the recipient condition holds, and `flat_letting_exception` does not hold (`holds` = `all` of the trigger, the recipient condition and `not` the exception).
- **`Negated`:** the trigger holds, but the recipient condition fails or the Satz 2 exception applies.
- **`Silent`:** the trigger fails. No domestic Bauleistung is performed, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS48`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Bauleistung to an Unternehmer, with the Satz 2 exception absent (`Holds`) and present (`Negated`). Only `flat_letting_exception` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the recipient condition, and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/leistender.json` (Leistender) and `seats/leistungsempfaenger.json` (Leistungsempfänger). `tests/mirror_cases.json` holds six cases: `Holds` (base vector), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`), a further `Negated` with several failures, and an all-false `Silent`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 and Satz 2 are met in the input facts. It does not model the Freistellungsbescheinigung under Abs. 2, the Betragsgrenzen, the Anmeldung and Abführung of the Steuerabzugsbetrag, or any liability consequence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
