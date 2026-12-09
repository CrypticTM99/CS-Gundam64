-- name: [wip] gundamflightpack
-- description: Zaku Fin + Zaku Axes.\nD-Pad Left: Color Editor\nL Trigger or /moveset: Moveset Menu\nHold A in air: Thruster Flight (jump+flip+hover)\n\nBy CrypticTM\nRequires Character Select

if not _G.charSelectExists then
    djui_popup_create("[wip] gundamtestpack needs Character Select enabled.", 4)
    return
end

_G.GUNDAM = _G.GUNDAM or {}

local E_MODEL_FIN  = smlua_model_util_get_id("zaku64fin_geo")
local E_MODEL_AXES = smlua_model_util_get_id("zaku64axes_geo")
_G.GUNDAM.MODEL_FIN = E_MODEL_FIN
_G.GUNDAM.MODEL_AXES = E_MODEL_AXES

local PART_LIST = { SHIRT, PANTS, CAP, SHOES, HAIR, EMBLEM }
local PART_NAMES = {
    [SHIRT] = "Body", [PANTS] = "Visor+Hands", [CAP] = "Waist",
    [SHOES] = "Eye", [HAIR] = "Antenna", [EMBLEM] = "NULL",
}
local ALL_PARTS = { SHIRT, PANTS, CAP, SKIN, GLOVES, SHOES, HAIR, EMBLEM }

local STANDARD = {
    [SHIRT] = {231,53,52}, [PANTS] = {55,44,44}, [CAP] = {115,8,17},
    [SKIN] = {254,193,121}, [GLOVES] = {255,255,255}, [SHOES] = {142,92,135},
    [HAIR] = {115,83,0}, [EMBLEM] = {255,222,0},
}

local function clone_palette(src)
    local t = {}
    for part, c in pairs(src) do t[part] = { c[1], c[2], c[3] } end
    return t
end

local function to_hex(c)
    return string.format("%02X%02X%02X", c[1], c[2], c[3])
end

local function palette_to_hex(src)
    local t = {}
    for part, c in pairs(src) do t[part] = to_hex(c) end
    return t
end

local PRESETS = {
    { name = "Standard", colors = clone_palette(STANDARD) },
    { name = "Char Custom", colors = {
        [SHIRT]={200,40,40}, [PANTS]={40,30,30}, [CAP]={160,30,30}, [SKIN]={254,193,121},
        [GLOVES]={220,220,220}, [SHOES]={180,60,100}, [HAIR]={200,160,40}, [EMBLEM]={255,200,40},
    }},
    { name = "Zeon Green", colors = {
        [SHIRT]={46,90,28}, [PANTS]={26,58,18}, [CAP]={58,122,42}, [SKIN]={254,193,121},
        [GLOVES]={192,192,192}, [SHOES]={40,80,40}, [HAIR]={180,160,40}, [EMBLEM]={255,32,32},
    }},
    { name = "Desert", colors = {
        [SHIRT]={180,140,70}, [PANTS]={90,70,40}, [CAP]={140,100,50}, [SKIN]={254,193,121},
        [GLOVES]={220,200,160}, [SHOES]={100,70,40}, [HAIR]={160,120,40}, [EMBLEM]={255,200,60},
    }},
    { name = "Black Tri", colors = {
        [SHIRT]={30,30,32}, [PANTS]={18,18,20}, [CAP]={50,50,55}, [SKIN]={254,193,121},
        [GLOVES]={200,200,210}, [SHOES]={40,40,45}, [HAIR]={80,70,40}, [EMBLEM]={255,40,40},
    }},
}

local CT_FIN, CT_AXES = nil, nil
local menuOpen, menuAlpha, cursor, channel = false, 0, 1, 0
local holdTimer, presetIndex, editorDirty = 0, 1, false
local work = clone_palette(STANDARD)
local FADE_SPEED = 18

local function current_ct()
    if _G.charSelect == nil or _G.charSelect.character_get_current_number == nil then return nil end
    return _G.charSelect.character_get_current_number(0)
end

