-- Leuchtturm-Testszenario. Aufruf: lua5.1 tests/szenario.lua <rolle> <wow-ordner>
--   julia1 : Julias PC, Priesterin, Schneiderei + Erste Hilfe – speichert Variablen
--   daniel : Daniels PC, Krieger (Schmiedekunst, Bergbau, Kochkunst), liest Julias Daten
--   julia2 : Julias PC, liest Daniels Daten über den Index
local rolle, wow = arg[1], arg[2]
local M = dofile("tests/mock_wow.lua")
local addon = wow .. "/Interface/AddOns/Leuchtturm"

local fehler, gut = 0, 0
local function Pruefe(bedingung, text)
  if bedingung then gut = gut + 1 else fehler = fehler + 1; print("  FEHLER: " .. text) end
end
local function Ausgabe() local t = table.concat(M.ausgabe, "\n"); M.ausgabe = {}; return t end
local function Enthaelt(t, muster) return t:find(muster, 1, true) ~= nil end

-- Gegenstände --------------------------------------------------------------
M.Item(2589, { name = "Leinenstoff", klasse = 7 })
M.Item(2840, { name = "Kupferbarren", klasse = 7 })
M.Item(2770, { name = "Kupfererz", klasse = 7 })
M.Item(3471, { name = "Kupferkettenweste", slot = "INVTYPE_CHEST", klasse = 4, unterklasse = 3, ruestung = 60, stufeMin = 5 })
M.Item(2570, { name = "Leinenumhang", slot = "INVTYPE_CLOAK", klasse = 4, unterklasse = 1, ruestung = 8, stufeMin = 3 })
M.Item(2569, { name = "Leinenstiefel", slot = "INVTYPE_FEET", klasse = 4, unterklasse = 1, ruestung = 9, stufeMin = 4 })
M.Item(1251, { name = "Leinenverband", klasse = 0 })
M.Item(9001, { name = "Robe der Eule", slot = "INVTYPE_ROBE", klasse = 4, unterklasse = 1, ruestung = 30, stufeMin = 12 })
M.Item(9002, { name = "Robe des Lehrlings", slot = "INVTYPE_ROBE", klasse = 4, unterklasse = 1, ruestung = 29, stufeMin = 10 })
M.Item(9003, { name = "Dünne Robe", slot = "INVTYPE_ROBE", klasse = 4, unterklasse = 1, ruestung = 25, stufeMin = 10 })
M.Item(9004, { name = "Lumpiges Wams", slot = "INVTYPE_CHEST", klasse = 4, unterklasse = 2, ruestung = 20, stufeMin = 1 })
M.Item(9005, { name = "Weiße Leinenrobe", slot = "INVTYPE_ROBE", klasse = 4, unterklasse = 1, ruestung = 35, stufeMin = 12 })
M.Item(9006, { name = "Muster: Weiße Leinenrobe", klasse = 9, unterklasse = 2, zeilen = { "Benötigt Schneiderei (70)" } })
M.Item(9007, { name = "Rezept: Gewürzbrot", klasse = 9, unterklasse = 5, zeilen = { "Benötigt Kochkunst (1)" } })
M.Item(9008, { name = "Kupferring", slot = "INVTYPE_FINGER", klasse = 4, unterklasse = 0, stufeMin = 11 })
M.Item(9009, { name = "Alter Ring", slot = "INVTYPE_FINGER", klasse = 4, unterklasse = 0, stufeMin = 8 })
M.Item(9010, { name = "Kettenhaube der Priester", slot = "INVTYPE_HEAD", klasse = 4, unterklasse = 3, ruestung = 40, stufeMin = 5 })
M.Item(9020, { name = "Einfacher Dolch", slot = "INVTYPE_WEAPON", klasse = 2, unterklasse = 15, stufeMin = 5 })
M.Item(9021, { name = "Gebundene Robe", slot = "INVTYPE_ROBE", klasse = 4, unterklasse = 1, ruestung = 40, stufeMin = 10, zeilen = { "Seelengebunden" } })
M.Item(9023, { name = "Stab des Lehrlings", slot = "INVTYPE_2HWEAPON", klasse = 2, unterklasse = 10, stufeMin = 18 })
M.Item(9024, { name = "Stab der Sterne", slot = "INVTYPE_2HWEAPON", klasse = 2, unterklasse = 10, stufeMin = 21 })
M.Item(9025, { name = "Holzschild", slot = "INVTYPE_SHIELD", klasse = 4, unterklasse = 6, ruestung = 100, stufeMin = 1 })
M.Item(9011, { name = "Pläne: Kupferkettenweste", klasse = 9, unterklasse = 4, zeilen = { "Benötigt Schmiedekunst (1)" } })
M.Item(9012, { name = "Muster: Leinenhemd", klasse = 9, unterklasse = 2, zeilen = { "Benötigt Schneiderei (1)", "Benötigt: Leinenstoff (2), Grobes Garn" } })

local function Login() M.Feuer("PLAYER_LOGIN"); M.Feuer("PLAYER_ENTERING_WORLD"); M.Timer() end
local function Fenster(f) M.fenster = f; M.Feuer("TRADE_SKILL_SHOW"); M.Timer() end
local function Loot(...) M.beute = { ... }; M.Feuer("LOOT_OPENED"); M.Timer(); M.Zeitsprung(61); return Ausgabe() end
local function Tooltip(id) GameTooltip:SetHyperlink(M.Link(id)); M.Timer(); return table.concat(GameTooltip.lines, "\n") end
local function Befehl(t) SlashCmdList.LEUCHTTURM(t); M.Timer(); return Ausgabe() end

-- ============================================================================
if rolle == "julia1" or rolle == "julia2" then
  M.spieler = { name = "Priestername", realm = "Forever", klasse = "PRIEST", stufe = 15, sex = 3 }
  M.ausruestung = { [5] = 9001, [11] = 9009, [12] = 9009 }
  M.berufe = { { name = "Schneiderei", stufe = 40, max = 75, skill = 197 }, { name = "Erste Hilfe", stufe = 60, max = 75, skill = 129 } }
  if rolle == "julia2" then
    local env = {}; local f = loadfile(wow .. "/WTF/Account/JULIA/SavedVariables/Leuchtturm.lua"); setfenv(f, env); f()
    LeuchtturmDB = env.LeuchtturmDB
  end
  M.LadeAddon(addon)
  Login()
  local login = Ausgabe()
  Pruefe(LeuchtturmDB.spieler.Julia.charaktere["Priestername-Forever"] ~= nil, "Charakter unter Spieler Julia gespeichert")
  Fenster({ professionID = 197, professionName = "Schneiderei", skillLevel = 40, maxSkillLevel = 75, rezepte = {
    { name = "Leinenumhang", farbe = 1, ergebnis = 2570, zutaten = { [2589] = 2 } },
    { name = "Leinenstiefel", farbe = 3, ergebnis = 2569, zutaten = { [2589] = 3 } },
  } })
  Fenster({ professionID = 129, professionName = "Erste Hilfe", skillLevel = 60, maxSkillLevel = 75, rezepte = {
    { name = "Leinenverband", farbe = 0, ergebnis = 1251, zutaten = { [2589] = 1 } },
  } })
  local c = LeuchtturmDB.spieler.Julia.charaktere["Priestername-Forever"]
  Pruefe(c.berufe.SCHNEIDEREI and c.berufe.SCHNEIDEREI.stufe == 40, "Schneiderei 40 erfasst")
  Pruefe(c.berufe.ERSTEHILFE and c.berufe.ERSTEHILFE.rezepte.Leinenverband, "Erste Hilfe wird erfasst (Nebenberuf)")
  -- Taschen und Bank
  M.behaelter = { [0] = { { 2589, 5 }, { 2589, 3 } }, [-1] = { { 2589, 20 } } }
  M.Feuer("BAG_UPDATE_DELAYED"); M.Timer()
  Pruefe(c.taschen and c.taschen[2589] == 8, "Taschen gezählt (2 Stapel)")
  if rolle == "julia1" then Pruefe(c.bank == nil, "Bank ohne Besuch nicht erfasst") end
  M.bankOffen = true; M.Feuer("BANKFRAME_OPENED"); M.Timer()
  Pruefe(c.bank and c.bank[2589] == 20, "Bank beim Besuch erfasst")
  M.bankOffen = false; M.Feuer("BANKFRAME_CLOSED"); M.Timer()
  Pruefe(c.bank and c.bank[2589] == 20, "Bank bleibt nach dem Schließen gespeichert")
  Pruefe(c.berufe.SCHNEIDEREI.rezepte.Leinenumhang.farbe == "gelb", "Rezeptfarbe gelb")
  Pruefe(c.berufe.SCHNEIDEREI.rezepte.Leinenstiefel.farbe == "grau", "Rezeptfarbe grau")
  Pruefe(c.berufe.SCHNEIDEREI.rezepte.Leinenumhang.zutaten[2589] == 2, "Zutaten erfasst")
  Pruefe(c.ausruestung[5] and c.ausruestung[5].ruestung == 30, "Ausrüstung mit Rüstungswert erfasst")
  Pruefe(c.stufe == 15 and c.klasse == "PRIEST" and c.geschlecht == 3 and c.rolle == "Heiler", "Grunddaten erfasst")
  Pruefe(c.aktualisiert ~= nil, "Zeitstempel gesetzt")

  -- Ausrüstungswechsel aktualisiert die Daten
  M.ausruestung[1] = 9010; M.Zeitsprung(10); M.Feuer("PLAYER_EQUIPMENT_CHANGED"); M.Timer()
  Pruefe(c.ausruestung[1] ~= nil, "Ausrüstungswechsel gespeichert")
  M.ausruestung[1] = nil; M.Feuer("PLAYER_EQUIPMENT_CHANGED"); M.Timer()

  if rolle == "julia2" then
    Pruefe(Enthaelt(login, "Daten von Daniel"), "Login-Meldung zeigt Stand von Daniel")
    local t = Loot(2840)
    print(t)
    Pruefe(Enthaelt(t, "Upgrade Kupferkettenweste für Daniels Krieger (Kriegername), Daniels Paladin (Paladinname)"), "Julia sieht Daniels Paladin-Upgrade")
    Pruefe(Enthaelt(t, "herstellbar von Daniels Krieger (Kriegername)"), "Julia sieht Daniels Krieger als Hersteller")
    local tt = Tooltip(9004)
    print(tt)
    Pruefe(Enthaelt(tt, "Daniels Paladin (Paladinname), trägt aktuell Lumpiges Wams"), "Tooltip zeigt Daniels Paladin für Lederwams")
    print(Befehl("daten"))
  end
  M.Feuer("PLAYER_LOGOUT")
  local wtf = wow .. "/WTF/Account/JULIA/SavedVariables"
  os.execute("mkdir -p '" .. wtf .. "'")
  M.SchreibeSV(wtf .. "/Leuchtturm.lua")

