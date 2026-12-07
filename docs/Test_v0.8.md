# Leuchtturm v0.8.0 – Testanleitung (Siegel beim Paladin)

Dauer: etwa 10 Minuten mit einem Paladin.

## Installieren
1. WoW beenden (oder ausloggen).
2. In `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` daneben stehen lassen).
3. Aus der ZIP den Ordner `Leuchtturm` dorthin kopieren. Wer seine `Config.lua` angepasst hat:
   im Block `PALADIN = { … }` den neuen Eintrag `titel = "Siegel"` übernehmen.
4. In `Config.lua` den Platzhalter `["Paladinname"]` durch den echten Namen des Paladins ersetzen
   (und `spieler`/`rolle` anpassen). Danach mit dem Paladin einloggen.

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
