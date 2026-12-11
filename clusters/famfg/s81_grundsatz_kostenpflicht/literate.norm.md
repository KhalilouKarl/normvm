# FamFG § 81 — Grundsatz der Kostenpflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 81, 216164, 217991, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht kann die Kosten des Verfahrens nach billigem Ermessen den Beteiligten ganz oder zum Teil auferlegen. Es kann auch anordnen, dass von der Erhebung der Kosten abzusehen ist. In Familiensachen ist stets über die Kosten zu entscheiden.</P><P>(2) Das Gericht soll die Kosten des Verfahrens ganz oder teilweise einem Beteiligten auferlegen, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>der Beteiligte durch grobes Verschulden Anlass für das Verfahren gegeben hat;</LA></DD><DT>2.</DT><DD Font="normal"><LA>der Antrag des Beteiligten von vornherein keine Aussicht auf Erfolg hatte und der Beteiligte dies erkennen musste;</LA></DD><DT>3.</DT><DD Font="normal"><LA>der Beteiligte zu einer wesentlichen Tatsache schuldhaft unwahre Angaben gemacht hat;</LA></DD><DT>4.</DT><DD Font="normal"><LA>der Beteiligte durch schuldhaftes Verletzen seiner Mitwirkungspflichten das Verfahren erheblich verzögert hat;</LA></DD><DT>5.</DT><DD Font="normal"><LA>der Beteiligte einer richterlichen Anordnung zur Teilnahme an einem kostenfreien Informationsgespräch über Mediation oder über eine sonstige Möglichkeit der außergerichtlichen Konfliktbeilegung nach § 156 Absatz 1 Satz 3 oder einer richterlichen Anordnung zur Teilnahme an einer Beratung nach § 156 Absatz 1 Satz 4 nicht nachgekommen ist, sofern der Beteiligte dies nicht genügend entschuldigt hat.</LA></DD></DL></P><P>(3) Einem minderjährigen Beteiligten können Kosten in Kindschaftssachen, die seine Person betreffen, nicht auferlegt werden.</P><P>(4) Einem Dritten können Kosten des Verfahrens nur auferlegt werden, soweit die Tätigkeit des Gerichts durch ihn veranlasst wurde und ihn ein grobes Verschulden trifft.</P><P>(5) Bundesrechtliche Vorschriften, die die Kostenpflicht abweichend regeln, bleiben unberührt.</P></Content>
```

## Modelled subsection

Modelled: § 81 Abs. 4 (Kostenauferlegung auf einen Dritten). Out of scope: Abs. 1 (Ermessen des Gerichts), Abs. 2 (Nr. 1 bis 5, Auferlegung auf einen Beteiligten), Abs. 3 (minderjährige Beteiligte in Kindschaftssachen), Abs. 5 (Verweis auf bundesrechtliche Sonderregeln). Abs. 2 is a list of alternatives with a "soll" consequence and is not modelled here.

## Tatbestand → elements

| Element id | Statutory words (slice, Abs. 4) |
|---|---|
| `is_dritter` (trigger) | „Einem Dritten können Kosten des Verfahrens nur auferlegt werden“ |
| `taetigkeit_durch_ihn_veranlasst` | „soweit die Tätigkeit des Gerichts durch ihn veranlasst wurde“ |
| `grobes_verschulden` | „und ihn ein grobes Verschulden trifft“ |

The elements are cumulative (joined by „und“). `soweit` is a degree word; the model reduces it to a Boolean that states whether the court's activity was caused by the third party at all.

## Verdict rule

- **`Silent`:** `is_dritter` is false. Abs. 4 is not engaged.
- **`Holds`:** `is_dritter`, `taetigkeit_durch_ihn_veranlasst` and `grobes_verschulden` all hold. Under Abs. 4 costs may be imposed on the third party.
- **`Negated`:** `is_dritter` holds but at least one of the two further conditions fails.

## Verified witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, `boundary_witness` (both conditions true versus `grobes_verschulden` false, verdict changes from Holds to Negated), `holds_requires_all_elements` (structural) and `silent_requires_trigger` (structural).

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Scope limits

- The consequence words („können … auferlegt werden“) are not an element; `Holds` means the consequence of Abs. 4 is available.
- No integer elements: the slice states no numbers in Abs. 4.
- No Streitstand is recorded for this subsection.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