local function is_pack_char()
    local ct = current_ct()
    if ct == nil then return false end
    return ct == CT_FIN or ct == CT_AXES
end

local function apply_work(np)
    for i = 1, #ALL_PARTS do
        local p = ALL_PARTS[i]
        local c = work[p]
        if c ~= nil then
            network_player_set_override_palette_color(np, p, { r = c[1], g = c[2], b = c[3] })
        end
    end
end

local function sync_work_from_np(np)
    for i = 1, #ALL_PARTS do
        local p = ALL_PARTS[i]
        local c = network_player_get_override_palette_color(np, p)
        if c ~= nil then
            work[p] = { c.r, c.g, c.b }
        end
    end
end

local function palette_matches_work(np)
    for i = 1, #ALL_PARTS do
        local p = ALL_PARTS[i]
        local c = network_player_get_override_palette_color(np, p)
        local w = work[p]
        if c == nil or w == nil then return false end
        if c.r ~= w[1] or c.g ~= w[2] or c.b ~= w[3] then return false end
    end
    return true
end

local function load_preset(index)
    local preset = PRESETS[index]
    if preset == nil then return end
    work = clone_palette(preset.colors)
    presetIndex = index
    editorDirty = true
end

local function force_idle(m)
    m.forwardVel = 0
    m.vel.x = 0
    m.vel.z = 0
    if m.action ~= ACT_IDLE and m.action ~= ACT_PANTING and m.pos.y == m.floorHeight then
        set_mario_action(m, ACT_IDLE, 0)
    end
end

local function on_mario_update(m)
    if m.playerIndex ~= 0 then return end
    if not is_pack_char() then
        menuOpen = false
        _G.GUNDAM.colorMenuOpen = false
        editorDirty = false
        return
    end

    local np = gNetworkPlayers[0]
    if np == nil then return end

    if not menuOpen then
        if editorDirty then
            if not palette_matches_work(np) then
                editorDirty = false
                sync_work_from_np(np)
            else
                apply_work(np)
            end
        else
            sync_work_from_np(np)
        end
    else
        apply_work(np)
    end

    if menuOpen then
        if menuAlpha < 255 then menuAlpha = math.min(255, menuAlpha + FADE_SPEED) end
    else
        if menuAlpha > 0 then menuAlpha = math.max(0, menuAlpha - FADE_SPEED) end
    end

    if (m.controller.buttonPressed & L_JPAD) ~= 0 then
        menuOpen = not menuOpen
        _G.GUNDAM.colorMenuOpen = menuOpen
        if menuOpen then
            sync_work_from_np(np)
            play_sound(SOUND_MENU_CLICK_FILE_SELECT, m.marioObj.header.gfx.cameraToObject)
        else
            play_sound(SOUND_MENU_HAND_DISAPPEAR, m.marioObj.header.gfx.cameraToObject)
        end
    end

    if not menuOpen then
        holdTimer = 0
        return
    end

    force_idle(m)

    local part = PART_LIST[cursor]
    local c = work[part]

    if (m.controller.buttonPressed & U_JPAD) ~= 0 then
        cursor = cursor - 1
        if cursor < 1 then cursor = #PART_LIST end
        play_sound(SOUND_MENU_CHANGE_SELECT, m.marioObj.header.gfx.cameraToObject)
    elseif (m.controller.buttonPressed & D_JPAD) ~= 0 then
        cursor = cursor + 1
        if cursor > #PART_LIST then cursor = 1 end
        play_sound(SOUND_MENU_CHANGE_SELECT, m.marioObj.header.gfx.cameraToObject)
    end

    if (m.controller.buttonPressed & R_JPAD) ~= 0 then
        channel = (channel + 1) % 3
        play_sound(SOUND_MENU_CHANGE_SELECT, m.marioObj.header.gfx.cameraToObject)
    end

    local held = (m.controller.buttonDown & L_JPAD) == 0
    local up = (m.controller.buttonDown & U_CBUTTONS) ~= 0
    local down = (m.controller.buttonDown & D_CBUTTONS) ~= 0
    if up or down then
        holdTimer = holdTimer + 1
        local step = 1
        if holdTimer > 20 then step = 4 end
        if holdTimer > 45 then step = 8 end
        if up then
            c[channel + 1] = math.min(255, c[channel + 1] + step)
        else
            c[channel + 1] = math.max(0, c[channel + 1] - step)
        end
        editorDirty = true
    else
        holdTimer = 0
    end

    if (m.controller.buttonPressed & L_TRIG) ~= 0 then
        presetIndex = presetIndex + 1
        if presetIndex > #PRESETS then presetIndex = 1 end
        load_preset(presetIndex)
        play_sound(SOUND_MENU_STAR_SOUND, m.marioObj.header.gfx.cameraToObject)
    end

    if (m.controller.buttonPressed & Z_TRIG) ~= 0 then
        load_preset(1)
        play_sound(SOUND_MENU_CLICK_FILE_SELECT, m.marioObj.header.gfx.cameraToObject)
    end

    if (m.controller.buttonPressed & START_BUTTON) ~= 0 then
        menuOpen = false
        _G.GUNDAM.colorMenuOpen = false
    end
