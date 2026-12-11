# SGB 11 § 56 — Beitragsfreiheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_11, § 56, 417642, 420298, 3ea35ac49ff03b68a865d16303a7a95995f5e3ade770873f17e9d43496108965) -->
```xml-slice
<Content><P>(1) Familienangehörige sind für die Dauer der Familienversicherung nach § 25 beitragsfrei.</P><P>(2) Beitragsfreiheit besteht vom Zeitpunkt der Rentenantragstellung bis zum Beginn der Rente einschließlich einer Rente nach dem Gesetz über die Alterssicherung der Landwirte für: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">den hinterbliebenen Ehegatten oder hinterbliebenen Lebenspartner eines Rentners, der bereits Rente bezogen hat, wenn Hinterbliebenenrente beantragt wird,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Waise eines Rentners, der bereits Rente bezogen hat, vor Vollendung des 18. Lebensjahres; dies gilt auch für Waisen, deren verstorbener Elternteil eine Rente nach dem Gesetz über die Alterssicherung der Landwirte bezogen hat,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">den hinterbliebenen Ehegatten oder hinterbliebenen Lebenspartner eines Beziehers einer Rente nach dem Gesetz über die Alterssicherung der Landwirte, wenn die Ehe vor Vollendung des 65. Lebensjahres des Verstorbenen geschlossen oder die eingetragene Lebenspartnerschaft vor Vollendung des 65. Lebensjahres des Verstorbenen gemäß § 1 des Lebenspartnerschaftsgesetzes begründet wurde,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">den hinterbliebenen Ehegatten oder hinterbliebenen Lebenspartner eines Beziehers von Landabgaberente.</LA></DD></DL>Satz 1 gilt nicht, wenn der Rentenantragsteller eine eigene Rente, Arbeitsentgelt, Arbeitseinkommen oder Versorgungsbezüge erhält.</P><P>(3) Beitragsfrei sind Mitglieder für die Dauer des Bezuges von Mutterschafts- oder Elterngeld. Die Beitragsfreiheit erstreckt sich nur auf die in Satz 1 genannten Leistungen.</P><P>(4) Beitragsfrei sind auf Antrag Mitglieder, die sich auf nicht absehbare Dauer in stationärer Pflege befinden und bereits Leistungen bei Pflegebedürftigkeit nach § 74 Satz 1 Nummer 1 des Vierzehnten Buches oder Pflegeleistungen für Geschädigte nach § 146 Absatz 2 des Vierzehnten Buches in Verbindung mit § 43 des Elften Buches, nach § 44 des Siebten Buches, nach § 34 des Beamtenversorgungsgesetzes, nach § 16 Nummer 8 des Soldatenentschädigungsgesetzes in Verbindung mit § 17 des Soldatenentschädigungsgesetzes oder nach Gesetzen erhalten, die eine entsprechende Anwendung des Vierzehnten Buches vorsehen, sofern sie keine Familienangehörigen haben, für die eine Versicherung nach § 25 besteht.</P><P>(5) Beitragsfrei sind Mitglieder für die Dauer des Bezuges von Pflegeunterstützungsgeld. Die Beitragsfreiheit erstreckt sich nur auf die in Satz 1 genannten Leistungen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 56 Abs. 4** (Beitragsfreiheit auf Antrag für Mitglieder in stationärer Pflege mit Bezug bestimmter Pflegeleistungen). The other subsections are out of scope: Abs. 1 (Familienangehörige, Familienversicherung nach § 25), Abs. 2 (Rentenantragstellung, Satz 1 gilt nicht), Abs. 3 (Mutterschafts- oder Elterngeld) and Abs. 5 (Pflegeunterstützungsgeld). The sentence "Beitragsfrei sind auf Antrag Mitglieder" is the legal consequence and is not an element; `Holds` means that the consequence applies. The sentence on the scope of the exemption is also not modelled.

Abs. 4 is the only subsection in this slice with four separate conditions. Abs. 3 and Abs. 5 contain one condition each, and Abs. 1 contains two, so they cannot give six distinct test inputs.

| Element id | Words of the slice (Abs. 4) | Kind | Role |
|---|---|---|---|
| `stationaer_gepflegt_unabsehbar` | „Mitglieder, die sich auf nicht absehbare Dauer in stationärer Pflege befinden“ | BOOL | `trigger` and condition in `holds` |
| `antrag_gestellt` | „Beitragsfrei sind auf Antrag“ | BOOL | condition in `holds` |
| `pflegeleistungen_bezogen` | „bereits Leistungen bei Pflegebedürftigkeit nach § 74 Satz 1 Nummer 1 des Vierzehnten Buches oder Pflegeleistungen für Geschädigte nach § 146 Absatz 2 des Vierzehnten Buches in Verbindung mit § 43 des Elften Buches, nach § 44 des Siebten Buches, nach § 34 des Beamtenversorgungsgesetzes, nach § 16 Nummer 8 des Soldatenentschädigungsgesetzes in Verbindung mit § 17 des Soldatenentschädigungsgesetzes oder nach Gesetzen erhalten, die eine entsprechende Anwendung des Vierzehnten Buches vorsehen“ | BOOL | condition in `holds` (all listed alternatives form one element) |
| `familienangehoerige_mit_versicherung` | „sofern sie keine Familienangehörigen haben, für die eine Versicherung nach § 25 besteht“ | BOOL | condition in `holds`, entered negated (`not`) |

The slice states no number in Abs. 4 that is a threshold. The period „auf nicht absehbare Dauer“ is qualitative and is modelled as a BOOL element. No integer element is used.

## Verdict rule

- **`Silent`:** `stationaer_gepflegt_unabsehbar` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `antrag_gestellt` and `pflegeleistungen_bezogen` are true, and `familienangehoerige_mit_versicherung` is false.
- **`Negated`:** the trigger is true, but an application or the care benefits are missing, or a family member is insured under § 25.

`export.lean` implements `evalVerdict` in element order. `tests/mirror_cases.json` holds seven cases: one Holds, two Silent, four Negated. Case C5 flips only the trigger from the Holds vector. Cases C3, C6 and C7 flip only the application, the care benefits and the family element. Case C2 (all false) and case C4 are the other base vectors.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `antrag_gestellt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/entscheidende_stelle.json` (Pflegekasse as deciding body) and `seats/betroffene_person.json` (Mitglied) map the same four core fields. The care-benefit question names every statutory alternative: § 74 Satz 1 Nummer 1 SGB XIV, § 146 Absatz 2 SGB XIV in conjunction with § 43 SGB XI, § 44 SGB VII, § 34 BeamtVG, § 16 Nummer 8 SEG in conjunction with § 17 SEG, and laws with a corresponding application of the Fourteenth Book. The family question names the § 25 insurance.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