-- ============================================================================
elseif rolle == "daniel" then
  M.spieler = { name = "Kriegername", realm = "Forever", klasse = "WARRIOR", stufe = 20, sex = 2 }
  M.ausruestung = { [5] = 9004 }
  M.berufe = { { name = "Schmiedekunst", stufe = 50, max = 75, skill = 164 },
               { name = "Bergbau", stufe = 60, max = 75, skill = 186 },
               [5] = { name = "Kochkunst", stufe = 10, max = 75, skill = 185 } }
  -- Bereits gespeicherte Daten von Daniels Paladin (früherer Login)
  LeuchtturmDB = { spieler = { Daniel = { charaktere = { ["Paladinname-Forever"] = {
    name = "Paladinname", realm = "Forever", klasse = "PALADIN", geschlecht = 2, stufe = 8, rolle = "Tank",
    berufe = {}, ausruestung = { [5] = { link = M.Link(9004), ruestung = 20, stufeMin = 1 } },
    aktualisiert = time() - 3 * 86400 },
    -- Bankcharakter (nur Lager) mit Kupferbarren und leerem Brust-Slot
    ["Bankie-Forever"] = { name = "Bankie", realm = "Forever", klasse = "WARRIOR", stufe = 30, berufe = {},
      ausruestung = {}, taschen = { [2840] = 40 }, aktualisiert = time() - 60 },
    -- Hexenmeister mit Zweihand-Stab; alter Datenstand ohne gespeicherten Slot-Typ
    ["Gomez-Forever"] = { name = "Gomez", realm = "Forever", klasse = "WARLOCK", stufe = 23, geschlecht = 2, berufe = {},
      ausruestung = { [16] = { link = M.Link(9023), stufeMin = 18 }, [5] = { link = M.Link(9001), ruestung = 30, stufeMin = 12 } },
      aktualisiert = time() - 60 },
    -- früher erfasster, jetzt ausgeschlossener Charakter
    ["Altchar-Forever"] = { name = "Altchar", realm = "Forever", klasse = "MAGE", stufe = 5, berufe = {},
      ausruestung = {}, aktualisiert = time() - 60 } } } } }
  M.LadeAddon(addon)
  Leuchtturm_Config.charaktere.Bankie = { spieler = "Daniel", nurLager = true }
  Leuchtturm_Config.charaktere.Altchar = { spieler = "Daniel", ausschliessen = true }
  Login()
  local login = Ausgabe()
  Pruefe(Enthaelt(login, "Daten von Julia"), "Login-Meldung zeigt Stand von Julia")
  Pruefe(MOCK.ns.fremd.Julia ~= nil, "Julias Datei über den Index geladen")
  Fenster({ professionID = 164, professionName = "Schmiedekunst", skillLevel = 50, maxSkillLevel = 75, rezepte = {
    { name = "Kupferkettenweste", farbe = 0, ergebnis = 3471, zutaten = { [2840] = 8 } },
  } })
  Fenster({ professionID = 186, professionName = "Bergbau", skillLevel = 60, maxSkillLevel = 75, rezepte = {
    { name = "Kupfer verhütten", farbe = 2, ergebnis = 2840, zutaten = { [2770] = 1 } },
  } })
  local c = LeuchtturmDB.spieler.Daniel.charaktere["Kriegername-Forever"]
  Pruefe(c.berufe.KOCHKUNST ~= nil, "Kochkunst wird erfasst (Nebenberuf)")
  Pruefe(LeuchtturmDB.spieler.Daniel.charaktere["Altchar-Forever"] == nil, "ausgeschlossener Charakter beim Login gelöscht")
  Pruefe(MOCK.ns.W.BerufIgnoriert("ANGELN"), "Angeln bleibt ignoriert")
  Pruefe(c.berufe.SCHMIEDEKUNST.rezepte.Kupferkettenweste.ergebnisInfo.slot == "INVTYPE_CHEST", "Ergebnis-Werte gespeichert")

  -- Schritt 2: Zutaten
  local t = Loot(2589)
  print(t)
  Pruefe(Enthaelt(t, "Julias Priesterin (Priestername) – Schneiderei, 1 Rezept(e) nicht grau"), "Leinenstoff: Julia (Schneiderei)")
  Pruefe(Enthaelt(t, "Julias Priesterin (Priestername) – Erste Hilfe, 1 Rezept(e) orange/gelb"), "Leinenstoff: Erste Hilfe bei orangem Verband")
  Pruefe(Enthaelt(t, "Vorrat bei anderen: 28 Stück"), "Leinenstoff: Vorrat-Summe")
  Pruefe(Enthaelt(t, "Priestername: 28 (8 im Inventar, 20 in der Bank)"), "Leinenstoff: Vorrat bei Julia (Inventar + Bank)")
  Pruefe(not Enthaelt(t, "Taschen"), "Vorrat sagt nicht mehr 'Taschen'")
  t = Loot(2840)
  print(t)
  Pruefe(Enthaelt(t, "Bankie: 40 im Inventar"), "Kupferbarren: Vorrat beim Bankcharakter (nurLager zählt mit)")
  Pruefe(not Enthaelt(t, "Krieger (Bankie)"), "Bankcharakter ist kein Upgrade-Empfänger")
  Pruefe(Enthaelt(t, "Daniels Krieger (Kriegername) – Schmiedekunst"), "Kupferbarren: Krieger braucht ihn zum Leveln")
  -- Schritt 3: Handwerk
  Pruefe(Enthaelt(t, "Daniels Paladin (Paladinname) – herstellbar von Daniels Krieger (Kriegername)"), "Kupferbarren: Kupferweste für den Paladin")
  Pruefe(not Enthaelt(t, "Priesterin (Priestername) – herst"), "Priesterin bekommt keine Kettenweste")
  t = Loot(2770)
  Pruefe(Enthaelt(t, "Bergbau"), "Kupfererz: Bergbau-Hinweis")
  -- Schritt 2: Rezepte
  t = Loot(9006)
  print(t)
  Pruefe(Enthaelt(t, "Rezept fehlt bei: Julias Priesterin (Priestername)"), "Muster: Julia kennt es nicht")
  Pruefe(Enthaelt(t, "Skill 40/70, noch zu niedrig"), "Muster: Skill als Zusatzinfo")
  t = Loot(9007)
  Pruefe(Enthaelt(t, "Rezept fehlt bei: Daniels Krieger (Kriegername)"), "Kochrezept: lernbar für den Krieger (Nebenberuf)")
  Pruefe(not Enthaelt(t, "Bankie"), "Kochrezept: Lager-Charakter bekommt keinen Hinweis")
  t = Loot(9011)
  Pruefe(t == "", "Bekanntes Schmiede-Rezept: niemand braucht es")
  -- Kein Doppel-Hinweis innerhalb von 60 s
  M.beute = { 2589 }; M.Feuer("LOOT_OPENED"); M.Feuer("CHAT_MSG_LOOT", "Ihr erhaltet Beute: " .. M.Link(2589), "", "", "", "", "", 0, 0, "", 0, 1, "Player-1"); M.Timer()
  local einmal = Ausgabe(); local _, anzahl = einmal:gsub("Zum Leveln", "")
  Pruefe(anzahl == 1, "Hinweis nur einmal trotz Fenster + Chatmeldung")
  M.Zeitsprung(61)
  M.Feuer("CHAT_MSG_LOOT", "Mitspieler erhält Beute: " .. M.Link(2589), "", "", "", "", "", 0, 0, "", 0, 1, "Player-2"); M.Timer()
  Pruefe(Ausgabe() == "", "Beute anderer Gruppenmitglieder wird ignoriert")

  -- Schritt 4: Tooltips
  local tt = Tooltip(9002)
  print(tt)
  Pruefe(Enthaelt(tt, "Könnte brauchen: Julias Priesterin (Priestername), trägt aktuell Robe der Eule"), "Tooltip: Julia bei 29 von 30 Rüstung (≥ 95 %)")
  Pruefe(not Enthaelt(tt, "Krieger (Kriegername)"), "Tooltip: aktueller Charakter nicht aufgeführt")
  Pruefe(LeuchtturmVergleich1.shown and LeuchtturmVergleich1.item == M.Link(9001), "Vergleichs-Tooltip zeigt Robe der Eule")
  tt = Tooltip(9003)
  Pruefe(not Enthaelt(tt, "Könnte brauchen"), "Tooltip: 25 von 30 Rüstung (< 95 %) kein Hinweis")
  tt = Tooltip(9006)
  print(tt)
  Pruefe(Enthaelt(tt, "Könnte brauchen: Julias Priesterin (Priestername), trägt aktuell Robe der Eule"), "Rezept-Tooltip über Ergebnis-Gegenstand")
  tt = Tooltip(9008)
  Pruefe(Enthaelt(tt, "Julias Priesterin (Priestername), trägt aktuell Alter Ring"), "Ring: Mindeststufe 11 ≥ 8")
  Pruefe(not Enthaelt(tt, "Paladin (Paladinname)"), "Ring: Paladin Stufe 8 < 11")
  tt = Tooltip(9010)
  Pruefe(not Enthaelt(tt, "Priesterin"), "Kettenhaube: Priesterin trägt keine Kette")
  tt = Tooltip(9004)
  Pruefe(Enthaelt(tt, "Daniels Paladin (Paladinname), trägt aktuell Lumpiges Wams |cff999999(Rüstung 20 statt 20)|r |cff999999(Stand vor 3 Tag(en))"), "Alte Daten tragen ihren Stand")

  -- Leiste läuft weiter
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Schlachtruf"), "Klassen-Leiste: Schlachtruf vorhanden")

  -- Leiste verschieben und skalieren (Wunsch aus dem zweiten Test)
  local L, db = LeuchtturmLeiste, LeuchtturmCharDB.leiste
  local function Mitte() local x, y = L:GetCenter(); local s = L:GetScale(); return x * s, y * s end
  local x0, y0 = Mitte()
  Pruefe(math.abs(x0 - 500) < 0.01 and math.abs(y0 - 120) < 0.01, "Startposition Mitte, 180 unter der Bildschirmmitte")
  t = Befehl("verschieben")
  local griff
  for _, f in ipairs(M.alleFrames or {}) do if f.scripts.OnMouseWheel then griff = f end end
  Pruefe(griff and griff.shown, "/ltm verschieben zeigt den Griff")
  griff.scripts.OnDragStart(griff); M.Ziehe(L, 100, 50); griff.scripts.OnDragStop(griff)
  local x1, y1 = Mitte()
  Pruefe(math.abs(x1 - 600) < 0.01 and math.abs(y1 - 170) < 0.01 and db.mitte, "Ziehen verschiebt und speichert die Mitte")
  griff.scripts.OnMouseWheel(griff, 1); griff.scripts.OnMouseWheel(griff, 1)
  Pruefe(math.abs(L:GetScale() - 1.1) < 0.001, "Mausrad vergrößert in 5-%-Schritten")
  local x2, y2 = Mitte()
  Pruefe(math.abs(x2 - 600) < 0.01 and math.abs(y2 - 170) < 0.01, "Größenänderung lässt die Mitte stehen")
  t = Befehl("groesse 80")
  Pruefe(math.abs(db.skalierung - 0.8) < 0.001 and Enthaelt(t, "80 %"), "/ltm groesse 80")
  Befehl("groesse 999")
  Pruefe(db.skalierung == 2.5, "Größe nach oben begrenzt")
  M.Feuer("PLAYER_REGEN_DISABLED")
  Pruefe(not griff.shown, "Kampfbeginn sperrt die Leiste")
  M.Feuer("PLAYER_REGEN_ENABLED")
  Befehl("reset")
  local x3, y3 = Mitte()
  Pruefe(db.skalierung == nil and math.abs(x3 - 500) < 0.01 and math.abs(y3 - 120) < 0.01, "/ltm reset setzt Position und Größe zurück")
  t = Befehl("daten")
  print(t)
  Pruefe(Enthaelt(t, "Daniel (du): 4 Charakter(e), 3 Berufe, 2 Rezepte"), "/ltm daten: Daniels Zählung (mit Bankie, Gomez, Kochkunst)")
  Pruefe(Enthaelt(t, "Julia: 1 Charakter(e), 2 Berufe, 3 Rezepte"), "/ltm daten: Julias Zählung (mit Erster Hilfe)")
  -- Kinderkrankheiten 28.11.: Waffen, gebundene Gegenstände, Reihenfolge
  tt = Tooltip(9020)
  Pruefe(not Enthaelt(tt, "Gomez"), "Dolch: Hexenmeister mit Zweihand-Stab bekommt keinen Hinweis (Nebenhand belegt)")
  tt = Tooltip(9025)
  Pruefe(not Enthaelt(tt, "Gomez"), "Schild: nicht für Zweihand-Träger")
  tt = Tooltip(9024)
  Pruefe(Enthaelt(tt, "Könnte brauchen: Daniels Hexenmeister (Gomez), trägt aktuell Stab des Lehrlings |cff999999(Stufe 21 statt 18)"), "Besserer Stab: Hinweis mit Vergleich")
  tt = Tooltip(9021)
  Pruefe(not Enthaelt(tt, "Könnte brauchen"), "Seelengebundene Robe: keine Hinweise")
  tt = Tooltip(9005)
  local p1 = tt:find("Priesterin", 1, true); local p2 = tt:find("Hexenmeister", 1, true)
  Pruefe(p1 and p2, "Weiße Leinenrobe: Priesterin und Hexenmeister")
  Pruefe(LeuchtturmVergleich1.shown and LeuchtturmVergleich2.shown, "zwei Vergleichs-Tooltips bei zwei Kandidaten")

  -- Tooltip zeigt Vorrat bei Materialien
  tt = Tooltip(2589)
  Pruefe(Enthaelt(tt, "Vorrat bei anderen: 28 Stück") and Enthaelt(tt, "Priestername: 28 (8 im Inventar, 20 in der Bank)"), "Tooltip: Vorrat bei Leinenstoff")
  -- Rezept-Tooltip: Materialien aus gespeichertem Rezept
  tt = Tooltip(9011)
  print(tt)
  Pruefe(Enthaelt(tt, "Materialien je Herstellung (Bestand/benötigt):"), "Rezept-Tooltip: Materialien-Kopfzeile")
  Pruefe(Enthaelt(tt, "   Kupferbarren 40/8: Bankie 40"), "Rezept-Tooltip: Kupferbarren beim Bankcharakter")
  -- Niemand kennt das Rezept: Zutaten aus dem Tooltip
  tt = Tooltip(9012)
  print(tt)
  Pruefe(Enthaelt(tt, "   Leinenstoff 28/2: Priestername 28"), "Rezept-Tooltip: Zutaten aus dem Tooltip gelesen")
  Pruefe(Enthaelt(tt, "   Grobes Garn ?/1: unbekannt"), "Rezept-Tooltip: unbekannte Zutat")
  -- Profession-Anforderung allein ist keine Zutatenliste
  Pruefe(MOCK.ns.Tooltip.ZutatenAusZeilen({ "Benötigt Schneiderei (70)", "Benötigt: Schneiderei (70)" }) == nil, "Berufs-Anforderung wird nicht als Zutat gelesen")
  -- Muster ohne Wissen und ohne Zutatenzeile: keine Materialien
  tt = Tooltip(9006)
  Pruefe(not Enthaelt(tt, "Materialien je"), "Rezept ohne bekannte Zutaten: keine Materialien-Zeile")
  -- Begrenzung: höchstens N Charaktere, Rest zusammengefasst
  do
    local W = MOCK.ns.W
    local alt = W.Vorrat
    W.Vorrat = function() return {
      { eintrag = { c = { name = "A" } }, taschen = 1, bank = 0 },
      { eintrag = { c = { name = "B" } }, taschen = 0, bank = 9 },
      { eintrag = { c = { name = "C" } }, taschen = 3, bank = 0 },
      { eintrag = { c = { name = "D" } }, taschen = 2, bank = 0 },
      { eintrag = { c = { name = "E" } }, taschen = 0, bank = 5 },
    } end
    local z = table.concat(W.VorratZeilen(1, 3), "\n")
    W.Vorrat = alt
    print(z)
    Pruefe(Enthaelt(z, "Vorrat bei anderen: 20 Stück"), "Vorrat: Summe über alle")
    Pruefe(z:find("B: 9 in der Bank", 1, true) < z:find("E: 5", 1, true), "Vorrat: größter zuerst")
    Pruefe(Enthaelt(z, "… und 2 weitere (zusammen 3 Stück)") and not Enthaelt(z, "A: 1"), "Vorrat: Rest zusammengefasst")
  end
  -- /ltm vergessen und erinnern
  t = Befehl("daten")
  Pruefe(Enthaelt(t, "Bankie) [nur Lager]"), "/ltm daten: Lager-Charakter markiert")
  t = Befehl("vergessen Bankie")
  Pruefe(LeuchtturmDB.spieler.Daniel.charaktere["Bankie-Forever"] == nil, "/ltm vergessen löscht den Charakter")
  t = Befehl("daten")
  Pruefe(not Enthaelt(t, "Bankie"), "/ltm daten: vergessener Charakter fehlt")
  t = Befehl("erinnern Bankie")
  Pruefe(LeuchtturmDB.vergessen.Bankie == nil, "/ltm erinnern nimmt ihn von der Liste")
  Befehl("neu")
  Pruefe(M.reload, "/ltm neu lädt neu")
  M.Feuer("PLAYER_LOGOUT")
  local wtf = wow .. "/WTF/Account/DANIEL/SavedVariables"
  os.execute("mkdir -p '" .. wtf .. "'")
  M.SchreibeSV(wtf .. "/Leuchtturm.lua")
