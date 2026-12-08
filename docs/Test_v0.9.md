# Leuchtturm v0.9.0 – Testanleitung (Läutern beim Paladin)

Dauer: etwa 10 Minuten mit dem Paladin, am besten mit Julia in einer Gruppe.

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben).
5. In deiner `Config.lua` im Block `PALADIN = {` diesen Eintrag einfügen (z. B. nach dem Siegel).
   Falls das Siegel noch fehlt: den Siegel-Eintrag aus `TEST_v0.8.md` gleich mit.

```lua
          { art = "reinigen", titel = "Läutern",
            zauber = { "Läutern", "Reinigung des Glaubens" },
            typen = { ["Läutern"] = { "Magic", "Poison", "Disease" },
                      ["Reinigung des Glaubens"] = { "Poison", "Disease" } } },
```

6. Speichern, mit dem Paladin einloggen.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer Button Läutern (unter Stufe 42: Reinigung des Glaubens), blass |
| `/ltm test` | Button leuchtet 8 s grün, eigener Ton, Text „Magie auf dir: Läutern – klicken!“ |
| Gegner suchen, der vergiftet, Krankheiten oder Magie-Debuffs wirkt (Spinnen, Ghule, Zauberwirker) | sobald du den Debuff hast: grün, Ton, Text; Linksklick entfernt ihn |
| Fluch (z. B. Fluch der Schwäche) | **kein** Leuchten, den kann der Paladin nicht entfernen |
| in der Gruppe: Julia hat so einen Debuff | Button gelb mit „1“, ohne Ton. Julia anklicken, Rechtsklick auf den Button entfernt ihn |
| ohne entfernbaren Debuff (seit v0.9.5) | Button bleibt blass, kein Ton – auch im Kampf |
| `/ltm reinigen` | listet deine Debuffs mit Typ und den Stand des Spielfilters |
| nach dem Kampf `/ltm leiste` | Zeile „Läutern: … – Wege: du lesbar/gesperrt, Gruppe …, N Erkennungen seit Login“ |

## Was ich zurück brauche
- ob der Button **im Kampf** grün wird (das ist die große Unbekannte wegen der Kampfsperre)
- einen Screenshot von `/ltm leiste` nach so einem Kampf
- ob die gelbe Gruppenanzeige im Kampf funktioniert
- jede rote Lua-Fehlermeldung
