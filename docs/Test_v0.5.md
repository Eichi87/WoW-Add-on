# Leuchtturm v0.5.0 – Testanleitung

Dauer: etwa 15 Minuten.

## Installieren
1. Im Ordner `World of Warcraft\_forever_\Interface\AddOns\` den alten Ordner `Leuchtturm` löschen
   (`Leuchtturm_Sync` daneben bleibt stehen).
2. Den Ordner `Leuchtturm` aus der ZIP dorthin kopieren.
3. Falls du einen Bankcharakter hast: in `Leuchtturm\Config.lua` bei `charaktere` eine Zeile ergänzen,
   z. B. `["Bankname"] = { spieler = "Daniel", nurLager = true },`

## Testen
| Schritt | Erwartung |
|---|---|
| Mit Guile einloggen, Kochen bzw. Erste Hilfe öffnen (falls gelernt) | „Kochkunst: … Rezepte gespeichert." |
| Zur Bank gehen und das Bankfenster öffnen | – |
| `/ltm daten` | bei Guile „Taschen, Bank gerade eben" |
| Mit Gomez einloggen, Maus über ein Material, das Guile auf der Bank hat | Tooltip-Zeile „Vorrat: Guile: … Bank" |
| `/ltm hinweis` + Shift-Klick auf Leinenstoff | Schneiderei-Hinweis und, falls ein Verband noch orange/gelb ist, Erste Hilfe; darunter der Vorrat |
| Bankcharakter (mit `nurLager`) einloggen, einmal zur Bank, ausloggen | in `/ltm daten` mit „[nur Lager]", taucht nie bei „Könnte brauchen" auf |
| `/ltm vergessen Testname` und danach `/ltm daten` | der Charakter ist weg; `/ltm erinnern Testname` holt ihn beim nächsten Login zurück |
| `/ltm verschieben`, ziehen, Mausrad, `/ltm verschieben` | Leiste sitzt und hat die Größe auch nach `/reload` |

## Was ich zurück brauche
- Screenshot von `/ltm daten` nach dem Bankbesuch
- Steht bei der Bank etwas Falsches (z. B. fehlen Bankbeutel-Inhalte): Screenshot von `/ltm diagnose` am offenen Bankfenster
- jede rote Lua-Fehlermeldung
- und die Kinderkrankheiten vom letzten Mal, falls sie noch auftreten
