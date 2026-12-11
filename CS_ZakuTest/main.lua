-- name: [CS] ZakuTest
-- description: Zaku character model for Character Select.\n\nMade by: CrypticTM\n\n\\#ff7777\\This Pack requires Character Select\nto use as a Library!
-- category: cs

local TEXT_MOD_NAME = get_active_mod().name

-- Stops mod from loading if Character Select isn't on
if not _G.charSelectExists then
    djui_popup_create("\\#ffffdc\\\n"..TEXT_MOD_NAME.."\nRequires the Character Select Mod\nto use as a Library!\n\nPlease turn on the Character Select Mod\nand Restart the Room!", 6)
    return 0
end

--- Load Models ---
local E_MODEL_ZAKU = smlua_model_util_get_id("zaku2_geo")

--- Load Textures (safe) ---
local TEX_ZAKU_LIFE_ICON = get_texture_info("zaku-icon")

local PALETTE_ZAKU = {
    [PANTS]  = "2a2a2a",
    [SHIRT]  = "4a7a3a",
    [GLOVES] = "c0c0c0",
    [SHOES]  = "1a1a1a",
    [HAIR]   = "2a2a2a",
    [SKIN]   = "8a9a7a",
    [CAP]    = "4a7a3a",
    [EMBLEM] = "ffcc00",
}

local function on_character_select_load()
    if E_MODEL_ZAKU == nil then
        djui_popup_create("\\#ff7777\\\n[CS] ZakuTest\nFailed to load model zaku2_geo!\nCheck actors/zaku2/", 4)
        return
    end

    -- Adds the custom character to the Character Select Menu
    CT_ZAKU = _G.charSelect.character_add(
        "Zaku",
        {"Demo Zaku model.", "A custom character for testing."},
        "CrypticTM",
        "4a7a3a",
        E_MODEL_ZAKU,
        CT_MARIO,
        TEX_ZAKU_LIFE_ICON,
        1
    )

    if CT_ZAKU == nil then
        djui_popup_create("\\#ff7777\\\n[CS] ZakuTest\ncharacter_add failed!", 3)
        return
    end

    _G.charSelect.character_add_palette_preset(E_MODEL_ZAKU, PALETTE_ZAKU)
    _G.charSelect.character_set_category(CT_ZAKU, TEXT_MOD_NAME)
    _G.charSelect.credit_add(TEXT_MOD_NAME, "CrypticTM", "Model & Pack")
end

hook_event(HOOK_ON_MODS_LOADED, on_character_select_load)
