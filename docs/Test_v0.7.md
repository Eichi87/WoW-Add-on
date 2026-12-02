# Leuchtturm v0.7.1 – Testanleitung (Entfesselungskünstler beim Gnom)

Dauer: etwa 10 Minuten mit deinem Gnom.

## Installieren
1. WoW beenden (oder ausloggen).
2. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` daneben stehen lassen).
3. Aus der ZIP den Ordner `Leuchtturm` dorthin kopieren. Wer seine `Config.lua` angepasst hat:
   den neuen Block `alle = { … }` (Entfesselungskünstler) in die eigene Config übernehmen.
4. Mit dem Gnom einloggen.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer Button mit dem Entfesselungskünstler-Symbol, blass. Andere Völker haben ihn nicht. |
| `/ltm fessel` eingeben | Chat: „Fessel-Protokoll an …“ |
| `/ltm test` eingeben | Button leuchtet 8 s türkis, Glocke wie beim Bereitschaftscheck (nicht der Weckerton von Schattentrance), Text „Gefesselt (Test): Entfesselungskünstler – klicken!“ |
| Gegner suchen, der festwurzelt oder verlangsamt (z. B. Frostnova, Wurzeln, Netz, Kniesehne, Frostblitz), und kämpfen | sobald du festsitzt oder langsamer bist: Button leuchtet türkis, Glocke, Text. Im Chat steht, woran es erkannt wurde, z. B. „Wurzeln erkannt über Kontrollverlust (ROOT)“ |
| festgewurzelt eine Laufrichtungstaste (W/A/S/D) gedrückt halten | spätestens jetzt sollte er leuchten („erkannt über Tastendruck“) |
| während des Leuchtens auf den Button klicken | du bist frei, Leuchten geht aus, der Button zeigt die Abklingzeit |
| nach dem Kampf `/ltm leiste` eingeben | Zeile „Entfesselungskünstler: …“ mit den vier Wegen (Kontrollverlust, Tempo, Debuffs, Tastendruck) und „Erkennungen seit Login“ |
| zum Schluss `/ltm fessel` | Protokoll wieder aus |

## Was ich zurück brauche
- einen Screenshot vom Chat mit den Protokollzeilen und `/ltm leiste` nach einem Kampf
- ob der Button auch mal **nicht** geleuchtet hat, obwohl du festsaßt (welcher Gegner/Zauber?)
- ob er geleuchtet hat, obwohl du frei warst (z. B. betäubt, auf dem Reittier, im Wasser)
- jede rote Lua-Fehlermeldung