end

-- ============================================================================
-- Hexenmeister: Schattentrance-Proc (Wunsch 02.12.2026)
if rolle == "hexer" then
  M.spieler = { name = "Gomez", realm = "Forever", klasse = "WARLOCK", stufe = 23, sex = 2 }
  local zeit = 2500                           -- Zauberzeit Schattenblitz in ms
  local auren, gesperrt = {}, false
  C_Spell.GetSpellInfo = function(n)
    if n == "Schattenblitz" or n == 686 then return { name = "Schattenblitz", iconID = 136197, spellID = 686, castTime = zeit } end
    if n == "Leerwandler beschwören" or n == "Wichtel beschwören" then return { name = n, iconID = 1, spellID = n == "Wichtel beschwören" and 688 or 697, castTime = 10000 } end
  end
  C_Spell.GetSpellName = function(id)
    if id == 686 or id == 705 then return "Schattenblitz" end
    if id == 17941 then return "Schattentrance" end
    if id == 1234 then return "Irgendwas" end
    if id == 688 then return "Wichtel beschwören" end
  end
  C_UnitAuras.GetAuraDataByIndex = function(_, i) return auren[i] end
  C_Secrets = { ShouldAurasBeSecret = function() return gesperrt end }
  local toene, texte = {}, {}
  PlaySound = function(id) toene[#toene + 1] = id end
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login()
  Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local knopf
  for _, f in ipairs(M.alleFrames) do local a = rawget(f, "attr"); if a and a.spell1 == "Schattenblitz" then knopf = f end end
  Pruefe(knopf ~= nil, "Hexer: Schattentrance-Knopf mit Schattenblitz auf Linksklick")
  Pruefe(knopf and knopf.attr.unit == "target", "Schattenblitz geht aufs Ziel, nicht auf dich")
  local daemon
  for _, f in ipairs(M.alleFrames) do local a = rawget(f, "attr"); if a and a.spell1 and a.spell1:find("beschwören") then daemon = a end end
  Pruefe(daemon and daemon.spell1 == "Leerwandler beschwören", "Dämon: ohne Vorgeschichte der erste aus der Config")
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "y", 688)
  Pruefe(daemon.spell1 == "Wichtel beschwören" and LeuchtturmCharDB.leiste.letzter["Dämon"] == "Wichtel beschwören",
    "Dämon: zuletzt beschworener Wichtel kommt auf Linksklick und wird gemerkt")
  Tick(4)
  Pruefe(#texte == 0 or not Enthaelt(table.concat(texte, " "), "Schattentrance"), "ohne Proc keine Meldung")

  -- 1) Im Kampf: Auren gesperrt, Spiel meldet Leuchten
  gesperrt = true
  M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); M.Feuer("UNIT_AURA", "player")
  M.Feuer("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", 705)
  Tick()
  Pruefe(Enthaelt(table.concat(texte, " "), "Schattentrance! Schattenblitz ist sofort"), "Leuchten-Ereignis: Bildschirmtext")
  Pruefe(#toene >= 1 and toene[#toene] == SOUNDKIT.RAID_WARNING, "Leuchten-Ereignis: Ton")
  local t = Befehl("leiste")
  Pruefe(Enthaelt(t, "PROC aktiv") and Enthaelt(t, "Leuchten"), "/ltm leiste zeigt Proc und Erkennungsweg")
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 705)
  Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "bereit, 1 Procs seit Login"), "Schattenblitz gewirkt: Proc weg")
  -- Leuchten ohne Ende-Ereignis läuft nach 11 s ab
  M.Feuer("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", 686); Tick()
  for _ = 1, 60 do Tick() end
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "bereit, 2 Procs"), "Leuchten läuft nach Zeitlimit ab")
  -- fremdes Leuchten zählt nicht
  M.Feuer("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", 1234); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "bereit, 2 Procs"), "fremdes Leuchten wird ignoriert")

  -- 2) Im Kampf ohne Leuchten-Ereignis: Zauberzeit fällt auf 0
  local vorher = #texte
  zeit = 0; Tick()
  Pruefe(#texte == vorher + 1, "Zauberzeit 0: Meldung")
  Pruefe(Enthaelt(Befehl("leiste"), "erkannt über Zauberzeit"), "Zauberzeit als Erkennungsweg")
  zeit = 2500; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "bereit, 3 Procs"), "Zauberzeit wieder normal: Proc weg")

  -- 3) Außerhalb der Sperre: Aura lesbar
  gesperrt = false; M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED")
  auren = { { name = "Schattentrance", spellId = 17941, expirationTime = GetTime() + 7, duration = 10, sourceUnit = "player" } }
  M.Feuer("UNIT_AURA", "player"); Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "erkannt über Aura") and Enthaelt(t, "Aura lesbar"), "Aura erkannt")
  auren = {}; M.Feuer("UNIT_AURA", "player"); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "bereit, 4 Procs"), "Aura weg: Proc weg")

  -- 4) Zauberzeit liefert dauerhaft 0, obwohl die Aura fehlt: Weg wird abgeschaltet
  zeit = 0
  for _ = 1, 10 do Tick() end
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Zauberzeit abgeschaltet") and Enthaelt(t, "bereit, 4 Procs"), "unzuverlässige Zauberzeit wird abgeschaltet")

  -- 5) /ltm test lässt den Proc aufleuchten
  vorher = #texte
  Befehl("test"); Tick(); Tick(2)
  Pruefe(#texte > vorher and Enthaelt(Befehl("leiste"), "erkannt über Test"), "/ltm test zeigt den Proc")
end

-- ============================================================================
-- Paladin: Siegel (Wunsch 07.12.2026)
if rolle == "paladin" then
  M.spieler = { name = "Paladinname", realm = "Forever", klasse = "PALADIN", stufe = 20, sex = 2 }
  local ids = { ["Siegel der Rechtschaffenheit"] = 21084, ["Siegel des Kreuzfahrers"] = 21082, ["Siegel des Furors"] = 90001,
                ["Richturteil"] = 20271, ["Aura der Hingabe"] = 465, ["Vergeltungsaura"] = 7294 }
  local namen = {}
  for n, id in pairs(ids) do namen[id] = n end
  C_Spell.GetSpellInfo = function(n)
    local name = type(n) == "number" and namen[n] or (ids[n] and n)
    if name then return { name = name, iconID = ids[name], spellID = ids[name], castTime = 0 } end
  end
  C_Spell.GetSpellName = function(id) return namen[id] end
  local auren, gesperrt = {}, false
  C_UnitAuras.GetAuraDataByIndex = function(_, i, filter) if filter ~= "HARMFUL" then return auren[i] end end
  C_Secrets = { ShouldAurasBeSecret = function() return gesperrt end }
  local toene, texte = {}, {}
  PlaySound = function(id) toene[#toene + 1] = id end
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local function Knopf(muster)
    for _, f in ipairs(M.alleFrames) do
      local a = rawget(f, "attr"); if a and a.spell1 and a.spell1:find(muster, 1, true) then return f end
    end
  end
  local function Meldungen() return table.concat(texte, " ") end
  local siegel = Knopf("Siegel")
  Pruefe(siegel ~= nil and siegel.shown, "Paladin: Siegel-Knopf sichtbar")
  Pruefe(siegel and siegel.attr.spell1 == "Siegel der Rechtschaffenheit", "ohne Vorgeschichte: Siegel der Rechtschaffenheit")
  Pruefe(siegel and siegel.attr.unit == "player", "Siegel wird auf dich gewirkt")
  Tick(4)
  Pruefe(not Enthaelt(Meldungen(), "Siegel"), "außerhalb des Kampfes keine Siegel-Warnung")
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: |cffff5555fehlt"), "/ltm leiste: Siegel fehlt")

  -- Kreuzfahrer gewirkt (lesbar): aktiv und künftig auf Linksklick
  auren = { { name = "Siegel des Kreuzfahrers", spellId = 21082, expirationTime = GetTime() + 30, duration = 30, sourceUnit = "player" } }
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "a", 21082); M.Feuer("UNIT_AURA", "player"); Tick()
  Pruefe(siegel.attr.spell1 == "Siegel des Kreuzfahrers" and LeuchtturmCharDB.leiste.letzter["Siegel"] == "Siegel des Kreuzfahrers",
    "zuletzt gewirktes Siegel kommt auf Linksklick und wird gemerkt")
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: aktiv, noch"), "Siegel aktiv")

  -- Kampf: Auren gesperrt; Richturteil verbraucht das Siegel in Forever NICHT (Daniel, 08.12.)
  gesperrt = true; M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); M.Feuer("UNIT_AURA", "player"); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: aktiv"), "im Kampf (gesperrt) bleibt das Siegel aktiv")
  local vorher = #texte
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "b", 20271); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: aktiv, noch"), "Richturteil: Siegel bleibt aktiv")
  Pruefe(#texte == vorher, "Richturteil: keine Meldung")
  -- Siegel läuft aus: Button sofort rot, aber erst nach 5 s eine Meldung
  for _ = 1, 150 do Tick() end
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: |cffff5555fehlt"), "Siegel ausgelaufen: fehlt")
  for _ = 1, 30 do Tick() end
  Pruefe(#texte == vorher + 1 and Enthaelt(Meldungen(), "Siegel fehlt!"), "nach 5 s ohne Siegel: eine Meldung")
  for _ = 1, 20 do Tick() end
  Pruefe(#texte == vorher + 1, "keine Dauermeldung")
  -- neues Siegel und gleich wieder weg (< 5 s): keine weitere Meldung
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "e", 21082); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: aktiv, noch"), "Siegel erneuert: aktiv")
  gesperrt = false; M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED")

  -- Siegel des Furors (neu in Forever) zählt auch
  auren = { { name = "Siegel des Furors", spellId = 90001, expirationTime = GetTime() + 30, duration = 30, sourceUnit = "player" } }
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "h", 90001); M.Feuer("UNIT_AURA", "player"); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Siegel: aktiv, noch") and siegel.attr.spell1 == "Siegel des Furors",
    "Siegel des Furors zählt und kommt auf Linksklick")

  -- Aura: zuletzt gewirkte merken
  local aura = Knopf("Aura der Hingabe")
  Pruefe(aura ~= nil, "Aura-Knopf: ohne Vorgeschichte Aura der Hingabe")
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 7294)
  Pruefe(aura and aura.attr.spell1 == "Vergeltungsaura", "Aura: zuletzt gewirkte Vergeltungsaura auf Linksklick")
