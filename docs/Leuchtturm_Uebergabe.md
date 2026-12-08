# Leuchtturm – Übergabe (Stand 08.12.2026, v0.9.5)

Eigenes WoW-Forever-Addon für Daniel und Julia (weitere Spieler wie Björn möglich).
- Klassen-Leiste (v0.3): erinnert an fehlende/auslaufende Buffs und Ressourcen, Klick wirkt den Zauber, keine Automatisierung.
- Hinweissystem (v0.4, Ausbaustufe 2): charakterübergreifende Datenbasis, Hinweise beim Looten, Ausrüstungsbedarf über Handwerk, Tooltips, Datenabgleich per Syncthing. Keine Berufs-Leveling-Hilfe, keine Armory-Anbindung.

## Rahmenbedingungen (WoW: Forever)
- Forever läuft auf dem modernen Client (Mainline-API ca. 12.1.5), nicht auf Classic. Interface-Nummer laut Warcraft Wiki: 16001.
- Midnight-Addon-Einschränkungen gelten: Im Kampf sind Buffs (ggf. auch Waffenverzauberungen, Pet-Daten) „Secret Values“ und nicht lesbar. Lösung im Addon: außerhalb des Kampfes echt lesen, im Kampf ab eigenem Cast hochrechnen, Dauer lernen.
- Autocast ist weder erlaubt noch möglich. Erlaubt: SecureActionButton, Klick wirkt Zauber. Attribute, Show/Hide und Positionen nur außerhalb des Kampfes ändern, Alpha/Texturen/Text gehen immer.
- Ein Addon darf keine Netzwerkverbindungen aufbauen, keine Dateien lesen und nur seine eigenen gespeicherten Variablen schreiben. Lua-Dateien werden nur beim Login/Reload geladen, und nur die in der .toc. Darum läuft der Abgleich über ein Python-Hilfsskript, das `Index.lua` erzeugt.

## Aufbau
- `Leuchtturm.toc` – Interface 16001, Version 0.9.5, SavedVariables: LeuchtturmDB (kontoweit), SavedVariablesPerCharacter: LeuchtturmCharDB
- `Config.lua` – Charaktere (Name → spieler, klasse, rolle, spec), Leisten-Einträge je Klasse, Moduleinstellungen
- `Index.lua` – vom Hilfsskript erzeugt (Platzhalter im Repo): Metadaten + Inhalt aller Spielerdateien
- `Core.lua` – erkennt Charakter/Klasse/Spieler, liest Config, startet Module, Chatbefehle `/ltm`
- `Wissen.lua` – Berufe-Tabelle, alle Charaktere aller Spieler, Gegenstandsauswertung, Upgrade-Prüfung (`ns.W`)
- `Module/Leiste.lua` – die Leiste; Arten: buff, waffe, stein, pet, zaehler, munition, proc, befreien, reinigen
- `Module/Daten.lua` – Schritt 1, Datenbasis in `LeuchtturmDB.spieler[Spieler].charaktere["Name-Realm"]`
- `Module/Beute.lua` – Schritt 2 und 3, Hinweise beim Looten (Rezept, Zutat, Upgrade über Handwerk)
- `Module/Tooltip.lua` – Schritt 4, „Könnte brauchen“ + bis zu 2 Vergleichs-Tooltips
- `Module/Abgleich.lua` – Schritt 5 Addon-Seite: liest Index, Datenstand, `/ltm daten`, `/ltm neu`
- `Werkzeug/leuchtturm_sync.py` + `leuchtturm_sync.ini` + `Abgleich_starten.bat` – Schritt 5 Hilfsskript
- `tests/` – Mock-Umgebung (Lua 5.1) und Gesamttest mit zwei PCs

