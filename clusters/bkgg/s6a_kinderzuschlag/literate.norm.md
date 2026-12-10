# BKGG § 6a — Kinderzuschlag & Transfer Cliff Specification

Formal verification of entitlement boundaries under `§ 6a Abs. 1, 1a BKGG` (`StatutoryVerdict::{Holds, Negated, Silent}`), demonstrating a sharp `-€99.64` net disposable-income cliff upon `+€1` monthly gross wage transition (`€2,007 -> €2,008`) for a couple household with one child.

## Official Statutory Text (`§ 5 UrhG`)

### § 6a Abs. 1 BKGG — Entitlement & SGB II Avoidance Gate
<!-- @ref(bkgg_1996, § 6a Abs. 1, 21102, 22598, 5df8172355832dfd4b418f8bb1ef4848aff29bd5b0135cba60b6fd663a2be8b8) -->
```xml-slice
<P>(1) Personen erhalten für in ihrem Haushalt lebende unverheiratete oder nicht verpartnerte Kinder, die noch nicht das 25. Lebensjahr vollendet haben, einen Kinderzuschlag, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sie für diese Kinder nach diesem Gesetz oder nach dem X. Abschnitt des Einkommensteuergesetzes Anspruch auf Kindergeld oder Anspruch auf andere Leistungen im Sinne von § 4 haben,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sie mit Ausnahme des Wohngeldes, des Kindergeldes und des Kinderzuschlags über Einkommen im Sinne des § 11 Absatz 1 Satz 1 und 2 des Zweiten Buches Sozialgesetzbuch in Höhe von mindestens 900 Euro oder, wenn sie alleinerziehend sind, in Höhe von mindestens 600 Euro verfügen, wobei Beträge nach § 11b des Zweiten Buches Sozialgesetzbuch nicht abzusetzen sind, und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">bei Bezug des Kinderzuschlags keine Hilfebedürftigkeit im Sinne des § 9 des Zweiten Buches Sozialgesetzbuch besteht, wobei die Bedarfe nach § 28 des Zweiten Buches Sozialgesetzbuch außer Betracht bleiben. Bei der Prüfung der Hilfebedürftigkeit ist das für den Antragsmonat bewilligte Wohngeld zu berücksichtigen. Wird kein Wohngeld bezogen und könnte mit Wohngeld und Kinderzuschlag Hilfebedürftigkeit vermieden werden, ist bei der Prüfung Wohngeld in der Höhe anzusetzen, in der es voraussichtlich für den Antragsmonat zu bewilligen wäre.</LA></DD></DL></P>
```

### § 6a Abs. 1a BKGG — 100-Euro Tolerance Bridge
<!-- @ref(bkgg_1996, § 6a Abs. 1a, 22598, 23456, 5df8172355832dfd4b418f8bb1ef4848aff29bd5b0135cba60b6fd663a2be8b8) -->
```xml-slice
<P>(1a) Ein Anspruch auf Kinderzuschlag besteht abweichend von Absatz 1 Nummer 3, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei Bezug von Kinderzuschlag Hilfebedürftigkeit besteht, der Bedarfsgemeinschaft zur Vermeidung von Hilfebedürftigkeit aber mit ihrem Einkommen, dem Kinderzuschlag und dem Wohngeld höchstens 100 Euro fehlen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sich bei der Ermittlung des Einkommens der Eltern nach § 11b Absatz 2 bis 3 des Zweiten Buches Sozialgesetzbuch wegen Einkommen aus Erwerbstätigkeit Absetzbeträge in Höhe von mindestens 100 Euro ergeben und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">kein Mitglied der Bedarfsgemeinschaft Leistungen nach dem Zweiten oder nach dem Zwölften Buch Sozialgesetzbuch erhält oder beantragt hat.</LA></DD></DL></P>
```

## Three-Valued Verdict & Verified Witnesses
- **`Holds`:** Monthly household gross meets the statutory minimum gate (`600 EUR` single / `900 EUR` couple) and KiZ + Wohngeld avoids SGB II need (or stays within the `100 EUR` `Abs. 1a` band).
- **`Negated`:** Eligibility gate fails cleanly below minimum earned income or exceeds SGB II need threshold beyond tolerance.
- **`Silent`:** Statutory text raises no Kinderzuschlag entitlement/disqualification when no eligible child resides in the household (`children = 0`).

> **Verification Notice (`§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`):** Scientific *research artifact* providing **no legal or tax advice** and creating no confidentiality obligation under `§ 203 StGB`. Verbatim statutory slices quoted under `§ 5 UrhG`.