end

-- ============================================================================
-- Paladin: Läutern (Wunsch 07.12.2026)
if rolle == "laeutern" then
  M.spieler = { name = "Paladinname", realm = "Forever", klasse = "PALADIN", stufe = 45, sex = 2 }
  local ids = { ["Läutern"] = 4987, ["Reinigung des Glaubens"] = 1152 }
  local namen = {}
  for n, id in pairs(ids) do namen[id] = n end
  C_Spell.GetSpellInfo = function(n)
    local name = type(n) == "number" and namen[n] or (ids[n] and n)
    if name then return { name = name, iconID = ids[name], spellID = ids[name], castTime = 0 } end
  end
  C_Spell.GetSpellName = function(id) return namen[id] end
  local debuffs = { player = {}, party1 = {}, party2 = {} }
  local raidFilter, gesperrt, raidAlles = true, false, false
  local GEHEIM = setmetatable({}, { __tostring = function() return "geheim" end })
  issecretvalue = function(v) return v == GEHEIM end
  local function Gesperrt() return { name = GEHEIM, dispelName = GEHEIM } end
  C_UnitAuras.GetAuraDataByIndex = function(unit, i, filter)
    local liste = debuffs[unit] or {}
    if filter == "HARMFUL|RAID" then
      if not raidFilter then error("Filter unbekannt") end
      if raidAlles then return liste[i] and (gesperrt and Gesperrt() or liste[i]) end
      local n = 0
      for _, d in ipairs(liste) do
        if d.dispelName == "Magic" or d.dispelName == "Poison" or d.dispelName == "Disease" then
          n = n + 1; if n == i then return gesperrt and Gesperrt() or d end
        end
      end
      return nil
    end
    if filter == "HARMFUL" then return liste[i] and (gesperrt and Gesperrt() or liste[i]) end
  end
  C_Secrets = { ShouldAurasBeSecret = function() return gesperrt end }
  UnitExists = function(u) return u == "player" or u == "party1" or u == "party2" end
  UnitIsDeadOrGhost = function() return false end
  GetNumGroupMembers = function() return 3 end
  IsInRaid = function() return false end
  local toene, texte = {}, {}
  PlaySound = function(id) toene[#toene + 1] = id end
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local knopf
  for _, f in ipairs(M.alleFrames) do local a = rawget(f, "attr"); if a and a.spell1 == "Läutern" then knopf = f end end
  Pruefe(knopf ~= nil and knopf.shown, "Paladin: Läutern-Knopf sichtbar")
  Pruefe(knopf and knopf.attr.unit == "player" and knopf.attr.spell2 == "Läutern" and knopf.attr.unit2 == "target",
    "Linksklick auf dich, Rechtsklick aufs Ziel")
  local function Meldungen() return table.concat(texte, " ") end
  Tick(4)
  Pruefe(not Enthaelt(Meldungen(), "Läutern"), "ohne Debuff keine Meldung")
  Pruefe(Enthaelt(Befehl("leiste"), "Läutern: nichts auf dir, Gruppe: 0"), "/ltm leiste: nichts zu tun")

  -- 1) Fluch kann der Paladin nicht entfernen
  debuffs.player = { { name = "Fluch der Schwäche", dispelName = "Curse" } }
  Tick(); Tick(1)
  Pruefe(not Enthaelt(Meldungen(), "Läutern"), "Fluch: keine Meldung")

  -- 2) Gift auf dir (lesbar): grün, Ton, Text
  debuffs.player = { { name = "Fluch der Schwäche", dispelName = "Curse" }, { name = "Schwaches Gift", dispelName = "Poison" } }
  Tick()
  Pruefe(Enthaelt(Meldungen(), "Gift auf dir: Läutern – klicken!"), "Gift auf dir: Bildschirmtext")
  Pruefe(toene[#toene] == 12197, "eigener Ton (Boss-Emote)")
  local vorher = #texte
  Tick(); Tick(1)
  Pruefe(#texte == vorher, "keine Dauermeldung")
  debuffs.player = {}; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Läutern: nichts auf dir"), "Debuff weg: wieder ruhig")

  -- 3) Im Kampf gesperrt: Filter RAID liefert nur noch, dass es einen gibt
  gesperrt = true; M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED")
  debuffs.player = { { name = "Frostblitz", dispelName = "Magic" } }
  Tick()
  Pruefe(#texte == vorher + 1 and Enthaelt(texte[#texte], "Debuff auf dir"), "gesperrt: über Spiel-Filter erkannt (Typ unbekannt)")
  Pruefe(Enthaelt(Befehl("leiste"), "erkannt über Spiel"), "/ltm leiste nennt den Weg")
  debuffs.player = {}; Tick()

  -- 4) Gruppe: zwei Mitglieder vergiftet → gelb mit Zahl, kein Ton
  vorher = #texte
  debuffs.party1 = { { name = "Krankheit", dispelName = "Disease" } }
  debuffs.party2 = { { name = "Gift", dispelName = "Poison" } }
  Tick(1.1)
  Pruefe(Enthaelt(Befehl("leiste"), "Gruppe: 2 betroffen"), "Gruppe: 2 betroffen")
  Pruefe(#texte == vorher, "Gruppe: kein Ton/Text")

  -- 4b) Forever: Spielfilter liefert auch Unpassendes (Fehler 08.12.)
  vorher = #texte
  gesperrt, M.kampf = false, false; M.Feuer("PLAYER_REGEN_ENABLED")
  debuffs.party1, debuffs.party2 = {}, {}
  raidAlles = true
  debuffs.player = { { name = "Erschöpfung", dispelName = nil } }
  Tick(); Tick(1.1)
  Pruefe(#texte == vorher, "Spielfilter liefert Debuff ohne Typ: kein Alarm")
  local t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Läutern: nichts auf dir") and Enthaelt(t, "Spielfilter abgeschaltet (lieferte Erschöpfung"), "Spielfilter wird abgeschaltet")
  -- danach im Kampf (gesperrt): Filter wird nicht mehr geglaubt
  gesperrt = true; M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); Tick()
  Pruefe(#texte == vorher, "abgeschalteter Filter: auch im Kampf kein Fehlalarm")
  t = Befehl("reinigen")
  Pruefe(Enthaelt(t, "HARMFUL|RAID: Name gesperrt (Typ gesperrt)") and Enthaelt(t, "Spielfilter abgeschaltet"), "/ltm reinigen zeigt Diagnose")
  -- außerhalb: echtes Gift wird weiter über den Typ erkannt
  gesperrt = false; M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED")
  debuffs.player = { { name = "Erschöpfung" }, { name = "Gift", dispelName = "Poison" } }
  Tick()
  Pruefe(#texte == vorher + 1 and Enthaelt(texte[#texte], "Gift auf dir"), "Gift weiter über Typ erkannt")
  Pruefe(Enthaelt(Befehl("reinigen"), "HARMFUL: Erschöpfung (kein Typ), Gift (Poison)"), "/ltm reinigen listet Debuffs mit Typ")
  debuffs.player = {}; raidAlles = false; Tick()
  gesperrt = true; M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED")

  -- 5) Ohne RAID-Filter und gesperrt: nichts lesbar
  raidFilter = false; debuffs.party1, debuffs.party2 = {}, {}
  debuffs.player = { { name = "Fluch", dispelName = "Curse" } }
  Tick(1.1)
  Pruefe(Enthaelt(Befehl("leiste"), "Wege: du gesperrt"), "ohne Filter und gesperrt: Weg gesperrt")
end

-- ============================================================================
-- Gnom: Entfesselungskünstler bei Wurzeln/Verlangsamung (Wunsch 02.12.2026)
if rolle == "gnom" then
  M.spieler = { name = "Gomez", realm = "Forever", klasse = "WARLOCK", stufe = 23, sex = 2 }
  local volk = "Gnome"
  UnitRace = function() return "Gnom", volk end
  C_Spell.GetSpellInfo = function(n)
    if n == "Entfesselungskünstler" or n == 20589 then return { name = "Entfesselungskünstler", iconID = 132309, spellID = 20589, castTime = 0 } end
  end
  C_Spell.GetSpellName = function(id) if id == 20589 then return "Entfesselungskünstler" end end
  local tempo, lauf = 0, 7
  GetUnitSpeed = function() return tempo, lauf, 7, 4.7 end
  local loc, locGesperrt = {}, false
  C_LossOfControl = {
    GetActiveLossOfControlDataCount = function() return #loc end,
    GetActiveLossOfControlData = function(i) return { locType = loc[i] } end,
  }
  issecretvalue = function(v) return locGesperrt and (v == "ROOT" or v == "STUN") end
  local debuffs, gesperrt = {}, false
  C_UnitAuras.GetAuraDataByIndex = function(_, i, filter)
    if filter == "HARMFUL" and debuffs[i] then return { name = debuffs[i] } end
  end
  C_Secrets = { ShouldAurasBeSecret = function() return gesperrt end }
  local cd = nil   -- nil = Abklingzeit gesperrt (Schätzung), sonst { startTime, duration }
  C_Spell.GetSpellCooldown = function() if cd == "gesperrt" then return nil end return cd or { startTime = 0, duration = 0 } end
  local haken = {}
  hooksecurefunc = function(name, f) haken[name] = f end
  for _, n in ipairs({ "MoveForwardStart", "MoveForwardStop", "MoveBackwardStart", "MoveBackwardStop",
                       "StrafeLeftStart", "StrafeLeftStop", "StrafeRightStart", "StrafeRightStop" }) do
    _G[n] = function() end
  end
  local toene, texte = {}, {}
  PlaySound = function(id) toene[#toene + 1] = id end
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local knopf
  for _, f in ipairs(M.alleFrames) do local a = rawget(f, "attr"); if a and a.spell1 == "Entfesselungskünstler" then knopf = f end end
  Pruefe(knopf ~= nil and knopf.shown, "Gnom: Knopf Entfesselungskünstler auch beim Hexer (für alle Klassen)")
  Pruefe(knopf and knopf.attr.unit == "player" and knopf.attr.type1 == "spell", "Klick wirkt Entfesselungskünstler auf dich")
  local function Meldungen() return table.concat(texte, " ") end
  Tick(4)
  Pruefe(not Enthaelt(Meldungen(), "Entfesselungskünstler"), "frei: keine Meldung")
  Pruefe(Enthaelt(Befehl("leiste"), "Entfesselungskünstler: frei, bereit"), "/ltm leiste: frei und bereit")
  Befehl("fessel")

  -- 1) Kontrollverlust ROOT (im Kampf)
  M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); gesperrt = true
  loc = { "ROOT" }; M.Feuer("LOSS_OF_CONTROL_ADDED"); Tick()
  local t = Ausgabe()
  Pruefe(Enthaelt(Meldungen(), "Wurzeln: Entfesselungskünstler – klicken!"), "Wurzeln (Kontrollverlust): Bildschirmtext")
  Pruefe(Enthaelt(t, "Wurzeln erkannt über Kontrollverlust (ROOT)"), "Protokoll nennt Weg Kontrollverlust")
  Pruefe(#toene > 0 and toene[#toene] == 8960, "Wurzeln: eigener Ton (Bereitschaftscheck), nicht der Proc-Ton")
  loc = {}; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Entfesselungskünstler: frei"), "Wurzeln vorbei: wieder frei")

  -- 2) Betäubung zählt nicht, auch nicht mit gedrückter Taste
  loc = { "STUN" }; haken.MoveForwardStart(); Tick(); Tick(0.5)
  Pruefe(Enthaelt(Befehl("leiste"), "Entfesselungskünstler: frei"), "Betäubung + Taste: kein Fehlalarm")
  haken.MoveForwardStop(); loc = {}; Tick()

  -- 3) Verlangsamung über die Laufgeschwindigkeit
  local vorher = #texte
  lauf = 3.5; Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Verlangsamung") and Enthaelt(t, "erkannt über Tempo"), "Verlangsamung über Tempo erkannt")
  Pruefe(#texte == vorher + 1, "Verlangsamung: eine Meldung")
  Tick(); Tick()
  Pruefe(#texte == vorher + 1, "keine Dauermeldung, solange es anhält")

  -- 4) Klick: Abklingzeit (geschätzt, Spiel sperrt), kein Leuchten mehr
  cd = "gesperrt"
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "z", 20589); Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Abklingzeit noch 2m (geschätzt)"), "nach dem Wirken: Abklingzeit geschätzt (105 s)")
  lauf = 7; Tick()
  -- 5) Wurzeln während der Abklingzeit: keine Meldung
  vorher = #texte
  loc = { "ROOT" }; Tick()
  Pruefe(#texte == vorher, "gefesselt, aber Abklingzeit: keine Meldung")
  loc = {}; Tick(106); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "frei, bereit"), "Abklingzeit abgelaufen: bereit")

  -- 6) Kontrollverlust gesperrt: Wurzeln über Tastendruck ohne Bewegung
  cd = nil
  locGesperrt = true; loc = { "ROOT" }
  haken.StrafeLeftStart(); tempo = 0; Tick(); Tick(0.5)
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Wurzeln") and Enthaelt(t, "erkannt über Tastendruck"), "Wurzeln über Tastendruck erkannt")
  Pruefe(Enthaelt(t, "Kontrollverlust aktiv, Art gesperrt"), "Diagnose: Kontrollverlust-Art gesperrt")
  tempo = 7; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), ": frei"), "Bewegung wieder möglich: frei")
  haken.StrafeLeftStop(); loc = {}; locGesperrt = false; Tick()
  -- gegenläufige Tasten: Stillstand ist normal
  haken.MoveForwardStart(); haken.MoveBackwardStart(); tempo = 0; Tick(); Tick(0.5)
  Pruefe(Enthaelt(Befehl("leiste"), ": frei"), "vor + zurück gleichzeitig: kein Fehlalarm")
  haken.MoveForwardStop(); haken.MoveBackwardStop()

  -- 7) außerhalb der Sperre: Debuff nach Namen
  M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED"); gesperrt = false
  debuffs = { "Frostnova" }; Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "erkannt über Debuff") and Enthaelt(t, "Debuffs lesbar"), "Debuff Frostnova erkannt")
  Pruefe(Enthaelt(t, "Erkennungen seit Login: Debuff 1, Kontrollverlust 2, Tastendruck 1, Tempo 1"), "Diagnose zählt die Wege")
  debuffs = {}; Tick()

  -- 8) /ltm test lässt ihn leuchten
  vorher = #texte
  Befehl("test"); Tick(); Tick(2)
  Pruefe(#texte > vorher and Enthaelt(Befehl("leiste"), "erkannt über Test"), "/ltm test zeigt Entfesselungskünstler")
  Befehl("fessel")
  Pruefe(LeuchtturmCharDB.leiste.fesselProtokoll == nil, "/ltm fessel schaltet das Protokoll wieder aus")
end

-- ============================================================================
-- Mensch: Überlebenswille bei Betäubung (Wunsch 07.12.2026)
if rolle == "mensch" then
  M.spieler = { name = "Guile", realm = "Forever", klasse = "WARRIOR", stufe = 20, sex = 2 }
  UnitRace = function() return "Mensch", "Human" end
  local alt = C_Spell.GetSpellInfo
  C_Spell.GetSpellInfo = function(n)
    if n == "Überlebenswille" or n == 1259718 then return { name = "Überlebenswille", iconID = 136129, spellID = 1259718, castTime = 0 } end
    if n == "Entfesselungskünstler" then return { name = n, iconID = 1, spellID = 20589 } end
    return alt(n)
  end
  local altName = C_Spell.GetSpellName
  C_Spell.GetSpellName = function(id) if id == 1259718 then return "Überlebenswille" end return altName and altName(id) end
  local tempo, lauf = 7, 7
  GetUnitSpeed = function() return tempo, lauf, 7, 4.7 end
  local loc, locGesperrt = {}, false
  C_LossOfControl = {
    GetActiveLossOfControlDataCount = function() return #loc end,
    GetActiveLossOfControlData = function(i) return { locType = loc[i] } end,
  }
  issecretvalue = function(v) return locGesperrt and (v == "ROOT" or v == "STUN" or v == "FEAR") end
  local voll = true
  HasFullControl = function() return voll end
  local debuffs, gesperrt = {}, false
  C_UnitAuras.GetAuraDataByIndex = function(_, i, filter)
    if filter == "HARMFUL" and debuffs[i] then return { name = debuffs[i] } end
  end
  C_Secrets = { ShouldAurasBeSecret = function() return gesperrt end }
  local cd = nil
  C_Spell.GetSpellCooldown = function() if cd == "gesperrt" then return nil end return cd or { startTime = 0, duration = 0 } end
  local haken = {}
  hooksecurefunc = function(name, f) haken[name] = f end
  for _, n in ipairs({ "MoveForwardStart", "MoveForwardStop", "MoveBackwardStart", "MoveBackwardStop",
                       "StrafeLeftStart", "StrafeLeftStop", "StrafeRightStart", "StrafeRightStop" }) do
    _G[n] = function() end
  end
  local toene, texte = {}, {}
  PlaySound = function(id) toene[#toene + 1] = id end
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local knopf, gnom
  for _, f in ipairs(M.alleFrames) do
    local a = rawget(f, "attr")
    if a and a.spell1 == "Überlebenswille" then knopf = f end
    if a and a.spell1 == "Entfesselungskünstler" then gnom = f end
  end
  Pruefe(knopf ~= nil and knopf.shown, "Mensch: Knopf Überlebenswille")
  Pruefe(gnom == nil or not gnom.shown, "Mensch: kein Entfesselungskünstler")
  Pruefe(knopf and knopf.attr.unit == "player" and knopf.attr.type1 == "spell", "Klick wirkt Überlebenswille")
  local function Meldungen() return table.concat(texte, " ") end
  Tick(4)
  local t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Überlebenswille: frei, bereit"), "/ltm leiste: frei und bereit")
  Pruefe(Enthaelt(t, "Steuerung lesbar") and not Enthaelt(t, "Tastendruck"), "Diagnose zeigt Weg Steuerung, nicht Tastendruck")
  Befehl("fessel")

  -- 1) Wurzeln und Verlangsamung zählen nicht
  M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); gesperrt = true
  loc = { "ROOT" }; haken.MoveForwardStart(); tempo = 0; Tick(); Tick(0.5)
  lauf = 3.5; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Überlebenswille: frei"), "Wurzeln/Verlangsamung: kein Alarm")
  haken.MoveForwardStop(); loc = {}; tempo, lauf = 7, 7; Tick()

  -- 2) Betäubung über Kontrollverlust
  loc = { "STUN" }; voll = false; tempo = 0; M.Feuer("LOSS_OF_CONTROL_ADDED"); Tick()
  t = Ausgabe()
  Pruefe(Enthaelt(Meldungen(), "Betäubung: Überlebenswille – klicken!"), "Betäubung: Bildschirmtext")
  Pruefe(Enthaelt(t, "Betäubung erkannt über Kontrollverlust (STUN)"), "Protokoll nennt Kontrollverlust")
  Pruefe(toene[#toene] == 8960, "Betäubung: Bereitschaftscheck-Ton")
  loc = {}; voll = true; tempo = 7; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Überlebenswille: frei"), "Betäubung vorbei: frei")
  loc = { "STUN_MECHANIC" }; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "erkannt über Kontrollverlust"), "STUN_MECHANIC zählt auch")
  loc = {}; Tick()

  -- 3) Furcht (lesbar): kein Alarm, auch ohne Kontrolle
  loc = { "FEAR" }; voll = false; tempo = 0; Tick(); Tick(0.5)
  Pruefe(Enthaelt(Befehl("leiste"), "Überlebenswille: frei"), "Furcht: kein Alarm")
  loc = {}; voll = true; tempo = 7; Tick()

  -- 4) Kontrollverlust gesperrt: Weg Steuerung
  locGesperrt = true; loc = { "STUN" }; voll = false; tempo = 0; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Überlebenswille: frei"), "Steuerung: wartet kurz (kein Fehlalarm beim Ruckeln)")
  Tick(0.4)
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Betäubung") and Enthaelt(t, "erkannt über Steuerung"), "Betäubung über Steuerung erkannt")
  -- 5) Klick: Abklingzeit 3 min geschätzt
  cd = "gesperrt"
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "z", 1259718); loc = {}; voll = true; tempo = 7; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Abklingzeit noch 3m (geschätzt)"), "nach dem Wirken: Abklingzeit 180 s geschätzt")
  local vorher = #texte
  loc = { "STUN" }; voll = false; tempo = 0; Tick(); Tick(0.5)
  Pruefe(#texte == vorher, "betäubt, aber Abklingzeit: keine Meldung")
  loc = {}; voll = true; tempo = 7; locGesperrt = false; Tick(181); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "frei, bereit"), "Abklingzeit abgelaufen: bereit")

  -- 6) außerhalb der Sperre: Debuff nach Namen
  M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED"); gesperrt = false
  debuffs = { "Hammer der Gerechtigkeit" }; Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Betäubung") and Enthaelt(t, "erkannt über Debuff"), "Debuff Hammer der Gerechtigkeit erkannt")
  debuffs = {}; Tick()
  Befehl("fessel")