## Entscheidungen
- Zaubernamen (deutscher Client) statt IDs in der Config; gewirkt wird der erste bekannte Name einer Liste.
- Rolle statt Spec als Hauptfilter (Tank/Heiler/DD, ohne Angabe = DD).
- Krieger-Schlachtruf warnt nur im Kampf, alle anderen Einträge auch außerhalb.
- Klick wirkt auf den Spieler selbst (unit = player), nur Proc-Buttons (Schattenblitz) wirken aufs Ziel (unit = target).
- v0.9.5: Daniel (08.12.): Läutern schlug ständig an, obwohl nichts zu läutern war. Ursache: v0.9.0 glaubte dem Filter `HARMFUL|RAID` schon, wenn er irgendeinen Eintrag lieferte – in Forever liefert er offenbar auch nicht entfernbare Debuffs. Jetzt: lesbarer Typ entscheidet immer; liefert der Filter lesbar Unpassendes → für die Sitzung abgeschaltet; im Kampf (gesperrt) zählt er nur, wenn er vorher lesbar weniger Einträge als `HARMFUL` lieferte („bestätigt“). Neuer Befehl `/ltm reinigen` (Debuffs beider Filter mit Typ), `/ltm leiste` zeigt den Filterstand. Welcher Debuff den Fehlalarm auslöste, ist unbekannt.
- v0.9.4: Daniel (08.12.): In Forever verbraucht Richturteil das Siegel **nicht** (Annahme aus v0.8 nach Classic-Regeln war falsch). `verbrauchtDurch` beim Siegel entfernt; das Feld bleibt als allgemeine Möglichkeit im Code. Siegel-Dauer lernt das Addon selbst (Startwert 30 s), tatsächliche Dauer in Forever noch unbekannt.
- v0.9.3: Daniel (08.12.) meldete, dass „Siegel des Furors“ (neu in Forever, nicht in Classic/Retail) vom Siegel-Button nicht erkannt wird. In die Siegel-Liste aufgenommen (als letztes, damit der Standard-Klick ohne Vorgeschichte Rechtschaffenheit bleibt).
- v0.9.2: Daniel (07.12.) fragte „Rauer Gewichtstein usw.?“. Neue Leisten-Art `stein` (zwei Einträge in `leiste.alle`: Haupthand/Nebenhand, neues allgemeines Feld `nurKlassen = { "WARRIOR", "ROGUE", "PALADIN" }`, Nebenhand ohne Paladin). Waffe über `GetInventoryItemID(16/17)` + `GetItemInfoInstant` (Klasse 2): Unterklassen 0/1/6/7/8/15 = scharf (Wetzstein), 4/5/10 = stumpf (Gewichtsstein), 13 Faust = beide (im Client ungeprüft, welcher Stein wirklich passt). Steine als IDs im Code (`STEINE` in Leiste.lua): Wetzstein 12404/7964/2871/2863/2862, Gewichtsstein 12643/7965/3241/3240/3239, bester zuerst; Elementar-/Geweihter Wetzstein bewusst nicht. Button nur mit passendem Stein in den Taschen (`GetItemCount`), Grund sonst in `/ltm leiste`. Klick = `type1 = "macro"`, `macrotext1 = "/use item:ID\n/use 16|17"`; Umbau nur außerhalb des Kampfes (`BAG_UPDATE_DELAYED`, `UNIT_INVENTORY_CHANGED`, `PLAYER_EQUIPMENT_CHANGED`). Zustand über `GetWeaponEnchantInfo` wie beim Schamanen (jede Waffenverzauberung zählt, auch Gift/Öl), Dauer 30 min, gelb ab 60 s, warnt auch außerhalb des Kampfes. Ungeprüft: ob `/use item:ID` + `/use 16` in Forever geht, Bestätigungsfrage beim Überschreiben.
- v0.9.1: Daniel (07.12.) fragte nach „Überlebenswille der Menschen“. Laut Warcraft Wiki/Warcraft Tavern gibt es in Forever die Menschen-Fähigkeit Überlebenswille (ID 1259718, „Entfernt sofort alle Betäubungseffekte“, 3 min, teilt ggf. 90 s mit ähnlichen Effekten). Umgesetzt als zweiter `befreien`-Eintrag in `leiste.alle` mit `voelker = { "Human" }` und neuem allgemeinem Config-Feld `gegen` (Kontrollverlust-Arten, Standard `{ "ROOT", "SNARE" }`; STUN schließt STUN_MECHANIC ein). Wege je nach `gegen`: Kontrollverlust immer, Tempo nur bei SNARE, Tastendruck nur bei ROOT, neuer Weg 5 „Steuerung“ nur bei STUN: `HasFullControl()` false + Geschwindigkeit 0 für ≥ 0,3 s, nur wenn `C_LossOfControl` die Art nicht lesbar liefert (sonst entscheidet die gelesene Art; Furcht/Verwandlung lösen nicht aus). Fehlalarm-Risiko von Weg 5: Kopfnuss/Verwandlung/Schlaf bei gesperrter Art (Überlebenswille wirkt dann einfach nicht). Debuff-Namen und der deutsche Zaubername (Überlebenswille, alternativ Jeder für sich) ungeprüft.
- v0.9.0: Daniel (07.12.) fragte nach Läutern. Neue Leisten-Art `reinigen`: Button blass; entfernbarer Debuff auf dir → grün pulsierend, eigener Ton (`SOUNDKIT.RAID_BOSS_EMOTE_WARNING` bzw. 12197), Bildschirmtext mit Typ; nur Gruppenmitglieder betroffen → gelb mit Anzahl, ohne Ton. Linksklick wirkt auf dich, Rechtsklick (`unit2 = target`) aufs Ziel; kein automatisches Anvisieren (keine Automatisierung). Erkennung: (1) `C_UnitAuras.GetAuraDataByIndex(unit, 1, "HARMFUL|RAID")` – schon ein Eintrag zählt, auch wenn Felder geheim sind; (2) ohne Aurensperre `dispelName` gegen `typen` je Zauber (Läutern: Magie/Gift/Krankheit, Reinigung des Glaubens: Gift/Krankheit). Gruppe (party1–4 bzw. raidN) im 1-s-Takt, Spieler im 0,1-s-Takt. Ob Forever im Kampf über den RAID-Filter etwas verrät, ist ungeprüft.
- v0.8.0: Daniel (07.12.) fragte nach Paladin-Siegeln (Siegel der Rechtschaffenheit usw.). Neuer Buff-Eintrag „Siegel“ (alle sechs Siegel zählen, Dauer 30 s, nur im Kampf). Drei neue, allgemeine Config-Felder: `merken = true` (Linksklick = zuletzt selbst gewirkter Zauber der Liste, `db.letzter[titel]` wie beim Dämon; auch für die Aura gesetzt), `verbrauchtDurch = { "Richturteil", "Judgement" }` (Cast setzt den Buff sofort auf „fehlt“, 0,5 s später wird bei lesbaren Auren nachgeprüft, falls Forever das Siegel doch nicht verbraucht) und `lautNach = 5` (Button leuchtet sofort, Ton/Bildschirmtext erst nach 5 s im selben Zustand, damit die normale Rotation nicht piept). Annahme: Classic-Regeln (Siegel 30 s, Richturteil verbraucht es); im Client ungeprüft. Aura-Liste um Aura der Heiligkeit und die drei Widerstandsauren ergänzt (Namen ungeprüft).
- v0.7.0: Daniel (02.12.) will die Gnom-Volksfähigkeit Entfesselungskünstler, wenn sein Gnom bewegungsunfähig ist. Neue Config-Liste `module.leiste.alle` (Einträge für jede Klasse, angehängt an die Klassenliste) und Leisten-Art `befreien`; Feld `voelker = { "Gnome" }` (über `UnitRace`, zweiter Wert) plus „nur wenn im Zauberbuch“. Welche von Daniels Chars ein Gnom ist, muss deshalb nicht in der Config stehen. Button blass mit Abklingzeit; gefesselt + bereit → türkis pulsierend, Weckerton, Bildschirmtext. Erkennung über vier Wege, jeder reicht: (1) `C_LossOfControl` (`GetActiveLossOfControlData*`, sonst `GetNumEvents/GetEventInfo`), Art `ROOT`/`SNARE`; ist nur die Anzahl lesbar, steht „Art gesperrt“ in der Diagnose. (2) `GetUnitSpeed` Laufgeschwindigkeit < 95 % von `BASE_MOVEMENT_SPEED` (7). (3) Debuff-Namen aus der Config (nur ohne Aurensperre). (4) `hooksecurefunc` auf `MoveForwardStart` usw.: Taste ≥ 0,4 s gedrückt und aktuelle Geschwindigkeit 0 → Wurzeln; nicht bei gegenläufigen Tasten oder wenn der Kontrollverlust lesbar eine andere Art (Betäubung, Furcht …) meldet. Abklingzeit aus `C_Spell.GetSpellCooldown`, sonst ab eigenem Cast geschätzt (Startwert 105 s, gelernt). `/ltm fessel` schaltet ein Chat-Protokoll an (gespeichert je Charakter), `/ltm leiste` zeigt Wege und Treffer. Was in Forever im Kampf lesbar ist, ist ungeprüft. Nicht abgedeckt: Laufen mit beiden Maustasten und Autolauf (Weg 4 kennt nur die Tasten).
- Nach Ladebildschirm 3 s Ruhe, Warnton höchstens 1×/s.
- v0.6.1: Daniel (02.12.) wunderte sich, dass der Dämon-Button den Leerwandler beschwört (erster bekannter aus der Config, nur bei Klick). Jetzt merkt sich die Leiste je Charakter den zuletzt selbst beschworenen Begleiter (`LeuchtturmCharDB.leiste.letzter[Titel]`, aus `UNIT_SPELLCAST_SUCCEEDED`) und legt ihn auf Linksklick; Umbelegung erst außerhalb des Kampfes. Config-Reihenfolge nur noch Startwert.
- v0.6.0: Daniel (02.12.) will als Hexer (Gomez) deutlich sehen, wenn Schattentrance procct. Neue Leisten-Art `proc`: Button blass, bei Proc violett pulsierend mit Restzeit, Weckerton (`SOUNDKIT.ALARM_CLOCK_WARNING_3`, sonst Raid-Warnung) und Bildschirmtext mit Icon; Klick = Schattenblitz aufs Ziel. Erkennung über drei Wege, jeder reicht: Aura „Schattentrance“/ID 17941 (nur ohne Kampfsperre), `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW/HIDE` bzw. `SPELL_ACTIVATION_OVERLAY_SHOW/HIDE` (geschützt angemeldet, Zeitlimit Dauer + 1 s, Schattenblitz-Cast nimmt es zurück) und Zauberzeit von Schattenblitz = 0 (`C_Spell.GetSpellInfo().castTime`). Meldet die Zauberzeit länger als 1 s „sofort“, obwohl die Aura lesbar fehlt, wird dieser Weg für die Sitzung abgeschaltet. Welche Wege in Forever wirklich ankommen, ist ungeprüft; `/ltm leiste` zeigt es. Kein Blizzard-Overlay-Glow am sicheren Button (Taint-Risiko im Kampf), eigener Rahmen.
- v0.5.1: Daniel (29.11.): „95 % des Rüstungswertes oder der Mindeststufe, nach oben offen“ – gilt jetzt für beide Vergleiche (vorher Mindeststufe ≥ 100 %).
- v0.5.3: Daniel (30.11.) wollte im Rezept-Tooltip die Materialien sehen: Block „Materialien je Herstellung (Bestand/benötigt)“, je Zutat Bestand aller Charaktere (inkl. aktueller und Lager, Taschen + Bank) und bis zu 3 Besitzer. Zutaten aus gespeicherten Rezepten, sonst aus der Tooltip-Zeile „Benötigt: …“ (im echten Client ungeprüft). Config `tooltip.materialien`.
- v0.5.2: Daniel (29.11.) fand „Guile: 6 Taschen“ missverständlich und wählte Variante B: Kopfzeile „Vorrat bei anderen: N Stück“, darunter je Charakter „X im Inventar“/„in der Bank“, größter zuerst, höchstens 3 (Config `vorratZeilen`), Rest zusammengefasst. Lager-Charaktere zählen mit. 
- v0.5.1: Mehrere Kandidaten: Zeilen nach Upgrade-Größe sortiert, Vergleichs-Tooltips für die ersten zwei, Rest als „… und N weitere“.
- v0.5.0: Kochen/Erste Hilfe auf Daniels Wunsch wieder dabei (weicht von „komplett ignorieren“ aus dem Auftrag ab). Stoff zählt damit auch für Erste Hilfe, aber nur solange ein Verband noch orange/gelb ist. Angeln bleibt ignoriert, weil es keine Rezepte hat.
- v0.5.0: Bank nur beim Bankbesuch lesbar; gelesen werden Bankfach −1, Bankbeutel nach den Taschen, Material-/Charakter-Bankfächer aus `Enum.BagIndex`, soweit vorhanden. Gespeichert wird nur Anzahl je Gegenstands-ID.
- v0.5.0: `nurLager` statt Ausschluss für den Bankcharakter, damit sein Vorrat sichtbar bleibt; `ausschliessen`/`/ltm vergessen` blenden einen Charakter überall aus.
- v0.4.2: Verschieben/Skalieren über einen eingeblendeten Griff statt dauerhaft ziehbarer Buttons, damit Klicks auf die Leiste nie versehentlich verschieben. Größe 50–250 %.
- v0.4: Syncthing-Ordner ist `Interface\AddOns\Leuchtturm_Sync` (neben dem Addon, ohne .toc, wird vom Spiel ignoriert), damit er ein Addon-Update übersteht. `Index.lua` liegt im Addon-Ordner und wird von jedem lokal erzeugt (nicht synchronisiert).
- v0.4: Spielerdateien werden im Addon per `loadstring` + `setfenv` in einer leeren Umgebung ausgeführt; eine kaputte Datei stört nichts.
- v0.4: Gespeicherte Ausrüstung und Rezept-Ergebnisse tragen Rüstungswert, Mindeststufe, Slot und Typ mit, damit die anderen ohne Item-Cache vergleichen können.
- v0.4: Rezept-Gegenstände werden über den Namen nach dem Doppelpunkt erkannt; Beruf und Mindestskill aus der Tooltip-Zeile „Benötigt Beruf (Skill)“, sonst aus der Item-Unterklasse.
- v0.4: Zwei-Slot-Gegenstände (Ringe, Schmuck, Einhand) werden gegen den schwächeren getragenen verglichen; freier Slot = immer Upgrade.
- v0.4: Rüstungstypen nach Classic-Regeln (Kette für Jäger/Schamane ab 40, Platte für Krieger/Paladin ab 40); Waffenfertigkeiten je Klasse als Tabelle in `Wissen.lua`.
- v0.4: Derselbe Gegenstand wird beim Looten höchstens alle 60 s gemeldet; nur eigene Beute.

