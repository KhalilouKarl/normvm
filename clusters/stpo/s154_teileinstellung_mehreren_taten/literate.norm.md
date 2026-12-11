# StPO § 154 — Teileinstellung bei mehreren Taten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 154, 521141, 523117, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Die Staatsanwaltschaft kann von der Verfolgung einer Tat absehen, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">wenn die Strafe oder die Maßregel der Besserung und Sicherung, zu der die Verfolgung führen kann, neben einer Strafe oder Maßregel der Besserung und Sicherung, die gegen den Beschuldigten wegen einer anderen Tat rechtskräftig verhängt worden ist oder die er wegen einer anderen Tat zu erwarten hat, nicht beträchtlich ins Gewicht fällt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">darüber hinaus, wenn ein Urteil wegen dieser Tat in angemessener Frist nicht zu erwarten ist und wenn eine Strafe oder Maßregel der Besserung und Sicherung, die gegen den Beschuldigten rechtskräftig verhängt worden ist oder die er wegen einer anderen Tat zu erwarten hat, zur Einwirkung auf den Täter und zur Verteidigung der Rechtsordnung ausreichend erscheint.</LA></DD></DL></P><P>(2) Ist die öffentliche Klage bereits erhoben, so kann das Gericht auf Antrag der Staatsanwaltschaft das Verfahren in jeder Lage vorläufig einstellen.</P><P>(3) Ist das Verfahren mit Rücksicht auf eine wegen einer anderen Tat bereits rechtskräftig erkannten Strafe oder Maßregel der Besserung und Sicherung vorläufig eingestellt worden, so kann es, falls nicht inzwischen Verjährung eingetreten ist, wieder aufgenommen werden, wenn die rechtskräftig erkannte Strafe oder Maßregel der Besserung und Sicherung nachträglich wegfällt.</P><P>(4) Ist das Verfahren mit Rücksicht auf eine wegen einer anderen Tat zu erwartende Strafe oder Maßregel der Besserung und Sicherung vorläufig eingestellt worden, so kann es, falls nicht inzwischen Verjährung eingetreten ist, binnen drei Monaten nach Rechtskraft des wegen der anderen Tat ergehenden Urteils wieder aufgenommen werden.</P><P>(5) Hat das Gericht das Verfahren vorläufig eingestellt, so bedarf es zur Wiederaufnahme eines Gerichtsbeschlusses.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 154 Abs. 1** (Nr. 1 and Nr. 2). Abs. 2 (nach erhobener öffentlicher Klage), Abs. 3, Abs. 4 (Wiederaufnahme, drei Monate) and Abs. 5 (Gerichtsbeschluss) are out of scope and are not modelled here.

Reading of the slice: the consequence phrase "Die Staatsanwaltschaft kann von der Verfolgung einer Tat absehen" is not an element. Abs. 1 Nr. 1 and Nr. 2 are read as alternatives (`oder`); Nr. 2 is read as the further branch introduced by "darüber hinaus". Every element below is a condition taken from the slice.

| Element id | Kind | Words of the slice (verbatim) |
|---|---|---|
| `other_act_sanction` (trigger) | BOOL | "neben einer Strafe oder Maßregel der Besserung und Sicherung, die gegen den Beschuldigten wegen einer anderen Tat rechtskräftig verhängt worden ist oder die er wegen einer anderen Tat zu erwarten hat" |
| `not_considerable` | BOOL | "nicht beträchtlich ins Gewicht fällt" (Nr. 1) |
| `no_timely_judgment` | BOOL | "wenn ein Urteil wegen dieser Tat in angemessener Frist nicht zu erwarten ist" (Nr. 2) |
| `sufficient_effect` | BOOL | "zur Einwirkung auf den Täter und zur Verteidigung der Rechtsordnung ausreichend erscheint" (Nr. 2) |

No element is an integer: the slice of Abs. 1 states no number. The three-month period in Abs. 4 is outside the modelled subsection.

## Three-valued verdict

- `trigger` = `other_act_sanction`. When it is false the verdict is `Silent`.
- `holds` = `other_act_sanction` AND (`not_considerable` OR (`no_timely_judgment` AND `sufficient_effect`)).
- Otherwise (trigger true, `holds` false) the verdict is `Negated`.

`Holds` means that the conditions of Abs. 1 are met. It does not state the discretionary decision of the Staatsanwaltschaft.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Nr. 1 vector `Holds` versus the same vector with `not_considerable` set to false, which is `Negated`.
- `holds_requires_other_act_sanction` and `silent_requires_no_other_act` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Seats and tests

Two seats, `seats/staatsanwaltschaft.json` and `seats/beschuldigter.json`, map the four core fields. Each seat question covers both alternatives of the element `other_act_sanction` ("rechtskräftig verhängt" and "zu erwarten") and both aspects of `sufficient_effect` ("Einwirkung auf den Täter" and "Verteidigung der Rechtsordnung").

`tests/mirror_cases.json` holds nine fixtures: two `Holds` (one per branch), one `Silent`, two base `Negated`, and one isolated flip per element from a base vector. No two fixtures share an input vector. The isolated flips start from different base vectors, because no single `Holds` vector breaks on every element.

## Scope and context

Only the four Abs. 1 elements are inputs. The verdict does not depend on Abs. 2 to 5, on the decision of the Staatsanwaltschaft, or on the sanction amount.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