end

-- ============================================================================
-- Untoter: Wille der Verlassenen bei Furcht/Bezauberung/Schlaf (Wunsch 11.12.2026)
if rolle == "untot" then
  M.spieler = { name = "Guile", realm = "Forever", klasse = "WARRIOR", stufe = 20, sex = 2 }
  UnitRace = function() return "Untoter", "Scourge" end
  local alt = C_Spell.GetSpellInfo
  C_Spell.GetSpellInfo = function(n)
    if n == "Wille der Verlassenen" or n == 7744 then return { name = "Wille der Verlassenen", iconID = 136187, spellID = 7744, castTime = 0 } end
    if n == "Überlebenswille" then return { name = n, iconID = 1, spellID = 1259718 } end
    return alt(n)
  end
  local altName = C_Spell.GetSpellName
  C_Spell.GetSpellName = function(id) if id == 7744 then return "Wille der Verlassenen" end return altName and altName(id) end
  local tempo, lauf = 7, 7
  GetUnitSpeed = function() return tempo, lauf, 7, 4.7 end
  local loc, locGesperrt = {}, false
  C_LossOfControl = {
    GetActiveLossOfControlDataCount = function() return #loc end,
    GetActiveLossOfControlData = function(i) return { locType = loc[i] } end,
  }
  issecretvalue = function(v) return locGesperrt and (v == "STUN" or v == "FEAR" or v == "CHARM") end
  local voll, taxi = true, false
  HasFullControl = function() return voll end
  UnitOnTaxi = function() return taxi end
  local debuffs, gesperrt = {}, false
  C_UnitAuras.GetAuraDataByIndex = function(_, i, filter)
    if filter == "HARMFUL" and debuffs[i] then return { name = debuffs[i] } end
  end
  C_Secrets = { ShouldAurasBeSecret = function() return gesperrt end }
  local cd = nil
  C_Spell.GetSpellCooldown = function() if cd == "gesperrt" then return nil end return cd or { startTime = 0, duration = 0 } end
  local toene, texte = {}, {}
  PlaySound = function(id) toene[#toene + 1] = id end
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local knopf, mensch
  for _, f in ipairs(M.alleFrames) do
    local a = rawget(f, "attr")
    if a and a.spell1 == "Wille der Verlassenen" then knopf = f end
    if a and a.spell1 == "Überlebenswille" then mensch = f end
  end
  Pruefe(knopf ~= nil and knopf.shown, "Untoter: Knopf Wille der Verlassenen")
  Pruefe(mensch == nil or not mensch.shown, "Untoter: kein Überlebenswille")
  Pruefe(knopf and knopf.attr.unit == "player" and knopf.attr.type1 == "spell", "Klick wirkt Wille der Verlassenen")
  local function Meldungen() return table.concat(texte, " ") end
  Tick(4)
  local t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Wille der Verlassenen: frei, bereit"), "/ltm leiste: frei und bereit")
  Pruefe(Enthaelt(t, "Steuerung lesbar") and not Enthaelt(t, "Tastendruck") and not Enthaelt(t, "Tempo"), "Diagnose zeigt Weg Steuerung")
  Befehl("fessel")

  -- 1) Betäubung, Wurzeln, Verlangsamung zählen nicht
  M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); gesperrt = true
  loc = { "STUN" }; voll = false; tempo = 0; Tick(); Tick(0.5)
  Pruefe(Enthaelt(Befehl("leiste"), "Wille der Verlassenen: frei"), "Betäubung: kein Alarm")
  loc = { "ROOT" }; voll = true; Tick(); lauf = 3.5; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Wille der Verlassenen: frei"), "Wurzeln/Verlangsamung: kein Alarm")
  loc = {}; tempo, lauf = 7, 7; Tick()

  -- 2) Furcht über Kontrollverlust
  loc = { "FEAR" }; voll = false; M.Feuer("LOSS_OF_CONTROL_ADDED"); Tick()
  t = Ausgabe()
  Pruefe(Enthaelt(Meldungen(), "Furcht: Wille der Verlassenen – klicken!"), "Furcht: Bildschirmtext")
  Pruefe(Enthaelt(t, "Furcht erkannt über Kontrollverlust (FEAR)"), "Protokoll nennt Kontrollverlust")
  Pruefe(toene[#toene] == 8960, "Furcht: Bereitschaftscheck-Ton")
  loc = {}; voll = true; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Wille der Verlassenen: frei"), "Furcht vorbei: frei")
  loc = { "FEAR_MECHANIC" }; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "erkannt über Kontrollverlust"), "FEAR_MECHANIC zählt auch")
  loc = { "CHARM" }; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Bezauberung"), "Bezauberung erkannt")
  loc = { "SLEEP" }; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Schlaf"), "Schlaf erkannt")
  loc = {}; Tick()

  -- 3) Kontrollverlust gesperrt: Weg Steuerung (keine Kontrolle, Figur läuft)
  locGesperrt = true; loc = { "FEAR" }; voll = false; tempo = 7; Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Wille der Verlassenen: frei"), "Steuerung: wartet kurz")
  Tick(0.4)
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Furcht") and Enthaelt(t, "erkannt über Steuerung"), "Furcht über Steuerung erkannt")
  loc = { "STUN" }; tempo = 0; Tick(); Tick(0.5)
  Pruefe(Enthaelt(Befehl("leiste"), "Wille der Verlassenen: frei"), "gesperrt, ohne Kontrolle, Stillstand (Betäubung): kein Alarm")
  loc = {}; voll = false; tempo = 7; taxi = true; Tick(); Tick(0.5)
  Pruefe(Enthaelt(Befehl("leiste"), "Wille der Verlassenen: frei"), "Flugpfad: kein Alarm")
  taxi = false; voll = true; Tick()

  -- 4) Klick: Abklingzeit 2 min geschätzt
  cd = "gesperrt"
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "z", 7744); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "Abklingzeit noch 2m (geschätzt)"), "nach dem Wirken: Abklingzeit 120 s geschätzt")
  local vorher = #texte
  loc = { "FEAR" }; voll = false; Tick(); Tick(0.5)
  Pruefe(#texte == vorher, "verängstigt, aber Abklingzeit: keine Meldung")
  loc = {}; voll = true; locGesperrt = false; Tick(121); Tick()
  Pruefe(Enthaelt(Befehl("leiste"), "frei, bereit"), "Abklingzeit abgelaufen: bereit")

  -- 5) außerhalb der Sperre: Debuff nach Namen
  M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED"); gesperrt = false
  debuffs = { "Psychischer Schrei" }; Tick()
  t = Befehl("leiste")
  Pruefe(Enthaelt(t, "Furcht") and Enthaelt(t, "erkannt über Debuff"), "Debuff Psychischer Schrei erkannt")
  debuffs = {}; Tick()
  Befehl("fessel")
