# AVBFernwärmeV § 33 — Einstellung der Versorgung, fristlose Kündigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(avbfernw_rmev, § 33, 50788, 52878, 564b2c397659d2cc94ec1ab766c33c10afe7af5596e1a47dfa70aaac6c211d45) -->
```xml-slice
<Content><P>(1) Das Fernwärmeversorgungsunternehmen ist berechtigt, die Versorgung fristlos einzustellen, wenn der Kunde den allgemeinen Versorgungsbedingungen zuwiderhandelt und die Einstellung erforderlich ist, um <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine unmittelbare Gefahr für die Sicherheit von Personen oder Anlagen abzuwenden,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">den Verbrauch von Fernwärme unter Umgehung, Beeinflussung oder vor Anbringung der Meßeinrichtungen zu verhindern oder</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">zu gewährleisten, daß Störungen anderer Kunden oder störende Rückwirkungen auf Einrichtungen des Unternehmens oder Dritter ausgeschlossen sind.</LA></DD> </DL> </P><P>(2) Bei anderen Zuwiderhandlungen, insbesondere bei Nichterfüllung einer Zahlungsverpflichtung trotz Mahnung, ist das Fernwärmeversorgungsunternehmen berechtigt, die Versorgung zwei Wochen nach Androhung einzustellen. Dies gilt nicht, wenn der Kunde darlegt, daß die Folgen der Einstellung außer Verhältnis zur Schwere der Zuwiderhandlung stehen, und hinreichende Aussicht besteht, daß der Kunde seinen Verpflichtungen nachkommt. Das Fernwärmeversorgungsunternehmen kann mit der Mahnung zugleich die Einstellung der Versorgung androhen.</P><P>(3) Das Fernwärmeversorgungsunternehmen hat die Versorgung unverzüglich wieder aufzunehmen, sobald die Gründe für ihre Einstellung entfallen sind und der Kunde die Kosten der Einstellung und Wiederaufnahme der Versorgung ersetzt hat. Die Kosten können pauschal berechnet werden.</P><P>(4) Das Fernwärmeversorgungsunternehmen ist in den Fällen des Absatzes 1 berechtigt, das Vertragsverhältnis fristlos zu kündigen, in den Fällen der Nummern 1 und 3 jedoch nur, wenn die Voraussetzungen zur Einstellung der Versorgung wiederholt vorliegen. Bei wiederholten Zuwiderhandlungen nach Absatz 2 ist das Unternehmen zur fristlosen Kündigung berechtigt, wenn sie zwei Wochen vorher angedroht wurde; Absatz 2 Satz 2 und 3 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 33 Abs. 2 Satz 1 und 2** (Einstellung der Versorgung bei anderen Zuwiderhandlungen nach Androhung, und die Ausnahme des Satzes 2). Out of scope: § 33 Abs. 1 (Einstellung bei den Fällen der Nummern 1 bis 3; this subsection has only two conditions and therefore cannot supply six distinct test vectors), § 33 Abs. 2 Satz 3 (gleichzeitige Androhung mit der Mahnung), § 33 Abs. 3 (Wiederaufnahme und Kosten) and § 33 Abs. 4 (fristlose Kündigung). The legal consequence of Satz 1 („berechtigt, die Versorgung … einzustellen“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 2) | Kind | Role |
|---|---|---|---|
| `andere_zuwiderhandlung` | „Bei anderen Zuwiderhandlungen, insbesondere bei Nichterfüllung einer Zahlungsverpflichtung trotz Mahnung“ | BOOL | `trigger` |
| `frist_nach_androhung_verstrichen` | „ist das Fernwärmeversorgungsunternehmen berechtigt, die Versorgung zwei Wochen nach Androhung einzustellen“ | BOOL | condition in `holds` |
| `ausnahme_greift` | „Dies gilt nicht, wenn der Kunde darlegt, daß die Folgen der Einstellung außer Verhältnis zur Schwere der Zuwiderhandlung stehen, und hinreichende Aussicht besteht, daß der Kunde seinen Verpflichtungen nachkommt“ | BOOL | negated condition in `holds` |

Notes on the mapping:
- The period „zwei Wochen“ is a period in weeks, not in days, so it is not an integer element (DAYS is reserved for periods stated in days). It is modelled as the Boolean `frist_nach_androhung_verstrichen`, which combines the Androhung with the lapse of the two weeks, because the period runs from the Androhung and forms one condition.
- `ausnahme_greift` combines the two cumulative requirements of Satz 2 (Darlegung unverhältnismäßiger Folgen and hinreichende Aussicht) into one condition, because the exception applies only when both are present.
- The word „andere“ in Satz 1 is read as the scope of Abs. 2 (not the Abs. 1 cases). It is recorded as a trigger condition for the case of a contravention outside Abs. 1; the seat questions state this explicitly.

## Verdict rule

- **`Silent`:** `andere_zuwiderhandlung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `frist_nach_androhung_verstrichen` is true, and `ausnahme_greift` is false.
- **`Negated`:** the trigger is true, and either the period has not run or the exception of Satz 2 applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct vectors: Holds, two Silent (one base case, one isolated trigger flip), and three Negated (one base case, two isolated flips of the other elements).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ausnahme_greift` set to true, which gives Negated.
- `holds_requires_all_elements`: Holds forces the trigger, the period element, and the absence of the exception.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/versorgungsunternehmen.json` (Fernwärmeversorgungsunternehmen) and `seats/kunde.json` (Kunde) map the same three core fields. The trigger question on each seat names the alternative of „andere Zuwiderhandlungen“ and its example „Nichterfüllung einer Zahlungsverpflichtung trotz Mahnung“. The period question names Androhung and the two weeks. The exception question names both cumulative requirements of Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
