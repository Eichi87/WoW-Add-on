--[[ Leuchtturm – Modul: Klassen-Leiste (alle Klassen)

  Was überwacht wird, steht in Config.lua unter module.leiste.klassen.
  Jeder Eintrag wird ein Button in einer gemeinsamen Leiste:
   - blass/grau: alles in Ordnung
   - gelb pulsierend: läuft bald aus / wird knapp / Begleiter unglücklich
   - rot pulsierend: fehlt / leer
  Linksklick wirkt den Zauber (auf dich selbst), Rechtsklick ggf. einen
  zweiten (z. B. Tier wiederbeleben). Verschieben und skalieren:
  /ltm verschieben (Griff erscheint, ziehen + Mausrad), /ltm groesse 80,
  oder Shift + Rechtsklick ziehen. Nicht im Kampf; je Charakter gespeichert.

  Arten (Feld "art" in der Config):
   buff     – Buff auf dir (Standard)
   waffe    – Waffenverzauberung (Schamane)
   pet      – Begleiter vorhanden / glücklich (Jäger, Hexenmeister)
   zaehler  – Anzahl eines Gegenstands in den Taschen (Seelensplitter)
   munition – angelegte Munition (Jäger)
   proc     – kurzzeitiger Proc (Hexenmeister: Schattentrance). Blass, solange
              nichts los ist; bei Proc leuchtet der Button violett, dazu Ton
              und Bildschirmtext. Linksklick wirkt den Zauber aufs Ziel.

  Im Kampf sperrt Forever das Auslesen von Buffs (ggf. auch
  Waffenverzauberungen). Dann rechnet Leuchtturm ab deinem eigenen Cast
  hoch und gleicht nach dem Kampf mit dem echten Stand ab.
]]

local ADDON, ns = ...

local TAKT             = 0.1   -- Anzeige
local TAKT_LANGSAM     = 1.0   -- Gegenstände, Begleiter, Waffe
local DAUERHAFT        = math.huge
local STUMM_NACH_LADEN = 3     -- Sekunden Ruhe nach Ladebildschirm

local MELDUNGEN = {
  buff     = { bald = "%s läuft aus!",       fehlt = "%s fehlt!" },
  waffe    = { bald = "%s läuft aus!",       fehlt = "%s fehlt!" },
  pet      = { bald = "%s ist unglücklich!", fehlt = "%s fehlt!" },
  zaehler  = { bald = "%s wird knapp!",      fehlt = "%s: keine mehr!" },
  munition = { bald = "%s wird knapp!",      fehlt = "%s: keine mehr!" },
  proc     = { bald = "%s!",                 fehlt = "%s!" },
}
local PROC_FARBE = { 0.75, 0.35, 1 }   -- violett

local function AlsListe(x)
  if type(x) == "table" then return x end
  if x ~= nil then return { x } end
  return {}
end

local function Enthaelt(liste, wert)
  for _, v in ipairs(liste or {}) do
    if v == wert then return true end
  end
  return false
end

local function Zeitformat(rest)
  if rest >= 60 then return ("%dm"):format(math.ceil(rest / 60)) end
  return ("%d"):format(math.ceil(rest))
end

-- Ruft f geschützt auf; liefert nil, falls Fehler oder ein Secret dabei ist
local function Pruefe(ok, ...)
  if not ok then return nil end
  for i = 1, select("#", ...) do
    if ns.IstGeheim((select(i, ...))) then return nil end
  end
  return ...
end
local function Sicher(f, ...)
  return Pruefe(pcall(f, ...))
end

local function Gegenstandsanzahl(id)
  if C_Item and C_Item.GetItemCount then return Sicher(C_Item.GetItemCount, id) end
  if GetItemCount then return Sicher(GetItemCount, id) end
end

local function GegenstandsIcon(id)
  if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
  if GetItemIcon then return GetItemIcon(id) end
end

-- Zauberzeit eines bekannten Zaubers in ms (nil = unbekannt/gesperrt)
local function Zauberzeit(name)
  if not name then return nil end
  if C_Spell and C_Spell.GetSpellInfo then
    local ok, info = pcall(C_Spell.GetSpellInfo, name)
    if ok and type(info) == "table" and type(info.castTime) == "number"
        and not ns.IstGeheim(info.castTime) then
      return info.castTime
    end
    return nil
  end
  if GetSpellInfo then
    local z = select(4, Sicher(GetSpellInfo, name))
    if type(z) == "number" then return z end
  end
end

local function Menge(liste)
  local t = {}
  for _, v in ipairs(liste or {}) do t[v] = true end
  return t
end