end

-- ============================================================================
-- Kein Gnom: kein Knopf, obwohl der Eintrag für alle Klassen gilt
if rolle == "keingnom" then
  M.spieler = { name = "Guile", realm = "Forever", klasse = "WARRIOR", stufe = 20, sex = 2 }
  UnitRace = function() return "Mensch", "Human" end
  local alt = C_Spell.GetSpellInfo
  C_Spell.GetSpellInfo = function(n)
    if n == "Entfesselungskünstler" then return { name = n, iconID = 1, spellID = 20589 } end
    return alt(n)
  end
  M.LadeAddon(addon); Login(); Ausgabe()
  local knopf
  for _, f in ipairs(M.alleFrames) do local a = rawget(f, "attr"); if a and a.spell1 == "Entfesselungskünstler" then knopf = f end end
  Pruefe(knopf == nil or not knopf.shown, "Mensch: kein Entfesselungskünstler-Knopf")
  Pruefe(Enthaelt(Befehl("leiste"), "Schlachtruf"), "Mensch-Krieger: Klassenleiste unverändert")
end

-- ============================================================================
-- Nachgestellte Befunde aus Daniels erstem Ingame-Test (26.11.2026)
if rolle == "ausgeschlossen" then
  M.spieler = { name = "Altchar", realm = "Forever", klasse = "MAGE", stufe = 5, sex = 2 }
  LeuchtturmDB = { ich = "Daniel", spieler = { Daniel = { charaktere = { ["Altchar-Forever"] = { name = "Altchar", berufe = {} } } } } }
  M.LadeAddon(addon)
  Leuchtturm_Config.charaktere.Altchar = { spieler = "Daniel", klasse = "MAGE", ausschliessen = true }
  Login()
  local t = Ausgabe()
  Pruefe(Enthaelt(t, "Altchar ist ausgeschlossen"), "Hinweis beim Login eines ausgeschlossenen Charakters")
  Pruefe(not (LeuchtturmDB.spieler.Daniel and LeuchtturmDB.spieler.Daniel.charaktere["Altchar-Forever"]), "nichts gespeichert")
  M.Feuer("PLAYER_EQUIPMENT_CHANGED"); M.Feuer("PLAYER_LOGOUT"); M.Timer()
  Pruefe(not (LeuchtturmDB.spieler.Daniel and LeuchtturmDB.spieler.Daniel.charaktere["Altchar-Forever"]), "auch nach Logout nichts gespeichert")
end

