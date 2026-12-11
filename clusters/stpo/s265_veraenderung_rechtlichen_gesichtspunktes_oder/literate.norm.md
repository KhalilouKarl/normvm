# StPO § 265 — Veränderung des rechtlichen Gesichtspunktes oder der Sachlage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 265, 667375, 669039, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Der Angeklagte darf nicht auf Grund eines anderen als des in der gerichtlich zugelassenen Anklage angeführten Strafgesetzes verurteilt werden, ohne daß er zuvor auf die Veränderung des rechtlichen Gesichtspunktes besonders hingewiesen und ihm Gelegenheit zur Verteidigung gegeben worden ist.</P><P>(2) Ebenso ist zu verfahren, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sich erst in der Verhandlung vom Strafgesetz besonders vorgesehene Umstände ergeben, welche die Strafbarkeit erhöhen oder die Anordnung einer Maßnahme oder die Verhängung einer Nebenstrafe oder Nebenfolge rechtfertigen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Gericht von einer in der Verhandlung mitgeteilten vorläufigen Bewertung der Sach- oder Rechtslage abweichen will oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Hinweis auf eine veränderte Sachlage zur genügenden Verteidigung des Angeklagten erforderlich ist.</LA></DD></DL></P><P>(3) Bestreitet der Angeklagte unter der Behauptung, auf die Verteidigung nicht genügend vorbereitet zu sein, neu hervorgetretene Umstände, welche die Anwendung eines schwereren Strafgesetzes gegen den Angeklagten zulassen als des in der gerichtlich zugelassenen Anklage angeführten oder die zu den in Absatz 2 Nummer 1 bezeichneten gehören, so ist auf seinen Antrag die Hauptverhandlung auszusetzen.</P><P>(4) Auch sonst hat das Gericht auf Antrag oder von Amts wegen die Hauptverhandlung auszusetzen, falls dies infolge der veränderten Sachlage zur genügenden Vorbereitung der Anklage oder der Verteidigung angemessen erscheint.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 265 Abs. 1 only. The bar on a conviction under a different statute without prior notice and opportunity to defend.

| Element id | Words of the verbatim slice | Kind |
|---|---|---|
| `different_statute` | "auf Grund eines anderen als des in der gerichtlich zugelassenen Anklage angeführten Strafgesetzes verurteilt" | BOOL (trigger) |
| `prior_notice` | "zuvor auf die Veränderung des rechtlichen Gesichtspunktes besonders hingewiesen" | BOOL |
| `defense_opportunity` | "ihm Gelegenheit zur Verteidigung gegeben worden ist" | BOOL |

No integer element: Abs. 1 states no number, period or amount.

## Verdict rule

- **`Silent`:** `different_statute` is false. Abs. 1 is not engaged.
- **`Holds`:** `different_statute` is true, and `prior_notice` and `defense_opportunity` are both true.
- **`Negated`:** `different_statute` is true, and at least one of `prior_notice` and `defense_opportunity` is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: two inputs differing only in `prior_notice` (Holds versus Negated).
- `holds_requires_all_elements` and `silent_requires_no_statute_change` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/staatsanwaltschaft.json` (prosecution) and `seats/angeklagter.json` (defendant). `tests/mirror_cases.json` holds six fixtures: the Holds vector, the isolated flip of each element (`different_statute` gives Silent, the other two give Negated), and two further Negated and Silent vectors.

## Scope limits

- Out of scope: § 265 Abs. 2 Nr. 1 to 3, Abs. 3 (suspension on motion for newly arisen circumstances) and Abs. 4 (suspension in general).
- "Zuvor" is modelled as a Boolean input. The model does not order events in time.
- Whether a notice was given in fact, and whether it was adequate, is an input and not decided by this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
