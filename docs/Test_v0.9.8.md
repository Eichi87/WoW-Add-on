# Leuchtturm v0.9.8 – Testanleitung (Tooltips entwirrt, Horde und Allianz getrennt)

Dauer: etwa 5 Minuten. Deine `Config.lua` bleibt unverändert, es kommt nichts Neues hinein.

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben).
5. **Jeden deiner Charaktere einmal kurz einloggen** – dabei merkt sich jeder seine Fraktion.
   Bis dahin zählt ein Charakter wie bisher mit.

## Testen
| Schritt | Erwartung |
|---|---|
| `/ltm daten` | hinter jedem Charakter `[Allianz]` oder `[Horde]`; Charaktere der anderen Fraktion mit „ausgeblendet“; noch nicht eingeloggte mit „Fraktion offen – einmal einloggen“ |
| Maus über einen Gegenstand, den ein anderer Charakter brauchen könnte (z. B. im Händlerfenster oder Auktionshaus) | Zeile „Könnte brauchen: …“ und daneben bis zu zwei kleine Tooltips „Getragen von …“ – **nebeneinander, nichts übereinander** |
| dabei **Shift** gedrückt halten und wieder loslassen | Blizzards eigener Vergleich erscheint; unsere Tooltips rücken daneben und beim Loslassen wieder heran |
| dasselbe mit einem Gegenstand ganz rechts am Bildschirm (z. B. Taschen unten rechts) | unsere Tooltips weichen nach links aus, ohne den Haupt-Tooltip zu verdecken |
| Maus vom Gegenstand auf eine Figur oder einen Zauber | die „Getragen von“-Tooltips verschwinden |
| Gegenstand, den nur ein Charakter der **anderen** Fraktion tragen könnte | **keine** „Könnte brauchen“-Zeile für ihn |
| Stoff oder Erz, das ein Charakter der anderen Fraktion in Taschen oder Bank hat | zählt **nicht** bei „Vorrat bei anderen“ |

## Was ich zurück brauche
- ob sich noch irgendwann Tooltips überlagern (wenn ja: Screenshot und wo am Bildschirm)
- Screenshot von `/ltm daten`
- jede rote Lua-Fehlermeldung
