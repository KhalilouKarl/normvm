# AktG § 71c — Veräußerung und Einziehung eigener Aktien

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 71c, 143673, 144322, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Hat die Gesellschaft eigene Aktien unter Verstoß gegen § 71 Abs. 1 oder 2 erworben, so müssen sie innerhalb eines Jahres nach ihrem Erwerb veräußert werden.</P><P>(2) Entfallen auf die Aktien, welche die Gesellschaft nach § 71 Abs. 1 in zulässiger Weise erworben hat und noch besitzt, mehr als zehn vom Hundert des Grundkapitals, so muß der Teil der Aktien, der diesen Satz übersteigt, innerhalb von drei Jahren nach dem Erwerb der Aktien veräußert werden.</P><P>(3) Sind eigene Aktien innerhalb der in den Absätzen 1 und 2 vorgesehenen Fristen nicht veräußert worden, so sind sie nach § 237 einzuziehen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 71c Abs. 2 Satz 1** (Veräußerung des Teils eigener Aktien, der zehn vom Hundert des Grundkapitals übersteigt). Out of scope: Abs. 1 (Veräußerung innerhalb eines Jahres nach Erwerb unter Verstoß gegen § 71 Abs. 1 oder 2), Abs. 2 Satz 1 only as to its conditions, and Abs. 3 (Einziehung nach § 237). The consequence of Abs. 2 (the Teil must be sold within three years) is not an input element; `Holds` means that this consequence applies.

Unit convention (not statute text): `zehn vom Hundert` is encoded as 1000 basis points (BPS; 10000 = 100 Prozent of the Grundkapital).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `lawfully_acquired_and_held` (trigger) | BOOL | `Aktien, welche die Gesellschaft nach § 71 Abs. 1 in zulässiger Weise erworben hat und noch besitzt` | `lawfullyAcquiredAndHeld` |
| `held_share_bps` | BPS (0 to 10000) | `Entfallen auf die Aktien ... mehr als zehn vom Hundert des Grundkapitals` | `heldShareBps` |

## Verdict rule

- **`Holds`:** `lawfully_acquired_and_held` holds and `held_share_bps` is greater than 1000 (`all` of the trigger and `gt`).
- **`Negated`:** the trigger holds and `held_share_bps` is at most 1000 (the threshold is "mehr als", so exactly 1000 bps does not engage the Teil-Veräußerung).
- **`Silent`:** the trigger fails. No lawfully acquired and still held shares, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS71c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 1001 bps (`Holds`) versus 1000 bps (`Negated`). Only `held_share_bps` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and a held share above 1000 bps.
- `silent_requires_not_held`: `Silent` is reached only when the trigger is absent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/aktionaer.json` (Aktionär). The trigger question asks for both statutory alternatives (permissible acquisition under § 71 Abs. 1 and continued holding). `tests/mirror_cases.json` holds seven cases: `Holds` (1001 and 10000 bps), `Negated` (1000, 500 and 0 bps with the trigger true), and `Silent` (trigger false, with 1001 and 0 bps). The isolated flips from the `Holds` vector are the trigger flip (`A71C-C3`, Silent) and the threshold flip (`A71C-C2`, Negated).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model how the acquisition under § 71 Abs. 1 was established, whether the holding is measured at a particular date, or the consequences of the Veräußerungspflicht.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