end

local function on_hud_render()
    if menuAlpha <= 0 then return end
    djui_hud_set_resolution(RESOLUTION_DJUI)
    local a = menuAlpha
    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()
    local pw = math.min(420, sw - 40)
    local ph = 280
    local px = 24
    local py = sh - ph - 24

    djui_hud_set_color(0, 0, 0, math.floor(a * 0.7))
    djui_hud_render_rect(px, py, pw, ph)
    djui_hud_set_color(120, 30, 34, a)
    djui_hud_render_rect(px, py, pw, 28)

    djui_hud_set_font(FONT_NORMAL)
    djui_hud_set_color(255, 255, 255, a)
    djui_hud_print_text("COLOR EDITOR", px + 12, py + 6, 0.5)

    local preset = PRESETS[presetIndex]
    local pname = preset and preset.name or "Standard"
    djui_hud_set_color(220, 200, 180, a)
    djui_hud_print_text("Preset: " .. pname .. "  (L cycle)", px + 12, py + 36, 0.40)

    for i = 1, #PART_LIST do
        local p = PART_LIST[i]
        local y = py + 58 + (i - 1) * 26
        local selected = (i == cursor)
        local col = work[p]
        if selected then
            djui_hud_set_color(90, 28, 32, a)
            djui_hud_render_rect(px + 8, y - 2, pw - 16, 24)
        end
        djui_hud_set_color(selected and 255 or 180, selected and 255 or 180, selected and 255 or 180, a)
        djui_hud_print_text(PART_NAMES[p], px + 14, y + 2, 0.40)
        if col ~= nil then
            djui_hud_set_color(col[1], col[2], col[3], a)
            djui_hud_render_rect(px + pw - 56, y + 2, 40, 16)
        end
    end

    local chLabel = ({"RED", "GREEN", "BLUE"})[channel + 1]
    djui_hud_set_color(200, 200, 200, a)
    djui_hud_print_text("Channel: " .. chLabel .. "  C-Up/Down adjust", px + 12, py + ph - 28, 0.38)
end

