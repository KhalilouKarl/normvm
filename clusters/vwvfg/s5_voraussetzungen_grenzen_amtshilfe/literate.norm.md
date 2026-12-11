# VwVfG § 5 — Voraussetzungen und Grenzen der Amtshilfe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 5, 42745, 45633, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Eine Behörde kann um Amtshilfe insbesondere dann ersuchen, wenn sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">aus rechtlichen Gründen die Amtshandlung nicht selbst vornehmen kann;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">aus tatsächlichen Gründen, besonders weil die zur Vornahme der Amtshandlung erforderlichen Dienstkräfte oder Einrichtungen fehlen, die Amtshandlung nicht selbst vornehmen kann;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">zur Durchführung ihrer Aufgaben auf die Kenntnis von Tatsachen angewiesen ist, die ihr unbekannt sind und die sie selbst nicht ermitteln kann;</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">zur Durchführung ihrer Aufgaben Urkunden oder sonstige Beweismittel benötigt, die sich im Besitz der ersuchten Behörde befinden;</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">die Amtshandlung nur mit wesentlich größerem Aufwand vornehmen könnte als die ersuchte Behörde.</LA></DD> </DL> </P><P>(2) Die ersuchte Behörde darf Hilfe nicht leisten, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sie hierzu aus rechtlichen Gründen nicht in der Lage ist;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">durch die Hilfeleistung dem Wohl des Bundes oder eines Landes erhebliche Nachteile bereitet würden.</LA></DD> </DL>Die ersuchte Behörde ist insbesondere zur Vorlage von Urkunden oder Akten sowie zur Erteilung von Auskünften nicht verpflichtet, wenn die Vorgänge nach einem Gesetz oder ihrem Wesen nach geheim gehalten werden müssen.</P><P>(3) Die ersuchte Behörde braucht Hilfe nicht zu leisten, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine andere Behörde die Hilfe wesentlich einfacher oder mit wesentlich geringerem Aufwand leisten kann;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">sie die Hilfe nur mit unverhältnismäßig großem Aufwand leisten könnte;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">sie unter Berücksichtigung der Aufgaben der ersuchenden Behörde durch die Hilfeleistung die Erfüllung ihrer eigenen Aufgaben ernstlich gefährden würde.</LA></DD> </DL> </P><P>(4) Die ersuchte Behörde darf die Hilfe nicht deshalb verweigern, weil sie das Ersuchen aus anderen als den in Absatz 3 genannten Gründen oder weil sie die mit der Amtshilfe zu verwirklichende Maßnahme für unzweckmäßig hält.</P><P>(5) Hält die ersuchte Behörde sich zur Hilfe nicht für verpflichtet, so teilt sie der ersuchenden Behörde ihre Auffassung mit. Besteht diese auf der Amtshilfe, so entscheidet über die Verpflichtung zur Amtshilfe die gemeinsame fachlich zuständige Aufsichtsbehörde oder, sofern eine solche nicht besteht, die für die ersuchte Behörde fachlich zuständige Aufsichtsbehörde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 5 Abs. 3** (Hilfe der ersuchten Behörde, die nicht zu leisten ist). Sentence 1 of Abs. 3 (`Die ersuchte Behörde braucht Hilfe nicht zu leisten, wenn`) carries the conditions, in three numbered alternatives. The trigger is the request for assistance, which Abs. 3 presupposes with the words `Die ersuchte Behörde`.

Out of scope: Abs. 1 (grounds for requesting assistance), Abs. 2 (grounds for not providing assistance and the secrecy exception), Abs. 4 (no refusal for other reasons or for inexpedience) and Abs. 5 (procedure on disputed obligation and supervisory authority).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `assistance_requested` (trigger) | BOOL | `Die ersuchte Behörde braucht Hilfe nicht zu leisten` (the request presupposed by `ersuchte Behörde`) | `assistanceRequested` |
| `other_authority_easier` | BOOL | `eine andere Behörde die Hilfe wesentlich einfacher oder mit wesentlich geringerem Aufwand leisten kann` (Nr. 1) | `otherAuthorityEasier` |
| `disproportionate_effort` | BOOL | `sie die Hilfe nur mit unverhältnismäßig großem Aufwand leisten könnte` (Nr. 2) | `disproportionateEffort` |
| `own_tasks_seriously_endangered` | BOOL | `durch die Hilfeleistung die Erfüllung ihrer eigenen Aufgaben ernstlich gefährden würde` (Nr. 3) | `ownTasksSeriouslyEndangered` |

No element is an integer: the slice states no amount, day count or number for this subsection. The consequence (`braucht ... nicht zu leisten`) is not an input element. `Holds` means that the refusal conditions of Abs. 3 are met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `other_authority_easier`, `disproportionate_effort`, `own_tasks_seriously_endangered` holds (`holds` = `all` of the trigger and `any` of the three alternatives).
- **`Negated`:** the trigger holds but none of the three alternatives holds.
- **`Silent`:** the trigger fails. No assistance is requested, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS5`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the request with only Nr. 1 holding is `Holds`; the same request with Nr. 1 removed (no alternative holding) is `Negated`. Only `other_authority_easier` differs.
- `holds_requires_request_and_alternative`: `Holds` forces the request and at least one of the three alternatives.
- `silent_requires_no_request`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/ersuchte_behoerde.json` (Ersuchte Behörde) and `seats/ersuchende_behoerde.json` (Ersuchende Behörde). Each seat covers the trigger and all three numbered alternatives.

`tests/mirror_cases.json` holds nine cases: `Holds` with all alternatives (C1), with only Nr. 1 (C2), only Nr. 2 (C3), only Nr. 3 (C4) and with two alternatives (C9); `Negated` with no alternative (C5); `Silent` with no request (C6) and with the trigger flipped from the Nr. 1 vector (C7) and with all alternatives present but no request (C8). Because Abs. 3 is a disjunction, flipping a single element of the `Holds` vector does not always change the verdict. The isolated flip for each of Nr. 1, Nr. 2 and Nr. 3 is therefore taken from the vector in which that alternative is the only one holding; each such flip gives the same input vector, C5, which is stored once. The trigger flip is C7.

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model how the facts are established, whether the requesting authority's request is otherwise admissible, or the procedure of Abs. 5 after a refusal.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
