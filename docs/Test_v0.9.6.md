# Leuchtturm v0.9.6 – Testanleitung (Demoralisierender Ruf)

Dauer: etwa 5 Minuten mit Guile. Ein paar Gegner zum Verhauen reichen.
Hinweis: Beim Krieger heißt die Fähigkeit im deutschen Client „Demoralisierender Ruf“
(„Demoralisierendes Gebrüll“ ist die Druiden-Version). Beide zählen.

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben).
5. In deiner `Config.lua` den Block `alle = {` suchen (dort stehen schon Entfesselungskünstler und die Steine)
   und **vor** der schließenden Zeile `},` dieses Stück einfügen:

```lua
        { art = "debuff", titel = "Demoralisierender Ruf",
          zauber = { "Demoralisierender Ruf", "Demoralisierendes Gebrüll" },
          nurKlassen = { "WARRIOR", "DRUID" },
          dauer = 30, warnenAb = 5, wann = "kampf", lautNach = 3 },
```

6. Speichern, mit Guile einloggen.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer Button mit dem Ruf-Symbol, blass |
| `/ltm leiste` | Zeile „Demoralisierender Ruf: kein feindliches Ziel im Kampf …“ (steht dort „nicht im Zauberbuch“, Name melden) |
| Gegner angreifen, Ruf nicht benutzen | Button rot; nach 3 s Ton und „Demoralisierender Ruf fehlt auf dem Ziel!“ |
| Button anklicken | Ruf wird gewirkt, Button blass, Uhr-Schatten läuft |
| warten | ab 5 s vor Ende gelb mit Sekunden und „Demoralisierender Ruf läuft aus!“ |
| im Kampf `/ltm leiste` | „auf dem Ziel, noch … – erkannt über Aura“ oder „… über eigener Timer“ |
| Ziel wechseln auf einen Gegner, der den Ruf nicht abbekommen hat | Button rot (nur, wenn „über Aura“ steht) |
| `/ltm test` | Button 5 s gelb, dann rot |

## Was ich zurück brauche
- was `/ltm leiste` im Kampf hinter „erkannt über“ zeigt (Aura oder eigener Timer)
- ob die Dauer stimmt (Zahl hinter „Dauer“ in `/ltm leiste`)
- ob der Ton zu oft kommt (z. B. bei jedem Trash-Gegner) – dann mache ich ihn leiser oder seltener
- jede rote Lua-Fehlermeldung
