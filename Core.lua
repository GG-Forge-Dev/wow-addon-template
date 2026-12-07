-- AddonTemplate - by GG Forge
-- Punto de partida de un addon del catálogo. Cambia lo marcado con "EJEMPLO"
-- por lo que haga tu addon; el resto (ventana, icono, marca, comandos) ya sigue
-- las reglas de CLAUDE.md.
--
-- Rendimiento: sin OnUpdate ni temporizadores repetitivos; la ventana se crea
-- al abrirla por primera vez; los eventos se registran después de cargar.
local ADDON, ns = ...
local L = ns.L
local Brand = ns.Brand

local PREFIX = "|cffe6b84d" .. ADDON .. "|r: "

local db
local frame -- ventana principal (se crea al abrirla por primera vez)

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg)
end
ns.Print = Print

-- En combate y en algunas instancias el cliente da valores "secretos" que un
-- addon no puede comparar ni usar como clave. Esos datos se ignoran.
local issecretvalue = _G.issecretvalue
function ns.Secret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

------------------------------------------------------------------------
-- Ventana: pequeña, sin plantillas pesadas, movible y redimensionable.
------------------------------------------------------------------------

local function SavePlace(self)
    local point, _, relPoint, x, y = self:GetPoint()
    db.pos = { point, relPoint, x, y }
    db.size = { self:GetWidth(), self:GetHeight() }
end

-- EJEMPLO: rellena la ventana con lo que toque. Solo se llama con ella abierta.
local function Refresh()
    if not frame or not frame:IsShown() then return end
    frame.body:SetText(L.HELLO)
end
ns.Refresh = Refresh

local function CreateMainFrame()
    local name = ADDON .. "Frame"
    local f = CreateFrame("Frame", name, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(db.size and db.size[1] or 240, db.size and db.size[2] or 160)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:SetResizable(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(200, 120, 480, 600)
    else
        f:SetMinResize(200, 120)
        f:SetMaxResize(480, 600)
    end
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePlace(self)
    end)
    if db.pos then
        f:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
    else
        f:SetPoint("CENTER")
    end
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(0, 0, 0, 0.8)
    f:SetBackdropBorderColor(0.6, 0.6, 0.6, 0.9)

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(Brand.MEDIA .. "Icon")
    icon:SetSize(14, 14)
    icon:SetPoint("TOPLEFT", 6, -5)

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    title:SetText(ADDON)

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", 1, 1)

    f.body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.body:SetPoint("TOPLEFT", 8, -24)
    f.body:SetPoint("BOTTOMRIGHT", -8, 28)
    f.body:SetJustifyH("LEFT")
    f.body:SetJustifyV("TOP")

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(14, 14)
    grip:SetPoint("BOTTOMLEFT", 2, 2)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:GetNormalTexture():SetTexCoord(1, 0, 0, 1) -- esquina izquierda: la derecha es para la marca
    grip:GetHighlightTexture():SetTexCoord(1, 0, 0, 1)
    grip:GetPushedTexture():SetTexCoord(1, 0, 0, 1)
    grip:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMLEFT") end)
    grip:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
        SavePlace(f)
    end)

    Brand.AddLogo(f)
    Brand.AddCredit(f)

    f:SetScript("OnShow", Refresh)
    tinsert(UISpecialFrames, name) -- se cierra con Escape
    f:Hide()
    return f
end

local function Toggle()
    frame = frame or CreateMainFrame()
    frame:SetShown(not frame:IsShown())
end
ns.Toggle = Toggle

------------------------------------------------------------------------
-- Icono del minimapa (LibDBIcon: lo recogen los addons que agrupan iconos)
------------------------------------------------------------------------

local function MinimapLibs()
    local stub = _G.LibStub
    if not stub then return nil, nil end
    return stub:GetLibrary("LibDataBroker-1.1", true), stub:GetLibrary("LibDBIcon-1.0", true)
end

local function CreateMinimapIcon()
    local ldb, dbicon = MinimapLibs()
    if not ldb or not dbicon then return end
    local launcher = ldb:NewDataObject(ADDON, {
        type = "launcher",
        text = ADDON,
        icon = Brand.MEDIA .. "Icon",
        OnClick = Toggle,
        OnTooltipShow = function(tip)
            tip:AddLine(ADDON)
            tip:AddLine(L.TIP, 0.8, 0.8, 0.8, true)
            Brand.TooltipLine(tip)
        end,
    })
    dbicon:Register(ADDON, launcher, db.minimap)
end

local function ToggleMinimapIcon()
    local _, dbicon = MinimapLibs()
    if not dbicon then return end
    db.minimap.hide = not db.minimap.hide or nil
    if db.minimap.hide then
        dbicon:Hide(ADDON)
        Print(L.MINIMAP_OFF)
    else
        dbicon:Show(ADDON)
        Print(L.MINIMAP_ON)
    end
end

------------------------------------------------------------------------
-- Eventos: solo ADDON_LOADED al principio; el resto después de cargar.
------------------------------------------------------------------------

-- EJEMPLO: los eventos que necesite el addon. Registra solo los imprescindibles.
local EVENTS = { "PLAYER_ENTERING_WORLD" }

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        Refresh()
    elseif event == "ADDON_LOADED" then
        if ... ~= ADDON then return end
        AddonTemplateDB = AddonTemplateDB or {}
        db = AddonTemplateDB
        db.minimap = db.minimap or {}
        ns.db = db
        CreateMinimapIcon()
        self:UnregisterEvent("ADDON_LOADED")
        for _, e in ipairs(EVENTS) do
            pcall(self.RegisterEvent, self, e) -- por si el cliente no tiene alguno
        end
    end
end)

SLASH_ADDONTEMPLATE1 = "/addontemplate"
SlashCmdList.ADDONTEMPLATE = function(msg)
    if not db then return end
    msg = strlower(strtrim(msg or ""))
    if msg == "minimap" then
        ToggleMinimapIcon()
    elseif msg == "?" or msg == "help" or msg == "ayuda" or msg == "ajuda" then
        Print(L.HELP)
    else
        Toggle()
    end
end
