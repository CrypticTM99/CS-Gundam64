-- Gundam moveset controller + thruster flight
-- Open: L Trigger (color editor closed)  OR  /moveset
-- Flight: Hold A while airborne → enter (jump + flip + hover) then free thruster flight

_G.GUNDAM = _G.GUNDAM or {}
local G = _G.GUNDAM

G.MOVESET_STANDARD = 1
G.MOVESET_HEAVY    = 2
G.MOVESET_MOBILE   = 3
G.MOVESET_ACE      = 4

G.currentMoveset = G.currentMoveset or G.MOVESET_STANDARD
G.menuOpen = false
G.menuAlpha = 0
G.menuCursor = 1
G.aimActive = false
G.lastTagKey = nil
G.tagCooldown = 0
G.colorMenuOpen = G.colorMenuOpen or false

-- Flight state
G.flightMode = false
G.flightEnterTimer = 0   -- >0 = playing jump/flip/hover intro
G.flightHoverTimer = 0

local FADE_SPEED = 20
local AIM_RANGE = 2200

-- Flight tuning (PS2-era mobile-suit feel)
local FLIGHT_ENTER_FRAMES = 48      -- ~1.6 s intro
local FLIGHT_MAX_SPEED    = 48
local FLIGHT_ACCEL        = 2.4
local FLIGHT_DRAG         = 0.92
local FLIGHT_VERT_ACCEL   = 1.8
local FLIGHT_HOVER_DAMP   = 0.78
local FLIGHT_TURN_RATE    = 0x600

local MOVESETS = {
    { id = G.MOVESET_STANDARD, name = "STANDARD PILOT",  desc = "Stock thruster response. Clean jumps." },
    { id = G.MOVESET_HEAVY,    name = "HEAVY FRAME",     desc = "Extra thrust. Higher apex, slower fall." },
    { id = G.MOVESET_MOBILE,   name = "MOBILE SUIT AIM", desc = "3rd-person combat cam + target reticle." },
    { id = G.MOVESET_ACE,      name = "ACE PILOT",       desc = "Aggressive boost jumps. Extra triple lift." },
}

local function current_ct()
    if _G.charSelect == nil or _G.charSelect.character_get_current_number == nil then return nil end
    local ok, ct = pcall(_G.charSelect.character_get_current_number, 0)
    if ok and ct ~= nil then return ct end
    ok, ct = pcall(_G.charSelect.character_get_current_number)
    if ok then return ct end
    return nil
end

local function is_gundam(m)
    if m == nil or m.playerIndex ~= 0 then return false end
    local ct = current_ct()
    if ct ~= nil then
        if G.CT_FIN ~= nil and ct == G.CT_FIN then return true end
        if G.CT_AXES ~= nil and ct == G.CT_AXES then return true end
    end
    return false
end

local function open_menu(m)
    if G.colorMenuOpen then return end
    G.menuOpen = true
    G.menuCursor = 1
    for i = 1, #MOVESETS do
        if MOVESETS[i].id == G.currentMoveset then G.menuCursor = i break end
    end
    if m ~= nil and m.marioObj ~= nil then
        play_sound(SOUND_MENU_PAUSE, m.marioObj.header.gfx.cameraToObject)
    end
end

local function close_menu(m)
    G.menuOpen = false
    if m ~= nil and m.marioObj ~= nil then
        play_sound(SOUND_MENU_PAUSE_2, m.marioObj.header.gfx.cameraToObject)
    end
end

local function apply_moveset(index, m)
    local entry = MOVESETS[index]
    if entry == nil then return end
    G.currentMoveset = entry.id
    G.menuCursor = index
    if G.currentMoveset ~= G.MOVESET_MOBILE then
        G.aimActive = false
        if m ~= nil and m.area ~= nil and m.area.camera ~= nil then
            soft_reset_camera(m.area.camera)
        end
        if camera_config_enable_free_cam ~= nil then
            camera_config_enable_free_cam(false)
        end
    end
    if m ~= nil and m.marioObj ~= nil then
        play_sound(SOUND_MENU_STAR_SOUND, m.marioObj.header.gfx.cameraToObject)
    end
    djui_chat_message_create("Moveset: " .. entry.name)
end

