# Leuchtturm v0.8.0 – Testanleitung (Siegel beim Paladin)

Dauer: etwa 10 Minuten mit einem Paladin.

## Installieren
1. WoW beenden (oder ausloggen).
2. Deine eigene `Leuchtturm\Config.lua` vorher an einen sicheren Ort kopieren (z. B. Desktop).
3. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` daneben stehen lassen) und den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
4. Deine gesicherte `Config.lua` zurück in den Ordner `Leuchtturm` kopieren (die aus der ZIP überschreiben),
   damit deine Charaktere erhalten bleiben.
5. In deiner `Config.lua` im Block `PALADIN = {` direkt nach dem Eintrag „Zorn der Gerechtigkeit“
   den Siegel-Eintrag einfügen (steht unten zum Kopieren). Speichern, mit dem Paladin einloggen.

```lua
          { titel = "Siegel",
            zauber = { "Siegel der Rechtschaffenheit", "Siegel des Befehls", "Siegel des Kreuzfahrers",
                       "Siegel der Weisheit", "Siegel des Lichts", "Siegel der Gerechtigkeit",
                       "Siegel des Furors" },
            dauer = 30, warnenAb = 5, wann = "kampf", lautNach = 5, merken = true,
            verbrauchtDurch = { "Richturteil", "Judgement" } },
```

Optional: Beim Eintrag `titel = "Aura"` hinten `merken = true` ergänzen, dann merkt sich auch der
Aura-Button die zuletzt gewirkte Aura.

## Testen
| Schritt | Erwartung |
|---|---|
| Leiste ansehen | neuer Button mit dem Symbol von Siegel der Rechtschaffenheit; außerhalb des Kampfes blass, auch ohne Siegel |
| Maus auf den Button | Tooltip „Linksklick: Siegel der Rechtschaffenheit“ |
| Siegel der Weisheit (oder ein anderes) aus dem Zauberbuch wirken | Button wird grau/aktiv und zeigt das Symbol von Siegel der Weisheit; ab jetzt wirkt der Klick dieses Siegel (im Kampf gewechselt: ab Kampfende) |
| Kampf beginnen, Siegel aktiv, dann Richturteil | Button leuchtet sofort rot, aber noch **kein** Ton |
| gleich wieder Siegel per Klick wirken | Button wieder grau, kein Ton |
| Richturteil und dann 5 s kein Siegel | Ton und „Siegel fehlt!“ in der Bildschirmmitte, einmal |
| Siegel 30 s auslaufen lassen | in den letzten 5 s gelb mit Sekunden |
| nach dem Kampf `/ltm leiste` | Zeile „Siegel: aktiv, noch …“ bzw. „fehlt“ |

## Was ich zurück brauche
- ob Richturteil das Siegel in Forever wirklich verbraucht (Siegel-Symbol über der Minikarte bzw. bei den Buffs weg?)
- ob 5 s bis zum Ton passt oder lieber kürzer/länger
- ob die Siegel- und Aurennamen stimmen (fehlt ein Siegel, das du kennst, in der Leiste? `/ltm leiste` zeigt es)
- jede rote Lua-Fehlermeldung
