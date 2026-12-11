# VwGO § 53 — Bestimmung des zuständigen Gerichts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 53, 66051, 67464, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Das zuständige Gericht innerhalb der Verwaltungsgerichtsbarkeit wird durch das nächsthöhere Gericht bestimmt, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn das an sich zuständige Gericht in einem einzelnen Fall an der Ausübung der Gerichtsbarkeit rechtlich oder tatsächlich verhindert ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wenn es wegen der Grenzen verschiedener Gerichtsbezirke ungewiß ist, welches Gericht für den Rechtsstreit zuständig ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn der Gerichtsstand sich nach § 52 richtet und verschiedene Gerichte in Betracht kommen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">wenn verschiedene Gerichte sich rechtskräftig für zuständig erklärt haben,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">wenn verschiedene Gerichte, von denen eines für den Rechtsstreit zuständig ist, sich rechtskräftig für unzuständig erklärt haben.</LA></DD></DL></P><P>(2) Wenn eine örtliche Zuständigkeit nach § 52 nicht gegeben ist, bestimmt das Bundesverwaltungsgericht das zuständige Gericht.</P><P>(3) Jeder am Rechtsstreit Beteiligte und jedes mit dem Rechtsstreit befaßte Gericht kann das im Rechtszug höhere Gericht oder das Bundesverwaltungsgericht anrufen. Das angerufene Gericht kann ohne mündliche Verhandlung entscheiden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 53 Abs. 1** (Bestimmung des zuständigen Gerichts durch das nächsthöhere Gericht). Abs. 1 is modelled as one trigger and one disjunction of the five alternatives of Nr. 1 to 5. Abs. 2 (Bundesverwaltungsgericht bei fehlender örtlicher Zuständigkeit nach § 52) and Abs. 3 (Anrufung durch Beteiligte und befasste Gerichte) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `rechtsstreit_zustaendigkeit_offen` (trigger) | BOOL | `Das zuständige Gericht innerhalb der Verwaltungsgerichtsbarkeit wird ... bestimmt` (the subject of Abs. 1; the consequence itself is not an input) | `zustaendigkeitOffen` |
| `gericht_verhindert` | BOOL | `wenn das an sich zuständige Gericht in einem einzelnen Fall an der Ausübung der Gerichtsbarkeit rechtlich oder tatsächlich verhindert ist` (Nr. 1) | `gerichtVerhindert` |
| `bezirksgrenzen_ungewiss` | BOOL | `wenn es wegen der Grenzen verschiedener Gerichtsbezirke ungewiß ist, welches Gericht für den Rechtsstreit zuständig ist` (Nr. 2) | `bezirksgrenzenUngewiss` |
| `gerichtsstand_52_mehrere_gerichte` | BOOL | `wenn der Gerichtsstand sich nach § 52 richtet und verschiedene Gerichte in Betracht kommen` (Nr. 3) | `gerichtsstand52MehrereGerichte` |
| `mehrere_gerichte_rechtskraeftig_zustaendig` | BOOL | `wenn verschiedene Gerichte sich rechtskräftig für zuständig erklärt haben` (Nr. 4) | `mehrereGerichteRechtskraeftigZustaendig` |
| `mehrere_gerichte_rechtskraeftig_unzustaendig` | BOOL | `wenn verschiedene Gerichte, von denen eines für den Rechtsstreit zuständig ist, sich rechtskräftig für unzuständig erklärt haben` (Nr. 5) | `mehrereGerichteRechtskraeftigUnzustaendig` |

No element is an integer: the slice states no amount, period or count. The trigger is the subject of Abs. 1, which the slice does not state as a separate condition; it is modelled so that the verdict is `Silent` when no competence determination under Abs. 1 is in question. This is the one element whose status as a condition rather than a presupposition is a reading and is flagged for review.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the five alternatives Nr. 1 to 5 holds (`holds` = `all` of the trigger and `any` of the five alternatives).
- **`Negated`:** the trigger holds but none of the five alternatives holds.
- **`Silent`:** the trigger fails. Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS53`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the trigger is present and Nr. 1 holds (`Holds`), versus the same case with Nr. 1 absent and no other alternative (`Negated`). Only `gericht_verhindert` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of Nr. 1 to 5.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat has one question for the trigger and one per alternative Nr. 1 to 5. `tests/mirror_cases.json` holds eight cases: `Holds` for each of Nr. 1 to 5 taken alone, `Negated` with the trigger and no alternative, `Silent` with the trigger absent, and one isolated trigger flip from a `Holds` vector (Silent).

Note on the isolated flips: for a disjunction, flipping one alternative from a `Holds` vector that has only that alternative yields the same input vector for each of Nr. 1 to 5 (trigger only). That vector is therefore included once as the `Negated` case.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, which court decides, the procedural consequences of a determination, or the content of Abs. 2 and Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