local function on_jump_start(m, action)
    if G.flightMode then return end
    if G.currentMoveset == G.MOVESET_HEAVY then
        if action == ACT_JUMP or action == ACT_DOUBLE_JUMP or action == ACT_TRIPLE_JUMP then
            m.vel.y = m.vel.y * 1.18
        elseif action == ACT_LONG_JUMP then
            m.vel.y = m.vel.y * 1.10
            m.forwardVel = m.forwardVel * 0.92
        end
    elseif G.currentMoveset == G.MOVESET_ACE then
        if action == ACT_DOUBLE_JUMP then
            m.vel.y = m.vel.y * 1.22
        elseif action == ACT_TRIPLE_JUMP then
            m.vel.y = m.vel.y * 1.35
            m.forwardVel = m.forwardVel + 8
        elseif action == ACT_JUMP then
            m.vel.y = m.vel.y * 1.08
        end
    elseif G.currentMoveset == G.MOVESET_MOBILE then
        if action == ACT_JUMP or action == ACT_DOUBLE_JUMP then
            m.vel.y = m.vel.y * 1.05
        end
    end
end

local function boost_air(m)
    if G.flightMode then return end
    if (m.action & ACT_FLAG_AIR) == 0 then return end
    if G.currentMoveset == G.MOVESET_HEAVY then
        if m.vel.y < 0 then m.vel.y = m.vel.y * 0.96 end
    elseif G.currentMoveset == G.MOVESET_ACE then
        if m.intendedMag > 8 then
            local diff = m.intendedYaw - m.faceAngle.y
            if diff > 32767 then diff = diff - 65536 end
            if diff < -32768 then diff = diff + 65536 end
            local step = 0x400
            if diff > step then diff = step end
            if diff < -step then diff = -step end
            m.faceAngle.y = m.faceAngle.y + diff
        end
    end
end

local function style_jump_anim(m)
    if G.flightMode then return end
    if G.currentMoveset == G.MOVESET_STANDARD then return end
    if m.action == ACT_JUMP and G.currentMoveset == G.MOVESET_HEAVY then
        set_mario_animation(m, MARIO_ANIM_DOUBLE_JUMP_RISE)
    elseif m.action == ACT_DOUBLE_JUMP and G.currentMoveset == G.MOVESET_ACE then
        set_mario_animation(m, MARIO_ANIM_TRIPLE_JUMP)
    elseif m.action == ACT_TRIPLE_JUMP and G.currentMoveset == G.MOVESET_ACE then
        set_mario_animation(m, MARIO_ANIM_TWIRL)
    end
end

local function is_hostile_obj(o)
    if o == nil or o.oInteractType == nil then return false end
    local t = o.oInteractType
    if (t & INTERACT_DAMAGE) ~= 0 then return true end
    if (t & INTERACT_KOOPA) ~= 0 then return true end
    if (t & INTERACT_BULLY) ~= 0 then return true end
    if (t & INTERACT_MR_BLIZZARD) ~= 0 then return true end
    if (t & INTERACT_HIT_FROM_BELOW) ~= 0 then return true end
    if (t & INTERACT_BOUNCE_TOP) ~= 0 then return true end
    if (t & INTERACT_BOUNCE_TOP2) ~= 0 then return true end
    return false
end

local function find_aim_target(m)
    local best, bestScore = nil, 999
    local fx, fz = sins(m.faceAngle.y), coss(m.faceAngle.y)
    local function scan(listId)
        local o = obj_get_first(listId)
        while o ~= nil do
            if is_hostile_obj(o) then
                local dx = o.oPosX - m.pos.x
                local dy = o.oPosY - (m.pos.y + 80)
                local dz = o.oPosZ - m.pos.z
                local dist = math.sqrt(dx*dx + dy*dy + dz*dz)
                if dist > 80 and dist < AIM_RANGE then
                    local inv = 1.0 / dist
                    local dot = (dx*inv)*fx + (dz*inv)*fz
                    if dot > 0.92 then
                        local score = (1.0 - dot) + (dist / AIM_RANGE) * 0.15
                        if score < bestScore then bestScore = score best = o end
                    end
                end
            end
            o = obj_get_next(o)
        end
    end
    scan(OBJ_LIST_GENACTOR)
    scan(OBJ_LIST_DESTRUCTIVE)
    scan(OBJ_LIST_PUSHABLE)
    return best
end

