-- Custom bitmap fonts
-- Title: SD Dystopian | Subtext: Robot Renegades

local FONT_SD = {
    tex = nil,
    texName = "font_sd_dystopian",
    lineH = 34,
    texW = 1024,
    texH = 128,
    glyphs = {
        [" "] = { x = 0, y = 0, w = 14, h = 34, adv = 14 },
        ["!"] = { x = 16, y = 0, w = 22, h = 34, adv = 22 },
        ["\""] = { x = 40, y = 0, w = 22, h = 34, adv = 22 },
        ["#"] = { x = 64, y = 0, w = 22, h = 34, adv = 22 },
        ["$"] = { x = 88, y = 0, w = 22, h = 34, adv = 22 },
        ["%"] = { x = 112, y = 0, w = 22, h = 34, adv = 22 },
        ["&"] = { x = 136, y = 0, w = 22, h = 34, adv = 22 },
        ["'"] = { x = 160, y = 0, w = 22, h = 34, adv = 22 },
        ["("] = { x = 184, y = 0, w = 22, h = 34, adv = 22 },
        [")"] = { x = 208, y = 0, w = 22, h = 34, adv = 22 },
        ["*"] = { x = 232, y = 0, w = 22, h = 34, adv = 22 },
        ["+"] = { x = 256, y = 0, w = 22, h = 34, adv = 22 },
        [","] = { x = 280, y = 0, w = 22, h = 34, adv = 22 },
        ["-"] = { x = 304, y = 0, w = 22, h = 34, adv = 22 },
        ["."] = { x = 328, y = 0, w = 22, h = 34, adv = 22 },
        ["/"] = { x = 352, y = 0, w = 22, h = 34, adv = 22 },
        ["0"] = { x = 376, y = 0, w = 22, h = 34, adv = 22 },
        ["1"] = { x = 400, y = 0, w = 22, h = 34, adv = 22 },
        ["2"] = { x = 424, y = 0, w = 22, h = 34, adv = 22 },
        ["3"] = { x = 448, y = 0, w = 22, h = 34, adv = 22 },
        ["4"] = { x = 472, y = 0, w = 22, h = 34, adv = 22 },
        ["5"] = { x = 496, y = 0, w = 22, h = 34, adv = 22 },
        ["6"] = { x = 520, y = 0, w = 22, h = 34, adv = 22 },
        ["7"] = { x = 544, y = 0, w = 22, h = 34, adv = 22 },
        ["8"] = { x = 568, y = 0, w = 22, h = 34, adv = 22 },
        ["9"] = { x = 592, y = 0, w = 22, h = 34, adv = 22 },
        [":"] = { x = 616, y = 0, w = 22, h = 34, adv = 22 },
        [";"] = { x = 640, y = 0, w = 22, h = 34, adv = 22 },
        ["<"] = { x = 664, y = 0, w = 22, h = 34, adv = 22 },
        ["="] = { x = 688, y = 0, w = 22, h = 34, adv = 22 },
        [">"] = { x = 712, y = 0, w = 22, h = 34, adv = 22 },
        ["?"] = { x = 736, y = 0, w = 22, h = 34, adv = 22 },
        ["@"] = { x = 760, y = 0, w = 22, h = 34, adv = 22 },
        ["A"] = { x = 784, y = 0, w = 26, h = 34, adv = 23 },
        ["B"] = { x = 809, y = 0, w = 25, h = 34, adv = 24 },
        ["C"] = { x = 835, y = 0, w = 25, h = 34, adv = 24 },
        ["D"] = { x = 861, y = 0, w = 25, h = 34, adv = 24 },
        ["E"] = { x = 887, y = 0, w = 23, h = 34, adv = 22 },
        ["F"] = { x = 911, y = 0, w = 21, h = 34, adv = 20 },
        ["G"] = { x = 933, y = 0, w = 25, h = 34, adv = 24 },
        ["H"] = { x = 959, y = 0, w = 25, h = 34, adv = 24 },
        ["I"] = { x = 985, y = 0, w = 18, h = 34, adv = 17 },
        ["J"] = { x = 1004, y = 0, w = 20, h = 34, adv = 18 },
        ["K"] = { x = 0, y = 36, w = 24, h = 34, adv = 24 },
        ["L"] = { x = 26, y = 36, w = 21, h = 34, adv = 21 },
        ["M"] = { x = 49, y = 36, w = 27, h = 34, adv = 27 },
        ["N"] = { x = 78, y = 36, w = 25, h = 34, adv = 25 },
        ["O"] = { x = 105, y = 36, w = 24, h = 34, adv = 23 },
        ["P"] = { x = 130, y = 36, w = 23, h = 34, adv = 23 },
        ["Q"] = { x = 155, y = 36, w = 24, h = 34, adv = 23 },
        ["R"] = { x = 180, y = 36, w = 26, h = 34, adv = 26 },
        ["S"] = { x = 208, y = 36, w = 24, h = 34, adv = 23 },
        ["T"] = { x = 233, y = 36, w = 22, h = 34, adv = 21 },
        ["U"] = { x = 256, y = 36, w = 22, h = 34, adv = 22 },
        ["V"] = { x = 280, y = 36, w = 24, h = 34, adv = 24 },
        ["W"] = { x = 306, y = 36, w = 31, h = 34, adv = 31 },
        ["X"] = { x = 339, y = 36, w = 24, h = 34, adv = 24 },
        ["Y"] = { x = 365, y = 36, w = 23, h = 34, adv = 23 },
        ["Z"] = { x = 390, y = 36, w = 22, h = 34, adv = 21 },
        ["["] = { x = 413, y = 36, w = 22, h = 34, adv = 22 },
        ["\\"] = { x = 437, y = 36, w = 22, h = 34, adv = 22 },
        ["]"] = { x = 461, y = 36, w = 22, h = 34, adv = 22 },
        ["^"] = { x = 485, y = 36, w = 22, h = 34, adv = 22 },
        ["_"] = { x = 509, y = 36, w = 22, h = 34, adv = 22 },
        ["`"] = { x = 533, y = 36, w = 22, h = 34, adv = 22 },
        ["a"] = { x = 557, y = 36, w = 26, h = 34, adv = 23 },
        ["b"] = { x = 582, y = 36, w = 25, h = 34, adv = 24 },
        ["c"] = { x = 608, y = 36, w = 25, h = 34, adv = 24 },
        ["d"] = { x = 634, y = 36, w = 25, h = 34, adv = 24 },
        ["e"] = { x = 660, y = 36, w = 23, h = 34, adv = 22 },
        ["f"] = { x = 684, y = 36, w = 21, h = 34, adv = 20 },
        ["g"] = { x = 706, y = 36, w = 25, h = 34, adv = 24 },
        ["h"] = { x = 732, y = 36, w = 25, h = 34, adv = 24 },
        ["i"] = { x = 758, y = 36, w = 18, h = 34, adv = 17 },
        ["j"] = { x = 777, y = 36, w = 20, h = 34, adv = 18 },
        ["k"] = { x = 797, y = 36, w = 24, h = 34, adv = 24 },
        ["l"] = { x = 823, y = 36, w = 21, h = 34, adv = 21 },
        ["m"] = { x = 846, y = 36, w = 27, h = 34, adv = 27 },
        ["n"] = { x = 875, y = 36, w = 25, h = 34, adv = 25 },
        ["o"] = { x = 902, y = 36, w = 24, h = 34, adv = 23 },
        ["p"] = { x = 927, y = 36, w = 23, h = 34, adv = 23 },
        ["q"] = { x = 952, y = 36, w = 24, h = 34, adv = 23 },
        ["r"] = { x = 977, y = 36, w = 26, h = 34, adv = 26 },
        ["s"] = { x = 0, y = 72, w = 24, h = 34, adv = 23 },
        ["t"] = { x = 25, y = 72, w = 22, h = 34, adv = 21 },
        ["u"] = { x = 48, y = 72, w = 22, h = 34, adv = 22 },
        ["v"] = { x = 72, y = 72, w = 24, h = 34, adv = 24 },
        ["w"] = { x = 98, y = 72, w = 31, h = 34, adv = 31 },
        ["x"] = { x = 131, y = 72, w = 24, h = 34, adv = 24 },
        ["y"] = { x = 157, y = 72, w = 23, h = 34, adv = 23 },
        ["z"] = { x = 182, y = 72, w = 22, h = 34, adv = 21 },
        ["{"] = { x = 205, y = 72, w = 22, h = 34, adv = 22 },
        ["|"] = { x = 229, y = 72, w = 22, h = 34, adv = 22 },
        ["}"] = { x = 253, y = 72, w = 22, h = 34, adv = 22 },
        ["~"] = { x = 277, y = 72, w = 22, h = 34, adv = 22 },
    },
}

