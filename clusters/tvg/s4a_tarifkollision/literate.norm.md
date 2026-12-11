# TVG § 4a — Tarifkollision

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tvg, § 4a, 5139, 8211, 3fbea7dba027779232f044a844ca78ca427edfbd23a525bc11500fbb36fc9f8f) -->
```xml-slice
<Content><P>(1) Zur Sicherung der Schutzfunktion, Verteilungsfunktion, Befriedungsfunktion sowie Ordnungsfunktion von Rechtsnormen des Tarifvertrags werden Tarifkollisionen im Betrieb vermieden.</P><P>(2) Der Arbeitgeber kann nach § 3 an mehrere Tarifverträge unterschiedlicher Gewerkschaften gebunden sein. Soweit sich die Geltungsbereiche nicht inhaltsgleicher Tarifverträge verschiedener Gewerkschaften überschneiden (kollidierende Tarifverträge), sind im Betrieb nur die Rechtsnormen des Tarifvertrags derjenigen Gewerkschaft anwendbar, die zum Zeitpunkt des Abschlusses des zuletzt abgeschlossenen kollidierenden Tarifvertrags im Betrieb die meisten in einem Arbeitsverhältnis stehenden Mitglieder hat (Mehrheitstarifvertrag); wurden beim Zustandekommen des Mehrheitstarifvertrags die Interessen von Arbeitnehmergruppen, die auch von dem nach dem ersten Halbsatz nicht anzuwendenden Tarifvertrag erfasst werden, nicht ernsthaft und wirksam berücksichtigt, sind auch die Rechtsnormen dieses Tarifvertrags anwendbar. Kollidieren die Tarifverträge erst zu einem späteren Zeitpunkt, ist dieser für die Mehrheitsfeststellung maßgeblich. Als Betriebe gelten auch ein Betrieb nach § 1 Absatz 1 Satz 2 des Betriebsverfassungsgesetzes und ein durch Tarifvertrag nach § 3 Absatz 1 Nummer 1 bis 3 des Betriebsverfassungsgesetzes errichteter Betrieb, es sei denn, dies steht den Zielen des Absatzes 1 offensichtlich entgegen. Dies ist insbesondere der Fall, wenn die Betriebe von Tarifvertragsparteien unterschiedlichen Wirtschaftszweigen oder deren Wertschöpfungsketten zugeordnet worden sind.</P><P>(3) Für Rechtsnormen eines Tarifvertrags über eine betriebsverfassungsrechtliche Frage nach § 3 Absatz 1 und § 117 Absatz 2 des Betriebsverfassungsgesetzes gilt Absatz 2 Satz 2 nur, wenn diese betriebsverfassungsrechtliche Frage bereits durch Tarifvertrag einer anderen Gewerkschaft geregelt ist.</P><P>(4) Eine Gewerkschaft kann vom Arbeitgeber oder von der Vereinigung der Arbeitgeber die Nachzeichnung der Rechtsnormen eines mit ihrem Tarifvertrag kollidierenden Tarifvertrags verlangen. Der Anspruch auf Nachzeichnung beinhaltet den Abschluss eines die Rechtsnormen des kollidierenden Tarifvertrags enthaltenden Tarifvertrags, soweit sich die Geltungsbereiche und Rechtsnormen der Tarifverträge überschneiden. Die Rechtsnormen eines nach Satz 1 nachgezeichneten Tarifvertrags gelten unmittelbar und zwingend, soweit der Tarifvertrag der nachzeichnenden Gewerkschaft nach Absatz 2 Satz 2 nicht zur Anwendung kommt.</P><P>(5) Nimmt ein Arbeitgeber oder eine Vereinigung von Arbeitgebern mit einer Gewerkschaft Verhandlungen über den Abschluss eines Tarifvertrags auf, ist der Arbeitgeber oder die Vereinigung von Arbeitgebern verpflichtet, dies rechtzeitig und in geeigneter Weise bekanntzugeben. Eine andere Gewerkschaft, zu deren satzungsgemäßen Aufgaben der Abschluss eines Tarifvertrags nach Satz 1 gehört, ist berechtigt, dem Arbeitgeber oder der Vereinigung von Arbeitgebern ihre Vorstellungen und Forderungen mündlich vorzutragen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4a Abs. 2 Satz 2 Halbsatz 2** (Anwendbarkeit der Rechtsnormen eines Tarifvertrags, der nicht der Mehrheitstarifvertrag ist, wenn die Interessen bestimmter Arbeitnehmergruppen beim Zustandekommen des Mehrheitstarifvertrags nicht ernsthaft und wirksam berücksichtigt wurden). The consequence clause (`sind auch die Rechtsnormen dieses Tarifvertrags anwendbar`) is the verdict `Holds`, not an input.

Out of scope: Abs. 1 (Zweck), Abs. 2 Satz 1 (Mehrheitstarifvertrag rule as such, including the timing rule for the majority determination), Abs. 2 Satz 2 Halbsatz 1 (the majority determination itself, which the modelled Halbsatz presupposes), the Betrieb deeming sentence of Abs. 2 Satz 3 and following, Abs. 3 (Betriebsverfassungsrechtliche Fragen), Abs. 4 (Nachzeichnung) and Abs. 5 (Verhandlungsbekanntgabe). No integer element is modelled: the slice states no amount, count or period that the Halbsatz uses as a threshold; the majority comparison is a qualitative comparison and is presupposed, not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `collision_of_agreements` (trigger) | BOOL | `Soweit sich die Geltungsbereiche nicht inhaltsgleicher Tarifverträge verschiedener Gewerkschaften überschneiden (kollidierende Tarifverträge)` | `collisionOfAgreements` |
| `group_covered_by_other_tv` | BOOL | `die Interessen von Arbeitnehmergruppen, die auch von dem nach dem ersten Halbsatz nicht anzuwendenden Tarifvertrag erfasst werden` | `groupCoveredByOtherTv` |
| `interests_not_considered` | BOOL | `wurden beim Zustandekommen des Mehrheitstarifvertrags die Interessen … nicht ernsthaft und wirksam berücksichtigt` | `interestsNotConsidered` |

## Verdict rule

- **`Holds`:** `collision_of_agreements`, `group_covered_by_other_tv` and `interests_not_considered` all hold (`holds` = `all` of the three elements). The norms of the non-majority agreement are then applicable in addition.
- **`Negated`:** the collision holds, but the group condition or the consideration condition fails. The exception of Halbsatz 2 is not met.
- **`Silent`:** no collision of agreements exists (trigger false). § 4a Abs. 2 Satz 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TvgS4a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same collision with group covered and interests not considered, `Holds`, versus the same collision with the interests considered, `Negated`. Only `interests_not_considered` differs.
- `holds_requires_all_elements`: `Holds` forces each of the three elements.
- `silent_requires_no_collision`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/minderheitsgewerkschaft.json` (Gewerkschaft mit nicht mehrheitlichem Tarifvertrag) and `seats/arbeitgeber.json` (Arbeitgeber). `tests/mirror_cases.json` holds six cases: `Holds` (all conditions), `Silent` (no collision, two variants), `Negated` (multiple failures, group not covered, interests considered), each covering one isolated flip of the `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Halbsatz 2 are met in the input facts. It does not determine the majority union, the timing of the majority determination, whether a Betrieb is deemed under Abs. 2, or how the facts about the consideration of interests are established. `Negated` does not state which agreement applies in its place.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