local function update_aim(m)
    if G.currentMoveset ~= G.MOVESET_MOBILE or G.flightMode then
        if G.aimActive then
            G.aimActive = false
            if m.area ~= nil and m.area.camera ~= nil then soft_reset_camera(m.area.camera) end
            if camera_config_enable_free_cam ~= nil then camera_config_enable_free_cam(false) end
        end
        return nil
    end
    if not G.aimActive then
        G.aimActive = true
        if m.area ~= nil and m.area.camera ~= nil then
            set_camera_mode(m.area.camera, CAMERA_MODE_FREE_ROAM, 1)
        end
        if camera_config_enable_free_cam ~= nil then camera_config_enable_free_cam(true) end
    end
    if m.area ~= nil and m.area.camera ~= nil and m.area.camera.mode ~= CAMERA_MODE_FREE_ROAM then
        set_camera_mode(m.area.camera, CAMERA_MODE_FREE_ROAM, 1)
    end
    local target = find_aim_target(m)
    if G.tagCooldown > 0 then G.tagCooldown = G.tagCooldown - 1 end
    if target ~= nil then
        local key = math.floor(target.oPosX) .. ":" .. math.floor(target.oPosZ)
        if G.lastTagKey ~= key and G.tagCooldown == 0 then
            G.lastTagKey = key
            G.tagCooldown = 45
            djui_chat_message_create("ENM_TAGGED")
        end
        return target
    end
    G.lastTagKey = nil
    return nil
end

--------------------------------------------------
-- Thruster flight
--------------------------------------------------

local function exit_flight(m)
    G.flightMode = false
    G.flightEnterTimer = 0
    G.flightHoverTimer = 0
    if m ~= nil then
        if (m.action & ACT_FLAG_AIR) ~= 0 then
            set_mario_action(m, ACT_FREEFALL, 0)
        end
    end
end

local function enter_flight(m)
    G.flightMode = true
    G.flightEnterTimer = FLIGHT_ENTER_FRAMES
    G.flightHoverTimer = 0
    -- initial boost upward so the "jump" part of the anim reads clearly
    m.vel.y = math.max(m.vel.y, 32)
    m.forwardVel = m.forwardVel * 0.35
    m.vel.x = m.vel.x * 0.35
    m.vel.z = m.vel.z * 0.35
    set_mario_action(m, ACT_FREEFALL, 0)
    if m.marioObj ~= nil then
        play_sound(SOUND_MARIO_YAHOO, m.marioObj.header.gfx.cameraToObject)
        play_character_sound(m, CHAR_SOUND_YAH_WAH_HOO)
    end
end

local function update_flight_enter_anim(m)
    local t = G.flightEnterTimer
    -- Phase 1 (48→32): strong rise + start flip (spin + twirl)
    if t > 32 then
        set_mario_animation(m, MARIO_ANIM_TWIRL)
        m.faceAngle.y = m.faceAngle.y + 0x1200   -- visible flip spin
        m.vel.y = m.vel.y * 0.96 + 1.4
        m.forwardVel = m.forwardVel * 0.88
    -- Phase 2 (32→16): continue flip, start damping into hover
    elseif t > 16 then
        set_mario_animation(m, MARIO_ANIM_TWIRL)
        m.faceAngle.y = m.faceAngle.y + 0x0C00
        m.vel.y = m.vel.y * 0.82
        m.forwardVel = m.forwardVel * 0.85
        if math.abs(m.vel.y) < 4 then m.vel.y = m.vel.y * 0.6 end
    -- Phase 3 (16→0): settle into hover pose
    else
        set_mario_animation(m, MARIO_ANIM_DOUBLE_JUMP_FALL)
        m.vel.y = m.vel.y * FLIGHT_HOVER_DAMP
        m.forwardVel = m.forwardVel * 0.8
        if math.abs(m.vel.y) < 2.5 then m.vel.y = 0 end
        if math.abs(m.forwardVel) < 3 then m.forwardVel = 0 end
    end
    -- Keep velocity vector consistent during the intro
    m.vel.x = sins(m.faceAngle.y) * m.forwardVel
    m.vel.z = coss(m.faceAngle.y) * m.forwardVel
end