## Gespielte Klassen und Rollen
Paladin Tank, Druide Tank, Priester Heilig; Krieger, Jäger, Magier, Hexenmeister, Schamane DD. Echte Namen bisher: Daniel – Guile (Krieger, Bergbau/Schmiedekunst), Gomez (Hexenmeister, Schneiderei/Verzauberkunst). Die übrigen Config-Namen sind noch Platzhalter.

## Stand
- v0.3-Logik (Leiste) getestet in nachgebauter WoW-Umgebung: alle Klassen, Kampf mit gesperrten Werten, Pet, Munition, Splitter, Waffe.
- v0.4: Hinweissystem, Mock-Test mit zwei PCs und echtem Python-Skript.
- 26.11.2026 erster Ingame-Test v0.4.0 (Daniel, Guile + Gomez): Build 16001 bestätigt, keine Lua-Fehler, alle 5 Module laden, Leiste erkennt fehlenden Schlachtruf. Befunde: Guile ohne Config-Eintrag landete unter Spieler „Unbekannt“, Realm beim Login leer („Guile-“), Berufe wurden beim Logout gelöscht, Rezepte wurden in keinem Beruf erfasst (0 Rezepte), Hinweise blieben deshalb leer.
- v0.4.1 behebt das: Spieler wird kontoweit gelernt und „Unbekannt“-Einträge umgezogen, Realm-Rückfall über `GetRealmName`, Berufe beim Logout nicht mehr neu gelesen, Berufserkennung unscharf („Classic-Schmiedekunst“), Rezepte erst über die moderne, dann über die klassische API, Meldung „X Rezepte gespeichert“, neuer Befehl `/ltm diagnose`.
- 28.11.2026 zweiter Ingame-Test v0.4.1 (Daniel): grundsätzlich lauffähig, „ein paar Kinderkrankheiten“ (Details stehen noch aus). Wunsch: Buff-Leiste verschieben und skalieren.
- v0.4.2: `/ltm verschieben` (Griff: ziehen + Mausrad), `/ltm groesse <Prozent>`, `/ltm reset` setzt auch die Größe zurück. Position wird als Mitte in Bildschirm-Einheiten gespeichert (`LeuchtturmCharDB.leiste.mitte`, `.skalierung`), damit die Größe die Leiste nicht verschiebt; alte `position` wird weiter gelesen.
- v0.5.0 (Daniels Wünsche vom 28.11.): Kochen und Erste Hilfe als Nebenberufe (Rezepte immer, Material nur bei orange/gelb), Taschen- und Bankinhalte je Charakter mit „Vorrat“-Zeile in Loot-Hinweisen und Tooltips, Charaktere ausnehmen (`nurLager`, `ausschliessen`, `/ltm vergessen`, `/ltm erinnern`).
- 29.11.2026 Kinderkrankheit (Daniel): Schurkendolch zeigte „Könnte brauchen: Hexenmeister, Slot leer“, obwohl er einen Stab trägt.
- v0.5.1 behebt das: Zweihänder belegt auch die Nebenhand, Einhand in der Nebenhand nur für Beidhänder, Schild/Nebenhand nie neben einem Zweihänder. Gebundene Gegenstände ohne Hinweis. 95-%-Regel jetzt auch für die Mindeststufe. Leerer Slot zählt nur, wenn Ausrüstung erfasst ist. Reihenfolge nach Upgrade-Größe, Vergleichstext „Rüstung x statt y“/„Stufe x statt y“, höchstens 4 Zeilen, Vergleichs-Tooltips für die ersten zwei. Eigene Vergleichs-Tooltips lösen keine Hinweise mehr aus (blendeten sich sonst gegenseitig aus).
- v0.6.0: Schattentrance-Meldung für den Hexenmeister (siehe Entscheidungen), Test `hexer` mit 16 Prüfungen.
- v0.6.1: Dämon-Button merkt den zuletzt beschworenen Dämon (+2 Prüfungen).
- v0.7.1: eigener Ton für Entfesselungskünstler (Bereitschaftscheck-Glocke, `SOUNDKIT.READY_CHECK` bzw. 8960), weil Daniel (02.12.) derselbe Weckerton wie bei Schattentrance irritierte.
- v0.7.0: Entfesselungskünstler (Tests `gnom` mit 23 und `keingnom` mit 2 Prüfungen).
- v0.8.0: Paladin-Siegel (Test `paladin` mit 17 Prüfungen).
- v0.9.0: Läutern (Test `laeutern` mit 14 Prüfungen).
- v0.9.1: Überlebenswille (Test `mensch` mit 18 Prüfungen).
- v0.9.2: Wetz- und Gewichtssteine (Tests `steine` mit 18 und `steinehexer` mit 1 Prüfung).
- v0.9.3: Siegel des Furors (+1 Prüfung im Test `paladin`).
- v0.9.4: Test `paladin` umgestellt (Richturteil lässt Siegel stehen, Meldung nach Auslaufen + 5 s), 17 Prüfungen.
- v0.9.5: Test `laeutern` mit 20 Prüfungen (Filter liefert Unpassendes, Diagnose).
- `tests/alle_tests.sh`: 230 Prüfungen, alle bestanden.