if rolle == "befunde" then
  -- Guile ist nicht in der Config, Realm beim Login leer; Gomez (Daniel) gibt es schon,
  -- dazu ein alter Eintrag "Guile-" unter "Unbekannt" aus v0.4.0
  M.spieler = { name = "Guile", realm = "Forever", realmAnzeige = "Forever", klasse = "WARRIOR", stufe = 10, sex = 2 }
  M.realmLeer = true
  M.ausruestung = { [5] = 9004 }
  M.berufe = { { name = "Bergbau", stufe = 57, max = 75, skill = 186 }, { name = "Schmiedekunst", stufe = 34, max = 75, skill = 164 } }
  LeuchtturmDB = { spieler = {
    Daniel = { charaktere = { ["Gomez-Forever"] = { name = "Gomez", realm = "Forever", klasse = "WARLOCK", stufe = 23,
      berufe = { SCHNEIDEREI = { name = "Schneiderei", stufe = 74, max = 150, rezepte = {} } }, ausruestung = {}, aktualisiert = time() - 600 } } },
    Unbekannt = { charaktere = { ["Guile-"] = { name = "Guile", klasse = "WARRIOR", stufe = 10, berufe = {},
      ausruestung = {}, aktualisiert = time() - 900 } } } } }
  M.LadeAddon(addon)
  Leuchtturm_Config.charaktere.Guile = nil   -- Zustand beim ersten Test: Guile fehlte in der Config
  Login()
  Ausgabe()
  Pruefe(LeuchtturmDB.spieler.Unbekannt == nil, "kein Spieler 'Unbekannt' mehr")
  Pruefe(LeuchtturmDB.spieler.Daniel.charaktere["Guile-Forever"] ~= nil, "Guile unter Daniel mit Realm aus GetRealmName")
  Pruefe(LeuchtturmDB.spieler.Daniel.charaktere["Guile-"] == nil, "alter Schlüssel ohne Realm entfernt")
  Pruefe(LeuchtturmDB.ich == "Daniel", "Spieler des Kontos gemerkt")
  local t = Befehl("")
  Pruefe(Enthaelt(t, "Rolle: DD (Standard)") and Enthaelt(t, "Spieler: Daniel"), "/ltm zeigt Standardrolle und Spieler")
  Pruefe(Enthaelt(t, "nicht in Config.lua"), "/ltm weist auf fehlenden Config-Eintrag hin")
  local c = LeuchtturmDB.spieler.Daniel.charaktere["Guile-Forever"]
  -- /ltm hinweis ohne erfasste Rezepte erklärt warum
  t = Befehl("hinweis " .. M.Link(2840))
  Pruefe(Enthaelt(t, "Rezepte noch nicht erfasst bei") and Enthaelt(t, "Guile (Schmiedekunst)"), "Hinweis erklärt fehlende Rezepte")
  -- Moderne API mit unbekannter ID und Namen "Classic-Schmiedekunst"
  Fenster({ professionID = 2477, professionName = "Classic-Schmiedekunst", skillLevel = 34, maxSkillLevel = 75, rezepte = {
    { name = "Kupferkettenweste", farbe = 0, ergebnis = 3471, zutaten = { [2840] = 8 } } } })
  t = Ausgabe()
  Pruefe(c.berufe.SCHMIEDEKUNST.rezepte.Kupferkettenweste ~= nil, "unscharfe Berufserkennung (Classic-Schmiedekunst)")
  Pruefe(Enthaelt(t, "Schmiedekunst: 1 Rezepte gespeichert."), "Rückmeldung nach dem Erfassen")
  -- Moderne API liefert nichts → klassische API
  M.fenster = { professionID = 186, professionName = "Bergbau", skillLevel = 57, maxSkillLevel = 75, rezepte = {} }
  M.altFenster = { name = "Verhüttung", stufe = 57, max = 75, rezepte = {
    { name = "Kupfer verhütten", farbe = 2, ergebnis = 2840, zutaten = { [2770] = 1 } } } }
  M.Feuer("TRADE_SKILL_SHOW"); M.Timer()
  Pruefe(c.berufe.BERGBAU.rezepte["Kupfer verhütten"] and c.berufe.BERGBAU.rezepte["Kupfer verhütten"].farbe == "grün",
    "Rückfall auf klassische API")
  t = Befehl("diagnose")
  Pruefe(Enthaelt(t, "klassische API: trade: Beruf Verhüttung") and Enthaelt(t, "0 Rezept-IDs"), "/ltm diagnose zeigt beide APIs")
  -- Logout: Spiel liefert keine Berufe mehr → nichts löschen
  M.logout = true; M.Feuer("PLAYER_LOGOUT"); M.Timer()
  Pruefe(c.berufe.SCHMIEDEKUNST and c.berufe.BERGBAU, "Berufe überstehen den Logout")
  t = Befehl("daten")
  print(t)
  Pruefe(Enthaelt(t, "Gomez") and Enthaelt(t, "Rezepte offen"), "/ltm daten zeigt offene Rezepte")
end

-- ============================================================================
-- Wetz- und Gewichtssteine (Wunsch 07.12.2026: „Rauer Gewichtstein usw.“)
if rolle == "steine" or rolle == "steinehexer" then
  local istHexer = rolle == "steinehexer"
  M.spieler = { name = istHexer and "Gomez" or "Guile", realm = "Forever",
                klasse = istHexer and "WARLOCK" or "WARRIOR", stufe = 20, sex = 2 }
  M.Item(2862, { name = "Rauer Wetzstein", klasse = 0 })
  M.Item(2863, { name = "Grober Wetzstein", klasse = 0 })
  M.Item(3239, { name = "Rauer Gewichtsstein", klasse = 0 })
  M.Item(9030, { name = "Kurzschwert", slot = "INVTYPE_WEAPON", klasse = 2, unterklasse = 7 })
  M.Item(9031, { name = "Streitkolben", slot = "INVTYPE_WEAPON", klasse = 2, unterklasse = 4 })
  M.Item(9032, { name = "Faustklinge", slot = "INVTYPE_WEAPON", klasse = 2, unterklasse = 13 })
  local ausr = { [16] = 9030 }
  local taschen = { [2862] = 3, [2863] = 1, [3239] = 2 }
  local verz = { false, 0, false, 0 }   -- Haupt: hat, rest ms; Neben: hat, rest ms
  local gesperrt = false
  function GetInventoryItemID(_, platz) return ausr[platz] end
  function GetItemInfoInstant(id) local it = M.items[id]; if it then return id, "", "", it.slot, 1, it.klasse, it.unterklasse end end
  function GetItemCount(id) return taschen[id] or 0 end
  function GetItemIcon(id) return id end
  issecretvalue = function(v) return gesperrt and v == "geheim" end
  function GetWeaponEnchantInfo()
    if gesperrt then return "geheim" end
    return verz[1], verz[2], 0, nil, verz[3], verz[4], 0, nil
  end
  local texte = {}
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local function Knopf(hand)
    for _, f in ipairs(M.alleFrames) do
      local a = rawget(f, "attr")
      if a and a.macrotext1 and a.macrotext1:find("/use " .. hand, 1, true) and f.shown then return f end
    end
  end
  local function Bag() M.Feuer("BAG_UPDATE_DELAYED") end

  if istHexer then
    Tick(2)
    Pruefe(Knopf(16) == nil and not Enthaelt(Befehl("leiste"), "Stein"), "Hexenmeister: kein Stein-Eintrag (nurKlassen)")
  else
    -- Schwert: bester Wetzstein (Grober vor Rauer), kein Gewichtsstein
    local k = Knopf(16)
    Pruefe(k ~= nil, "Krieger mit Schwert: Stein-Knopf Haupthand sichtbar")
    Pruefe(k and k.attr.type1 == "macro" and k.attr.macrotext1 == "/use item:2863\n/use 16",
      "Klick benutzt Groben Wetzstein auf Haupthand")
    Pruefe(Knopf(17) == nil, "ohne Nebenhandwaffe kein Nebenhand-Knopf")
    Tick(4); Tick()
    local t = Befehl("leiste")
    Pruefe(Enthaelt(t, "Stein (Haupthand): |cffff5555fehlt|r – Klick: Grober Wetzstein (1 in den Taschen)"), "/ltm leiste: Stein fehlt, Klick-Stein genannt")
    Pruefe(Enthaelt(t, "Stein (Nebenhand): |cff999999ausgeblendet:|r keine Waffe in der Nebenhand"), "/ltm leiste: Nebenhand-Grund")
    Pruefe(Enthaelt(table.concat(texte, " "), "Stein (Haupthand) fehlt!"), "Warnung: Stein fehlt")

    -- Stein drauf: aktiv mit Restzeit
    verz[1], verz[2] = true, 1800 * 1000
    Tick(1.1)
    Pruefe(Enthaelt(Befehl("leiste"), "Stein (Haupthand): aktiv, noch 30m"), "Stein aktiv, noch 30 Minuten")
    -- Grober verbraucht → Rauer
    taschen[2863] = nil; Bag()
    Pruefe(Knopf(16) and Knopf(16).attr.macrotext1 == "/use item:2862\n/use 16", "nach Verbrauch: Rauer Wetzstein")
    -- läuft aus
    verz[2] = 50 * 1000; Tick(1.1)
    Pruefe(Enthaelt(table.concat(texte, " "), "Stein (Haupthand) läuft aus!"), "Warnung: Stein läuft aus")

    -- Streitkolben: Gewichtsstein
    ausr[16] = 9031; M.Feuer("PLAYER_EQUIPMENT_CHANGED")
    Pruefe(Knopf(16) and Knopf(16).attr.macrotext1 == "/use item:3239\n/use 16", "Streitkolben: Rauer Gewichtsstein")
    -- keine Gewichtssteine mehr: Knopf weg, Grund genannt
    taschen[3239] = nil; Bag()
    Pruefe(Knopf(16) == nil, "ohne passenden Stein kein Knopf")
    Pruefe(Enthaelt(Befehl("leiste"), "kein passender Stein in den Taschen (stumpf – Gewichtsstein)"), "/ltm leiste nennt fehlenden Stein")

    -- Beidhändig: Schwert links, Faustwaffe rechts
    ausr[16], ausr[17] = 9031, 9032; taschen[3239] = 2; M.Feuer("PLAYER_EQUIPMENT_CHANGED")
    Pruefe(Knopf(17) and Knopf(17).attr.macrotext1 == "/use item:2862\n/use 17", "Faustwaffe Nebenhand: Wetzstein (beide Sorten erlaubt)")
    verz[3], verz[4] = false, 0; Tick(1.1)
    Pruefe(Enthaelt(Befehl("leiste"), "Stein (Nebenhand): |cffff5555fehlt|r"), "Nebenhand getrennt bewertet")
    -- Schild in der Nebenhand
    ausr[17] = 9025; M.Feuer("PLAYER_EQUIPMENT_CHANGED")
    Pruefe(Knopf(17) == nil, "Schild: kein Nebenhand-Knopf")

    -- im Kampf gesperrt: Stand bleibt, kein Fehler
    verz[1], verz[2] = true, 600 * 1000; Tick(1.1)
    gesperrt = true; M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); Tick(1.1)
    Pruefe(Enthaelt(Befehl("leiste"), "Stein (Haupthand): aktiv, noch 10m"), "im Kampf gesperrt: geschätzter Stand bleibt")
    taschen[3239] = nil; Bag()
    Pruefe(Knopf(16) ~= nil, "im Kampf wird der Knopf nicht umgebaut")
    gesperrt = false; M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED")
    Pruefe(Knopf(16) == nil, "nach dem Kampf nachgeholt")
  end
end