local function update_flight_controls(m)
    -- Keep an air action so the engine treats us as airborne
    if (m.action & ACT_FLAG_AIR) == 0 then
        set_mario_action(m, ACT_FREEFALL, 0)
    end

    local stickX = m.controller.stickX
    local stickY = m.controller.stickY
    local stickMag = m.controller.stickMag
    if stickMag > 64 then stickMag = 64 end

    -- Vertical thrust from stick Y (PS2-style: push up = climb, down = descend)
    local vertTarget = 0
    if stickY > 12 then
        vertTarget = (stickY / 64) * 28
    elseif stickY < -12 then
        vertTarget = (stickY / 64) * 32
    end
    m.vel.y = m.vel.y * 0.88 + vertTarget * 0.18
    -- slight natural buoyancy so pure hover feels floaty
    if math.abs(stickY) < 10 then
        m.vel.y = m.vel.y * FLIGHT_HOVER_DAMP
        if math.abs(m.vel.y) < 1.8 then m.vel.y = 0 end
    end

    -- Horizontal thrust along intended direction
    if stickMag > 8 then
        local targetSpeed = (stickMag / 64) * FLIGHT_MAX_SPEED
        -- turn toward stick
        local diff = m.intendedYaw - m.faceAngle.y
        if diff > 32767 then diff = diff - 65536 end
        if diff < -32768 then diff = diff + 65536 end
        local step = FLIGHT_TURN_RATE
        if diff > step then diff = step end
        if diff < -step then diff = -step end
        m.faceAngle.y = m.faceAngle.y + diff
        m.intendedYaw = m.faceAngle.y

        -- accelerate forward
        if m.forwardVel < targetSpeed then
            m.forwardVel = m.forwardVel + FLIGHT_ACCEL
            if m.forwardVel > targetSpeed then m.forwardVel = targetSpeed end
        else
            m.forwardVel = m.forwardVel * FLIGHT_DRAG
        end
    else
        -- stick neutral → strong drag → hover in place
        m.forwardVel = m.forwardVel * 0.86
        if math.abs(m.forwardVel) < 2.5 then m.forwardVel = 0 end
        m.vel.x = m.vel.x * 0.9
        m.vel.z = m.vel.z * 0.9
    end

    -- Apply forward vector so physics actually moves us
    m.vel.x = sins(m.faceAngle.y) * m.forwardVel
    m.vel.z = coss(m.faceAngle.y) * m.forwardVel

    -- Visual: steady thruster pose after intro
    set_mario_animation(m, MARIO_ANIM_DOUBLE_JUMP_FALL)
    -- small continuous bob so it never looks frozen
    G.flightHoverTimer = (G.flightHoverTimer or 0) + 1
    if (G.flightHoverTimer % 20) < 10 then
        if m.marioObj ~= nil and m.marioObj.header ~= nil and m.marioObj.header.gfx ~= nil then
            m.marioObj.header.gfx.pos.y = m.marioObj.header.gfx.pos.y + 0.4
        end
    end
end

local function update_flight(m)
    if not G.flightMode then return end

    -- Exit conditions
    local aDown = (m.controller.buttonDown & A_BUTTON) ~= 0
    local nearGround = (m.pos.y <= m.floorHeight + 12) and (m.vel.y <= 2)
    if not aDown or nearGround then
        exit_flight(m)
        return
    end

    -- Keep a clean air action so the engine treats us as airborne
    if m.action ~= ACT_FREEFALL and m.action ~= ACT_TWIRL then
        set_mario_action(m, ACT_FREEFALL, 0)
    end

    if G.flightEnterTimer > 0 then
        G.flightEnterTimer = G.flightEnterTimer - 1
        update_flight_enter_anim(m)
    else
        update_flight_controls(m)
    end
end

--------------------------------------------------
-- Main update
--------------------------------------------------

local function moveset_mario_update(m)
    if m.playerIndex ~= 0 then return end

    if G.menuOpen then
        if G.menuAlpha < 255 then G.menuAlpha = math.min(255, G.menuAlpha + FADE_SPEED) end
    else
        if G.menuAlpha > 0 then G.menuAlpha = math.max(0, G.menuAlpha - FADE_SPEED) end
    end

    if not is_gundam(m) then
        if G.menuOpen then G.menuOpen = false end
        if G.flightMode then exit_flight(m) end
        if G.aimActive then
            G.aimActive = false
            if m.area ~= nil and m.area.camera ~= nil then soft_reset_camera(m.area.camera) end
        end
        return
    end

    -- L Trigger opens moveset menu (only when color editor is closed)
    if (m.controller.buttonPressed & L_TRIG) ~= 0 then
        if not G.colorMenuOpen then
            if G.menuOpen then close_menu(m) else open_menu(m) end
        end
    end

    if G.menuOpen then
        m.controller.stickX = 0
        m.controller.stickY = 0
        m.controller.stickMag = 0
        m.intendedMag = 0
        m.forwardVel = 0
        if (m.action & ACT_FLAG_AIR) == 0 then
            if m.action ~= ACT_IDLE and m.action ~= ACT_PANTING then
                set_mario_action(m, ACT_IDLE, 0)
            end
        end
        if (m.controller.buttonPressed & U_JPAD) ~= 0 then
            G.menuCursor = G.menuCursor - 1
            if G.menuCursor < 1 then G.menuCursor = #MOVESETS end
            play_sound(SOUND_MENU_CHANGE_SELECT, m.marioObj.header.gfx.cameraToObject)
        elseif (m.controller.buttonPressed & D_JPAD) ~= 0 then
            G.menuCursor = G.menuCursor + 1
            if G.menuCursor > #MOVESETS then G.menuCursor = 1 end
            play_sound(SOUND_MENU_CHANGE_SELECT, m.marioObj.header.gfx.cameraToObject)
        end
        if (m.controller.buttonPressed & A_BUTTON) ~= 0 then
            apply_moveset(G.menuCursor, m)
            close_menu(m)
        elseif (m.controller.buttonPressed & B_BUTTON) ~= 0 or (m.controller.buttonPressed & START_BUTTON) ~= 0 then
            close_menu(m)
        end
        return
    end

    -- Flight entry / update (highest priority after menus)
    local inAir = (m.action & ACT_FLAG_AIR) ~= 0
    local aDown = (m.controller.buttonDown & A_BUTTON) ~= 0
    if G.flightMode then
        update_flight(m)
    elseif inAir and aDown and not G.colorMenuOpen then
        enter_flight(m)
        update_flight(m)
    end

    -- Normal moveset helpers only when not flying
    if not G.flightMode then
        boost_air(m)
        style_jump_anim(m)
        update_aim(m)
    end