## Offene Punkte
0. v0.9.2 ingame prüfen (Guile): Stein-Button mit Schwert/Kolben, legt der Klick den Stein auf die Waffe, Faustwaffe (welcher Stein passt wirklich), Restzeit und Warnung.
0. v0.9.1 ingame prüfen (Mensch, z. B. Guile): erscheint der Button Überlebenswille (deutscher Name?), leuchtet er bei Betäubung und über welchen Weg (`/ltm fessel`, `/ltm leiste`), Fehlalarme bei Furcht/Kopfnuss/Verwandlung?
0. v0.9.0 ingame prüfen (Paladin): leuchtet Läutern bei Gift/Krankheit/Magie auf dir auch im Kampf (`/ltm leiste` zeigt „Wege: du lesbar/gesperrt“), Gruppenanzeige, Rechtsklick aufs Ziel.
0. v0.8.0 ingame prüfen (Paladin): Siegel-Button, Ton nach 5 s ohne Siegel, Klick wirkt zuletzt benutztes Siegel. Daniel hat den Paladin in seiner lokalen Config eingetragen (Name nicht im Repo).
0. v0.7.0 ingame prüfen (Gnom): leuchtet Entfesselungskünstler bei Wurzeln und Verlangsamung, über welchen Weg (`/ltm fessel`, `/ltm leiste`), Fehlalarme (z. B. Betäubung, Reittier, Wasser)?
0. v0.6.0 ingame prüfen (Gomez): leuchtet Schattentrance im Kampf, über welchen Weg (`/ltm leiste`), Ton/Text deutlich genug, trifft der Klick das Ziel.
1. Kinderkrankheiten aus dem zweiten Ingame-Test (28.11.) beschreiben lassen und beheben; Verschieben/Skalieren ingame prüfen.
2. v0.5.0 ingame prüfen: Bank-Erfassung (welche Bankfächer Forever hat, `/ltm daten` zeigt „Bank vor …“), Vorrat-Zeile, Kochen/Erste Hilfe, Bankcharakter mit `nurLager`.
3. Danach Hinweise (Loot, `/ltm hinweis`, Tooltip) mit erfassten Rezepten prüfen.
4. Prüfen: Zauber-Namen im deutschen Client (unsicher v. a. Vergeltungsaura, Göttlicher Willen, Aura des Volltreffers), ob Klick den höchsten Rang wirkt.
5. Restliche echte Charakternamen eintragen (mit `spieler`), auch Julias.
6. Syncthing einrichten und Hilfsskript bei Daniel und Julia starten; prüfen, dass `loadstring`/`setfenv` in Forever erlaubt sind (`/ltm diagnose` zeigt das).
7. Spätere Ideen: Konfiguration im Spiel statt Datei, Autostart des Hilfsskripts, Hinweise optional zusätzlich im Tooltip.