local FONT_ROBOT = {
    tex = nil,
    texName = "font_robot_ren",
    lineH = 34,
    texW = 1024,
    texH = 128,
    glyphs = {
        [" "] = { x = 0, y = 0, w = 11, h = 34, adv = 10 },
        ["!"] = { x = 12, y = 0, w = 7, h = 34, adv = 6 },
        ["\""] = { x = 20, y = 0, w = 14, h = 34, adv = 13 },
        ["#"] = { x = 35, y = 0, w = 19, h = 34, adv = 19 },
        ["$"] = { x = 56, y = 0, w = 16, h = 34, adv = 16 },
        ["%"] = { x = 74, y = 0, w = 19, h = 34, adv = 19 },
        ["&"] = { x = 95, y = 0, w = 18, h = 34, adv = 17 },
        ["'"] = { x = 114, y = 0, w = 7, h = 34, adv = 6 },
        ["("] = { x = 122, y = 0, w = 10, h = 34, adv = 9 },
        [")"] = { x = 133, y = 0, w = 10, h = 34, adv = 9 },
        ["*"] = { x = 144, y = 0, w = 14, h = 34, adv = 13 },
        ["+"] = { x = 159, y = 0, w = 15, h = 34, adv = 15 },
        [","] = { x = 176, y = 0, w = 8, h = 34, adv = 8 },
        ["-"] = { x = 186, y = 0, w = 11, h = 34, adv = 10 },
        ["."] = { x = 198, y = 0, w = 7, h = 34, adv = 6 },
        ["/"] = { x = 206, y = 0, w = 18, h = 34, adv = 18 },
        ["0"] = { x = 226, y = 0, w = 16, h = 34, adv = 16 },
        ["1"] = { x = 244, y = 0, w = 8, h = 34, adv = 8 },
        ["2"] = { x = 254, y = 0, w = 16, h = 34, adv = 16 },
        ["3"] = { x = 272, y = 0, w = 16, h = 34, adv = 16 },
        ["4"] = { x = 290, y = 0, w = 16, h = 34, adv = 16 },
        ["5"] = { x = 308, y = 0, w = 16, h = 34, adv = 16 },
        ["6"] = { x = 326, y = 0, w = 16, h = 34, adv = 16 },
        ["7"] = { x = 344, y = 0, w = 15, h = 34, adv = 15 },
        ["8"] = { x = 361, y = 0, w = 16, h = 34, adv = 16 },
        ["9"] = { x = 379, y = 0, w = 16, h = 34, adv = 16 },
        [":"] = { x = 397, y = 0, w = 7, h = 34, adv = 6 },
        [";"] = { x = 405, y = 0, w = 9, h = 34, adv = 9 },
        ["<"] = { x = 416, y = 0, w = 15, h = 34, adv = 15 },
        ["="] = { x = 433, y = 0, w = 14, h = 34, adv = 13 },
        [">"] = { x = 448, y = 0, w = 15, h = 34, adv = 15 },
        ["?"] = { x = 465, y = 0, w = 15, h = 34, adv = 15 },
        ["@"] = { x = 482, y = 0, w = 20, h = 34, adv = 19 },
        ["A"] = { x = 503, y = 0, w = 16, h = 34, adv = 16 },
        ["B"] = { x = 521, y = 0, w = 16, h = 34, adv = 16 },
        ["C"] = { x = 539, y = 0, w = 16, h = 34, adv = 16 },
        ["D"] = { x = 557, y = 0, w = 16, h = 34, adv = 16 },
        ["E"] = { x = 575, y = 0, w = 14, h = 34, adv = 13 },
        ["F"] = { x = 590, y = 0, w = 14, h = 34, adv = 13 },
        ["G"] = { x = 605, y = 0, w = 16, h = 34, adv = 16 },
        ["H"] = { x = 623, y = 0, w = 16, h = 34, adv = 16 },
        ["I"] = { x = 641, y = 0, w = 7, h = 34, adv = 6 },
        ["J"] = { x = 649, y = 0, w = 12, h = 34, adv = 12 },
        ["K"] = { x = 663, y = 0, w = 17, h = 34, adv = 17 },
        ["L"] = { x = 682, y = 0, w = 12, h = 34, adv = 12 },
        ["M"] = { x = 696, y = 0, w = 22, h = 34, adv = 21 },
        ["N"] = { x = 719, y = 0, w = 16, h = 34, adv = 16 },
        ["O"] = { x = 737, y = 0, w = 16, h = 34, adv = 16 },
        ["P"] = { x = 755, y = 0, w = 16, h = 34, adv = 16 },
        ["Q"] = { x = 773, y = 0, w = 16, h = 34, adv = 16 },
        ["R"] = { x = 791, y = 0, w = 17, h = 34, adv = 16 },
        ["S"] = { x = 809, y = 0, w = 16, h = 34, adv = 16 },
        ["T"] = { x = 827, y = 0, w = 15, h = 34, adv = 15 },
        ["U"] = { x = 844, y = 0, w = 16, h = 34, adv = 16 },
        ["V"] = { x = 862, y = 0, w = 16, h = 34, adv = 16 },
        ["W"] = { x = 880, y = 0, w = 26, h = 34, adv = 25 },
        ["X"] = { x = 907, y = 0, w = 18, h = 34, adv = 17 },
        ["Y"] = { x = 926, y = 0, w = 16, h = 34, adv = 16 },
        ["Z"] = { x = 944, y = 0, w = 16, h = 34, adv = 16 },
        ["["] = { x = 962, y = 0, w = 10, h = 34, adv = 9 },
        ["\\"] = { x = 973, y = 0, w = 18, h = 34, adv = 18 },
        ["]"] = { x = 993, y = 0, w = 10, h = 34, adv = 9 },
        ["^"] = { x = 1004, y = 0, w = 12, h = 34, adv = 12 },
        ["_"] = { x = 0, y = 36, w = 16, h = 34, adv = 16 },
        ["`"] = { x = 18, y = 36, w = 8, h = 34, adv = 7 },
        ["a"] = { x = 27, y = 36, w = 16, h = 34, adv = 16 },
        ["b"] = { x = 45, y = 36, w = 16, h = 34, adv = 16 },
        ["c"] = { x = 63, y = 36, w = 16, h = 34, adv = 16 },
        ["d"] = { x = 81, y = 36, w = 16, h = 34, adv = 16 },
        ["e"] = { x = 99, y = 36, w = 14, h = 34, adv = 13 },
        ["f"] = { x = 114, y = 36, w = 14, h = 34, adv = 13 },
        ["g"] = { x = 129, y = 36, w = 16, h = 34, adv = 16 },
        ["h"] = { x = 147, y = 36, w = 16, h = 34, adv = 16 },
        ["i"] = { x = 165, y = 36, w = 7, h = 34, adv = 6 },
        ["j"] = { x = 173, y = 36, w = 12, h = 34, adv = 12 },
        ["k"] = { x = 187, y = 36, w = 17, h = 34, adv = 17 },
        ["l"] = { x = 206, y = 36, w = 12, h = 34, adv = 12 },
        ["m"] = { x = 220, y = 36, w = 22, h = 34, adv = 21 },
        ["n"] = { x = 243, y = 36, w = 16, h = 34, adv = 16 },
        ["o"] = { x = 261, y = 36, w = 16, h = 34, adv = 16 },
        ["p"] = { x = 279, y = 36, w = 16, h = 34, adv = 16 },
        ["q"] = { x = 297, y = 36, w = 16, h = 34, adv = 16 },
        ["r"] = { x = 315, y = 36, w = 17, h = 34, adv = 16 },
        ["s"] = { x = 333, y = 36, w = 16, h = 34, adv = 16 },
        ["t"] = { x = 351, y = 36, w = 15, h = 34, adv = 15 },
        ["u"] = { x = 368, y = 36, w = 16, h = 34, adv = 16 },
        ["v"] = { x = 386, y = 36, w = 16, h = 34, adv = 16 },
        ["w"] = { x = 404, y = 36, w = 26, h = 34, adv = 25 },
        ["x"] = { x = 431, y = 36, w = 18, h = 34, adv = 17 },
        ["y"] = { x = 450, y = 36, w = 16, h = 34, adv = 16 },
        ["z"] = { x = 468, y = 36, w = 16, h = 34, adv = 16 },
        ["{"] = { x = 486, y = 36, w = 12, h = 34, adv = 12 },
        ["|"] = { x = 500, y = 36, w = 5, h = 34, adv = 5 },
        ["}"] = { x = 507, y = 36, w = 12, h = 34, adv = 12 },
        ["~"] = { x = 521, y = 36, w = 14, h = 34, adv = 13 },
    },
}