local function MunitionsPlatz()
  if not GetInventorySlotInfo then return nil end
  local ok, platz = pcall(GetInventorySlotInfo, "AMMOSLOT")
  if ok and type(platz) == "number" then return platz end
end

ns:RegistriereModul({
  name    = "leiste",
  titel   = "Klassen-Leiste",
  klassen = nil, -- alle; was angezeigt wird, kommt aus der Config

  standard = {
    aktiv            = true,
    groesse          = 56,
    abstand          = 8,
    ton              = true,
    bildschirmText   = true,
    alphaAktiv       = 0.35,
    alphaRuhe        = 0.6,
    warnenAbSekunden = 30,
    wann             = "immer",
  },

  init = function(ctx, einst, db)
    -- Charakter-eigene Liste (module.leiste.liste) hat Vorrang vor der Klassenliste
    local quelle = einst.liste or (einst.klassen and einst.klassen[ctx.klasse])
    if not quelle or #quelle == 0 then return end

    db.dauer = db.dauer or {}
    db.letzter = db.letzter or {}   -- pet: zuletzt beschworener Begleiter je Eintrag

    -- -----------------------------------------------------------------
    -- Einträge aufbereiten
    -- -----------------------------------------------------------------
    local eintraege = {}
    local rolle = ctx.rolle or "DD"   -- ohne Angabe in der Config: DD
    for _, e in ipairs(quelle) do
      local rollePasst = (e.rollen == nil) or Enthaelt(e.rollen, rolle)
      local specPasst  = (e.specs  == nil) or Enthaelt(e.specs,  ctx.spec)
      if rollePasst and specPasst and not Enthaelt(einst.aus, e.titel) then
        local art    = e.art or "buff"
        local zauber = AlsListe(e.zauber)
        local zaehlt = {}
        for _, n in ipairs(zauber) do zaehlt[n] = true end
        for _, n in ipairs(AlsListe(e.zaehltAuch)) do zaehlt[n] = true end
        eintraege[#eintraege + 1] = {
          art        = art,
          titel      = e.titel or zauber[1] or art,
          zauber     = zauber,
          rechts     = AlsListe(e.rechts),
          zaehlt     = zaehlt,
          startDauer = e.dauer or (art == "waffe" and 300 or art == "proc" and 10 or 1800),
          warnenAb   = e.warnenAb or einst.warnenAbSekunden,
          wann       = e.wann or einst.wann,
          abStufe    = e.abStufe or 0,
          item       = e.item,
          minimum    = e.minimum or 1,
          hand       = e.hand or "haupt",
          meldung    = MELDUNGEN[art] or MELDUNGEN.buff,
          ablauf     = nil,   -- buff/waffe: GetTime() des Auslaufens; DAUERHAFT; nil = fehlt
          dauer      = nil,
          wert       = nil,   -- zaehler/munition: Anzahl
          petStatus  = nil,   -- pet: "da" | "weg" | "ungluecklich"
          zustand    = nil,
          sichtbar   = false,
          bekannt    = nil,   -- Zauber auf Linksklick
          -- nur "proc":
          auraNamen  = Menge(AlsListe(e.aura)),
          auraIDs    = Menge(AlsListe(e.auraID)),
          pruefeZeit = e.zauberzeit ~= false,
          procText   = e.meldung,
          procTon    = e.ton,
          procAktiv  = false,
          auraStand  = nil,   -- true/false = Aura gelesen, nil = gesperrt/unbekannt
          overlayBis = nil,   -- Leuchten-Ereignis des Spiels gesehen (mit Zeitlimit)
          testBis    = nil,
          anzahl     = 0,     -- Procs seit Login
          quelle     = nil,   -- woran der letzte Proc erkannt wurde
        }
      end
    end
    if #eintraege == 0 then return end

    local imKampf    = InCombatLockdown()
    local testBis    = nil
    local stummBis   = GetTime() + STUMM_NACH_LADEN
    local letzterTon = 0

    local function DauerFuer(name, e)
      local d = db.dauer[name]
      if d == nil then d = e.startDauer end
      return d
    end

    -- -----------------------------------------------------------------
    -- Lesen: Buffs, Waffe, Begleiter, Gegenstände
    -- -----------------------------------------------------------------
    local function LeseAuren()
      if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then
        return nil
      end
      local ok, ergebnis = pcall(function()
        local t = {}
        for i = 1, 40 do
          local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
          if not aura then break end
          if ns.IstGeheim(aura.name) then return nil end
          local q = aura.sourceUnit
          local eintrag = {
            ende  = aura.expirationTime or 0,
            dauer = aura.duration or 0,
            mir   = (not ns.IstGeheim(q)) and q == "player",
          }
          t[aura.name] = eintrag
          local id = aura.spellId
          if type(id) == "number" and not ns.IstGeheim(id) then t[id] = eintrag end
        end
        return t
      end)
      if ok then return ergebnis end
    end

    local function AktualisiereBuffs()
      local auren = LeseAuren()
      for _, e in ipairs(eintraege) do
        if e.art == "proc" then
          if not auren then
            e.auraStand, e.auraEnde = nil, nil   -- gesperrt: andere Wege zählen
          else
            local a
            for name in pairs(e.auraNamen) do a = a or auren[name] end
            for id in pairs(e.auraIDs) do a = a or auren[id] end
            e.auraStand = a ~= nil
            e.auraEnde  = a and a.ende > 0 and a.ende or nil
          end
        end
      end
      if not auren then return end           -- gesperrt: Schätzungen behalten
      for _, e in ipairs(eintraege) do
        if e.art == "buff" then
          local gefunden
          for name in pairs(e.zaehlt) do
            local a = auren[name]
            if a then
              gefunden = a
              if a.mir and Enthaelt(e.zauber, name) then db.dauer[name] = a.dauer end
              break
            end
          end
          if not gefunden then
            e.ablauf, e.dauer = nil, nil
          elseif gefunden.ende > 0 then
            e.ablauf, e.dauer = gefunden.ende, gefunden.dauer
          else
            e.ablauf, e.dauer = DAUERHAFT, 0
          end
        end
      end
    end

    local function LeseWaffe(e)
      if not GetWeaponEnchantInfo then return end
      local hatH, restH, _, _, hatN, restN = Sicher(GetWeaponEnchantInfo)
      if hatH == nil then return end         -- gesperrt
      local hat, rest
      if e.hand == "neben" then hat, rest = hatN, restN else hat, rest = hatH, restH end
      if hat and rest and rest > 0 then
        local sek = rest / 1000
        e.ablauf = GetTime() + sek
        e.dauer  = math.max(e.dauer or 0, e.startDauer, sek)
      else
        e.ablauf, e.dauer = nil, nil
      end
    end

    local function LesePet(e)
      local da = Sicher(UnitExists, "pet")
      if da == nil then return end           -- gesperrt: alten Stand behalten
      local tot = da and Sicher(UnitIsDead, "pet")
      if not da or tot then e.petStatus = "weg" return end
      local glueck = GetPetHappiness and Sicher(GetPetHappiness)
      e.petStatus = (glueck == 1) and "ungluecklich" or "da"
    end

    local munitionsPlatz = MunitionsPlatz()
    local function LeseMunition(e)
      if not munitionsPlatz then return end
      local id = Sicher(GetInventoryItemID, "player", munitionsPlatz)
      if not id then e.wert = 0 return end
      e.wert = Sicher(GetInventoryItemCount, "player", munitionsPlatz) or e.wert
    end

    local function Langsam()
      for _, e in ipairs(eintraege) do
        if e.sichtbar then
          if e.art == "waffe" then LeseWaffe(e)
          elseif e.art == "pet" then LesePet(e)
          elseif e.art == "zaehler" and e.item then e.wert = Gegenstandsanzahl(e.item) or e.wert
          elseif e.art == "munition" then LeseMunition(e)
          end
        end
      end
    end

    -- -----------------------------------------------------------------
    -- Leiste und Buttons
    -- -----------------------------------------------------------------
    local g = einst.groesse

    local anker = CreateFrame("Frame", "LeuchtturmLeiste", UIParent)
    anker:SetSize(g, g)
    anker:SetMovable(true)
    anker:SetClampedToScreen(true)
    -- Position = Mitte der Leiste in UIParent-Einheiten (unabhängig von der
    -- Skalierung, damit Größenänderungen die Leiste nicht wegschieben).
    -- Beides wird je Charakter gespeichert (LeuchtturmCharDB.leiste).
    local function Begrenze(wert) return math.max(0.5, math.min(2.5, wert)) end
    local function SetzeStartposition()
      anker:SetScale(Begrenze(db.skalierung or 1))
      anker:ClearAllPoints()
      local s = anker:GetScale()
      if db.mitte then
        anker:SetPoint("CENTER", UIParent, "BOTTOMLEFT", db.mitte[1] / s, db.mitte[2] / s)
      elseif db.position then                -- gespeichert von v0.3/v0.4
        local pos = db.position
        anker:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
      else
        anker:SetPoint("CENTER", UIParent, "CENTER", 0, -180 / s)
      end
    end
    local function MerkePosition()
      local x, y = anker:GetCenter()
      if not x then return end
      local s = anker:GetScale()
      db.mitte, db.position = { x * s, y * s }, nil
    end
    local function SetzeGroesse(neu)
      if InCombatLockdown() then ns.Ausgabe("Nicht im Kampf.") return end
      MerkePosition()
      db.skalierung = Begrenze(neu)
      SetzeStartposition()
    end
    SetzeStartposition()

    -- Griff zum Verschieben und Skalieren (nur sichtbar nach /ltm verschieben)
    local griff = CreateFrame("Frame", nil, anker)
    griff:SetPoint("TOPLEFT", anker, "TOPLEFT", -6, 22)
    griff:SetPoint("BOTTOMRIGHT", anker, "BOTTOMRIGHT", 6, -6)
    griff:SetFrameStrata("DIALOG")
    griff:EnableMouse(true)
    griff:EnableMouseWheel(true)
    griff:RegisterForDrag("LeftButton")
    local griffFlaeche = griff:CreateTexture(nil, "BACKGROUND")
    griffFlaeche:SetAllPoints()
    griffFlaeche:SetColorTexture(0.31, 0.76, 0.97, 0.35)
    local griffText = griff:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    griffText:SetPoint("TOP", griff, "TOP", 0, -4)
    local function GriffText()
      griffText:SetText(("Ziehen = verschieben · Mausrad = Größe (%d %%) · /ltm verschieben = fertig")
        :format(math.floor((db.skalierung or 1) * 100 + 0.5)))
    end
    griff:SetScript("OnDragStart", function() if not InCombatLockdown() then anker:StartMoving() end end)
    griff:SetScript("OnDragStop", function() anker:StopMovingOrSizing(); MerkePosition(); SetzeStartposition() end)
    griff:SetScript("OnMouseWheel", function(_, richtung)
      SetzeGroesse((db.skalierung or 1) + 0.05 * richtung); GriffText()
    end)
    griff:Hide()
    local function Entsperren(an)
      if an and InCombatLockdown() then ns.Ausgabe("Nicht im Kampf.") return end
      if an then GriffText(); griff:Show() else griff:Hide() end
    end

    for i, e in ipairs(eintraege) do
      local btn = CreateFrame("Button", "LeuchtturmKnopf" .. i, anker, "SecureActionButtonTemplate")
      btn:SetSize(g, g)
      -- Buffs auf dich selbst, Procs (Schattenblitz) aufs Ziel
      btn:SetAttribute("unit", e.art == "proc" and "target" or "player")
      btn:RegisterForClicks("AnyUp", "AnyDown")
      btn:RegisterForDrag("RightButton")
      btn:SetScript("OnDragStart", function()
        if IsShiftKeyDown() and not InCombatLockdown() then anker:StartMoving() end
      end)
      btn:SetScript("OnDragStop", function()
        anker:StopMovingOrSizing()
        MerkePosition(); SetzeStartposition()
      end)

      local icon = btn:CreateTexture(nil, "ARTWORK")
      icon:SetAllPoints()
      icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

      local rahmen = btn:CreateTexture(nil, "OVERLAY")
      rahmen:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
      rahmen:SetBlendMode("ADD")
      rahmen:SetPoint("CENTER")
      rahmen:SetSize(g * 1.9, g * 1.9)
      rahmen:Hide()

      local puls = rahmen:CreateAnimationGroup()
      puls:SetLooping("BOUNCE")
      local anim = puls:CreateAnimation("Alpha")
      anim:SetFromAlpha(1.0)
      anim:SetToAlpha(0.25)
      anim:SetDuration(0.45)

      local sweep = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
      sweep:SetAllPoints()
      sweep:SetReverse(true)
      sweep:SetHideCountdownNumbers(true)

      -- Text auf eigener Ebene über dem Sweep
      local textEbene = CreateFrame("Frame", nil, btn)
      textEbene:SetAllPoints()
      textEbene:SetFrameLevel(sweep:GetFrameLevel() + 2)
      local text = textEbene:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
      text:SetPoint("CENTER")

      btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Leuchtturm: " .. e.titel)
        if e.bekannt then GameTooltip:AddLine("Linksklick: " .. e.bekannt, 1, 1, 1) end
        if e.bekanntRechts then GameTooltip:AddLine("Rechtsklick: " .. e.bekanntRechts, 1, 1, 1) end
        if e.wert then GameTooltip:AddLine(("Anzahl: %d (Minimum %d)"):format(e.wert, e.minimum), 1, 1, 1) end
        if e.art == "proc" then
          GameTooltip:AddLine("Leuchtet violett, sobald der Proc da ist.", 1, 1, 1)
          GameTooltip:AddLine(("Procs seit Login: %d"):format(e.anzahl), 1, 1, 1)
        end
        GameTooltip:AddLine("Verschieben/Größe: /ltm verschieben", 0.7, 0.7, 0.7)
        GameTooltip:Show()
      end)
      btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

      e.btn, e.icon, e.rahmen, e.puls, e.sweep, e.text = btn, icon, rahmen, puls, sweep, text
    end

    local function ErsterBekannter(liste)
      for _, n in ipairs(liste) do
        local name, ic = ns.ZauberInfo(n)
        if name then return name, ic end
      end
    end

    -- Was ist sichtbar? Zauber belegen, Buttons anordnen.
    -- (Attribute, Show/Hide und Positionen sind im Kampf gesperrt.)
    local function Anordnen()
      if InCombatLockdown() then return end
      local stufe = UnitLevel and UnitLevel("player") or 60
      local x = 0
      for _, e in ipairs(eintraege) do
        local iconID
        -- Begleiter: der zuletzt selbst beschworene kommt zuerst, sonst Config-Reihenfolge
        local letzter = e.art == "pet" and db.letzter[e.titel]
        if letzter and Enthaelt(e.zauber, letzter) and ns.ZauberInfo(letzter) then
          e.bekannt, iconID = ns.ZauberInfo(letzter)
        else
          e.bekannt, iconID = ErsterBekannter(e.zauber)
        end
        e.bekanntRechts = ErsterBekannter(e.rechts)

        local sichtbar = stufe >= e.abStufe
        if e.art == "zaehler" then
          sichtbar = sichtbar and e.item ~= nil
          iconID = e.item and GegenstandsIcon(e.item)
        elseif e.art == "munition" then
          sichtbar = sichtbar and munitionsPlatz ~= nil
          iconID = (munitionsPlatz and GetInventoryItemTexture("player", munitionsPlatz))
                   or "Interface\\Icons\\INV_Ammo_Arrow_02"
        else
          sichtbar = sichtbar and e.bekannt ~= nil
        end
        e.sichtbar = sichtbar

        e.btn:SetAttribute("type1", e.bekannt and "spell" or nil)
        e.btn:SetAttribute("spell1", e.bekannt)
        e.btn:SetAttribute("type2", e.bekanntRechts and "spell" or nil)
        e.btn:SetAttribute("spell2", e.bekanntRechts)

        if sichtbar then
          if iconID then e.icon:SetTexture(iconID) end
          e.btn:ClearAllPoints()
          e.btn:SetPoint("LEFT", anker, "LEFT", x, 0)
          e.btn:Show()
          x = x + g + einst.abstand
        else
          e.btn:Hide()
        end
      end
      anker:SetSize(math.max(g, x - einst.abstand), g)
    end

    local function SetzeSweep(e)
      if e.ablauf and e.ablauf ~= DAUERHAFT and e.dauer and e.dauer > 0 then
        e.sweep:SetCooldown(e.ablauf - e.dauer, e.dauer)
      else
        e.sweep:Clear()
      end
    end
    local function AlleSweeps() for _, e in ipairs(eintraege) do SetzeSweep(e) end end

    -- -----------------------------------------------------------------
    -- Anzeige
    -- -----------------------------------------------------------------
    local function Warnen(nachricht, ton)
      local jetzt = GetTime()
      if einst.ton and jetzt - letzterTon > 1 then
        PlaySound(ton or SOUNDKIT.RAID_WARNING, "Master")
        letzterTon = jetzt
      end
      if einst.bildschirmText and RaidNotice_AddMessage and RaidWarningFrame then
        RaidNotice_AddMessage(RaidWarningFrame, nachricht, ChatTypeInfo["RAID_WARNING"])
      end
    end

    local function SetzeZustand(e, neu, text)
      if neu == "aktiv" or neu == "ruhe" then
        e.btn:SetAlpha(neu == "aktiv" and einst.alphaAktiv or einst.alphaRuhe)
        e.icon:SetDesaturated(neu == "aktiv")
        e.rahmen:Hide(); e.puls:Stop()
        e.text:SetTextColor(1, 1, 1)
        e.text:SetText(text or "")
      else
        local r, gr, b = 1, 0.15, 0.1
        if neu == "bald" then r, gr, b = 1, 0.82, 0 end
        if neu == "proc" then r, gr, b = PROC_FARBE[1], PROC_FARBE[2], PROC_FARBE[3] end
        e.btn:SetAlpha(1)
        e.icon:SetDesaturated(false)
        e.rahmen:SetVertexColor(r, gr, b); e.rahmen:Show()
        if not e.puls:IsPlaying() then e.puls:Play() end
        e.text:SetTextColor(r, gr, b)
        e.text:SetText(text or "")
      end

      if neu ~= e.zustand then
        if neu == "bald"  then Warnen(e.meldung.bald:format(e.titel)) end
        if neu == "fehlt" then Warnen(e.meldung.fehlt:format(e.titel)) end
        if neu == "proc" then
          local icon = e.icon:GetTexture()
          local text = e.procText or (e.titel .. "! " .. (e.bekannt or "") .. " ist sofort")
          if icon then text = ("|T%s:0|t %s |T%s:0|t"):format(icon, text, icon) end
          Warnen(text, e.procTon or (SOUNDKIT.ALARM_CLOCK_WARNING_3 or SOUNDKIT.RAID_WARNING))
        end
        e.zustand = neu
      end
    end

    -- Proc erkennen. Drei Wege, jeder reicht:
    --  1. Aura (nur lesbar, solange Forever sie nicht sperrt)
    --  2. Leuchten-Ereignis des Spiels (SPELL_ACTIVATION_OVERLAY_*)
    --  3. Zauberzeit des Zaubers ist 0 (Schattenblitz wird sofort)
    -- Widerspricht Weg 3 länger als 1 s einer lesbaren Aura, wird er abgeschaltet.
    local function PruefeProc(e, jetzt)
      local quelle
      if e.testBis and jetzt < e.testBis then quelle = "Test" else e.testBis = nil end
      if not quelle and e.auraStand then quelle = "Aura" end
      if not quelle and e.overlayBis then
        if jetzt < e.overlayBis then quelle = "Leuchten" else e.overlayBis = nil end
      end
      if e.pruefeZeit then
        local z = Zauberzeit(e.bekannt)
        e.zeitZuletzt = z
        if z == 0 then
          if e.auraStand == false then
            e.widerspruchSeit = e.widerspruchSeit or jetzt
            if jetzt - e.widerspruchSeit > 1 then
              e.pruefeZeit = false
              e.zeitAbgeschaltet = true
            end
          else
            e.widerspruchSeit = nil
            quelle = quelle or "Zauberzeit"
          end
        else
          e.widerspruchSeit = nil
        end
      end

      if quelle and not e.procAktiv then
        e.procAktiv, e.quelle, e.anzahl = true, quelle, e.anzahl + 1
        e.dauer  = e.startDauer
        e.ablauf = e.auraEnde or (jetzt + e.startDauer)
        SetzeSweep(e)
      elseif not quelle and e.procAktiv then
        e.procAktiv, e.ablauf, e.dauer = false, nil, nil
        SetzeSweep(e)
      elseif quelle and e.auraEnde and e.auraEnde ~= e.ablauf then
        e.ablauf = e.auraEnde
        SetzeSweep(e)
      end
    end

    local function ProcPasst(e, id)
      if type(id) ~= "number" or ns.IstGeheim(id) then return false end
      if e.auraIDs[id] then return true end
      local name = ns.ZauberName(id)
      if not name or ns.IstGeheim(name) then return false end
      return e.zaehlt[name] or e.auraNamen[name] or false
    end

    -- Liefert Zustand ("aktiv" | "bald" | "fehlt" | "proc") und Text
    local function Bewerte(e, jetzt)
      if e.art == "proc" then
        if not e.procAktiv then return "aktiv", nil end
        local rest = e.ablauf and (e.ablauf - jetzt) or 0
        return "proc", rest > 0 and Zeitformat(rest) or "!"
      elseif e.art == "buff" or e.art == "waffe" then
        local rest = e.ablauf and (e.ablauf - jetzt) or nil
        if rest and rest <= 0 then e.ablauf, e.dauer, rest = nil, nil, nil end
        if not rest then return "fehlt", "!" end
        if rest <= e.warnenAb then return "bald", Zeitformat(rest) end
        return "aktiv", nil
      elseif e.art == "pet" then
        if e.petStatus == "weg" then return "fehlt", "!" end
        if e.petStatus == "ungluecklich" then return "bald", ":(" end
        return "aktiv", nil
      else -- zaehler, munition
        if e.wert == nil then return "aktiv", nil end
        if e.wert == 0 then return "fehlt", "0" end
        if e.wert < e.minimum then return "bald", tostring(e.wert) end
        return "aktiv", tostring(e.wert)
      end
    end

    local function KannWirken()
      if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return false end
      if UnitOnTaxi and UnitOnTaxi("player") then return false end
      return true
    end

    local warten, wartenLangsam = 0, 0
    local uhr = CreateFrame("Frame")
    uhr:SetScript("OnUpdate", function(_, vergangen)
      warten = warten - vergangen
      wartenLangsam = wartenLangsam - vergangen
      if warten > 0 then return end
      warten = TAKT

      local jetzt = GetTime()
      if jetzt < stummBis then return end      -- Daten nach Ladebildschirm abwarten
      if testBis and jetzt > testBis then testBis = nil; AktualisiereBuffs(); Langsam(); AlleSweeps() end
      if wartenLangsam <= 0 then wartenLangsam = TAKT_LANGSAM; Langsam() end

      local wirkbar = KannWirken()
      for _, e in ipairs(eintraege) do
        if e.sichtbar then
          if e.art == "proc" then PruefeProc(e, jetzt) end
          local zustand, text = Bewerte(e, jetzt)
          local scharf = wirkbar and (imKampf or e.wann == "immer" or testBis ~= nil or e.art == "proc")
          if zustand ~= "aktiv" and not scharf then
            -- Zähler zeigen ihre Zahl auch in Ruhe; Buffs nicht
            SetzeZustand(e, "ruhe", (e.art == "zaehler" or e.art == "munition") and text or nil)
          else
            SetzeZustand(e, zustand, text)
          end
        end
      end
    end)

    -- -----------------------------------------------------------------
    -- Ereignisse
    -- -----------------------------------------------------------------
    local ev = CreateFrame("Frame")
    ev:RegisterUnitEvent("UNIT_AURA", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    ev:RegisterEvent("PLAYER_REGEN_DISABLED")
    ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("PLAYER_DEAD")
    ev:RegisterEvent("SPELLS_CHANGED")
    ev:RegisterEvent("PLAYER_LEVEL_UP")
    ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    -- Leuchten-Ereignisse gibt es nicht in jedem Client: geschützt anmelden
    for _, name in ipairs({ "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE",
                            "SPELL_ACTIVATION_OVERLAY_SHOW", "SPELL_ACTIVATION_OVERLAY_HIDE" }) do
      pcall(ev.RegisterEvent, ev, name)
    end
    ev:SetScript("OnEvent", function(_, ereignis, a1, _, zauberID)
      if ereignis == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or ereignis == "SPELL_ACTIVATION_OVERLAY_SHOW" then
        for _, e in ipairs(eintraege) do
          if e.art == "proc" and ProcPasst(e, a1) then
            e.overlayBis = GetTime() + e.startDauer + 1
            e.overlayGesehen = true
          end
        end
      elseif ereignis == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" or ereignis == "SPELL_ACTIVATION_OVERLAY_HIDE" then
        for _, e in ipairs(eintraege) do
          if e.art == "proc" and (a1 == nil or ProcPasst(e, a1)) then e.overlayBis = nil end
        end
      elseif ereignis == "UNIT_SPELLCAST_SUCCEEDED" then
        if ns.IstGeheim(zauberID) then return end
        local name = ns.ZauberName(zauberID)
        if not name then return end
        for _, e in ipairs(eintraege) do
          -- Proc verbraucht: Leuchten zurücknehmen (Aura/Zauberzeit melden sich selbst)
          if e.art == "proc" and e.zaehlt[name] then e.overlayBis, e.testBis = nil, nil end
          -- Begleiter beschworen: diesen künftig auf Linksklick (Anordnen spätestens nach dem Kampf)
          if e.art == "pet" and e.zaehlt[name] and db.letzter[e.titel] ~= name then
            db.letzter[e.titel] = name
            Anordnen()
          end
        end
        for _, e in ipairs(eintraege) do
          if (e.art == "buff" or e.art == "waffe") and e.zaehlt[name] then
            local d = DauerFuer(name, e)
            if d == 0 then
              e.ablauf, e.dauer = DAUERHAFT, 0
            else
              e.ablauf, e.dauer = GetTime() + d, d
            end
            SetzeSweep(e)
          end
        end
      elseif ereignis == "UNIT_AURA" then
        AktualisiereBuffs(); AlleSweeps()
      elseif ereignis == "PLAYER_REGEN_DISABLED" then
        imKampf = true
        if griff:IsShown() then anker:StopMovingOrSizing(); MerkePosition(); Entsperren(false) end
      elseif ereignis == "PLAYER_REGEN_ENABLED" then
        imKampf = false
        Anordnen(); AktualisiereBuffs(); Langsam(); AlleSweeps()
      elseif ereignis == "PLAYER_DEAD" then
        for _, e in ipairs(eintraege) do
          if e.art == "buff" then e.ablauf, e.dauer = nil, nil end
        end
        AlleSweeps()
      elseif ereignis == "SPELLS_CHANGED" or ereignis == "PLAYER_LEVEL_UP"
          or ereignis == "PLAYER_EQUIPMENT_CHANGED" then
        Anordnen()
      elseif ereignis == "PLAYER_ENTERING_WORLD" then
        imKampf = InCombatLockdown()
        stummBis = GetTime() + STUMM_NACH_LADEN
        Anordnen(); AktualisiereBuffs(); Langsam(); AlleSweeps()
      end
    end)

    -- -----------------------------------------------------------------
    -- Befehle
    -- -----------------------------------------------------------------
    ns:RegistriereBefehl("leiste", "alle Einträge der Leiste und ihren Status anzeigen", function()
      local jetzt = GetTime()
      for _, e in ipairs(eintraege) do
        local status
        if not e.sichtbar then
          if e.art == "zaehler" or e.art == "munition" or (UnitLevel and UnitLevel("player") < e.abStufe) then
            status = "|cff999999ausgeblendet|r"
          else
            status = "|cff999999nicht im Zauberbuch:|r " .. table.concat(e.zauber, ", ")
          end
        elseif e.art == "zaehler" or e.art == "munition" then
          status = ("%s Stück (Minimum %d)"):format(tostring(e.wert or "?"), e.minimum)
        elseif e.art == "proc" then
          status = e.procAktiv and ("|cffbf59ffPROC aktiv|r (erkannt über %s)"):format(e.quelle or "?")
                   or ("bereit, %d Procs seit Login%s"):format(e.anzahl,
                        e.quelle and (", zuletzt erkannt über " .. e.quelle) or "")
          local wege = {}
          wege[#wege + 1] = "Aura " .. (e.auraStand == nil and "gesperrt" or "lesbar")
          wege[#wege + 1] = "Leuchten-Ereignis " .. (e.overlayGesehen and "gesehen" or "noch nicht gesehen")
          if e.zeitAbgeschaltet then
            wege[#wege + 1] = "Zauberzeit abgeschaltet (unzuverlässig)"
          elseif e.pruefeZeit then
            wege[#wege + 1] = "Zauberzeit " .. (e.zeitZuletzt and ("%.1f s"):format(e.zeitZuletzt / 1000) or "unbekannt")
          end
          status = status .. " – " .. table.concat(wege, ", ")
        elseif e.art == "pet" then
          status = ({ da = "da", weg = "|cffff5555fehlt|r", ungluecklich = "|cffffcc00unglücklich|r" })[e.petStatus or ""] or "?"
        elseif e.ablauf == DAUERHAFT then
          status = "aktiv (dauerhaft)"
        elseif e.ablauf then
          status = ("aktiv, noch %s"):format(Zeitformat(e.ablauf - jetzt))
        else
          status = "|cffff5555fehlt|r"
        end
        ns.Ausgabe(("%s: %s"):format(e.titel, status))
      end
    end)
    ns:RegistriereBefehl("test", "Warnungen testen (Buffs laufen in 5 s aus, Procs leuchten 10 s)", function()
      testBis = GetTime() + 40
      stummBis = 0
      for _, e in ipairs(eintraege) do
        if e.art == "proc" then e.testBis = GetTime() + e.startDauer end
        if e.art == "buff" or e.art == "waffe" then
          e.ablauf, e.dauer = GetTime() + 5, 5
          SetzeSweep(e)
        end
      end
    end)
    ns:RegistriereBefehl("reset", "Position und Größe der Leiste zurücksetzen", function()
      if InCombatLockdown() then ns.Ausgabe("Nicht im Kampf.") return end
      db.position, db.mitte, db.skalierung = nil, nil, nil
      SetzeStartposition()
      if griff:IsShown() then GriffText() end
    end)
    ns:RegistriereBefehl("verschieben", "Leiste verschieben und skalieren (nochmal eingeben = fertig)", function()
      Entsperren(not griff:IsShown())
      if griff:IsShown() then
        ns.Ausgabe("Leiste entsperrt: mit der Maus ziehen, Mausrad ändert die Größe. Fertig mit /ltm verschieben.")
      else
        ns.Ausgabe("Leiste gesperrt, Position und Größe gespeichert.")
      end
    end)
    ns:RegistriereBefehl("groesse", "Größe der Leiste in Prozent setzen, z. B. /ltm groesse 80 (50–250)", function(rest)
      local prozent = tonumber((rest or ""):match("%d+"))
      if not prozent then
        ns.Ausgabe(("Größe: %d %%. Ändern mit /ltm groesse 80"):format(math.floor((db.skalierung or 1) * 100 + 0.5)))
        return
      end
      SetzeGroesse(prozent / 100)
      if griff:IsShown() then GriffText() end
      ns.Ausgabe(("Größe der Leiste: %d %%"):format(math.floor((db.skalierung or 1) * 100 + 0.5)))
    end)

    Anordnen(); AktualisiereBuffs(); Langsam(); AlleSweeps()
  end,
})