end

local function moveset_on_set_action(m)
    if m.playerIndex ~= 0 then return end
    if not is_gundam(m) then return end
    if G.flightMode then return end   -- flight owns the action
    local a = m.action
    if a == ACT_JUMP or a == ACT_DOUBLE_JUMP or a == ACT_TRIPLE_JUMP
        or a == ACT_LONG_JUMP or a == ACT_SIDE_FLIP or a == ACT_WALL_KICK_AIR then
        on_jump_start(m, a)
    end
end

local function rect(x, y, w, h, r, g, b, a)
    if a <= 0 or w <= 0 or h <= 0 then return end
    djui_hud_set_color(r, g, b, a)
    djui_hud_render_rect(x, y, w, h)
end

local function draw_crosshair(cx, cy, size, r, g, b, a)
    local gap, thick, arm = 6, 2, size
    rect(cx - arm, cy - thick / 2, arm - gap, thick, r, g, b, a)
    rect(cx + gap, cy - thick / 2, arm - gap, thick, r, g, b, a)
    rect(cx - thick / 2, cy - arm, thick, arm - gap, r, g, b, a)
    rect(cx - thick / 2, cy + gap, thick, arm - gap, r, g, b, a)
    local bsz, bo = 10, size + 4
    rect(cx - bo, cy - bo, bsz, 2, r, g, b, a)
    rect(cx - bo, cy - bo, 2, bsz, r, g, b, a)
    rect(cx + bo - bsz, cy - bo, bsz, 2, r, g, b, a)
    rect(cx + bo - 2, cy - bo, 2, bsz, r, g, b, a)
    rect(cx - bo, cy + bo - 2, bsz, 2, r, g, b, a)
    rect(cx - bo, cy + bo - bsz, 2, bsz, r, g, b, a)
    rect(cx + bo - bsz, cy + bo - 2, bsz, 2, r, g, b, a)
    rect(cx + bo - 2, cy + bo - bsz, 2, bsz, r, g, b, a)
    rect(cx - 1, cy - 1, 3, 3, r, g, b, a)
end