local VOICETABLE = {
    [CHAR_SOUND_YAH_WAH_HOO] = "gundamJump.ogg",
    [CHAR_SOUND_HOOHOO] = "gundamJump2.ogg",
    [CHAR_SOUND_YAHOO_WAHA_YIPPEE] = { "gundamYell.ogg", "gundamYell2.ogg" },
    [CHAR_SOUND_YAHOO] = "gundamYell2.ogg",
    [CHAR_SOUND_PUNCH_YAH] = "gundamYell2.ogg",
    [CHAR_SOUND_PUNCH_WAH] = "gundamYell.ogg",
    [CHAR_SOUND_PUNCH_HOO] = "gundamJump.ogg",
    [CHAR_SOUND_GROUND_POUND_WAH] = "gundamYell.ogg",
    [CHAR_SOUND_WAH2] = "gundamYell2.ogg",
    [CHAR_SOUND_ATTACKED] = "gundamHurt.ogg",
    [CHAR_SOUND_OOOF] = "gundamHurt.ogg",
    [CHAR_SOUND_OOOF2] = "gundamHurt.ogg",
    [CHAR_SOUND_ON_FIRE] = "gundamHurt.ogg",
    [CHAR_SOUND_WAAAOOOW] = "gundamHurt.ogg",
    [CHAR_SOUND_DOH] = "gundamHurt.ogg",
    [CHAR_SOUND_DYING] = "gundamHurt.ogg",
    [CHAR_SOUND_DROWNING] = "gundamHurt.ogg",
    [CHAR_SOUND_HAHA] = "gundamLaugh.ogg",
    [CHAR_SOUND_HAHA_2] = "gundamLaugh.ogg",
    [CHAR_SOUND_WHOA] = "gundamYell.ogg",
    [CHAR_SOUND_UH] = "gundamLaugh.ogg",
    [CHAR_SOUND_UH2] = "gundamLaugh.ogg",
    [CHAR_SOUND_UH2_2] = "gundamLaugh.ogg",
    [CHAR_SOUND_HRMM] = "gundamLaugh.ogg",
    [CHAR_SOUND_HERE_WE_GO] = "gundamStarGet.ogg",
    [CHAR_SOUND_OKEY_DOKEY] = "gundamYell2.ogg",
    [CHAR_SOUND_LETS_A_GO] = "gundamYell.ogg",
    [CHAR_SOUND_SO_LONGA_BOWSER] = "gundamYell.ogg",
    [CHAR_SOUND_IMA_TIRED] = "gundamLaugh.ogg",
    [CHAR_SOUND_YAWNING] = "gundamLaugh.ogg",
    [CHAR_SOUND_TWIRL_BOUNCE] = "gundamJump2.ogg",
}

local function add_presets(model)
    for i = 1, #PRESETS do
        local p = PRESETS[i]
        _G.charSelect.character_add_palette_preset(model, palette_to_hex(p.colors), p.name)
    end
end

local function on_mods_loaded()
    CT_FIN = _G.charSelect.character_add(
        "Zaku Fin",
        { "Zaku with fin.", "D-Pad Left: colors  |  L /moveset: moveset", "Hold A in air: Thruster Flight" },
        "CrypticTM", "E73534", E_MODEL_FIN, CT_MARIO
    )
    CT_AXES = _G.charSelect.character_add(
        "Zaku Axes",
        { "Zaku with axes.", "D-Pad Left: colors  |  L /moveset: moveset", "Hold A in air: Thruster Flight" },
        "CrypticTM", "E73534", E_MODEL_AXES, CT_MARIO
    )
    _G.GUNDAM.CT_FIN = CT_FIN
    _G.GUNDAM.CT_AXES = CT_AXES
    add_presets(E_MODEL_FIN)
    add_presets(E_MODEL_AXES)
    _G.charSelect.character_add_voice(E_MODEL_FIN, VOICETABLE)
    _G.charSelect.character_add_voice(E_MODEL_AXES, VOICETABLE)
    _G.charSelect.character_set_category(CT_FIN, "[wip] gundamtestpack")
    _G.charSelect.character_set_category(CT_AXES, "[wip] gundamtestpack")
    _G.charSelect.credit_add("[wip] gundamtestpack", "CrypticTM", "Model & Pack")
end

hook_event(HOOK_CHARACTER_SOUND, function(m, sound)
    if _G.charSelect.character_get_voice(m) == VOICETABLE then
        return _G.charSelect.voice.sound(m, sound)
    end
end)

hook_event(HOOK_MARIO_UPDATE, function(m)
    if _G.charSelect.character_get_voice(m) == VOICETABLE then
        return _G.charSelect.voice.snore(m)
    end
end)

hook_event(HOOK_ON_MODS_LOADED, on_mods_loaded)
hook_event(HOOK_MARIO_UPDATE, on_mario_update)
hook_event(HOOK_ON_HUD_RENDER, on_hud_render)