## Ausbaustufe 2: Abweichungen vom Auftrag
1. Basis war schon die allgemeine Klassen-Leiste v0.3, nicht nur eine Krieger-Schlachtruf-Erinnerung. Die Leiste bleibt unverändert, das Hinweissystem kommt als neue Module dazu.
2. Ein Addon kann eine Indexdatei nicht zur Laufzeit lesen und keine Dateien nachladen (nur die Lua-Dateien aus der .toc, beim Login/Reload). Deshalb erzeugt das Skript `Index.lua` als Lua-Datei mit der Liste der Spielerdateien und deren Inhalt; das Addon liest darüber alle Spieler. Neue Spieler erscheinen trotzdem automatisch, ohne .toc-Änderung.
3. Der Syncthing-Ordner liegt neben dem Addon (`Interface\AddOns\Leuchtturm_Sync`) statt darin, damit er ein Addon-Update übersteht. `Index.lua` erzeugt jeder lokal; sie wird nicht synchronisiert (sonst würden alle dieselbe Datei schreiben).
4. Rezepte liefert das Spiel nur bei offenem Berufsfenster. Login, Logout und Ausrüstungswechsel aktualisieren Grunddaten, Berufe und Ausrüstung; Rezepte werden beim Öffnen des Berufsfensters erfasst und bleiben gespeichert.
5. Angeln, Erste Hilfe und Kochen werden gar nicht erst gespeichert (einfachste Lesart von „komplett ignorieren“).
6. Anzeige mit Charakternamen: „Julias Priesterin (Lyra)“, damit zwei Charaktere gleicher Klasse unterscheidbar sind. Der gerade gespielte Charakter fehlt im Tooltip (das Spiel vergleicht selbst); höchstens 2 Vergleichs-Tooltips.
7. Mindeststufen-Vergleich: neue Mindeststufe ≥ der des getragenen Gegenstands. Auch Hals und Distanz/Relikt vergleichen die Mindeststufe, Schilde den Rüstungswert. Bei zwei Slots zählt der schwächere, ein freier Slot ist immer ein Upgrade.
8. Die Forever-API ließ sich ohne Client nicht nachprüfen. Berufe und Rezepte sind deshalb für beide API-Familien umgesetzt (Mainline und Classic), Tooltips für `TooltipDataProcessor` und `OnTooltipSetItem`.
9. Rezept → Ergebnis-Gegenstand: aus den gespeicherten Rezepten; kennt niemand das Rezept, über den Namen (Ergebnis heißt fast immer wie das Rezept, klappt nur, wenn der Gegenstand im Cache ist).
10. Loot-Hinweise erscheinen im Chatfenster, höchstens einmal je Gegenstand in 60 s und nur für eigene Beute. Der Skill des Herstellers wird für Schritt 3 nicht geprüft (wer das Rezept kennt, kann es herstellen).
11. „Spezialisierung (Rolle)“ wird als `rolle` (aus der Config) und `spec` (Config oder Spiel) gespeichert.
