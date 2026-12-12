--[[ Leuchtturm – Modul: Tooltips (Schritt 4)

  Jeder Gegenstands-Tooltip bekommt die Charaktere (aller Spieler), die
  den Gegenstand brauchen könnten:
   - Slot, Rüstungstyp und Klasse passen, Mindeststufe erreicht
   - Rüstungs-Slots: Rüstungswert ≥ 95 % des getragenen (nach oben offen)
   - Schmuck, Ringe, Hals, Umhang, Waffen, Distanz: Mindeststufe ≥ der
     des getragenen Gegenstands
  Bei Rezepten gilt das für den Ergebnis-Gegenstand. Rezepte zeigen
  außerdem ihre Materialien und wer wie viel davon hat (alle Charaktere,
  Taschen + Bank); Zutaten aus den gespeicherten Rezepten, sonst aus dem
  Tooltip ("Benötigt: Leinenstoff (2), Grobes Garn").

  Anzeige:  Könnte brauchen: Julias Priesterin (Lyra), trägt aktuell Robe der Eule
  Reihenfolge: deutlichstes Upgrade zuerst (leerer Slot, dann größtes
  Verhältnis neu/getragen); höchstens 4 Zeilen, der Rest als "… und N weitere".
  Daneben öffnen sich Vergleichs-Tooltips für die ersten zwei mit dem
  getragenen Gegenstand (aus dem gespeicherten Item-Link, mit allen Stats).
  Gebundene Gegenstände (seelengebunden, beim Aufheben gebunden, Quest)
  bekommen keine Zeilen – die kann niemand anderes bekommen.
  Der gerade gespielte Charakter wird nicht aufgeführt – für ihn zeigt
  das Spiel den Vergleich selbst (Shift).
]]

local ADDON, ns = ...
local W = ns.W

local T = {}
ns.Tooltip = T

-- Gespeicherte Daten zu einem Rezept-Gegenstand (von irgendeinem Charakter,
-- der das Rezept kennt): { ergebnis, ergebnisLink, ergebnisInfo, zutaten }
function T.RezeptDaten(info)
  local r = info.rezept
  if not r then return nil end
  for _, e in ipairs(W.AlleCharaktere(true, true)) do
    local b = r.beruf and e.c.berufe and e.c.berufe[r.beruf]
    local rz = b and b.rezepte and b.rezepte[r.name]
    if rz then return rz end
  end
  return nil
end

-- Ergebnis-Gegenstand eines Rezept-Gegenstands
function T.ErgebnisVonRezept(info)
  local rz = T.RezeptDaten(info)
  if rz and rz.ergebnis then
    local voll = W.ItemInfo(rz.ergebnisLink or rz.ergebnis)
    if voll then return voll end
    if rz.ergebnisInfo then
      local k = {}
      for a, v in pairs(rz.ergebnisInfo) do k[a] = v end
      k.name, k.link = W.LinkName(rz.ergebnisLink), rz.ergebnisLink
      return k
    end
  end
  -- Niemand kennt das Rezept: Ergebnis trägt fast immer den Rezeptnamen
  return W.ItemInfo(info.rezept.name)
end