local function font_ensure(font)
    if font.tex == nil then
        font.tex = get_texture_info(font.texName)
    end
    return font.tex ~= nil
end

local function font_measure(font, text, scale)
    if text == nil or text == "" then return 0 end
    scale = scale or 1
    local w = 0
    for i = 1, #text do
        local ch = text:sub(i, i)
        local g = font.glyphs[ch]
        if g ~= nil then
            w = w + g.adv * scale
        else
            w = w + font.lineH * 0.35 * scale
        end
    end
    return w
end

local function font_print(font, text, x, y, scale, r, g, b, a)
    if text == nil or text == "" then return end
    if not font_ensure(font) then
        djui_hud_set_font(FONT_NORMAL)
        djui_hud_set_color(r, g, b, a)
        djui_hud_print_text(text, x, y, scale * 0.45)
        return
    end
    scale = scale or 1
    local cx = x
    local tex = font.tex
    for i = 1, #text do
        local ch = text:sub(i, i)
        local gl = font.glyphs[ch]
        if gl ~= nil and gl.w > 0 and gl.h > 0 then
            djui_hud_set_color(r, g, b, a)
            djui_hud_render_texture_tile(tex, cx, y, scale, scale, gl.x, gl.y, gl.w, gl.h)
            cx = cx + gl.adv * scale
        else
            cx = cx + font.lineH * 0.3 * scale
        end
    end
end

_G.GUNDAM = _G.GUNDAM or {}
_G.GUNDAM.font_sd = FONT_SD
_G.GUNDAM.font_robot = FONT_ROBOT
_G.GUNDAM.font_measure = font_measure
_G.GUNDAM.font_print = font_print