local function moveset_hud_render()
    djui_hud_set_resolution(RESOLUTION_DJUI)
    local m = gMarioStates[0]
    if m == nil then return end

    local sw = djui_hud_get_screen_width()
    local sh = djui_hud_get_screen_height()

    local fPrint = _G.GUNDAM.font_print
    local fMeasure = _G.GUNDAM.font_measure
    local fTitle = _G.GUNDAM.font_sd
    local fSub = _G.GUNDAM.font_robot

    -- Flight indicator
    if G.flightMode and is_gundam(m) then
        local label = (G.flightEnterTimer > 0) and "THRUSTER IGNITION" or "THRUSTER FLIGHT"
        local scale = 0.55
        if fPrint and fSub and fMeasure then
            local lw = fMeasure(fSub, label, scale)
            fPrint(fSub, label, (sw - lw) * 0.5, 28, scale, 120, 220, 255, 230)
        else
            djui_hud_set_font(FONT_NORMAL)
            djui_hud_set_color(120, 220, 255, 230)
            djui_hud_print_text(label, sw * 0.5 - 80, 28, 0.5)
        end
        -- small thrust bar
        local barW = 120
        local fill = math.min(1, math.abs(m.forwardVel) / FLIGHT_MAX_SPEED)
        rect(sw * 0.5 - barW * 0.5, 52, barW, 6, 20, 30, 40, 180)
        rect(sw * 0.5 - barW * 0.5, 52, barW * fill, 6, 80, 200, 255, 220)
    end

    if is_gundam(m) and G.currentMoveset == G.MOVESET_MOBILE and G.menuAlpha < 180 and not G.flightMode then
        local cx, cy = sw * 0.5, sh * 0.5
        local target = find_aim_target(m)
        if target ~= nil then
            draw_crosshair(cx, cy, 24, 255, 40, 40, 240)
            if fPrint and fSub then
                local lw = fMeasure(fSub, "LOCK", 0.55)
                fPrint(fSub, "LOCK", cx - lw * 0.5, cy + 30, 0.55, 255, 70, 70, 230)
            end
        else
            draw_crosshair(cx, cy, 22, 160, 210, 255, 200)
        end
    end

    if G.menuAlpha <= 0 then return end
    local a = math.floor(G.menuAlpha)

    -- full screen black
    rect(0, 0, sw, sh, 0, 0, 0, a)

    if fPrint == nil or fTitle == nil or fSub == nil then
        djui_hud_set_font(FONT_NORMAL)
        djui_hud_set_color(255, 255, 255, a)
        djui_hud_print_text("GUNDAM MOVESET", 40, 40, 0.7)
        return
    end

    -- Title: SD Dystopian
    local title = "GUNDAM MOVESET"
    local titleScale = 0.85
    local tw = fMeasure(fTitle, title, titleScale)
    fPrint(fTitle, title, (sw - tw) * 0.5, sh * 0.12, titleScale, 255, 255, 255, a)

    -- Hint: Robot Renegades
    local hint = "UP / DOWN  select     A  confirm     B  cancel"
    local hintScale = 0.50
    local hw = fMeasure(fSub, hint, hintScale)
    fPrint(fSub, hint, (sw - hw) * 0.5, sh * 0.12 + 48, hintScale, 180, 180, 180, a)

    local baseY = sh * 0.30
    local lineH = 52
    for i = 1, #MOVESETS do
        local e = MOVESETS[i]
        local selected = (i == G.menuCursor)
        local active = (e.id == G.currentMoveset)
        local label = e.name
        if active then label = label .. "  [ACTIVE]" end
        if selected then label = ">  " .. label .. "  <" else label = "   " .. label end

        local scale = 0.62
        local lw = fMeasure(fTitle, label, scale)
        local y = baseY + (i - 1) * lineH
        local tr, tg, tb = 140, 140, 140
        if selected then tr, tg, tb = 255, 255, 255
        elseif active then tr, tg, tb = 200, 200, 200 end
        fPrint(fTitle, label, (sw - lw) * 0.5, y, scale, tr, tg, tb, a)

        local dscale = 0.48
        local dw = fMeasure(fSub, e.desc, dscale)
        local dr, dg, db = 90, 90, 90
        if selected then dr, dg, db = 200, 200, 200 end
        fPrint(fSub, e.desc, (sw - dw) * 0.5, y + 26, dscale, dr, dg, db, a)
    end

    local cur = MOVESETS[G.menuCursor]
    if cur ~= nil then
        local foot = "SELECTED: " .. cur.name
        local fscale = 0.52
        local fw = fMeasure(fSub, foot, fscale)
        fPrint(fSub, foot, (sw - fw) * 0.5, sh * 0.88, fscale, 255, 255, 255, a)
    end
end

local function on_moveset_cmd(msg)
    local m = gMarioStates[0]
    if m == nil then return true end
    if not is_gundam(m) then
        djui_chat_message_create("Switch to Zaku Fin / Zaku Axes first.")
        return true
    end
    if G.menuOpen then close_menu(m) else open_menu(m) end
    return true
end

hook_chat_command("moveset", "open Gundam moveset menu", on_moveset_cmd)
hook_chat_command("gmoveset", "open Gundam moveset menu", on_moveset_cmd)
hook_event(HOOK_MARIO_UPDATE, moveset_mario_update)
hook_event(HOOK_ON_SET_MARIO_ACTION, moveset_on_set_action)
hook_event(HOOK_ON_HUD_RENDER, moveset_hud_render)