-- Zutaten aus dem Tooltip lesen (wenn noch niemand das Rezept kennt).
-- Classic-Rezepte zeigen z. B. "Benötigt: Leinenstoff (2), Grobes Garn".
-- Liste { {id, name, menge} }; nur wenn mindestens ein Teil ein bekannter
-- Gegenstand ist (sonst war es z. B. "Benötigt Schneiderei (70)").
function T.ZutatenAusZeilen(zeilen)
  for _, z in ipairs(zeilen or {}) do
    local rest = z:match("^Benötigt:%s*(.+)$") or z:match("^Reagenzien:%s*(.+)$")
      or z:match("^Requires:?%s*(.+)$") or z:match("^Reagents:%s*(.+)$")
    if rest then
      local liste, bekannt = {}, false
      for teil in rest:gmatch("[^,]+") do
        teil = teil:gsub("^%s+", ""):gsub("%s+$", "")
        local name, menge = teil:match("^(.-)%s*%((%d+)%)$")
        name, menge = name or teil, tonumber(menge) or 1
        local i = W.ItemInfo(name)
        if i and i.id then bekannt = true end
        liste[#liste + 1] = { id = i and i.id, name = name, menge = menge }
      end
      if bekannt then return liste end
    end
  end
  return nil
end

-- Wer hat wie viel von einem Gegenstand? (alle Charaktere inkl. Lager und
-- dem aktuellen, Taschen + Bank) → gesamt, { {name, anzahl} } größter zuerst
function T.Bestand(itemID)
  local gesamt, wer = 0, {}
  if not itemID then return gesamt, wer end
  for _, e in ipairs(W.AlleCharaktere(true)) do
    local n = (e.c.taschen and e.c.taschen[itemID] or 0) + (e.c.bank and e.c.bank[itemID] or 0)
    if n > 0 then
      gesamt = gesamt + n
      wer[#wer + 1] = { name = e.c.name or e.key, anzahl = n }
    end
  end
  table.sort(wer, function(a, b)
    if a.anzahl ~= b.anzahl then return a.anzahl > b.anzahl end
    return a.name < b.name
  end)
  return gesamt, wer
end

-- Zeilen "Materialien je Herstellung" für einen Rezept-Gegenstand.
-- Liste { text, genug } oder nil, wenn die Zutaten unbekannt sind.
function T.MaterialZeilen(info, zeilen, maxChars)
  local zutaten = {}
  local rz = T.RezeptDaten(info)
  if rz and rz.zutaten and next(rz.zutaten) then
    for id, menge in pairs(rz.zutaten) do
      local i = W.ItemInfo(id)
      zutaten[#zutaten + 1] = { id = id, name = i and i.name or ("Gegenstand " .. id), menge = menge }
    end
    table.sort(zutaten, function(a, b) return a.name < b.name end)
  else
    zutaten = T.ZutatenAusZeilen(zeilen)
    if not zutaten then return nil end
  end
  maxChars = maxChars or 3
  local aus = {}
  for _, z in ipairs(zutaten) do
    if z.id then
      local gesamt, wer = T.Bestand(z.id)
      local teile = {}
      for i, w in ipairs(wer) do
        if i > maxChars then teile[#teile + 1] = ("+%d weitere"):format(#wer - maxChars) break end
        teile[#teile + 1] = ("%s %d"):format(w.name, w.anzahl)
      end
      local wo = #teile > 0 and table.concat(teile, ", ") or "niemand"
      aus[#aus + 1] = { text = ("   %s %d/%d: %s"):format(z.name, gesamt, z.menge, wo), genug = gesamt >= z.menge }
    else
      aus[#aus + 1] = { text = ("   %s ?/%d: unbekannt"):format(z.name, z.menge), genug = false }
    end
  end
  return aus
end

-- Text des gerade angezeigten Tooltips (zeigt im Gegensatz zum Link auch
-- "Seelengebunden" bei Gegenständen in Taschen)
function T.AngezeigteZeilen(tooltip)
  local zeilen, name = {}, tooltip.GetName and tooltip:GetName()
  if not name then return zeilen end
  for i = 1, (tooltip.NumLines and tooltip:NumLines() or 0) do
    local fs = _G[name .. "TextLeft" .. i]
    local t = fs and fs.GetText and fs:GetText()
    if type(t) == "string" and not ns.IstGeheim(t) then zeilen[#zeilen + 1] = t end
  end
  return zeilen
end

-- Wird der Gegenstand in irgendeinem gespeicherten Rezept gebraucht?
function T.IstZutat(itemID)
  if not itemID then return false end
  for _, e in ipairs(W.AlleCharaktere(true, true)) do
    for _, b in pairs(e.c.berufe or {}) do
      for _, rz in pairs(b.rezepte or {}) do
        if rz.zutaten and rz.zutaten[itemID] then return true end
      end
    end
  end
  return false
end

-- Liste { eintrag, getragen, bewertung } für einen Gegenstand, deutlichstes
-- Upgrade zuerst (leerer Slot, dann größtes Verhältnis neu/getragen)
function T.Kandidaten(info)
  local ziel = info
  if info.rezept then ziel = T.ErgebnisVonRezept(info) end
  if not (ziel and ziel.slot) then return {}, ziel end
  local liste = {}
  for _, e in ipairs(W.AlleCharaktere()) do
    if not W.IstAktuell(e) then
      local ja, getragen, bewertung = W.KoennteBrauchen(ziel, e.c)
      if ja then liste[#liste + 1] = { eintrag = e, getragen = getragen, bewertung = bewertung or 0 } end
    end
  end
  table.sort(liste, function(a, b)
    if a.bewertung ~= b.bewertung then return a.bewertung > b.bewertung end
    return W.Bezeichnung(a.eintrag) < W.Bezeichnung(b.eintrag)
  end)
  return liste, ziel
end

ns:RegistriereModul({
  name  = "tooltip",
  titel = "Tooltip-Hinweise",
  standard = { aktiv = true, vergleiche = 2, maxZeilen = 4, altWarnungStunden = 24, vorrat = true, vorratZeilen = 3, materialien = true },

  init = function(ctx, einst)
    local vergleich = {}
    for i = 1, einst.vergleiche do
      local tt = CreateFrame("GameTooltip", "LeuchtturmVergleich" .. i, UIParent, "GameTooltipTemplate")
      tt:SetFrameStrata("TOOLTIP")
      tt:SetScale(0.9)
      vergleich[i] = tt
    end
    local function VergleichAus()
      for _, tt in ipairs(vergleich) do tt:Hide() end
    end

    -- Bildschirm-Kante eines Frames (unabhängig von seiner Skalierung)
    local function Kante(f, rechts)
      if not (f and f:IsShown()) then return nil end
      local v = rechts and f:GetRight() or f:GetLeft()
      if type(v) ~= "number" then return nil end
      return v * (f.GetEffectiveScale and f:GetEffectiveScale() or 1)
    end

    -- Unsere Vergleichs-Tooltips neben den ganzen Block setzen: GameTooltip
    -- plus Blizzards Vergleichs-Tooltips (Shift), egal auf welcher Seite
    -- die stehen. Alle auf dieselbe Seite, nebeneinander, nie darüber.
    local function Anordnen()
      local gezeigt = {}
      for _, tt in ipairs(vergleich) do if tt:IsShown() then gezeigt[#gezeigt + 1] = tt end end
      if #gezeigt == 0 or not GameTooltip:IsShown() then return end
      local links, rechts, linksF, rechtsF
      for _, f in ipairs({ GameTooltip, _G.ShoppingTooltip1, _G.ShoppingTooltip2, _G.ShoppingTooltip3 }) do
        local l, r = Kante(f, false), Kante(f, true)
        if l and (not links or l < links) then links, linksF = l, f end
        if r and (not rechts or r > rechts) then rechts, rechtsF = r, f end
      end
      local nachRechts, anker = true, rechtsF or GameTooltip
      if links and rechts then
        local breite = 0
        for _, tt in ipairs(gezeigt) do
          breite = breite + ((tt:GetWidth() or 0) + 4) * (tt.GetEffectiveScale and tt:GetEffectiveScale() or 1)
        end
        local schirm = (UIParent:GetRight() or 0) * (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1)
        if rechts + breite > schirm and (links - breite >= 0 or links > schirm - rechts) then
          nachRechts, anker = false, linksF
        end
      end
      for _, tt in ipairs(gezeigt) do
        tt:ClearAllPoints()
        if nachRechts then tt:SetPoint("TOPLEFT", anker, "TOPRIGHT", 4, 0)
        else tt:SetPoint("TOPRIGHT", anker, "TOPLEFT", -4, 0) end
        anker = tt
      end
    end
    local function SpaeterAnordnen()
      Anordnen()
      -- Blizzard setzt seine Vergleichs-Tooltips erst nach uns; Kanten
      -- frisch gesetzter Frames stehen erst im nächsten Bild fest
      if C_Timer and C_Timer.After then C_Timer.After(0, Anordnen) end
    end
    for _, n in ipairs({ "ShoppingTooltip1", "ShoppingTooltip2", "ShoppingTooltip3" }) do
      local st = _G[n]
      if st and st.HookScript then
        st:HookScript("OnShow", SpaeterAnordnen)
        st:HookScript("OnHide", SpaeterAnordnen)
      end
    end

    local function ZeigeVergleich(tooltip, liste)
      VergleichAus()
      if tooltip ~= GameTooltip then return end
      local n = 0
      for _, k in ipairs(liste) do
        if n >= #vergleich then break end
        if k.getragen and k.getragen.link then
          n = n + 1
          local tt = vergleich[n]
          tt:SetOwner(tooltip, "ANCHOR_NONE")
          tt:ClearAllPoints()
          tt:SetPoint("TOPLEFT", tooltip, "TOPRIGHT", 4, 0)
          if pcall(tt.SetHyperlink, tt, k.getragen.link) then
            tt:AddLine(" ")
            tt:AddLine("Getragen von " .. W.Bezeichnung(k.eintrag), 0.31, 0.76, 0.97)
            tt:Show()
          else
            tt:Hide(); n = n - 1
          end
        end
      end
      if n > 0 then SpaeterAnordnen() end
    end

    -- Schon ergänzt? Gleicher Gegenstand und unsere Zeilen noch da (das Spiel
    -- ruft die Tooltip-Funktionen teils mehrfach ohne Leeren auf)
    local function SchonErgaenzt(tooltip, link)
      return tooltip.leuchtturmFertig == link and tooltip.leuchtturmZeilen == (tooltip.NumLines and tooltip:NumLines())
    end

    local function Ergaenze(tooltip, link)
      if not link or SchonErgaenzt(tooltip, link) then return end
      tooltip.leuchtturmFertig = link
      local info = W.ItemInfo(link)
      if not info then return end
      -- Vorrat anderer Charaktere bei Handwerkswaren, Rezepten und allen Zutaten
      if einst.vorrat and (info.klasse == 7 or info.klasse == 9 or T.IstZutat(info.id)) then
        local z = W.VorratZeilen(info.id, einst.vorratZeilen)
        if z then
          for i, t in ipairs(z) do
            if i == 1 then tooltip:AddLine(t, 0.31, 0.76, 0.97)
            else tooltip:AddLine(t, 0.8, 0.8, 0.8) end
          end
          tooltip:Show()
        end
      end
      -- Rezepte: Materialien je Herstellung und wer sie hat
      if einst.materialien and info.rezept then
        local m = T.MaterialZeilen(info, T.AngezeigteZeilen(tooltip), einst.vorratZeilen)
        if m then
          tooltip:AddLine("Materialien je Herstellung (Bestand/benötigt):", 0.31, 0.76, 0.97)
          for _, z in ipairs(m) do
            if z.genug then tooltip:AddLine(z.text, 0.4, 0.9, 0.4) else tooltip:AddLine(z.text, 1, 0.45, 0.45) end
          end
          tooltip:Show()
        end
      end
      -- Gebundene Gegenstände (seelengebunden, beim Aufheben gebunden, Quest)
      -- kann niemand anderes bekommen: keine "Könnte brauchen"-Zeilen
      if W.IstGebunden(T.AngezeigteZeilen(tooltip)) then VergleichAus() return end
      local liste, ziel = T.Kandidaten(info)
      if #liste == 0 then VergleichAus() return end
      local grenze = time() - einst.altWarnungStunden * 3600
      for i, k in ipairs(liste) do
        if i > einst.maxZeilen then
          tooltip:AddLine(("… und %d weitere (/ltm hinweis zeigt alle)"):format(#liste - einst.maxZeilen), 0.6, 0.6, 0.6)
          break
        end
        local getragen = k.getragen and W.LinkName(k.getragen.link) or "nichts in diesem Slot"
        local alt = ""
        if (k.eintrag.c.aktualisiert or 0) < grenze then
          alt = " |cff999999(Stand " .. W.Alter(k.eintrag.c.aktualisiert) .. ")|r"
        end
        tooltip:AddLine(("Könnte brauchen: %s, trägt aktuell %s |cff999999(%s)|r%s"):format(
          W.Bezeichnung(k.eintrag), getragen, W.VergleichText(ziel, k.getragen), alt), 0.31, 0.76, 0.97, true)
      end
      tooltip:Show()
      ZeigeVergleich(tooltip, liste)
    end

    local function Verarbeite(tooltip)
      -- nur der normale und der Link-Tooltip; nie unsere eigenen Vergleichs-
      -- oder Blizzards Shopping-Tooltips (sonst blenden sie sich gegenseitig aus)
      if not (tooltip and tooltip.GetItem) or (tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip) then return end
      local ok, _, link = pcall(tooltip.GetItem, tooltip)
      if not ok or ns.IstGeheim(link) then return end
      pcall(Ergaenze, tooltip, link)
      -- Zeilenzahl nach unserer Ergänzung merken (auch nach einem Fehler, sonst
      -- kämen die Zeilen bei jedem Aufruf ein weiteres Mal dazu)
      if tooltip.leuchtturmFertig == link then tooltip.leuchtturmZeilen = tooltip:NumLines() end
    end

    -- Moderne Tooltip-API (Mainline) oder klassischer Hook
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
      TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, Verarbeite)
      for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
        if tt then tt:HookScript("OnTooltipCleared", function(self) self.leuchtturmFertig = nil end) end
      end
    else
      for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
        if tt then
          tt:HookScript("OnTooltipSetItem", Verarbeite)
          tt:HookScript("OnTooltipCleared", function(self) self.leuchtturmFertig = nil end)
        end
      end
    end
    GameTooltip:HookScript("OnHide", VergleichAus)
    -- GameTooltip zeigt etwas anderes (Einheit, Zauber): unsere weg
    GameTooltip:HookScript("OnTooltipCleared", VergleichAus)
  end,
})