-- Demoralisierender Ruf (Wunsch 09.12.2026: „ein Timer für demoralisierendes Gebrüll“)
if rolle == "gebruell" then
  M.spieler = { name = "Guile", realm = "Forever", klasse = "WARRIOR", stufe = 20, sex = 2 }
  local ids = { ["Demoralisierender Ruf"] = 1160, ["Demoralisierendes Gebrüll"] = 99, ["Schlachtruf"] = 6673 }
  local namen = {}
  for n, id in pairs(ids) do namen[id] = n end
  C_Spell.GetSpellInfo = function(n)
    local name = type(n) == "number" and namen[n] or (ids[n] and n)
    if name and name ~= "Demoralisierendes Gebrüll" then return { name = name, iconID = ids[name], spellID = ids[name], castTime = 0 } end
  end
  C_Spell.GetSpellName = function(id) return namen[id] end
  local ziel = { da = false, feind = true, tot = false, kampf = true }
  local debuffs, gesperrt = {}, false
  issecretvalue = function(v) return gesperrt and v == "geheim" end
  UnitExists = function(u) if u == "target" then return ziel.da end return false end
  UnitCanAttack = function() return ziel.feind end
  UnitIsDead = function() return ziel.tot end
  UnitAffectingCombat = function() return ziel.kampf end
  C_UnitAuras.GetAuraDataByIndex = function(u, i, filter)
    if u ~= "target" or filter ~= "HARMFUL" then return nil end
    local d = debuffs[i]
    if d and gesperrt then return { name = "geheim", expirationTime = "geheim" } end
    return d
  end
  local texte = {}
  RaidNotice_AddMessage = function(_, t) texte[#texte + 1] = t end
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local uhr
  for _, f in ipairs(M.alleFrames) do if f.scripts.OnUpdate then uhr = f end end
  local function Tick(sek) M.Zeitsprung(sek or 0.2); uhr.scripts.OnUpdate(uhr, sek or 0.2) end
  local function Knopf()
    for _, f in ipairs(M.alleFrames) do
      local a = rawget(f, "attr"); if a and a.spell1 == "Demoralisierender Ruf" then return f end
    end
  end
  local function Meldungen() return table.concat(texte, " ") end
  local function Zeile() local t = Befehl("leiste"); return t:match("Demoralisierender Ruf: [^\n]*") or "" end
  local k = Knopf()
  Pruefe(k ~= nil and k.shown, "Krieger: Knopf Demoralisierender Ruf sichtbar")
  Pruefe(k and k.attr.type1 == "spell", "Klick wirkt den Ruf")
  Tick(4)
  Pruefe(Enthaelt(Zeile(), "kein feindliches Ziel"), "ohne Ziel: kein feindliches Ziel")

  -- Ziel außerhalb des Kampfes: keine Warnung
  ziel.da = true; Tick(4); Tick()
  Pruefe(Enthaelt(Zeile(), "fehlt auf dem Ziel"), "Ziel ohne Debuff: fehlt")
  Pruefe(not Enthaelt(Meldungen(), "Demoralisierender Ruf"), "außerhalb des Kampfes keine Warnung")

  -- Kampf: nach 3 s ohne Debuff eine Warnung
  M.kampf = true; M.Feuer("PLAYER_REGEN_DISABLED"); Tick()
  Pruefe(not Enthaelt(Meldungen(), "Demoralisierender Ruf"), "im Kampf nicht sofort laut (lautNach 3 s)")
  for _ = 1, 16 do Tick() end
  Pruefe(Enthaelt(Meldungen(), "Demoralisierender Ruf fehlt auf dem Ziel!"), "nach 3 s: Warnung fehlt auf dem Ziel")

  -- Ruf gewirkt, Debuffs lesbar: 30 s, Dauer gelernt
  debuffs = { { name = "Demoralisierender Ruf", expirationTime = GetTime() + 30, duration = 30, sourceUnit = "player" } }
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "a", 1160); Tick()
  Pruefe(Enthaelt(Zeile(), "auf dem Ziel, noch 30") and Enthaelt(Zeile(), "erkannt über Aura"), "Ruf auf dem Ziel, über Aura erkannt")
  Pruefe(LeuchtturmCharDB.leiste.dauer["Demoralisierender Ruf"] == 30, "Dauer 30 s gelernt")
  -- läuft aus: gelb in den letzten 5 s
  local vorher = #texte
  for _ = 1, 130 do Tick() end
  Pruefe(Enthaelt(Zeile(), "auf dem Ziel, noch 4"), "4 s Rest")
  Pruefe(#texte == vorher + 1 and Enthaelt(Meldungen(), "Demoralisierender Ruf läuft aus!"), "Warnung: läuft aus")

  -- Gebrüll eines Druiden zählt auch
  debuffs = { { name = "Demoralisierendes Gebrüll", expirationTime = GetTime() + 30, duration = 30, sourceUnit = "party1" } }
  Tick()
  Pruefe(Enthaelt(Zeile(), "auf dem Ziel, noch 30"), "Gebrüll eines Druiden zählt mit")
  Pruefe(LeuchtturmCharDB.leiste.dauer["Demoralisierender Ruf"] == 30, "fremder Debuff ändert die gelernte Dauer nicht")

  -- Zielwechsel auf Gegner ohne Debuff: sofort fehlt
  debuffs = {}; Tick()
  Pruefe(Enthaelt(Zeile(), "fehlt auf dem Ziel"), "Zielwechsel: neuer Gegner ohne Debuff")

  -- Forever sperrt Ziel-Debuffs: eigener Timer ab Cast
  Tick(4)   -- eigener Timer vom ersten Cast ist inzwischen abgelaufen
  gesperrt = true; debuffs = { { name = "x" } }
  Tick()
  Pruefe(Enthaelt(Zeile(), "fehlt auf dem Ziel") and Enthaelt(Zeile(), "eigener Timer"), "gesperrt, kein Cast: fehlt (eigener Timer)")
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "b", 1160); Tick()
  Pruefe(Enthaelt(Zeile(), "auf dem Ziel, noch 30"), "gesperrt: eigener Timer 30 s ab Cast")
  for _ = 1, 151 do Tick() end
  Pruefe(Enthaelt(Zeile(), "fehlt auf dem Ziel"), "eigener Timer abgelaufen: fehlt")
  -- Freundliches oder totes Ziel: blass
  ziel.feind = false; Tick()
  Pruefe(Enthaelt(Zeile(), "kein feindliches Ziel"), "freundliches Ziel: keine Warnung")
  ziel.feind, ziel.tot = true, true; Tick()
  Pruefe(Enthaelt(Zeile(), "kein feindliches Ziel"), "totes Ziel: keine Warnung")
  ziel.tot, ziel.kampf = false, false; Tick()
  Pruefe(Enthaelt(Zeile(), "kein feindliches Ziel"), "Gegner nicht im Kampf (noch nicht gezogen): keine Warnung")
  ziel.kampf = true
  -- Kampfende setzt den eigenen Timer zurück
  M.Feuer("UNIT_SPELLCAST_SUCCEEDED", "player", "c", 1160); Tick()
  gesperrt = false; M.kampf = false; M.Feuer("PLAYER_REGEN_ENABLED"); gesperrt = true; Tick()
  Pruefe(Enthaelt(Zeile(), "fehlt auf dem Ziel"), "nach dem Kampf: eigener Timer verworfen")
  gesperrt = false

  -- /ltm test
  debuffs = {}; ziel.da = false
  Befehl("test"); Tick()
  Pruefe(Enthaelt(Zeile(), "auf dem Ziel, noch 5") and Enthaelt(Zeile(), "Test"), "/ltm test: Ruf läuft in 5 s aus")
end

-- ============================================================================
-- v0.9.8: Fraktionen trennen, Vergleichs-Tooltips ohne Überlagerung
if rolle == "fraktion" then
  M.spieler = { name = "Guile", realm = "Forever", klasse = "WARRIOR", stufe = 20, sex = 2, fraktion = "Alliance", volk = "Human" }
  local robe = { [5] = { link = M.Link(9001), ruestung = 30, stufeMin = 12 } }
  LeuchtturmDB = { ich = "Daniel", spieler = {
    Daniel = { charaktere = { ["Gomez-Forever"] = { name = "Gomez", realm = "Forever", klasse = "WARLOCK", stufe = 23,
      geschlecht = 2, fraktion = "Alliance", berufe = {}, ausruestung = robe, aktualisiert = time() - 60 } } },
    Julia = { charaktere = {
      ["Priestername-Forever"] = { name = "Priestername", realm = "Forever", klasse = "PRIEST", stufe = 15, geschlecht = 3,
        fraktion = "Horde", berufe = {}, ausruestung = robe, taschen = { [2589] = 10 }, aktualisiert = time() - 60 },
      -- alter Datenstand ohne Fraktion: zählt, bis der Charakter sich einloggt
      ["Magiername-Forever"] = { name = "Magiername", realm = "Forever", klasse = "MAGE", stufe = 15, geschlecht = 3,
        berufe = {}, ausruestung = robe, taschen = { [2589] = 5 }, aktualisiert = time() - 60 } } } } }
  M.LadeAddon(addon)
  Login(); Ausgabe()
  local c = LeuchtturmDB.spieler.Daniel.charaktere["Guile-Forever"]
  Pruefe(c and c.fraktion == "Alliance" and c.volk == "Human", "Fraktion und Volk des eingeloggten Charakters gespeichert")

  local tt = Tooltip(9005)
  print(tt)
  Pruefe(Enthaelt(tt, "Könnte brauchen: Daniels Hexenmeister (Gomez)"), "gleiche Fraktion: Hinweis")
  Pruefe(not Enthaelt(tt, "Priestername"), "andere Fraktion (Horde): kein Hinweis")
  Pruefe(Enthaelt(tt, "Julias Magierin (Magiername)"), "Fraktion noch unbekannt: zählt weiter mit")
  tt = Tooltip(2589)
  Pruefe(Enthaelt(tt, "Vorrat bei anderen: 5 Stück") and not Enthaelt(tt, "Priestername"), "Vorrat: Horde-Charakter zählt nicht")
  local t = Befehl("daten")
  print(t)
  Pruefe(Enthaelt(t, "(Priestername) [Horde, ausgeblendet]"), "/ltm daten: Horde-Charakter gekennzeichnet")
  Pruefe(Enthaelt(t, "(Magiername) [Fraktion offen"), "/ltm daten: fehlende Fraktion gekennzeichnet")
  Pruefe(Enthaelt(t, "(Gomez) [Allianz]"), "/ltm daten: gleiche Fraktion")
  Pruefe(Enthaelt(t, "Julia: 2 Charakter(e)"), "/ltm daten zählt alle Fraktionen")

  -- Doppelter Aufruf ohne Leeren: keine doppelten Zeilen
  tt = Tooltip(9005)
  local vorher = GameTooltip:NumLines()
  for _, pc in ipairs(M.postcalls) do pc(GameTooltip) end
  Pruefe(GameTooltip:NumLines() == vorher, "zweiter Aufruf fügt keine Zeilen doppelt an")
  GameTooltip:ClearLines(); GameTooltip:SetHyperlink(M.Link(9005))
  Pruefe(GameTooltip:NumLines() == vorher, "neu aufgebauter Tooltip bekommt die Zeilen wieder")

  -- Anordnung: nie über GameTooltip oder Blizzards Vergleich (Shift)
  local V1, V2 = LeuchtturmVergleich1, LeuchtturmVergleich2
  for _, f in ipairs({ V1, V2 }) do
    f.GetWidth = function() return 250 end
    f.SetPoint = function(self, p, rel, rp) self.anker = { p, rel, rp } end
  end
  UIParent.GetRight = function() return 1920 end
  local function Geo(f, l, r) f.GetLeft = function() return l end; f.GetRight = function() return r end end
  -- GameTooltip rechts am Rand, Blizzards Vergleich links daneben
  GameTooltip.shown = true; Geo(GameTooltip, 1500, 1800)
  ShoppingTooltip1.shown = false
  tt = Tooltip(9005)
  ShoppingTooltip1.shown = true; Geo(ShoppingTooltip1, 1200, 1500); ShoppingTooltip1.scripts.OnShow(ShoppingTooltip1); M.Timer()
  Pruefe(V1.shown and V2.shown, "zwei Vergleichs-Tooltips")
  Pruefe(V1.anker[1] == "TOPRIGHT" and V1.anker[2] == ShoppingTooltip1 and V1.anker[3] == "TOPLEFT",
    "rechts kein Platz: links neben Blizzards Vergleich")
  Pruefe(V2.anker[1] == "TOPRIGHT" and V2.anker[2] == V1, "zweiter schließt links an den ersten an")
  -- GameTooltip links, Blizzards Vergleich rechts daneben
  Geo(GameTooltip, 100, 400); Geo(ShoppingTooltip1, 400, 700)
  ShoppingTooltip1.scripts.OnShow(ShoppingTooltip1); M.Timer()
  Pruefe(V1.anker[1] == "TOPLEFT" and V1.anker[2] == ShoppingTooltip1 and V1.anker[3] == "TOPRIGHT",
    "Platz rechts: rechts neben Blizzards Vergleich")
  Pruefe(V2.anker[1] == "TOPLEFT" and V2.anker[2] == V1, "zweiter schließt rechts an den ersten an")
  -- Shift losgelassen: rücken an den GameTooltip heran
  ShoppingTooltip1:Hide(); M.Timer()
  Pruefe(V1.anker[2] == GameTooltip and V1.anker[1] == "TOPLEFT", "ohne Blizzards Vergleich: direkt rechts am Tooltip")
  -- GameTooltip zeigt etwas anderes: unsere verschwinden
  if GameTooltip.scripts.OnTooltipCleared then GameTooltip.scripts.OnTooltipCleared(GameTooltip) end
  Pruefe(not V1.shown and not V2.shown, "Tooltip geleert: Vergleichs-Tooltips weg")
end

print(("%s: %d Prüfungen bestanden, %d Fehler"):format(rolle, gut, fehler))
os.exit(fehler == 0 and 0 or 1)
