# StPO § 140 — Notwendige Verteidigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 140, 479622, 481890, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Ein Fall der notwendigen Verteidigung liegt vor, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zu erwarten ist, dass die Hauptverhandlung im ersten Rechtszug vor dem Oberlandesgericht, dem Landgericht oder dem Schöffengericht stattfindet;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">dem Beschuldigten ein Verbrechen zur Last gelegt wird;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">das Verfahren zu einem Berufsverbot führen kann;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">der Beschuldigte nach den §§ 115, 115a, 128 Absatz 1 oder § 129 einem Gericht zur Entscheidung über Haft oder einstweilige Unterbringung vorzuführen ist;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">der Beschuldigte sich auf Grund richterlicher Anordnung oder mit richterlicher Genehmigung in einer Anstalt befindet;</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">zur Vorbereitung eines Gutachtens über den psychischen Zustand des Beschuldigten seine Unterbringung nach § 81 in Frage kommt;</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">zu erwarten ist, dass ein Sicherungsverfahren durchgeführt wird;</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">der bisherige Verteidiger durch eine Entscheidung von der Mitwirkung in dem Verfahren ausgeschlossen ist;</LA></DD><DT>9.</DT><DD Font="normal"><LA Size="normal">dem Verletzten nach den §§ 397a und 406h Absatz 3 und 4 ein Rechtsanwalt beigeordnet worden ist;</LA></DD><DT>10.</DT><DD Font="normal"><LA Size="normal">bei einer richterlichen Vernehmung die Mitwirkung eines Verteidigers auf Grund der Bedeutung der Vernehmung zur Wahrung der Rechte des Beschuldigten geboten erscheint;</LA></DD><DT>11.</DT><DD Font="normal"><LA Size="normal">ein seh-, hör- oder sprachbehinderter Beschuldigter die Bestellung beantragt.</LA></DD></DL></P><P>(2) Ein Fall der notwendigen Verteidigung liegt auch vor, wenn wegen der Schwere der Tat, der Schwere der zu erwartenden Rechtsfolge oder wegen der Schwierigkeit der Sach- oder Rechtslage die Mitwirkung eines Verteidigers geboten erscheint oder wenn ersichtlich ist, dass sich der Beschuldigte nicht selbst verteidigen kann.</P><P>(3) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled rule: **Abs. 1 Nr. 11** only (`ein seh-, hör- oder sprachbehinderter Beschuldigter die Bestellung beantragt`). Abs. 1 Nr. 1 to 10, Abs. 2 and Abs. 3 are out of scope of this cluster.

| Element id | Kind | Statutory words (verbatim slice) |
|---|---|---|
| `beschuldigter` (trigger) | BOOL | "ein … Beschuldigter" (Nr. 11) |
| `sinnesbehindert` | BOOL | "seh-, hör- oder sprachbehinderter" (Nr. 11; the three alternatives are all covered by the seat questions) |
| `bestellung_beantragt` | BOOL | "die Bestellung beantragt" (Nr. 11) |

All three elements are BOOL. The slice states no number, so no integer element is used.

## Verdict rule

- **`Silent`:** `beschuldigter` is false. Nr. 11 is not engaged.
- **`Holds`:** `beschuldigter`, `sinnesbehindert` and `bestellung_beantragt` are all true.
- **`Negated`:** `beschuldigter` is true and at least one of `sinnesbehindert`, `bestellung_beantragt` is false.

## Witnesses (`core.lean`)

- `silent_witness`: not a Beschuldigter.
- `negated_witness`: Beschuldigter, not impaired.
- `holds_witness`: impaired Beschuldigter who requests the appointment.
- `boundary_witness`: flipping only `sinnesbehindert` moves the verdict from `Negated` to `Holds`.
- `holds_requires_all_elements`: `Holds` forces all three elements.

## Scope limits

- Only Abs. 1 Nr. 11 is modelled. Abs. 1 Nr. 1 to 10 (other grounds, such as a Verbrechen or a Berufsverbot) and Abs. 2 (Schwere der Tat, Schwere der Rechtsfolge, Schwierigkeit der Sach- oder Rechtslage, fehlende Selbstverteidigungsfähigkeit) are out of scope.
- `beschuldigter` is taken as the trigger because Nr. 11 speaks of "ein … Beschuldigter". Whether the trigger reading matches the full scope of § 140 is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
