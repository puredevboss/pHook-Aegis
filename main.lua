-- pHook - Aegis v0.9.1 - by puredevboss
-- github.com/puredevboss/pHook-Aegis
-- Matcha External Use Only
--
-- Copyright (c) 2026 puredevboss. pHook - Aegis is owned and made by puredevboss.
-- Do not reproduce, do not resell.
-- Credit to the original author must remain visible in any derivative release:
-- this header and the author line in the menu must not be removed.
local VERSION, OWNER = "v0.9.1", "puredevboss"
for _, k in ipairs({ "AegisESP_stop", "ChickUI_stop", "ChickAim_stop", "ChickESP_stop" }) do
    if _G[k] then pcall(_G[k]) end
end
do
local NAME = 'pHookVisuals'
if _G[NAME] and _G[NAME].stopAll then pcall(_G[NAME].stopAll) end
_G[NAME] = (function()
    local Library = {version = '1.0.0', name = NAME, rigs = {}}
    local DEFAULTS = {
        enabled = true,
        theme = 'phook',
        boxStyle = 'corners',
        boxFill = true,
        skeleton = true,
        skelStyle = 'depth',
        headCircle = true,
        chams = false,
        chamStyle = 'Solid',
        chamFill = .35,
        snaplines = false,
        snapFrom = 'bottom',
        aimRings = false,
        name = false,
        weapon = false,
        distance = true,
        flags = false,
        flagStyle = 'pill',
        flagTint = true,
        healthBar = false,
        healthNumber = false,
        armorBar = false,
        espLayout = '',
        teammates = false,
        dimHidden = false,
        fade = false,
        offscreen = false,
        arrowRadius = 230,
        maxDistance = 1500,
        skelDistance = 400,
        hitMarker = false,
        damageNumbers = false,
        hitFlash = false,
        hitBurst = false,
        killShatter = false,
        hurtArrows = false,
        tracers = false,
        tracerTime = .5,
        paths = false,
        objects = false,
        objectWarn = false,
        objectDistance = 1500,
        barrelDot = false,
        showFov = false,
        aimFov = 120,
        lockMarker = false,
        aimPart = false,
        predLine = false,
        info = false,
        cross = false,
        crossStyle = 'cross',
        crossSize = 7,
        crossGap = 4,
        crossThickness = 2,
        crossDot = true,
        crossDotSize = 1,
        crossOutline = true,
        crossOpacity = 1,
        crossReact = false,
        accent = {55, 177, 218},
        enemyColor = {255, 72, 102},
        hiddenColor = {150, 135, 175},
        mateColor = {90, 170, 255},
        skelColor = {255, 255, 255},
        chamColor = {255, 72, 102},
        chamHidden = {150, 135, 175},
        flagColor = {255, 186, 92},
        hpFull = {80, 230, 255},
        hpLow = {255, 70, 110},
        armorColor = {120, 160, 255},
        ringColor = {60, 255, 90},
        hitColor = {255, 255, 255},
        headColor = {255, 200, 40},
        killColor = {255, 50, 80},
        hurtColor = {255, 60, 60},
        tracerColor = {55, 177, 218},
        pathColor = {255, 160, 40},
        objectColor = {255, 255, 255},
        dangerColor = {255, 60, 60},
        fovColor = {255, 255, 255},
        readyColor = {60, 255, 90},
        predColor = {255, 225, 0},
        crossColor = {0, 255, 140},
        starColor = {0, 90, 255},
        starInner = {255, 255, 255},
    }
    Library.defaults = DEFAULTS
    local Z = {fill = 1, edge = 2, line = 3, bar = 4, text = 8, arrow = 9, ring = 12, pred = 14, mark = 16, world = 18,
        cross = 29, hit = 34, warn = 37}
    local floor, ceil, abs, max, min, sqrt, sin, cos, exp, huge, pi = math.floor, math.ceil, math.abs, math.max,
        math.min, math.sqrt, math.sin, math.cos, math.exp, math.huge, math.pi
    local insert, remove, concat = table.insert, table.remove, table.concat
    local BLACK, WHITE = {0, 0, 0}, {255, 255, 255}
    local function clamp(x, a, b)
        if x < a then return a end
        if x > b then return b end
        return x
    end
    local function px(x) return floor(x + .5) end
    local function mixc(a, b, t)
        return {a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t}
    end
    local function rgb(c)
        if type(c) == 'table' and c[1] then return c end
        return {c.R * 255, c.G * 255, c.B * 255}
    end
    local function hsv(h, s, v)
        h = h % 1 * 6
        local i = floor(h)
        local f = h - i
        local p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
        local r, g, b = v, t, p
        if i == 1 then r, g, b = q, v, p elseif i == 2 then r, g, b = p, v, t elseif i == 3 then r, g, b = p, q, v
        elseif i == 4 then r, g, b = t, p, v elseif i == 5 then r, g, b = v, p, q end
        return {r * 255, g * 255, b * 255}
    end
    local function toHsv(c)
        local r, g, b = c[1] / 255, c[2] / 255, c[3] / 255
        local top, low = max(r, g, b), min(r, g, b)
        local d, h = top - low, 0
        if d > 0 then
            if top == r then h = ((g - b) / d) % 6 elseif top == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
        end
        return h / 6, top > 0 and d / top or 0, top
    end
    local function tone(v, key)
        local raw = v.cfg[key]
        if raw == nil then raw = DEFAULTS[key] end
        local e = v.tones[key]
        if not e then
            e = {}
            v.tones[key] = e
        end
        if type(raw) == 'table' and raw[1] then return raw end
        if e.raw ~= raw then
            e.raw = raw
            e.c = rgb(raw)
        end
        return e.c
    end
    local CHAMS = {
        Solid = function(c) return c end,
        Pulse = function(c, now, s) return mixc(BLACK, c, .6 + .4 * sin(now * 5 + s * 6)) end,
        Rainbow = function(_, now, s) return hsv(now * .3 + s, 1, 1) end,
        Chroma = function(_, now, s)
            local t = now * 2 + s * 6
            return {128 + 127 * sin(t), 128 + 127 * sin(t + 2.094), 128 + 127 * sin(t + 4.188)}
        end,
        Plasma = function(_, now, s) return hsv(now * .5 + s * 2, .9, .7 + .3 * sin(now * 4 + s * 6)) end,
        Fire = function(_, now, s)
            local k = sin(now * 12 + s * 18) * .5 + .5
            return hsv(.03 + k * .08, 1, .9 + k * .1)
        end,
        Ice = function(_, now, s)
            local k = 255 * (.75 + .25 * sin(now * 1.5 + s * 6))
            return {.65 * k, .85 * k, k}
        end,
        Toxic = function(_, now, s)
            local k = sin(now * 9 + s * 24) * .5 + .5
            return hsv(.25 + k * .08, 1, .75 + k * .25)
        end,
        Crystal = function(_, now, s) return hsv(s * 7, .35, .75 + .25 * sin(now * 1.2 + s * 18)) end,
        Neon = function(_, now, s) return hsv(s * 5 + floor(now * .4) * .19, 1, .9 + .1 * sin(now * 8 + s * 6)) end,
    }
    Library.flagColors = {{'LOW', {255, 82, 96}}, {'DOWN', {255, 82, 96}}, {'RELOAD', {255, 186, 92}},
        {'SCOPE', {190, 140, 255}}, {'AIM', {190, 140, 255}}, {'CROUCH', {110, 180, 255}}, {'PRONE', {110, 180, 255}},
        {'AIR', {110, 225, 235}}, {'JUMP', {110, 225, 235}}, {'SPRINT', {120, 230, 150}}, {'RUN', {120, 230, 150}},
        {'SHIELD', {225, 235, 250}}, {'ARMOR', {225, 235, 250}}}
    Library.chamStyles = {'Solid', 'Pulse', 'Rainbow', 'Chroma', 'Plasma', 'Fire', 'Ice', 'Toxic', 'Crystal', 'Neon'}
    local told, tellings = {}, 0
    local function report(v, what, err)
        err = what .. ': ' .. tostring(err)
        if v then v.err = err end
        if not told[err] and tellings < 50 then
            told[err] = true
            tellings = tellings + 1
            print(NAME .. ' error in ' .. err)
        end
    end
    local V2 = Vector2.new
    local scopes, free, cur, tick = nil, nil, nil, 0
    local count = {made = 0, writes = 0}
    local function write(o, k, x)
        if o.c[k] ~= x then
            o.c[k] = x
            count.writes = count.writes + 1
            o.d[k] = x
        end
    end
    local function point(o, k, kx, ky, x, y)
        local c = o.c
        if c[kx] ~= x or c[ky] ~= y then
            c[kx], c[ky] = x, y
            count.writes = count.writes + 1
            o.d[k] = V2(x, y)
        end
    end
    local function paint(o, c)
        local r, g, b = px(c[1]), px(c[2]), px(c[3])
        local q = r * 65536 + g * 256 + b
        if o.c.col ~= q then
            o.c.col = q
            count.writes = count.writes + 1
            o.d.Color = Color3.fromRGB(clamp(r, 0, 255), clamp(g, 0, 255), clamp(b, 0, 255))
        end
    end
    local function hide(o) write(o, 'Visible', false) end
    local function release(o)
        hide(o)
        free[o.kind] = free[o.kind] or {}
        insert(free[o.kind], o)
    end
    local function take(kind)
        local f = free[kind]
        if f and #f > 0 then return remove(f) end
        local o = {kind = kind, c = {}, d = Drawing.new(kind)}
        count.made = count.made + 1
        write(o, 'Visible', false)
        if kind == 'Text' then
            o.d.Center = false
        end
        return o
    end
    local function begin(id)
        local s = scopes[id]
        if not s then
            s = {list = {}, n = 0}
            scopes[id] = s
        end
        if s.tick ~= tick then
            s.tick = tick
            s.n = 0
        end
        cur = s
    end
    local function slot(kind, a, z)
        local s = cur
        s.n = s.n + 1
        local o = s.list[s.n]
        if o and o.kind ~= kind then
            release(o)
            s.list[s.n] = false
            o = nil
        end
        if not (a > .004) then
            if o then hide(o) else s.list[s.n] = false end
            return nil
        end
        if not o then
            o = take(kind)
            s.list[s.n] = o
        end
        write(o, 'ZIndex', z)
        write(o, 'Transparency', floor(min(a, 1) * 200 + .5) / 200)
        write(o, 'Visible', true)
        return o
    end
    local function sweep()
        for id, s in pairs(scopes) do
            local used = s.tick == tick
            for i = used and s.n + 1 or 1, #s.list do
                if s.list[i] then
                    if used then hide(s.list[i]) else release(s.list[i]) end
                end
            end
            if not used then scopes[id] = nil end
        end
    end
    local pen = {}
    function pen.skip(n)
        for i = cur.n + 1, cur.n + n do
            local o = cur.list[i]
            if o then hide(o) elseif o == nil then cur.list[i] = false end
        end
        cur.n = cur.n + n
    end
    function pen.line(x0, y0, x1, y1, w, c, a, z)
        local o = slot('Line', a, z)
        if not o then return end
        point(o, 'From', 'ax', 'ay', x0, y0)
        point(o, 'To', 'bx', 'by', x1, y1)
        write(o, 'Thickness', w)
        paint(o, c)
    end
    function pen.rect(x, y, w, h, c, a, z, r)
        if w <= 0 or h <= 0 then a = 0 end
        local o = slot('Square', a, z)
        if not o then return end
        if o.c.Filled ~= true then write(o, 'Filled', true) end
        r = r and min(r, floor(min(w, h) / 2)) or 0
        if o.c.r ~= r then
            o.c.r = r
            pcall(function() o.d.Corner = r end)
            pcall(function() o.d.Rounding = r end)
        end
        point(o, 'Position', 'ax', 'ay', x, y)
        point(o, 'Size', 'bx', 'by', w, h)
        paint(o, c)
    end
    function pen.box(x, y, w, h, th, c, a, z)
        if w <= 0 or h <= 0 then a = 0 end
        local o = slot('Square', a, z)
        if not o then return end
        if o.c.Filled ~= false then write(o, 'Filled', false) end
        if o.c.r and o.c.r ~= 0 then
            o.c.r = 0
            pcall(function() o.d.Corner = 0 end)
            pcall(function() o.d.Rounding = 0 end)
        end
        write(o, 'Thickness', th)
        point(o, 'Position', 'ax', 'ay', x, y)
        point(o, 'Size', 'bx', 'by', w, h)
        paint(o, c)
    end
    function pen.circle(x, y, r, th, c, a, z, sides)
        local o = slot('Circle', a, z)
        if not o then return end
        write(o, 'Filled', th == nil)
        write(o, 'NumSides', sides or 24)
        if th then write(o, 'Thickness', th) end
        point(o, 'Position', 'ax', 'ay', x, y)
        write(o, 'Radius', r)
        paint(o, c)
    end
    function pen.quad(x0, y0, x1, y1, x2, y2, x3, y3, c, a, z)
        local o = slot('Quad', a, z)
        if not o then return end
        if o.c.Filled == nil then
            write(o, 'Filled', true)
            write(o, 'Thickness', 0)
        end
        point(o, 'PointA', 'ax', 'ay', x0, y0)
        point(o, 'PointB', 'bx', 'by', x1, y1)
        point(o, 'PointC', 'cx', 'cy', x2, y2)
        point(o, 'PointD', 'dx', 'dy', x3, y3)
        paint(o, c)
    end
    function pen.tri(x0, y0, x1, y1, x2, y2, th, c, a, z)
        local o = slot('Triangle', a, z)
        if not o then return end
        write(o, 'Filled', th == nil)
        write(o, 'Thickness', th or 1)
        point(o, 'PointA', 'ax', 'ay', x0, y0)
        point(o, 'PointB', 'bx', 'by', x1, y1)
        point(o, 'PointC', 'cx', 'cy', x2, y2)
        paint(o, c)
    end
    function pen.text(s, x, y, size, c, a, z, font, bare)
        if s == '' then a = 0 end
        local o = slot('Text', a, z)
        if not o then return end
        write(o, 'Font', font)
        write(o, 'Outline', not bare)
        write(o, 'Size', size)
        write(o, 'Text', s)
        point(o, 'Position', 'ax', 'ay', px(x), px(y))
        paint(o, c)
    end
    local function edge(p, x0, y0, x1, y1, w, a, z)
        local dx, dy = x1 - x0, y1 - y0
        local m = sqrt(dx * dx + dy * dy)
        if m > 0 then dx, dy = dx / m, dy / m end
        p.line(x0 - dx, y0 - dy, x1 + dx, y1 + dy, w + 2, BLACK, a, z)
    end
    local Layout = {SIDES = {'left', 'top', 'right', 'bottom'},
        IDS = {'health', 'armor', 'name', 'weapon', 'distance', 'flags'}, BAR = {health = true, armor = true},
        phook = 'left:health,armor;top:name,distance;right:flags;bottom:weapon',
        skeet = 'left:health,armor;top:;right:flags;bottom:name,weapon,distance', widths = {}, n = 0}
    Library.layout = Layout
    local FONT = {id = 2, width = .82, pixel = 7,
        adv = {248, 308, 395, 643, 649, 843, 662, 213, 393, 393, 543, 672, 295, 465, 290, 378, 666, 480, 621, 651,
            665, 632, 648, 587, 645, 648, 290, 295, 672, 672, 672, 544, 999, 723, 657, 743, 724, 607, 585, 754, 743,
            274, 560, 676, 566, 906, 740, 774, 643, 775, 650, 649, 659, 733, 723, 1006, 690, 704, 652, 393, 378, 393,
            481, 468, 497, 574, 630, 577, 630, 592, 377, 625, 612, 260, 260, 568, 260, 897, 609, 607, 624, 624, 396,
            549, 379, 608, 575, 837, 562, 575, 561, 393, 357, 393, 672}}
    Library.font = FONT
    local function skeet(v) return v.cfg.theme == 'skeet' end
    function Layout.read(str, usual)
        local sides, seen = {}, {}
        for _, s in ipairs(Layout.SIDES) do sides[s] = {} end
        local function add(text)
            for s, list in string.gmatch(tostring(text), '(%a+):([%a,]*)') do
                for id in string.gmatch(sides[s] and list or '', '%a+') do
                    for _, k in ipairs(Layout.IDS) do
                        if k == id and not seen[id] then
                            seen[id] = true
                            insert(sides[s], id)
                        end
                    end
                end
            end
        end
        add(str or '')
        add(usual)
        return sides
    end
    function Layout.write(sides)
        local out = {}
        for i, s in ipairs(Layout.SIDES) do out[i] = s .. ':' .. concat(sides[s], ',') end
        return concat(out, ';')
    end
    function Layout.get(v)
        local usual, str = skeet(v) and Layout.skeet or Layout.phook, v.cfg.espLayout
        if v.layStr ~= str or v.layUsual ~= usual then
            v.layStr, v.layUsual = str, usual
            v.sides = Layout.read(str, usual)
        end
        return v.sides
    end
    function Layout.width(v, t, z, font)
        if (font or skeet(v) and FONT.pixel) == FONT.pixel then return #t * z * .6 end
        local k = z .. '|' .. t
        local w = Layout.widths[k]
        if not w then
            w = 0
            for i = 1, #t do w = w + (FONT.adv[string.byte(t, i) - 31] or 600) end
            w = w / 1000 * z * FONT.width
            Layout.n = Layout.n + 1
            if Layout.n > 2000 then Layout.widths, Layout.n = {}, 1 end
            Layout.widths[k] = w
        end
        return w
    end
    function Layout.place(O, sides, M, x0, y0, x1, y1)
        local tall = 0
        for _, side in ipairs(Layout.SIDES) do
            local flat, off, row = side == 'top' or side == 'bottom', 3, 0
            if side == 'bottom' and tall > y1 - y0 then row = tall - (y1 - y0) end
            for _, id in ipairs(sides[side]) do
                local m, o = M[id], O[id]
                if Layout.BAR[id] and m.on then
                    local t = m.t
                    o.side = side
                    if flat then
                        o.x, o.y, o.w, o.h = x0, side == 'top' and y0 - off - 1 - t or y1 + off + 1, x1 - x0, t
                    else
                        o.x, o.y, o.w, o.h = side == 'left' and x0 - off - 1 - t or x1 + off + 1, y0, t, y1 - y0
                    end
                    off = off + t + 2 + (m.num and (flat and 12 or m.num) or 0)
                end
            end
            if not flat then off = off + 2 end
            for _, id in ipairs(sides[side]) do
                local m, o = M[id], O[id]
                if not Layout.BAR[id] and m.on then
                    o.side, o.w, o.h = side, m.w, m.h
                    if side == 'left' then o.x, o.y = x0 - off - m.w, y0 - 1 + row
                    elseif side == 'right' then o.x, o.y = x1 + off, y0 - 1 + row
                    elseif side == 'top' then o.x, o.y = (x0 + x1 - m.w) / 2, y0 - off - row - m.h
                    else o.x, o.y = (x0 + x1 - m.w) / 2, y1 + off + row end
                    row = row + m.h
                end
            end
            if not flat then tall = max(tall, row) end
        end
    end
    function Layout.part(o, k)
        if o.side == 'top' or o.side == 'bottom' then return o.x, o.y, px(o.w * k), o.h end
        local n = px(o.h * k)
        return o.x, o.y + o.h - n, o.w, n
    end
    function Layout.number(o, k, w)
        if o.side == 'top' or o.side == 'bottom' then
            local y = o.side == 'top' and o.y - 13 or o.y + o.h + 1
            if o.w + 4 < w then return o.x + (o.w - w) / 2, y end
            return clamp(o.x + o.w * k - w / 2, o.x - 2, o.x + o.w - w + 2), y
        end
        local y = clamp(o.y + o.h * (1 - k) - 6, o.y - 1, max(o.y - 1, o.y + o.h - 11))
        return o.side == 'left' and o.x - 3 - w or o.x + o.w + 4, y
    end
    function Layout.tint(v, k)
        if skeet(v) then return {255 * min(1, 2 - 2 * k), 255 * min(.9, 1.8 * k), 30} end
        local low, full = tone(v, 'hpLow'), tone(v, 'hpFull')
        local h0, s0, v0 = toHsv(low)
        local h1, s1, v1 = toHsv(full)
        if s0 < .02 then h0 = h1 elseif s1 < .02 then h1 = h0 end
        return hsv(h0 + ((h1 - h0 + .5) % 1 - .5) * k, clamp(s0 + (s1 - s0) * k, 0, 1), clamp(v0 + (v1 - v0) * k, 0, 1))
    end
    function Library.rig(name, o)
        local rig = {name = name, joints = {}, links = {}, far = {}, index = {}}
        for i, j in ipairs(o.joints) do
            if type(j) == 'string' then j = {j, j} end
            rig.joints[i] = {name = j[1], part = j[2] or j[1], x = j[3] or 0, y = j[4] or 0, z = j[5] or 0,
                off = j[3] ~= nil}
            rig.index[j[1]] = i
        end
        for _, chain in ipairs(o.chains or {}) do
            for i = 2, #chain do
                local a, b = rig.index[chain[i - 1]], rig.index[chain[i]]
                if not a or not b then
                    assert(false, NAME .. ': rig ' .. name .. ' has no joint ' .. (a and chain[i] or chain[i - 1]))
                end
                insert(rig.links, {a, b, (o.wide or {})[chain[i - 1]] or .25})
            end
        end
        rig.head = rig.index[o.head or 'Head'] or 1
        rig.body = rig.index[o.body or ''] or rig.head
        rig.all = {}
        for i = 1, #rig.joints do rig.all[i] = i end
        local seen = {}
        for _, n in ipairs(o.ends or {}) do
            local i = rig.index[n]
            if i and not seen[i] then
                seen[i] = true
                insert(rig.far, i)
            end
        end
        if #rig.far == 0 then rig.far = rig.all end
        rig.first = rig.joints[rig.head].name
        Library.rigs[name] = rig
        return rig
    end
    Library.rig('R15', {
        joints = {'Head', {'Neck', 'UpperTorso', 0, .75, 0}, {'Chest', 'UpperTorso'}, {'Hips', 'LowerTorso'},
            'LeftUpperArm', 'LeftLowerArm', 'LeftHand', 'RightUpperArm', 'RightLowerArm', 'RightHand',
            'LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot', 'RightUpperLeg', 'RightLowerLeg', 'RightFoot'},
        chains = {{'Head', 'Neck', 'Chest', 'Hips'}, {'Neck', 'LeftUpperArm', 'LeftLowerArm', 'LeftHand'},
            {'Neck', 'RightUpperArm', 'RightLowerArm', 'RightHand'},
            {'Hips', 'LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot'},
            {'Hips', 'RightUpperLeg', 'RightLowerLeg', 'RightFoot'}},
        wide = {Head = .3, Neck = .7, Chest = .7, Hips = .4, LeftUpperArm = .36, LeftLowerArm = .3,
            RightUpperArm = .36, RightLowerArm = .3, LeftUpperLeg = .42, LeftLowerLeg = .36, RightUpperLeg = .42,
            RightLowerLeg = .36},
        body = 'Chest', ends = {'Head', 'Chest', 'Hips', 'LeftFoot', 'RightFoot'}})
    Library.rig('R6', {
        joints = {'Head', {'Neck', 'Torso', 0, .95, 0}, {'Chest', 'Torso'}, {'Hips', 'Torso', 0, -.95, 0},
            {'LeftShoulder', 'Left Arm', 0, .7, 0}, {'LeftHand', 'Left Arm', 0, -.95, 0},
            {'RightShoulder', 'Right Arm', 0, .7, 0}, {'RightHand', 'Right Arm', 0, -.95, 0},
            {'LeftHip', 'Left Leg', 0, .9, 0}, {'LeftFoot', 'Left Leg', 0, -.95, 0},
            {'RightHip', 'Right Leg', 0, .9, 0}, {'RightFoot', 'Right Leg', 0, -.95, 0}},
        chains = {{'Head', 'Neck', 'Chest', 'Hips'}, {'Neck', 'LeftShoulder', 'LeftHand'},
            {'Neck', 'RightShoulder', 'RightHand'}, {'Hips', 'LeftHip', 'LeftFoot'}, {'Hips', 'RightHip', 'RightFoot'}},
        wide = {Head = .3, Neck = .9, Chest = .9, Hips = .4, LeftShoulder = .45, RightShoulder = .45, LeftHip = .45,
            RightHip = .45},
        body = 'Chest', ends = {'Head', 'Chest', 'Hips', 'LeftFoot', 'RightFoot'}})
    Library.rig('Root', {
        joints = {{'Head', 'HumanoidRootPart', 0, 1.6, 0}, {'Chest', 'HumanoidRootPart'},
            {'Feet', 'HumanoidRootPart', 0, -2.7, 0}, {'Left', 'HumanoidRootPart', -1.1, 0, 0},
            {'Right', 'HumanoidRootPart', 1.1, 0, 0}}, body = 'Chest'})
    local PRIM, POS = 0x180, 0xDC
    local fast, nextCheck, misses, scans = nil, 0, 0, 0
    Library.reader = function() return fast end
    local function pointer(a)
        local ok, p = pcall(memory_read, 'uintptr_t', a)
        if ok and type(p) == 'number' and p > 0x10000 and p < 0x7FF000000000 then return p end
    end
    local function sane(x) return x == x and abs(x) < 1e6 end
    local function vec(a)
        local ok, s = pcall(memory_read, 'buffer', a, 12)
        if not ok or type(s) ~= 'string' or #s < 12 then return nil end
        local x, y, z = string.unpack('<fff', s)
        if sane(x) and sane(y) and sane(z) then return x, y, z end
    end
    local function matches(part, t, prim, pos)
        local p = pointer(part.Address + prim)
        if not p then return false end
        local x, y, z = vec(p + pos)
        return x ~= nil and abs(x - t.X) < 2 and abs(y - t.Y) < 2 and abs(z - t.Z) < 2
    end
    local function probe(parts)
        if not memory_read or not string.unpack then return false end
        local at = {}
        for i, p in ipairs(parts) do
            at[i] = p.Position
            if not at[i] then return nil end
        end
        if abs(at[1].X) + abs(at[1].Y) + abs(at[1].Z) < 8 then return nil end
        local function all(prim, pos)
            for i, p in ipairs(parts) do
                if not matches(p, at[i], prim, pos) then return false end
            end
            return true
        end
        if all(PRIM, POS) then return true end
        if scans >= 3 then return false end
        scans = scans + 1
        for prim = 0x40, 0x300, 8 do
            if pointer(parts[1].Address + prim) then
                for pos = 0x40, 0x240, 4 do
                    if matches(parts[1], at[1], prim, pos) and all(prim, pos) then
                        PRIM, POS = prim, pos
                        return true
                    end
                end
            end
        end
        return false
    end
    local function isPart(x) return type(x) ~= 'table' and typeof(x) == 'Instance' end
    local function xyz(p)
        if type(p) == 'table' and p[1] then return p[1], p[2], p[3] end
        if isPart(p) then p = p.Position end
        if not p then return nil end
        return p.X, p.Y, p.Z
    end
    local function joint(t, st, rig, i, now)
        local j = rig.joints[i]
        if t.read then return t.read(t, j.name) end
        local src = t.joints[j.name]
        local off = false
        if src == nil then
            src = t.joints[j.part]
            off = j.off
        end
        if src == nil then return nil end
        if not rawequal(st.src[i], src) then
            st.src[i] = src
            st.isPart[i] = isPart(src)
            st.ptrAt[i] = 0
        end
        if not st.isPart[i] then
            local x, y, z = xyz(src)
            if x and off then return x + j.x, y + j.y, z + j.z end
            return x, y, z
        end
        if fast and not st.slowAt then
            if now >= st.ptrAt[i] then
                st.ptr[i] = pointer(src.Address + PRIM)
                st.ptrAt[i] = now + .4
            end
            local p = st.ptr[i]
            if not p then return nil end
            if not off then return vec(p + POS) end
            local ok, s = pcall(memory_read, 'buffer', p + POS - 36, 48)
            if not ok or type(s) ~= 'string' or #s < 48 then return nil end
            local _, b, _, _, e, _, _, h, _, x, y, z = string.unpack('<ffffffffffff', s)
            local a, _, c, d, _, f, g, _, k = string.unpack('<fffffffff', s)
            if not (sane(x) and sane(y) and sane(z)) or not (abs(b) < 1.1 and abs(e) < 1.1 and abs(h) < 1.1) then
                return nil
            end
            return x + a * j.x + b * j.y + c * j.z, y + d * j.x + e * j.y + f * j.z, z + g * j.x + h * j.y + k * j.z
        end
        if off then
            local cf = src.CFrame
            if not cf then return nil end
            local p, r, u, l = cf.Position, cf.RightVector, cf.UpVector, cf.LookVector
            return p.X + r.X * j.x + u.X * j.y - l.X * j.z, p.Y + r.Y * j.x + u.Y * j.y - l.Y * j.z,
                p.Z + r.Z * j.x + u.Z * j.y - l.Z * j.z
        end
        local p = src.Position
        if not p then return nil end
        return p.X, p.Y, p.Z
    end
    local function checkReader(t, st, rig, now)
        if now < (st.nextCheck or 0) or fast == false and now < nextCheck or t.read or not t.joints then return end
        local parts, seen = {}, {}
        for _, i in ipairs(rig.far) do
            local p = t.joints[rig.joints[i].part]
            if p and not seen[p] and isPart(p) and p.Position then
                seen[p] = true
                insert(parts, p)
            end
        end
        st.checkedAt, st.nextCheck = now, now + .5
        if #parts == 0 then return end
        local good = fast and matches(parts[1], parts[1].Position, PRIM, POS)
        if not good then good = probe(parts) end
        if good then
            fast, misses, st.slowAt, st.nextCheck = true, 0, nil, now + 5
        elseif good == false then
            st.slowAt, st.nextCheck = now, now + 10
            misses = misses + 1
            if misses >= 3 or fast == false then fast, misses, nextCheck = false, 0, now + 8 end
        end
    end
    local SX, SY, SZ = {}, {}, {}
    local WX, WY, WZ = {}, {}, {}
    local function newState()
        local st = {a = 0, seen = 0, vis = 1, src = {}, isPart = {}, ptr = {}, ptrAt = {}, M = {}, O = {}, chips = {},
            seed = math.random()}
        for _, id in ipairs(Layout.IDS) do st.M[id], st.O[id] = {}, {} end
        return st
    end
    local function value(x, t)
        if type(x) == 'function' then return x(t) end
        return x
    end
    local function share(x, most)
        if x >= most then return 1 end
        x = x / max(most, 1)
        return x == x and clamp(x, 0, 1) or 0
    end
    local function moveHealth(st, want, now, dt)
        if not st.hp then st.hp, st.ghost, st.hitAt = want, want, 0 end
        if want < st.hp - .004 then st.hitAt = now end
        st.hp = want < st.hp and want or st.hp + (want - st.hp) * min(1, dt * 8)
        if now - st.hitAt > .3 then st.ghost = st.ghost + (st.hp - st.ghost) * min(1, dt * 7) end
        st.ghost = max(st.ghost, st.hp)
    end
    local function drawBar(v, p, o, k, ghost, col, a, plain, now)
        local round = plain and 0 or 3
        p.rect(o.x - 1, o.y - 1, o.w + 2, o.h + 2, {9, 9, 9}, (plain and .75 or .82) * a, Z.bar, round)
        local x, y, w, h = Layout.part(o, ghost or 0)
        p.rect(x, y, w, h, WHITE, ghost and not plain and ghost > k + .01 and .4 * a or 0, Z.bar + 1, plain and 0 or 2)
        x, y, w, h = Layout.part(o, k)
        local breathe = ghost and not plain and k < .3 and .8 + .2 * sin(now * 6) or 1
        p.rect(x, y, w, h, col, k > .005 and a * breathe or 0, Z.bar + 2, plain and 0 or 2)
        if not plain and max(o.w, o.h) * k >= 24 then
            for i = 1, 5 do
                x, y, w, h = Layout.part(o, k * i / 6)
                p.rect(x, y, w, h, BLACK, .09 * a, Z.bar + 3, 2)
            end
        else
            p.skip(5)
        end
    end
    local function moveFlags(v, st, raw, now, dt)
        local chips = st.chips
        if type(raw) == 'string' then
            if st.flagRaw ~= raw then
                st.flagRaw, st.flagList = raw, {}
                for l in string.gmatch(raw, '[^\n]+') do insert(st.flagList, l) end
            end
            raw = st.flagList
        elseif type(raw) ~= 'table' then
            raw = {}
        end
        if #raw == 0 and #chips == 0 then return end
        for _, c in ipairs(chips) do c.on = false end
        for i, f in ipairs(raw) do
            local text, color = f, nil
            if type(f) == 'table' then text, color = f.text, f.color end
            text = tostring(text or '')
            if text ~= '' then
                local chip
                for _, c in ipairs(chips) do
                    if c.text == text and not c.on then chip = c break end
                end
                if not chip then
                    chip = {text = text, k = 0}
                    insert(chips, min(i, #chips + 1), chip)
                end
                chip.on, chip.color = true, color and rgb(color) or nil
            end
        end
        for i = #chips, 1, -1 do
            local c = chips[i]
            c.k = clamp(c.k + (c.on and dt or -dt) * 7, 0, 1)
            c.ease = 1 - (1 - c.k) ^ 3
            if c.k <= 0 and not c.on then remove(chips, i) end
            if not c.color then
                c.word = c.word or string.upper(c.text)
                c.color = tone(v, 'flagColor')
                for _, w in ipairs(v.cfg.flagTint and Library.flagColors or {}) do
                    if string.find(c.word, w[1], 1, true) then c.color = rgb(w[2]) break end
                end
            end
        end
    end
    local PILL, GAP = 15, 2
    local function sizeFlags(v, st, m, pill, flat, size)
        local w, h, tall = 0, 0, pill and PILL or size + 1
        for _, c in ipairs(st.chips) do
            c.w = pill and ceil(Layout.width(v, c.text, 11)) + 15 or Layout.width(v, c.text, size)
            if flat then
                w, h = w + (c.w + (pill and GAP or 6)) * c.ease, max(h, (tall + GAP) * c.ease)
            else
                w, h = max(w, c.w), h + (tall + (pill and GAP or 0)) * c.ease
            end
        end
        m.on, m.w, m.h = #st.chips > 0, w, h
    end
    local function drawFlags(p, st, o, pill, flat, size, a, font)
        local x, y, tall = o.x, o.y, pill and PILL or size + 1
        if pill and not flat then y = y + 1 end
        for _, c in ipairs(st.chips) do
            local k = c.ease
            local X, Y = x, y
            if not flat then
                if o.side == 'left' then X = x + o.w - c.w - 6 * (1 - k) else X = x - 6 * (1 - k) end
            end
            if pill then
                X, Y = px(X), px(Y)
                p.rect(X, Y, c.w, tall, {9, 9, 9}, .78 * a * k, Z.bar, 4)
                p.rect(X + 4, Y + 4, 2, tall - 8, c.color, a * k, Z.bar + 1, 1)
                p.text(c.text, X + 10, Y + 1, 11, mixc(c.color, WHITE, .3), a * k, Z.text, font, true)
            else
                p.text(c.text, X, Y, size, c.color, a * k, Z.text, font)
            end
            if flat then x = x + (c.w + (pill and GAP or 6)) * k else y = y + (tall + (pill and GAP or 0)) * k end
        end
    end
    local function drawBody(v, p, t, st, rig, b)
        local cfg, plain, a, col = v.cfg, skeet(v), b.a, b.col
        local x0, y0, x1, y1 = px(b.x0), px(b.y0), px(b.x1), px(b.y1)
        local w, h = x1 - x0, y1 - y0
        local kind = b.whole and cfg.boxStyle or 'off'
        if plain and kind ~= 'off' then kind = 'full' end
        p.rect(x0, y0, w, h, col, kind ~= 'off' and cfg.boxFill and not plain and .1 * a or 0, Z.fill)
        if b.cham then
            local ca = cfg.chamFill * a
            for _, l in ipairs(rig.links) do
                local i, j = l[1], l[2]
                local done = false
                if SX[i] and SX[j] then
                    local ax, ay, bx, by = SX[i], SY[i], SX[j], SY[j]
                    local dx, dy = bx - ax, by - ay
                    local m = sqrt(dx * dx + dy * dy)
                    if m > .5 then
                        done = true
                        local ux, uy = -dy / m * l[3] * b.f, dx / m * l[3] * b.f
                        local u, q = 1 / SZ[i], 1 / SZ[j]
                        p.quad(ax + ux * u, ay + uy * u, ax - ux * u, ay - uy * u, bx - ux * q, by - uy * q,
                            bx + ux * q, by + uy * q, b.cham, ca, Z.fill)
                    end
                end
                if not done then p.skip(1) end
            end
            if b.headR then p.circle(SX[rig.head], SY[rig.head], b.headR, nil, b.cham, ca, Z.fill, 20) else p.skip(1) end
        end
        local bones = cfg.skeleton and b.close and #rig.links > 0
        local depth = cfg.skelStyle == 'depth'
        local bw = depth and 2 or 1
        local near, span = 0, 1
        if bones and depth then
            local lo, hi = huge, -huge
            for i = 1, #rig.joints do
                if SX[i] then lo, hi = min(lo, SZ[i]), max(hi, SZ[i]) end
            end
            near, span = lo, max(hi - lo, .01)
        end
        local ring = cfg.headCircle and b.headR
        local L = max(4, floor(min(w, h) * .28))
        local skel = tone(v, 'skelColor')
        for pass = 1, 2 do
            local dark = pass == 1
            local z = dark and Z.edge or Z.line
            if kind == 'corners' then
                for i = 0, 3 do
                    local X, Y = i % 2 == 0 and x0 or x1, i < 2 and y0 or y1
                    local dx, dy = i % 2 == 0 and L or -L, i < 2 and L or -L
                    if dark then
                        edge(p, X, Y, X + dx, Y, 1, .8 * a, z)
                        edge(p, X, Y, X, Y + dy, 1, .8 * a, z)
                    else
                        p.line(X, Y, X + dx, Y, 1, col, a, z)
                        p.line(X, Y, X, Y + dy, 1, col, a, z)
                    end
                end
            elseif kind == 'full' then
                p.box(x0, y0, w, h, dark and 3 or 1, dark and BLACK or col, dark and .8 * a or a, z)
            end
            if bones and not (dark and plain) then
                for _, l in ipairs(rig.links) do
                    local i, j = l[1], l[2]
                    if SX[i] and SX[j] then
                        if dark then
                            edge(p, SX[i], SY[i], SX[j], SY[j], bw, .7 * a, z)
                        else
                            local k = depth and 1 - ((SZ[i] + SZ[j]) / 2 - near) / span * .75 or 1
                            p.line(SX[i], SY[i], SX[j], SY[j], bw, skel, k * a, z)
                        end
                    else
                        p.skip(1)
                    end
                end
            end
            if ring then
                p.circle(SX[rig.head], SY[rig.head], b.headR, dark and 3 or 1, dark and BLACK or col,
                    dark and .7 * a or a, z, 28)
            end
        end
        local M, O, sides, size = st.M, st.O, Layout.get(v), plain and 10 or 12
        local font = plain and FONT.pixel or FONT.id
        st.str = st.str or {}
        local S = st.str
        S.name = cfg.name and value(t.name, t) or ''
        S.weapon = cfg.weapon and value(t.weapon, t) or ''
        S.distance = cfg.distance and string.format('[%d]', floor(b.dist)) or ''
        moveFlags(v, st, cfg.flags and value(t.flags, t) or nil, b.now, b.dt)
        for _, id in ipairs({'name', 'weapon', 'distance'}) do
            local m = M[id]
            m.on, m.w, m.h = S[id] ~= '', Layout.width(v, S[id], size), size + 1
        end
        local pill = not plain and cfg.flagStyle ~= 'text'
        local flat = false
        for _, side in ipairs({'top', 'bottom'}) do
            for _, id in ipairs(sides[side]) do flat = flat or id == 'flags' end
        end
        sizeFlags(v, st, M.flags, pill, flat, size)
        local thick = plain and 2 or h < 45 and 2 or h < 120 and 3 or 4
        local hp, hpMax = value(t.health, t), value(t.maxHealth, t) or 100
        local armor, armorMax = value(t.armor, t), value(t.maxArmor, t) or 100
        M.health.on, M.health.t = cfg.healthBar and b.whole and hp ~= nil, thick
        local digits = hp and st.digits or 0
        if M.health.on and digits ~= #string.format('%d', clamp(max(hp, hpMax), 0, 1e6)) then
            digits = #string.format('%d', clamp(max(hp, hpMax), 0, 1e6))
            st.digits = digits
        end
        M.health.num = cfg.healthNumber and h >= 36 and max(18, digits * 6.5) or nil
        M.armor.on, M.armor.t, M.armor.num = cfg.armorBar and b.whole and armor ~= nil and armor > 0, thick, false
        Layout.place(O, sides, M, x0, y0, x1, y1)
        if b.move then b.move(M, O) end
        if hp then moveHealth(st, share(hp, hpMax), b.now, b.dt) end
        if M.health.on then
            local o = O.health
            drawBar(v, p, o, st.hp, st.ghost, t.shield and not plain and {235, 245, 255} or Layout.tint(v, st.hp), a,
                plain, b.now)
            local num = M.health.num and st.hp < .995 and string.format('%d', ceil(hp)) or ''
            local x, y = Layout.number(o, st.hp, Layout.width(v, num, plain and 10 or 11))
            p.text(num, x, y, plain and 10 or 11, plain and WHITE or {225, 225, 225}, a, Z.text, font)
        end
        if M.armor.on then
            drawBar(v, p, O.armor, share(armor, armorMax), nil, tone(v, 'armorColor'), a, plain, b.now)
        end
        for _, id in ipairs({'name', 'weapon', 'distance'}) do
            if M[id].on then p.text(S[id], O[id].x, O[id].y, size, plain and WHITE or col, a, Z.text, font) end
        end
        if M.flags.on then drawFlags(p, st, O.flags, pill, flat, size, a, font) end
    end
    local C = {ox = 0, oy = 0, oz = 0, cx = 0, cy = 0, f = 1, w = 0, h = 0}
    local NEAR = .5
    local function project(x, y, z)
        if not x then return nil end
        local dx, dy, dz = x - C.ox, y - C.oy, z - C.oz
        local d = dx * C.lx + dy * C.ly + dz * C.lz
        if d <= NEAR then return nil end
        return C.cx + (dx * C.rx + dy * C.ry + dz * C.rz) / d * C.f, C.cy - (dx * C.ux + dy * C.uy + dz * C.uz) / d * C.f,
            C.f / d
    end
    local function readCamera()
        local cam = workspace.CurrentCamera
        if not cam then return false end
        local cf, vp = cam.CFrame, cam.ViewportSize
        if not cf or not vp then return false end
        local o, r, u, l = cf.Position, cf.RightVector, cf.UpVector, cf.LookVector
        C.ox, C.oy, C.oz, C.rx, C.ry, C.rz = o.X, o.Y, o.Z, r.X, r.Y, r.Z
        C.ux, C.uy, C.uz, C.lx, C.ly, C.lz = u.X, u.Y, u.Z, l.X, l.Y, l.Z
        C.w, C.h = vp.X, vp.Y
        local a, seenA = WorldToScreen(o + l * 100)
        local b, seenB = WorldToScreen(o + l * 100 + r * 2)
        if seenA and seenB and b.X - a.X > 1 then
            C.cx, C.cy, C.f = a.X, a.Y, (b.X - a.X) * 50
        else
            C.cx, C.cy, C.f = C.w / 2, C.h / 2, C.h / 2 / math.tan(math.rad(cam.FieldOfView or 70) / 2)
        end
        return true
    end
    local function push(list, e, most)
        insert(list, 1, e)
        list[most + 1] = nil
    end
    local function hit(v, target, damage, o)
        o = o or {}
        local now, cfg = os.clock(), v.cfg
        local st = v.state[target] or type(target) == 'table' and target.id ~= nil and v.state[target.id] or nil
        local x, y, z
        if o.pos then x, y, z = xyz(o.pos)
        elseif st and st.hx then
            if o.head then x, y, z = st.hx, st.hy, st.hz else x, y, z = st.wx, st.wy, st.wz end
        elseif target ~= nil and not st and (type(target) ~= 'table' or target[1]) and type(target) ~= 'string'
            and type(target) ~= 'number' then
            x, y, z = xyz(target)
        end
        local col = o.head and 'headColor' or 'hitColor'
        local size = clamp(.7 + (damage or 0) / 60, .8, 1.8) * (o.head and 1.3 or 1)
        v.marker = {at = now, col = o.kill and 'killColor' or col, size = o.kill and 1.8 or o.head and 1.4 or 1,
            time = o.kill and .45 or .25}
        if st then st.flash, st.flashCol = now, col end
        if x then
            push(v.bursts, {at = now, x = x, y = y, z = z, col = col, seed = math.random() * 6.28, size = size}, 6)
            if damage then
                push(v.numbers, {at = now, x = x, y = y + 1, z = z, col = o.kill and 'killColor' or col,
                    text = tostring(px(damage)), drift = math.random(-16, 16), big = o.head or o.kill}, 16)
            end
        end
        if o.kill and cfg.killShatter and st and st.bones then
            local parts = {}
            local function away(d) return d * 3.5 + (math.random() - .5) * 5 end
            for _, l in ipairs(st.rig.links) do
                local p, q = st.bones[l[1]], st.bones[l[2]]
                if p and q then
                    local mx, my, mz = (p[1] + q[1]) / 2, (p[2] + q[2]) / 2, (p[3] + q[3]) / 2
                    insert(parts, {mx, my, mz, (q[1] - p[1]) / 2, (q[2] - p[2]) / 2, (q[3] - p[3]) / 2,
                        away(mx - st.wx), away(my - st.wy) + 5, away(mz - st.wz), (math.random() - .5) * 14})
                end
            end
            push(v.shatters, {at = now, parts = parts}, 3)
        end
    end
    local function drawHits(v, now)
        local cfg, p = v.cfg, pen
        for i, b in ipairs(v.bursts) do
            local k = (now - b.at) / .38
            local x, y, scale
            if k < 1 and cfg.hitBurst then x, y, scale = project(b.x, b.y, b.z) end
            if x then
                begin('burst' .. i)
                local out, col = 1 - (1 - k) ^ 3, tone(v, b.col)
                local R = clamp(scale * 1.6, 12, 70) * b.size
                p.circle(x, y, R * (.25 + .75 * out), 1 + 3 * (1 - k), col, (1 - k) * .8, Z.world, 32)
                for n = 1, 8 do
                    local ang, reach = b.seed + n * pi / 4, R * (n % 2 == 0 and 1.35 or .95)
                    local c, s = cos(ang), sin(ang)
                    local r1, r0 = reach * out, reach * max(0, out - .45 * (1 - k))
                    p.line(x + c * r0, y + s * r0, x + c * r1, y + s * r1, 2.5 * (1 - k) + .5, col, 1 - k * k, Z.world)
                end
            end
        end
        for i, sh in ipairs(v.shatters) do
            local age = now - sh.at
            if age < 1 and cfg.killShatter then
                begin('shatter' .. i)
                local slow = (1 - exp(-3 * age)) / 3
                local col = mixc(tone(v, 'hitColor'), tone(v, 'killColor'), min(1, age * 5))
                for _, q in ipairs(sh.parts) do
                    local x, y, z = q[1] + q[7] * slow, q[2] + q[8] * slow - 9 * age * age, q[3] + q[9] * slow
                    local c, s = cos(q[10] * age), sin(q[10] * age)
                    local hx, hy, hz = q[4] * c - q[5] * s, q[4] * s + q[5] * c, q[6]
                    local ax, ay = project(x - hx, y - hy, z - hz)
                    local bx, by = project(x + hx, y + hy, z + hz)
                    if ax and bx then p.line(ax, ay, bx, by, 3 - 2 * age, col, 1 - age * age, Z.world) else p.skip(1) end
                end
            end
        end
        if cfg.damageNumbers then
            for i, n in ipairs(v.numbers) do
                local k = now - n.at
                local x, y
                if k < 1 then x, y = project(n.x, n.y, n.z) end
                if x then
                    begin('number' .. i)
                    local up, size = 1 - (1 - k) ^ 3, n.big and 19 or 15
                    if k < .12 then size = size + floor((1 - k / .12) * 5) end
                    p.text(n.text, x + n.drift * up - Layout.width(v, n.text, size, FONT.id) / 2, y - 14 - 38 * up, size,
                        tone(v, n.col), k < .6 and 1 or 1 - (k - .6) / .4, Z.hit + 2, FONT.id)
                end
            end
        end
        local m = v.marker
        local k = m and (now - m.at) / m.time or 1
        if m and k < 1 and cfg.hitMarker then
            begin('marker')
            local g = 6 + 9 * m.size * (1 - (1 - k) ^ 3)
            local e, col = g + 8 * m.size, tone(v, m.col)
            for i = 1, 4 do
                local x, y = (i == 1 or i == 4) and .7071 or -.7071, i <= 2 and .7071 or -.7071
                p.line(C.cx + x * (g - 1), C.cy + y * (g - 1), C.cx + x * (e + 1), C.cy + y * (e + 1), 4, BLACK,
                    (1 - k * k) * .7, Z.hit)
                p.line(C.cx + x * g, C.cy + y * g, C.cx + x * e, C.cy + y * e, 2, col, 1 - k * k, Z.hit + 1)
            end
        end
        if cfg.hurtArrows then
            for i, h in ipairs(v.hurts) do
                local k = (now - h.at) / 1.4
                if k < 1 then
                    begin('hurt' .. i)
                    local dx, dy, dz = h.x - C.ox, h.y - C.oy, h.z - C.oz
                    local side, front = dx * C.rx + dy * C.ry + dz * C.rz, dx * C.lx + dy * C.ly + dz * C.lz
                    local d = sqrt(side * side + front * front)
                    local ux, uy = 0, -1
                    if d > .01 then ux, uy = side / d, -front / d end
                    local tx, ty = C.cx + ux * 112, C.cy + uy * 112
                    local a = k < .1 and k * 10 or 1 - (k - .1) / .9
                    for s = -1, 1, 2 do
                        local ex, ey = tx - ux * 15 - uy * 24 * s, ty - uy * 15 + ux * 24 * s
                        p.line(tx, ty, ex, ey, 6, BLACK, .6 * a, Z.hit)
                        p.line(tx, ty, ex, ey, 4, tone(v, 'hurtColor'), a, Z.hit + 1)
                    end
                end
            end
        end
    end
    local function segment(ax, ay, az, bx, by, bz)
        local cut = NEAR + .05
        local d0 = (ax - C.ox) * C.lx + (ay - C.oy) * C.ly + (az - C.oz) * C.lz - cut
        local d1 = (bx - C.ox) * C.lx + (by - C.oy) * C.ly + (bz - C.oz) * C.lz - cut
        if d0 <= 0 and d1 <= 0 then return nil end
        if d0 < 0 then
            local k = d0 / (d0 - d1)
            ax, ay, az = ax + (bx - ax) * k, ay + (by - ay) * k, az + (bz - az) * k
        elseif d1 < 0 then
            local k = d1 / (d1 - d0)
            bx, by, bz = bx + (ax - bx) * k, by + (ay - by) * k, bz + (az - bz) * k
        end
        local x0, y0 = project(ax, ay, az)
        local x1, y1 = project(bx, by, bz)
        if x0 and x1 then return x0, y0, x1, y1 end
    end
    local function drawTracers(v, now)
        local cfg, life = v.cfg, max(.05, v.cfg.tracerTime)
        for i = #v.beams, 1, -1 do
            local b = v.beams[i]
            local k = (now - b.at) / life
            if k >= 1 or not cfg.tracers then
                remove(v.beams, i)
            else
                begin('beam' .. b.n)
                local a, col = k < .75 and 1 or 1 - (k - .75) * 4, b.col or tone(v, 'tracerColor')
                local x0, y0, x1, y1 = segment(b[1], b[2], b[3], b[4], b[5], b[6])
                if x0 then
                    edge(pen, x0, y0, x1, y1, 1, .7 * a, Z.world)
                    pen.line(x0, y0, x1, y1, 1, col, a, Z.world + 1)
                end
            end
        end
    end
    local MOST = 96
    local function drawPath(v, id, q, now)
        local pts, n = q.points, #q.points
        if n < 2 then return end
        begin('path' .. tostring(id))
        local col = q.color and rgb(q.color) or tone(v, q.good and 'readyColor' or 'pathColor')
        local skip = max(1, ceil((n - 1) / MOST))
        local x0, y0 = project(xyz(pts[1]))
        for i = 1, ceil((n - 1) / skip) do
            local at = min(i * skip + 1, n)
            local x1, y1 = project(xyz(pts[at]))
            if x0 and x1 then
                local a = 1 - .55 * at / n
                pen.line(x0, y0, x1, y1, 7, col, a * .12, Z.world)
                edge(pen, x0, y0, x1, y1, 1, a * .55, Z.world + 1)
                pen.line(x0, y0, x1, y1, 1, col, a, Z.world + 2)
            else
                pen.skip(3)
            end
            x0, y0 = x1, y1
        end
        for i = 1, min(8, #(q.bounces or {})) do
            local x, y = project(xyz(q.bounces[i]))
            if x then
                pen.circle(x, y, 4, nil, BLACK, 1, Z.world + 3, 16)
                pen.circle(x, y, 2.5, nil, col, 1, Z.world + 4, 16)
            else
                pen.skip(2)
            end
        end
        if q.ring == false then return end
        local ex, ey, ez = xyz(pts[n])
        if not ex then return end
        local r = (q.radius or 1.6) * (1 + .09 * sin(now * 4))
        x0, y0 = project(ex + r, ey, ez)
        for i = 1, 32 do
            local x1, y1 = project(ex + cos(i * pi / 16) * r, ey, ez + sin(i * pi / 16) * r)
            if x0 and x1 then
                edge(pen, x0, y0, x1, y1, 1, .6, Z.world + 1)
                pen.line(x0, y0, x1, y1, 1, col, .95, Z.world + 2)
            else
                pen.skip(2)
            end
            x0, y0 = x1, y1
        end
        local x, y = project(ex, ey, ez)
        if x then
            pen.circle(x, y, 4.5, nil, BLACK, 1, Z.world + 3, 20)
            pen.circle(x, y, 3, nil, col, 1, Z.world + 4, 20)
            local text = value(q.text, q)
            if text then
                pen.text(text, x - Layout.width(v, text, 12, FONT.id) / 2, y + 9, 12, WHITE, 1, Z.world + 5, FONT.id)
            end
        end
    end
    local function drawObject(v, id, g, now, warn)
        local cfg = v.cfg
        local x, y, z = xyz(value(g.pos, g) or g.part)
        if not x then return end
        local dist = sqrt((x - C.ox) ^ 2 + (y - C.oy) ^ 2 + (z - C.oz) ^ 2)
        local col = g.color and rgb(g.color) or tone(v, g.danger and 'dangerColor' or 'objectColor')
        local fuse = g.fuse and g.fuse > 0 and g.fuse or nil
        local left = fuse and max(0, fuse - (now - g.at))
        if g.trail then
            g.past = g.past or {}
            if now - (g.pastAt or 0) > .05 then
                g.pastAt = now
                push(g.past, {x, y, z}, 10)
            end
        end
        local sx, sy = project(x, y, z)
        local text = tostring(value(g.text, g) or id)
        local close = g.danger and dist < g.danger
        if cfg.objects and sx and dist <= cfg.objectDistance then
            begin('object' .. tostring(id))
            local px0, py0 = sx, sy
            for i, q in ipairs(g.trail and g.past or {}) do
                local tx, ty = project(q[1], q[2], q[3])
                if tx and px0 then pen.line(px0, py0, tx, ty, 2, col, .8 * (1 - i / 11), Z.world) else pen.skip(1) end
                px0, py0 = tx, ty
            end
            local r = 4 + (close and abs(sin(now * 10)) * 2 or 0)
            pen.circle(sx, sy, r + 1.5, nil, BLACK, .8, Z.world + 1, 20)
            pen.circle(sx, sy, r, nil, col, 1, Z.world + 2, 20)
            local s = string.format('%s [%d]', text, floor(dist)) .. (left and string.format('  %.1fs', left) or '')
            pen.text(s, sx - Layout.width(v, s, 12, FONT.id) / 2, sy - 23, 12, col, 1, Z.world + 3, FONT.id)
            if left then
                local k = left / fuse
                pen.rect(px(sx) - 16, px(sy) + 10, 32, 5, {9, 9, 9}, .82, Z.world + 1, 2)
                pen.rect(px(sx) - 15, px(sy) + 11, px(30 * k), 3, mixc({255, 40, 40}, {90, 255, 90}, k), 1, Z.world + 2, 1)
            end
        end
        if cfg.objectWarn and close then
            if not warn.dist or dist < warn.dist then warn.dist, warn.text, warn.left = dist, text, left end
            if warn.n >= 4 then return end
            warn.n = warn.n + 1
            local dx, dy, dz = x - C.ox, y - C.oy, z - C.oz
            local side, front = dx * C.rx + dy * C.ry + dz * C.rz, dx * C.lx + dy * C.ly + dz * C.lz
            local d = sqrt(side * side + front * front)
            local ux, uy = 0, -1
            if d > .01 then ux, uy = side / d, -front / d end
            local bx, by = C.cx + ux * 80, C.cy + uy * 80
            begin('danger' .. warn.n)
            pen.tri(bx + ux * 16, by + uy * 16, bx - uy * 9, by + ux * 9, bx + uy * 9, by - ux * 9, nil,
                tone(v, 'dangerColor'), .65 + .35 * sin(now * 18), Z.warn)
        end
    end
    local function drawWarning(v, warn)
        if not warn.dist then return end
        begin('dangertext')
        local s = string.format('%s  %d studs', warn.text, floor(warn.dist))
            .. (warn.left and string.format('  %.1fs', warn.left) or '')
        pen.text(s, C.cx - Layout.width(v, s, 16, FONT.id) / 2, C.cy + 130, 16, tone(v, 'dangerColor'), 1, Z.warn, FONT.id)
    end
    local ARMS = {
        cross = {{0, -1}, {1, 0}, {0, 1}, {-1, 0}},
        t = {{1, 0}, {0, 1}, {-1, 0}},
        x = {{.7071, -.7071}, {.7071, .7071}, {-.7071, .7071}, {-.7071, -.7071}},
    }
    local function drawCrosshair(v, now)
        local cfg = v.cfg
        if not cfg.cross then return end
        begin('cross')
        local x, y, th, op, col = C.w / 2, C.h / 2, cfg.crossThickness, cfg.crossOpacity, tone(v, 'crossColor')
        local out, style, gap = cfg.crossOutline and .8 * op or 0, cfg.crossStyle, cfg.crossGap
        if cfg.crossReact and v.marker then gap = gap + 6 * max(0, 1 - (now - v.marker.at) / .15) end
        local e = gap + cfg.crossSize
        for _, a in ipairs(ARMS[style] or {}) do
            pen.line(x + a[1] * (gap - 1), y + a[2] * (gap - 1), x + a[1] * (e + 1), y + a[2] * (e + 1), th + 2, BLACK,
                out, Z.cross)
            pen.line(x + a[1] * gap, y + a[2] * gap, x + a[1] * e, y + a[2] * e, th, col, op, Z.cross + 1)
        end
        if style == 'star' then
            local r = e + 7
            for i = 0, 5 do
                local up = i < 3 and -90 or 90
                local a, b = math.rad(up + i * 120), math.rad(up + (i + 1) * 120)
                local x0, y0, x1, y1 = x + cos(a) * r, y + sin(a) * r, x + cos(b) * r, y + sin(b) * r
                pen.line(x0, y0, x1, y1, th + 4, BLACK, out, Z.cross)
                pen.line(x0, y0, x1, y1, th + 2, tone(v, 'starColor'), op, Z.cross + 1)
                pen.line(x0, y0, x1, y1, max(1, th / 2), tone(v, 'starInner'), op, Z.cross + 2)
            end
        elseif style == 'circle' then
            pen.circle(x, y, e, th + 2, BLACK, out, Z.cross, 48)
            pen.circle(x, y, e, th, col, op, Z.cross + 1, 48)
        end
        if cfg.crossDot or style == 'dot' then
            pen.circle(x, y, cfg.crossDotSize + 1, nil, BLACK, out, Z.cross + 3, 20)
            pen.circle(x, y, cfg.crossDotSize, nil, style == 'star' and tone(v, 'starInner') or col, op, Z.cross + 4, 20)
        end
    end
    local function drawAim(v, now, dt)
        local cfg, t = v.cfg, v.aim
        local locked = t and t.locked
        v.lock = v.lock + ((locked and 1 or 0) - v.lock) * min(1, dt * 12)
        if cfg.showFov then
            begin('fov')
            pen.circle(C.cx, C.cy, cfg.aimFov, 3, BLACK, .25 + .2 * v.lock, Z.ring, 64)
            pen.circle(C.cx, C.cy, cfg.aimFov, 1, mixc(tone(v, 'fovColor'), tone(v, 'accent'), v.lock), .35 + .4 * v.lock,
                Z.ring + 1, 64)
        end
        if t and t.x and cfg.predLine and t.leadX then
            begin('pred')
            local col = tone(v, 'predColor')
            pen.circle(t.x, t.y, 3, nil, col, 1, Z.pred + 1, 16)
            if t.leadX ^ 2 + t.leadY ^ 2 > 4 then
                edge(pen, t.x - t.leadX, t.y - t.leadY, t.x, t.y, 2, .7, Z.pred)
                pen.line(t.x - t.leadX, t.y - t.leadY, t.x, t.y, 2, col, 1, Z.pred + 1)
            end
        end
        if locked and t.x and cfg.lockMarker then
            begin('mark')
            local r = 6 + sin(now * 7) * .8
            pen.circle(t.x, t.y, r, 3, BLACK, .6, Z.mark, 24)
            pen.circle(t.x, t.y, r, t.ready and 3 or 1, tone(v, t.ready and 'readyColor' or 'accent'), 1, Z.mark + 1, 24)
        end
        if locked and t.x and t.part and cfg.aimPart then
            begin('part')
            local s = string.upper(tostring(t.part))
            pen.text(s, t.x - Layout.width(v, s, 11, FONT.id) / 2, t.y + 11, 11,
                tone(v, t.ready and 'readyColor' or 'accent'), 1, Z.mark + 1, FONT.id)
        end
        if cfg.barrelDot and v.barrel then
            local x, y = project(xyz(v.barrel))
            if x then
                begin('barrel')
                pen.circle(x, y, 3, nil, BLACK, .8, Z.world, 16)
                pen.circle(x, y, 2, nil, tone(v, 'accent'), 1, Z.world + 1, 16)
            end
        end
        local info = cfg.info and value(v.info, v)
        if info then
            begin('info')
            pen.text(info, C.cx - Layout.width(v, info, 13, FONT.id) / 2, C.h - 120, 13, {230, 230, 235}, 1, Z.world, FONT.id)
        end
    end
    local function drawArrow(v, i, dx, dy, dist, col, a)
        begin('arrow' .. i)
        local m = sqrt(dx * dx + dy * dy)
        if m < 1e-3 then dx, dy, m = 0, 1, 1 end
        dx, dy = dx / m, dy / m
        local R, x, y = v.cfg.arrowRadius, C.cx, C.cy
        local bx, by = x + dx * R, y + dy * R
        local op = a * clamp(1.15 - dist / v.cfg.maxDistance, .35, 1)
        for pass = 1, 2 do
            pen.tri(x + dx * (R + 15), y + dy * (R + 15), bx - dy * 8, by + dx * 8, bx + dy * 8, by - dx * 8,
                pass == 1 and 3 or nil, pass == 1 and BLACK or col, pass == 1 and op * .8 or op, Z.arrow + pass - 1)
        end
    end
    local function watchHits(v, t, st, now)
        local hp = value(t.health, t)
        if not hp then return end
        local who = t.humanoid and t.humanoid.Address
        if who ~= st.lastOf then st.lastOf, st.last = who, nil end
        if st.last and hp < st.last - .5 and v.shotAt and now - v.shotAt < .35 and st.near and st.near < 60 then
            hit(v, t, st.last - hp, {kill = hp <= 0})
        end
        st.last = hp
    end
    local REACH = 25
    local function drawTarget(v, t, now, dt)
        local cfg = v.cfg
        local id = t.id == nil and t or t.id
        local st = v.state[id]
        if not st then
            st = newState()
            v.state[id] = st
        end
        local rig = t.rig
        if type(rig) ~= 'table' then
            rig = Library.rigs[rig or t.joints and (t.joints.UpperTorso and 'R15' or t.joints.Torso and 'R6') or 'Root']
        end
        if not rig then
            report(v, 'target', 'there is no rig called ' .. tostring(t.rig))
            return
        end
        if st.rig ~= rig then st.rig, st.src, st.ptrAt = rig, {}, {} end
        checkReader(t, st, rig, now)
        local hx, hy, hz = joint(t, st, rig, rig.head, now)
        if not hx and fast and not st.slowAt then
            st.nextCheck = min(st.nextCheck or 0, (st.checkedAt or 0) + 1)
        end
        if not hx then return end
        local dist = sqrt((hx - C.ox) ^ 2 + (hy - C.oy) ^ 2 + (hz - C.oz) ^ 2)
        if dist < 2.5 or dist > cfg.maxDistance then return end
        local enemy = t.enemy ~= false
        if not enemy and not cfg.teammates then return end
        if now - st.seen > .5 then st.a = 0 end
        st.seen = now
        st.a = cfg.fade and min(1, st.a + dt * 6) or 1
        local x0, y0, x1, y1 = huge, huge, -huge, -huge
        local close = dist <= cfg.skelDistance
        local whole, any, headR = true, false, nil
        for i = 1, #rig.joints do SX[i], WX[i] = false, false end
        st.near = huge
        for _, i in ipairs(close and rig.all or rig.far) do
            local x, y, z = hx, hy, hz
            if i ~= rig.head then x, y, z = joint(t, st, rig, i, now) end
            if x and (x - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2 < REACH * REACH then
                WX[i], WY[i], WZ[i] = x, y, z
                local sx, sy, scale = project(x, y, z)
                if sx then
                    local pad = (i == rig.head and .75 or .45) * scale
                    SX[i], SY[i], SZ[i], any = sx, sy, C.f / scale, true
                    if i == rig.head then headR = max(2.5, .65 * scale) end
                    x0, y0, x1, y1 = min(x0, sx - pad), min(y0, sy - pad), max(x1, sx + pad), max(y1, sy + pad)
                    st.near = min(st.near, sqrt((sx - C.cx) ^ 2 + (sy - C.cy) ^ 2))
                else
                    whole = false
                end
            end
        end
        local c = WX[rig.body] and rig.body or rig.head
        st.hx, st.hy, st.hz, st.wx, st.wy, st.wz = hx, hy, hz, WX[c] or hx, WX[c] and WY[c] or hy, WX[c] and WZ[c] or hz
        if cfg.killShatter and close then
            st.bones = {}
            for i = 1, #rig.joints do st.bones[i] = WX[i] and {WX[i], WY[i], WZ[i]} or false end
        end
        if v.autoHits and enemy then watchHits(v, t, st, now) end
        local seen = value(t.visible, t) ~= false
        st.vis = st.vis + ((seen and 1 or 0) - st.vis) * min(1, dt * 10)
        local a = st.a * (cfg.fade and clamp(1 - (dist - 400) / 1600, .55, 1) or 1)
        local col
        if t.color then col = rgb(t.color) elseif not enemy then col = tone(v, 'mateColor')
        elseif cfg.dimHidden then col = mixc(tone(v, 'hiddenColor'), tone(v, 'enemyColor'), st.vis)
        else col = tone(v, 'enemyColor') end
        local cham
        if cfg.chams and close then
            local base = not enemy and tone(v, 'mateColor') or mixc(tone(v, 'chamHidden'), tone(v, 'chamColor'), st.vis)
            cham = (CHAMS[cfg.chamStyle] or CHAMS.Solid)(base, now, st.seed)
        end
        local lit = st.flash and cfg.hitFlash and 1 - (now - st.flash) / .35 or 0
        if lit > 0 then
            local fc = tone(v, st.flashCol)
            col, a, cham = mixc(col, fc, lit), max(a, lit), cham and mixc(cham, fc, lit)
        end
        if any and x1 > 0 and y1 > 0 and x0 < C.w and y0 < C.h then
            if v.shown >= v.max then return end
            v.shown = v.shown + 1
            begin(st)
            local b = v.b
            b.x0, b.y0, b.x1, b.y1, b.whole, b.close, b.headR = x0, y0, x1, y1, whole, close, headR
            b.col, b.a, b.cham, b.f, b.dist, b.now, b.dt = col, a, cham, C.f, dist, now, dt
            drawBody(v, pen, t, st, rig, b)
            if cfg.snaplines and whole then
                local fx, fy = C.w / 2, cfg.snapFrom == 'top' and 0 or cfg.snapFrom == 'middle' and C.h / 2 or C.h
                local tx, ty = px((x0 + x1) / 2), cfg.snapFrom == 'top' and y0 or y1
                edge(pen, fx, fy, tx, ty, 1, .5 * a, Z.fill)
                pen.line(fx, fy, tx, ty, 1, col, .8 * a, Z.edge)
            end
            local ring = cfg.aimRings and value(t.ring, t)
            if ring then
                local rx, ry, scale = project(xyz(ring))
                if rx then
                    local r = max(3, .4 * scale)
                    pen.circle(rx, ry, r, 3.5, BLACK, .7 * a, Z.world, 20)
                    pen.circle(rx, ry, r, 1.5, tone(v, 'ringColor'), a, Z.world + 1, 20)
                end
            end
        elseif enemy and cfg.offscreen and v.arrows < v.max then
            v.arrows = v.arrows + 1
            local dx, dy, dz = hx - C.ox, hy - C.oy, hz - C.oz
            drawArrow(v, v.arrows, dx * C.rx + dy * C.ry + dz * C.rz, -(dx * C.ux + dy * C.uy + dz * C.uz), dist, col, a)
        end
    end
    local function try(v, what, f, ...)
        local ok, err = pcall(f, ...)
        if not ok then report(v, what, err) end
        return ok, err
    end
    local function draw(v, now, dt)
        local cfg = v.cfg
        local on = cfg.enabled and true or false
        if on and v.when then
            local ok, yes = try(v, 'when', v.when)
            on = ok and yes and true or false
        end
        if not v.running then return end
        if on then
            local ok, list = try(v, 'targets', value, v.targets, v)
            if not v.running then return end
            if ok and list ~= nil and type(list) ~= 'table' then report(v, 'targets', 'a list is needed, not a ' .. type(list)) end
            for _, t in ipairs(ok and type(list) == 'table' and list or {}) do
                try(v, 'target', drawTarget, v, t, now, dt)
                if not v.running then return end
            end
            try(v, 'hits', drawHits, v, now)
            try(v, 'tracers', drawTracers, v, now)
            if cfg.paths then
                for id, q in pairs(v.paths) do try(v, 'path', drawPath, v, id, q, now) end
            end
            if cfg.objects or cfg.objectWarn then
                local warn = {n = 0}
                for id, g in pairs(v.objects) do try(v, 'object', drawObject, v, id, g, now, warn) end
                try(v, 'warning', drawWarning, v, warn)
            end
            try(v, 'aim', drawAim, v, now, dt)
        end
        try(v, 'crosshair', drawCrosshair, v, now)
    end
    local function step(v)
        local now = os.clock()
        local dt = clamp(now - v.last, 0, .1)
        v.last = now
        tick = tick + 1
        scopes, free = v.scopes, v.free
        v.shown, v.arrows = 0, 0
        if v.follow then try(v, 'menu', v.follow) end
        if v.autoHits and ismouse1pressed and ismouse1pressed() then v.shotAt = now end
        local ok, there = try(v, 'camera', readCamera)
        if ok and there then try(v, 'frame', draw, v, now, dt) end
        sweep()
        if now - v.cleanAt > 1 then
            v.cleanAt = now
            for id, st in pairs(v.state) do
                if now - st.seen > 2 then v.state[id] = nil end
            end
        end
        v.ms = v.ms * .95 + (os.clock() - now) * 50
    end
    local later, running = {}, nil
    local function frame(v)
        if not v.running then return end
        if running then
            if v ~= running then insert(later, v) end
            return
        end
        running, v.busy = v, true
        try(v, 'frame', step, v)
        running, v.busy = nil, false
        if not v.running then v:clear() end
        local q = remove(later, 1)
        if q then frame(q) end
    end
    local all = {}
    function Library.new(o)
        o = o or {}
        local cfg = o.cfg or {}
        for k, x in pairs(DEFAULTS) do
            if cfg[k] == nil then
                if type(x) == 'table' then x = {x[1], x[2], x[3]} end
                cfg[k] = x
            end
        end
        local v = {cfg = cfg, targets = o.targets or {}, max = o.max or 40, autoHits = o.autoHits, when = o.when,
            state = {}, tones = {}, scopes = {}, free = {}, b = {}, bursts = {}, shatters = {}, numbers = {}, hurts = {},
            beams = {}, paths = {}, objects = {}, shown = 0, arrows = 0, lock = 0, last = os.clock(), cleanAt = 0, ms = 0,
            beam = 0, running = true}
        function v:frame() frame(self) end
        function v:hit(target, damage, opt) hit(self, target, damage, opt) end
        function v:hurt(from)
            local x, y, z = xyz(from)
            if x then push(self.hurts, {at = os.clock(), x = x, y = y, z = z}, 6) end
        end
        function v:tracer(from, to, color)
            if not self.cfg.tracers then return end
            local a, b, c = xyz(from)
            local d, e, f = xyz(to)
            if not a or not d then return end
            self.beam = self.beam % 32 + 1
            for i = #self.beams, 1, -1 do
                if self.beams[i].n == self.beam then remove(self.beams, i) end
            end
            insert(self.beams, {a, b, c, d, e, f, n = self.beam, at = os.clock(), col = color and rgb(color)})
        end
        function v:path(id, points, opt)
            if not points then self.paths[id] = nil return end
            local q = {points = points}
            for k, x in pairs(opt or {}) do q[k] = x end
            self.paths[id] = q
        end
        function v:object(id, opt)
            if opt then opt.at = opt.at or os.clock() end
            self.objects[id] = opt
        end
        function v:project(p) return project(xyz(p)) end
        function v:stats()
            local drawn = 0
            for _, s in pairs(self.scopes) do
                for i = 1, #s.list do
                    if s.list[i] and s.list[i].c.Visible then drawn = drawn + 1 end
                end
            end
            return {players = self.shown, arrows = self.arrows, drawings = drawn, made = count.made,
                writes = count.writes, ms = self.ms, fast = fast == true}
        end
        function v:stop()
            if not self.running then return end
            self.running = false
            if self.conn then pcall(function() self.conn:Disconnect() end) end
            for i, x in ipairs(all) do
                if x == self then remove(all, i) break end
            end
            if not self.busy then self:clear() end
        end
        function v:clear()
            local function drop(o) if o then pcall(function() o.d:Remove() end) end end
            for _, s in pairs(self.scopes) do
                for i = 1, #s.list do drop(s.list[i]) end
            end
            for _, f in pairs(self.free) do
                for _, d in ipairs(f) do drop(d) end
            end
            self.scopes, self.free = {}, {}
        end
        insert(all, v)
        if o.loop ~= false then
            v.conn = game:GetService('RunService').RenderStepped:Connect(function()
                if v.running then try(v, 'frame', frame, v) end
            end)
        end
        return v
    end
    function Library.stopAll()
        for i = #all, 1, -1 do all[i]:stop() end
    end
    function Library.players(o)
        o = o or {}
        local Players = game:GetService('Players')
        local known, order, list = {}, {}, {}
        local listAt, turn = 0, 0
        local function team(p)
            local x = p.Team
            return x and x.Name
        end
        local function refresh(v, t)
            local char = t.char
            if t.player then char = t.player.Character end
            local hum = char and char:FindFirstChildOfClass('Humanoid')
            local ok = hum ~= nil and char:FindFirstChild('Head') ~= nil
            if ok and (hum.Health or 0) <= 0 then
                t.diedAt = t.diedAt or os.clock()
                ok = t.ok and os.clock() - t.diedAt < .1
            else
                t.diedAt = nil
            end
            t.ok = ok
            if not ok then return end
            t.char, t.humanoid = char, hum
            local rig = char:FindFirstChild('UpperTorso') and 'R15' or char:FindFirstChild('Torso') and 'R6' or 'Root'
            t.rig = rig
            for name in pairs(t.joints) do t.joints[name] = nil end
            for _, j in ipairs(Library.rigs[rig].joints) do t.joints[j.part] = char:FindFirstChild(j.part) end
            t.maxHealth = hum.MaxHealth
            local tool = char:FindFirstChildOfClass('Tool')
            t.weapon = tool and tool.Name or nil
            if o.enemy then
                local fine, yes = pcall(o.enemy, t.player, char)
                if not fine then report(v, 'enemy', yes) end
                t.enemy = not fine or yes and true or false
            elseif t.player then
                local mine = Players.LocalPlayer and team(Players.LocalPlayer)
                t.enemy = mine == nil or team(t.player) ~= mine
            else
                t.enemy = true
            end
            if o.change then
                local fine, err = pcall(o.change, t, char)
                if not fine then report(v, 'change', err) end
            end
        end
        local function health(t) return t.humanoid.Health end
        local function add(v, id, name, player, char, now)
            local t = known[id]
            if not t then
                t = {id = id, name = name, joints = {}, player = player, char = char, health = health}
                known[id] = t
                insert(order, t)
                refresh(v, t)
            end
            t.at = now
        end
        return function(v)
            local now = os.clock()
            if now - listAt > 1 then
                listAt = now
                local me = Players.LocalPlayer
                for _, p in ipairs(Players:GetPlayers()) do
                    local name = p.Name
                    if name and not (me and name == me.Name) then add(v, 'p' .. name, name, p, nil, now) end
                end
                for _, f in ipairs(o.folders or {}) do
                    for _, m in ipairs(f:GetChildren()) do
                        if m.ClassName == 'Model' and m.Address then add(v, 'm' .. m.Address, m.Name, nil, m, now) end
                    end
                end
                for i = #order, 1, -1 do
                    if order[i].at ~= now then
                        known[order[i].id] = nil
                        remove(order, i)
                    end
                end
            end
            for _ = 1, min(2, #order) do
                turn = turn % #order + 1
                refresh(v, order[turn])
            end
            list = {}
            for _, t in ipairs(order) do
                if t.ok then insert(list, t) end
            end
            return list
        end
    end
    function Library.dummies()
        local at, list = nil, {}
        local WHO = {{'Alex', 14, -7, true, 'AK-74M', 100}, {'Sam', 22, 1, true, 'M4A1', 62}, {'Kim', 34, 12, true, 'MP5', 24},
            {'Robin', 26, -17, false, 'HK 416', 88}}
        for i, w in ipairs(WHO) do
            list[i] = {id = 'dummy' .. i, name = w[1], enemy = w[4], weapon = w[5], rig = 'R15', joints = {}, health = w[6],
                maxHealth = 100, armor = i == 2 and 70 or i == 3 and 30 or 0, maxArmor = 100, flags = i == 2 and {'RELOADING'} or
                i == 3 and {'CROUCHED', 'LOW'} or nil}
        end
        return function()
            if C.f <= 1 then return {} end
            if not at then at = {C.ox, C.oy, C.oz, C.lx, C.lz, C.rx, C.rz} end
            local now, m = os.clock(), max(.05, sqrt(at[4] ^ 2 + at[5] ^ 2))
            for i, t in ipairs(list) do
                local w = WHO[i]
                local step, side = now * 5 + i, w[3] + sin(now * .5 + i * 2) * 2
                local X = at[1] + at[4] / m * w[2] + at[6] * side
                local Y, Z0 = at[2] - 4.5, at[3] + at[5] / m * w[2] + at[7] * side
                local yaw = now * .3 + i * 2
                local c, s = cos(yaw), sin(yaw)
                local function P(r, u, f) return {X + c * r + s * f, Y + u, Z0 - s * r + c * f} end
                local a, b = sin(step) * .55, -sin(step) * .55
                local up = abs(cos(step)) * .12
                local J = t.joints
                J.Head, J.Neck, J.Chest, J.Hips = P(0, 4.75 + up, 0), P(0, 4.05 + up, 0), P(0, 3.4 + up, 0), P(0, 2.4 + up, 0)
                J.LeftUpperArm, J.LeftLowerArm, J.LeftHand = P(-.95, 3.7 + up, b * .3), P(-1.15, 2.9 + up, b * .8),
                    P(-1.1, 2.25 + up, b * 1.3 + .25)
                J.RightUpperArm, J.RightLowerArm, J.RightHand = P(.95, 3.7 + up, a * .3), P(1.15, 2.9 + up, a * .8),
                    P(1.1, 2.25 + up, a * 1.3 + .25)
                J.LeftUpperLeg, J.LeftLowerLeg, J.LeftFoot = P(-.42, 1.9 + up, a * .4), P(-.45, 1.05, a), P(-.45, .15 + max(0, a) * .4, a * 1.5)
                J.RightUpperLeg, J.RightLowerLeg, J.RightFoot = P(.42, 1.9 + up, b * .4), P(.45, 1.05, b), P(.45, .15 + max(0, b) * .4, b * 1.5)
                t.visible = sin(now * .4 + i) > -.5
            end
            return list
        end
    end
    local function previewPen(D)
        local p = {}
        function p.skip() end
        function p.line(x0, y0, x1, y1, w, c, a) D.line(x0, y0, x1, y1, c, a, w) end
        function p.rect(x, y, w, h, c, a, _, r) D.fill(x, y, w, h, r or 0, c, a) end
        function p.box(x, y, w, h, th, c, a)
            local e = (th - 1) / 2
            D.fill(x - e, y - e, w + 2 * e, th, 0, c, a)
            D.fill(x - e, y + h - e - 1, w + 2 * e, th, 0, c, a)
            D.fill(x - e, y - e + th, th, h + 2 * e - 2 * th, 0, c, a)
            D.fill(x + w - e - 1, y - e + th, th, h + 2 * e - 2 * th, 0, c, a)
        end
        function p.circle(x, y, r, th, c, a)
            if th then D.ring(x, y, r + .5, c, a, th) else D.disc(x, y, r, c, a) end
        end
        function p.quad(x0, y0, x1, y1, x2, y2, x3, y3, c, a) D.quad(x0, y0, x1, y1, x2, y2, x3, y3, c, a) end
        function p.text(s, x, y, size, c, a) D.text(s, x, y + size * .845, size / 1.1, c, a) end
        return p
    end
    local POSE = {Head = {0, 5.1}, Neck = {0, 4.4}, Chest = {0, 3.7}, Hips = {0, 2.7}, LeftUpperArm = {-.8, 4},
        LeftLowerArm = {-1.05, 3.1}, LeftHand = {-.95, 2.3}, RightUpperArm = {.8, 4}, RightLowerArm = {1.05, 3.1},
        RightHand = {.95, 2.3}, LeftUpperLeg = {-.38, 2.3}, LeftLowerLeg = {-.45, 1.25}, LeftFoot = {-.5, .2},
        RightUpperLeg = {.38, 2.3}, RightLowerLeg = {.45, 1.25}, RightFoot = {.5, .2}}
    local function dropAt(v, id, x, y, x0, y0, x1, y1, M, O)
        local nx, ny = (x - (x0 + x1) / 2) / ((x1 - x0) / 2), (y - (y0 + y1) / 2) / ((y1 - y0) / 2)
        local side = abs(nx) > abs(ny) and (nx < 0 and 'left' or 'right') or ny < 0 and 'top' or 'bottom'
        local sides = {}
        for _, s in ipairs(Layout.SIDES) do
            sides[s] = {}
            for _, i in ipairs(Layout.get(v)[s]) do
                if i ~= id then insert(sides[s], i) end
            end
        end
        local at = 1
        for k, i in ipairs(sides[side]) do
            if M[i].on and (Layout.BAR[i] or false) == (Layout.BAR[id] or false) then
                local o = O[i]
                local mx, my = o.x + o.w / 2, o.y + o.h / 2
                local after
                if side == 'top' then after = y < my elseif side == 'bottom' then after = y > my
                elseif not Layout.BAR[id] then after = y > my
                elseif side == 'left' then after = x < mx else after = x > mx end
                if after then at = k + 1 end
            end
        end
        insert(sides[side], at, id)
        return sides
    end
    function Library.preview(v, ui, card, o)
        o = o or {}
        local D, rig, st = ui.draw, Library.rigs.R15, newState()
        local p, last, S = previewPen(D), os.clock(), 27
        local pos, held, gx, gy, moved = {}, nil, 0, 0, false
        local item
        local health = 100
        local t = {name = o.name or 'Player', weapon = o.weapon or 'AK-47', flags = o.flags or {'RELOADING', 'LOW'},
            health = function() return health end, armor = 60}
        local function take(str) v.cfg.espLayout = str end
        item = card:custom({id = o.id or 'v_layout', h = 350, value = v.cfg.espLayout, change = take, draw = function(x, y, w)
            local cfg, now = v.cfg, os.clock()
            local dt = clamp(now - last, 0, .1)
            last = now
            health = 55 + 45 * sin(now * .7)
            local cx, foot = x + floor(w / 2), y + 240
            for i, j in ipairs(rig.joints) do
                SX[i], SY[i], SZ[i] = cx + POSE[j.name][1] * S, foot - POSE[j.name][2] * S, 1
            end
            local x0, y0, x1, y1 = px(cx - 1.55 * S), px(foot - 5.85 * S), px(cx + 1.55 * S), px(foot + .3 * S)
            local function move(M, O)
                local over
                for e = 0, 4, 4 do
                    for _, id in ipairs(Layout.IDS) do
                        local q = pos[id]
                        if not held and not over and M[id].on and q
                            and D.hot(q[1] + x - e, q[2] + y - e, q[3] + 2 * e, q[4] + 2 * e) then over = id end
                    end
                end
                local state, mx, my = D.drag(o.id or 'v_layout', over ~= nil)
                if state == 'start' then held, gx, gy, moved = over, mx, my, false end
                if not state then held = nil end
                if held and (mx - gx) ^ 2 + (my - gy) ^ 2 > 16 then moved = true end
                if held and moved then
                    local sides = dropAt(v, held, mx, my, x0, y0, x1, y1, M, O)
                    if state == 'drop' then
                        local str = Layout.write(sides)
                        item:set(str ~= Layout.write(Layout.read('', skeet(v) and Layout.skeet or Layout.phook))
                            and str or '')
                    end
                    Layout.place(O, sides, M, x0, y0, x1, y1)
                end
                if state == 'drop' then held = nil end
                local grab = moved and held or nil
                for _, id in ipairs(Layout.IDS) do
                    local part = O[id]
                    if not M[id].on then
                        pos[id] = nil
                    else
                        local want = {part.x - x, part.y - y, part.w, part.h}
                        if grab == id then want[1], want[2] = mx - x - part.w / 2, my - y - part.h / 2 end
                        local q = pos[id] or want
                        pos[id] = q
                        local k = 1 - exp(-(grab == id and 40 or 16) * dt)
                        for i = 1, 4 do
                            q[i] = q[i] + (want[i] - q[i]) * k
                            if abs(want[i] - q[i]) < .3 then q[i] = want[i] end
                        end
                        part.x, part.y, part.w, part.h = px(q[1] + x), px(q[2] + y), max(1, px(q[3])), max(1, px(q[4]))
                        if Layout.BAR[id] and grab == id then part.side = part.w > part.h and 'top' or 'left' end
                        local lit = grab == id and .3 or over == id and .16 or 0
                        D.fill(part.x - 3, part.y - 1, part.w + 6, part.h + 2, 3, D.accent(), lit)
                    end
                end
            end
            local chams = cfg.chams and (CHAMS[cfg.chamStyle] or CHAMS.Solid)(tone(v, 'chamColor'), now, .4) or nil
            drawBody(v, p, t, st, rig, {x0 = x0, y0 = y0, x1 = x1, y1 = y1, whole = true, close = true, headR = .65 * S,
                col = tone(v, 'enemyColor'), a = cfg.enabled and 1 or .3, cham = chams, f = S, dist = 84, now = now, dt = dt,
                move = move})
            D.textC('Drag a part to any side of the box', x + w / 2, y + 340, 10, D.colors.low, 1)
        end})
        take(item:get() or '')
        return item
    end
    function Library.menu(v, ui, o)
        o = o or {}
        local cfg, gone, items = v.cfg, {}, {}
        for _, f in ipairs(o.hide or {}) do gone[f] = true end
        local watched = {}
        local function watch(item, i, f)
            local c = (ui.colors[item.id] or {})[i] or {}
            insert(watched, {c[1], c[2], c[3], id = item.id, i = i, f = f})
            cfg[f] = (item:getColor(i))
        end
        v.follow = function()
            for _, w in ipairs(watched) do
                local c = (ui.colors[w.id] or {})[w.i]
                if c and (c[1] ~= w[1] or c[2] ~= w[2] or c[3] ~= w[3]) then
                    cfg[w.f] = {c[1], c[2], c[3]}
                    w[1], w[2], w[3] = c[1], c[2], c[3]
                end
            end
        end
        local function without(colors)
            local left = {}
            for _, c in ipairs(colors or {}) do
                if not gone[c[2]] then insert(left, c) end
            end
            return #left > 0 and left or nil
        end
        local function finish(f, item, colors, take)
            items[f] = item
            take(item:get())
            for i, c in ipairs(colors or {}) do watch(item, i, c[2]) end
            return item
        end
        local function dots(colors)
            local out = {}
            for i, c in ipairs(colors or {}) do
                local k = tone(v, c[2])
                out[i] = {name = c[1], color = {px(k[1]), px(k[2]), px(k[3])}}
            end
            return out
        end
        local function recolor(colors)
            return function(i, c) cfg[colors[i][2]] = {c[1], c[2], c[3]} end
        end
        local function toggle(at, f, text, tip, colors)
            if gone[f] then return nil end
            colors = without(colors)
            local function take(x) cfg[f] = x and true or false end
            return finish(f, at:toggle({id = 'v_' .. f, text = text, tip = tip, value = cfg[f], change = take,
                colors = colors and dots(colors), recolor = colors and recolor(colors)}), colors, take)
        end
        local function slider(at, f, text, lo, hi, unit, tip, step)
            if gone[f] then return nil end
            step = step or 1
            local start, endless = cfg[f], not (abs(cfg[f]) < 1e9)
            if endless then start = hi else lo, hi = min(lo, start), max(hi, start) end
            local function take(x)
                if endless and x == hi then return end
                cfg[f], endless = x, false
            end
            return finish(f, at:slider({id = 'v_' .. f, text = text, tip = tip, min = lo, max = hi, step = step,
                decimals = step < .1 and 2 or step < 1 and 1 or 0, unit = unit, value = start, change = take}), nil, take)
        end
        local function choice(at, f, text, names, tip, width)
            if gone[f] then return nil end
            local labels, now = {}, nil
            for i, n in ipairs(names) do
                labels[i] = n[1]
                if n[2] == cfg[f] then now = n[1] end
            end
            local item
            local function take(x)
                for _, n in ipairs(names) do
                    if n[1] == x then
                        cfg[f] = n[2]
                        return
                    end
                end
                for _, n in ipairs(names) do
                    if n[2] == x then
                        cfg[f] = x
                        item:set(n[1], true)
                    end
                end
            end
            item = at:dropdown({id = 'v_' .. f, text = text, tip = tip, options = labels,
                value = now or labels[1], change = take, width = width})
            return finish(f, item, nil, take)
        end
        local function on(f, is)
            return function()
                if is then return cfg[f] == is end
                return cfg[f] and true or false
            end
        end
        local group, pages = o.group or 'Visuals', o.pages or {}
        local function page(id, name, icon)
            return pages[id] or ui:addPage({id = 'v_' .. id, name = name, icon = icon, group = group})
        end
        do
            local pg = page('players', 'Players', 'players')
            local c = pg:card({title = 'Players'})
            toggle(c, 'enabled', 'Enabled', 'Everything except the crosshair.')
            choice(c, 'theme', 'Look', {{'pHook', 'phook'}, {'Skeet', 'skeet'}})
            choice(c, 'boxStyle', 'Box', {{'Corners', 'corners'}, {'Full', 'full'}, {'Off', 'off'}},
                'The Skeet look always has a full box.')
            toggle(c:group(function() return cfg.theme ~= 'skeet' and cfg.boxStyle ~= 'off' end), 'boxFill', 'Box fill',
                'A faint color inside the box.')
            toggle(c, 'skeleton', 'Skeleton', nil, {{'Skeleton', 'skelColor'}})
            choice(c:group(on('skeleton')), 'skelStyle', 'Lines', {{'Depth', 'depth'}, {'Thin', 'thin'}},
                'Depth: bones closer to you are brighter.')
            toggle(c, 'headCircle', 'Head circle')
            toggle(c, 'chams', 'Chams', 'A solid body.', {{'Seen', 'chamColor'}, {'Hidden', 'chamHidden'}})
            local g, styles = c:group(on('chams')), {}
            for i, s in ipairs(Library.chamStyles) do styles[i] = {s, s} end
            choice(g, 'chamStyle', 'Style', styles)
            slider(g, 'chamFill', 'Opacity', .05, 1, nil, nil, .05)
            toggle(c, 'snaplines', 'Snaplines', 'A line from the screen edge to each player.')
            choice(c:group(on('snaplines')), 'snapFrom', 'From', {{'Bottom', 'bottom'}, {'Middle', 'middle'}, {'Top', 'top'}})
            toggle(c, 'aimRings', 'Aim rings', 'A ring where to aim.', {{'Ring', 'ringColor'}})
            local w = pg:card({title = 'Who'})
            if not gone.enemyColor then
                local list = {{'Enemy', 'enemyColor'}}
                local item = w:colors({id = 'v_enemy', text = 'Enemy color', colors = dots(list), recolor = recolor(list)})
                watch(item, 1, 'enemyColor')
                items.enemyColor = item
            end
            toggle(w, 'teammates', 'Teammates', nil, {{'Teammate', 'mateColor'}})
            toggle(w, 'dimHidden', 'Dim behind cover', 'Another color for players you cannot see.',
                {{'Hidden', 'hiddenColor'}})
            toggle(w, 'fade', 'Fade', 'Players fade in, and far ones are fainter.')
            toggle(w, 'offscreen', 'Off-screen arrows', 'Point at enemies outside your view.')
            slider(w:group(on('offscreen')), 'arrowRadius', 'Distance from middle', 80, 500, ' px')
            slider(w, 'maxDistance', 'Show up to', 50, 3000, ' studs', nil, 10)
            slider(w, 'skelDistance', 'Skeleton up to', 20, 1500, ' studs', 'Also for chams.', 10)
            local r = pg:card({title = 'Preview', side = 'right'})
            Library.preview(v, ui, r, o.preview)
            local b = pg:card({title = 'Text and bars', side = 'right'})
            toggle(b, 'name', 'Name')
            toggle(b, 'weapon', 'Weapon')
            toggle(b, 'distance', 'Distance')
            toggle(b, 'flags', 'Flags', 'What a player is doing.', {{'Flags', 'flagColor'}})
            local fl = b:group(on('flags'))
            choice(fl:group(function() return cfg.theme ~= 'skeet' end), 'flagStyle', 'Style',
                {{'Pills', 'pill'}, {'Text', 'text'}})
            toggle(fl, 'flagTint', 'Color by meaning', 'Red for low, orange for reloading, and so on.')
            toggle(b, 'healthBar', 'Health bar', nil, {{'Full', 'hpFull'}, {'Empty', 'hpLow'}})
            toggle(b:group(on('healthBar')), 'healthNumber', 'Health number')
            toggle(b, 'armorBar', 'Armor bar', nil, {{'Armor', 'armorColor'}})
        end
        do
            local pg = page('world', 'World', 'world')
            local c = pg:card({title = 'Hits'})
            toggle(c, 'hitMarker', 'Hitmarker', nil,
                {{'Hit', 'hitColor'}, {'Headshot', 'headColor'}, {'Kill', 'killColor'}})
            toggle(c, 'damageNumbers', 'Damage numbers')
            toggle(c, 'hitFlash', 'Flash', 'The player you hit lights up.')
            toggle(c, 'hitBurst', 'Burst', 'Sparks where you hit.')
            toggle(c, 'killShatter', 'Shatter on kill', 'The skeleton breaks apart.')
            toggle(c, 'hurtArrows', 'Hurt direction', 'Shows where a hit on you came from.', {{'Arrow', 'hurtColor'}})
            if not (gone.tracers and gone.paths and gone.barrelDot) then
                local b = pg:card({title = 'Bullets', side = 'right'})
                toggle(b, 'tracers', 'Bullet tracers', nil, {{'Tracer', 'tracerColor'}})
                slider(b:group(on('tracers')), 'tracerTime', 'Stay for', .1, 3, ' s', nil, .1)
                toggle(b, 'barrelDot', 'Barrel dot', 'Where your gun really points.')
                toggle(b, 'paths', 'Throw path', 'Where a grenade will fly.', {{'Path', 'pathColor'}})
            end
            if not (gone.objects and gone.objectWarn) then
                local g = pg:card({title = 'Objects', side = 'right'})
                toggle(g, 'objects', 'Objects', 'Grenades and items.', {{'Object', 'objectColor'}})
                slider(g:group(on('objects')), 'objectDistance', 'Show up to', 50, 3000, ' studs', nil, 10)
                toggle(g, 'objectWarn', 'Danger warning', 'An arrow and a text when a grenade is close.',
                    {{'Danger', 'dangerColor'}})
            end
        end
        do
            local pg = page('screen', 'Crosshair', 'crosshair')
            local c = pg:card({title = 'Crosshair'})
            toggle(c, 'cross', 'Crosshair')
            local g = c:group(on('cross'))
            choice(g, 'crossStyle', 'Style', {{'Cross', 'cross'}, {'Star', 'star'}, {'T', 't'}, {'X', 'x'},
                {'Circle', 'circle'}, {'Dot', 'dot'}})
            local function colors(at, id, list)
                list = without(list)
                if not list then return end
                local item = at:colors({id = 'v_' .. id, text = 'Color', colors = dots(list), recolor = recolor(list)})
                for i, q in ipairs(list) do watch(item, i, q[2]) end
                items[id] = item
            end
            colors(g:group(on('crossStyle', 'star')), 'starColor', {{'Star', 'starColor'}, {'Inside', 'starInner'}})
            colors(g:group(function() return cfg.crossStyle ~= 'star' end), 'crossColor', {{'Crosshair', 'crossColor'}})
            local lines = g:group(function() return cfg.crossStyle ~= 'dot' end)
            slider(lines, 'crossSize', 'Size', 1, 40, ' px')
            slider(lines, 'crossGap', 'Gap', 0, 30, ' px')
            slider(lines, 'crossThickness', 'Thickness', 1, 8, ' px')
            toggle(lines, 'crossDot', 'Dot in the middle')
            slider(g:group(function() return cfg.crossDot or cfg.crossStyle == 'dot' end), 'crossDotSize', 'Dot size', 1, 8, ' px')
            toggle(g, 'crossOutline', 'Outline')
            toggle(lines, 'crossReact', 'Open on hit')
            slider(g, 'crossOpacity', 'Opacity', .1, 1, nil, nil, .05)
            if not (gone.showFov and gone.lockMarker and gone.aimPart and gone.predLine and gone.info) then
                local a = pg:card({title = 'Aim', side = 'right'})
                toggle(a, 'showFov', 'FOV circle', nil, {{'Circle', 'fovColor'}, {'Locked', 'accent'}})
                slider(a:group(on('showFov')), 'aimFov', 'Size', 20, 500, ' px')
                toggle(a, 'lockMarker', 'Target marker', 'A ring on the player you aim at.', {{'Ready', 'readyColor'}})
                toggle(a, 'aimPart', 'Aim part', 'The part the aim pulls to, written under the target.')
                toggle(a, 'predLine', 'Prediction line', 'From the player to where to aim.', {{'Line', 'predColor'}})
                toggle(a, 'info', 'Info text', 'A line of text at the bottom.')
            end
        end
        return items
    end
    return Library
end)()
end
local Visuals = _G.pHookVisuals
local pHookUI = (function()
local NAME = 'pHook'
local Library = (function()
    local SURF = {side = 10, bg = 13, card = 18, pop = 22, line = 30, soft = 39, pill = 30, band = 24, field = 12,
        track = 47, rowHot = 32, item = 35, chipOff = 31, chipHot = 39, chipOn = 43, grip = 78, sep = 61}
    local K = {text = {232, 232, 232}, lift = {222, 222, 222}, mid = {205, 205, 205}, dim = {163, 163, 163},
        mut = {163, 163, 163}, navIcon = {145, 145, 145}, val = {163, 163, 163}, icon = {145, 145, 145},
        low = {143, 143, 143}, head = {143, 143, 143}, hot = {216, 216, 216}, white = {255, 255, 255},
        black = {0, 0, 0}, knob = {240, 240, 240}, rest = {150, 150, 150}, ok = {96, 196, 116}, warn = {232, 184, 82},
        bad = {232, 78, 84}}
    local THEMES = {{'Dark', {9, 9, 9}, {214, 112, 145}}, {'Midnight', {10, 12, 20}, {112, 142, 255}},
        {'Ocean', {7, 13, 17}, {64, 192, 222}}, {'Forest', {8, 13, 9}, {112, 204, 124}},
        {'Amethyst', {13, 10, 19}, {172, 122, 255}}, {'Crimson', {15, 8, 9}, {236, 82, 82}},
        {'Sunset', {15, 11, 8}, {255, 152, 72}}, {'Mono', {9, 9, 9}, {225, 225, 225}}}
    local T = {toggle = 122, switchK = 14.5, gearK = 8.14, gearFade = 116, knobK = 17, hover = 140, text = 150,
        open = 300, close = 220, cardK = 15.5, swap = 240, pageOut = 60, pageIn = 190, pageStagger = 25,
        pillLead = 270, pillTrail = 370, popIn = 170, hold = 800, find = 320, done = 1500, popOut = 106,
        popGrace = 123, pickIn = 125, pop = 150, tip = 100, tipDelay = 350, setOpen = 240, setClose = 165,
        ripple = 450, menu = 160, note = 5000, noteIn = 240, noteOut = 170, small = 11, rPanel = 10, rBox = 6,
        rItem = 4, rChip = 4, rField = 5, rSmall = 4}
    local FONT = {id = 2, size = 1.1, width = .82, base = .93,
        adv = {248, 308, 395, 643, 649, 843, 662, 213, 393, 393, 543, 672, 295, 465, 290, 378, 666, 480, 621, 651,
        665, 632, 648, 587, 645, 648, 290, 295, 672, 672, 672, 544, 999, 723, 657, 743, 724, 607, 585, 754, 743, 274,
        560, 676, 566, 906, 740, 774, 643, 775, 650, 649, 659, 733, 723, 1006, 690, 704, 652, 393, 378, 393, 481, 468,
        497, 574, 630, 577, 630, 592, 377, 625, 612, 260, 260, 568, 260, 897, 609, 607, 624, 624, 396, 549, 379, 608,
        575, 837, 562, 575, 561, 393, 357, 393, 672}}
    local F = {}
    local floor, ceil, abs, max, min, exp, sqrt, sin, cos = math.floor, math.ceil, math.abs, math.max, math.min,
        math.exp, math.sqrt, math.sin, math.cos
    local insert, remove, concat = table.insert, table.remove, table.concat
    local function clamp(v, a, b)
        a = a or 0
        b = b or 1
        if v < a then return a end
        if v > b then return b end
        return v
    end
    local function round(v) return floor(v + .5) end
    local function mix(a, b, t) return a + (b - a) * t end
    local function mixc(a, b, t)
        return {a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t}
    end
    local E = {lin = function(t)
        return t
    end, outQuad = function(t)
        return 1 - (1 - t)^2
    end, outCubic = function(t)
        return 1 - (1 - t)^3
    end, outQuart = function(t)
        return 1 - (1 - t)^4
    end, outQuint = function(t)
        return 1 - (1 - t)^5
    end, inCubic = function(t)
        return t^3
    end, inOutCubic = function(t)
        if t < .5 then return 4 * t^3 end
        return 1 - (2 - 2 * t)^3 / 2
    end}
    function F.hsv2rgb(h, s, v)
        local function f(n)
            local k = (n + h * 6) % 6
            return 255 * (v - v * s * max(0, min(k, 4 - k, 1)))
        end
        return {f(5), f(3), f(1)}
    end
    function F.rgb2hsv(c)
        local r, g, b = c[1] / 255, c[2] / 255, c[3] / 255
        local m = max(r, g, b)
        local d, h = m - min(r, g, b), 0
        if d > 0 then
            if m == r then h = ((g - b) / d) % 6 elseif m == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
        end
        return h / 6, m > 0 and d / m or 0, m
    end
    function F.hex(c) return string.format('#%02X%02X%02X', round(c[1]), round(c[2]), round(c[3])) end
    function F.unhex(t)
        t = tostring(t):gsub('[^%x]', '')
        if #t == 3 then t = t:gsub('.', '%0%0') end
        if #t ~= 6 and #t ~= 8 then return nil end
        local o8 = #t == 8 and round(tonumber(t:sub(7), 16) / 2.55) / 100 or nil
        return {tonumber(t:sub(1, 2), 16), tonumber(t:sub(3, 4), 16), tonumber(t:sub(5, 6), 16), o8}
    end
    function F.try(f, ...)
        local ok, v = pcall(f, ...)
        if ok then return v end
        F.oops = tostring(v)
    end
    local function str(v)
        if type(v) == 'function' then
            local t = F.try(v)
            if t == nil then return '' end
            return t
        end
        return v
    end
    local function copy(v)
        if type(v) ~= 'table' then return v end
        local t = {}
        for k, x in pairs(v) do t[k] = copy(x) end
        return t
    end
    local function same(a, b)
        if type(a) ~= 'table' or type(b) ~= 'table' then return a == b end
        for k, x in pairs(a) do
            if not same(x, b[k]) then return false end
        end
        for k in pairs(b) do
            if a[k] == nil then return false end
        end
        return true
    end
    local function index(t, v)
        for i = 1, #t do
            if t[i] == v then return i end
        end
    end
    local function assign(t, ...)
        for _, o in ipairs({...}) do
            for k, v in pairs(o) do t[k] = v end
        end
        return t
    end
    local function num(v, d)
        local s = string.format('%.' .. (d or 0) .. 'f', v)
        if not s:find('[1-9]') then s = s:gsub('^%-', '') end
        return s
    end
    local V2 = Vector2.new
    local tick = 0
    local gx, gy, sc, alpha = 0, 0, 1, 1
    local ASSET
    local clip = {-1e5, -1e5, 1e5, 1e5}
    local clips, alphas, offs, stack, scopes, free = {}, {}, {}, {}, {}, {}
    local cur = nil
    local R = {made = 0, live = 0, writes = 0, base = 1000, log = nil, pics = {}}
    local function write(o, k, v)
        local c = o.c
        if c[k] ~= v then
            c[k] = v
            R.writes = R.writes + 1
            o.d[k] = v
        end
    end
    local function writeV(o, k, x, y)
        local c = o.c
        if c[k .. 'x'] ~= x or c[k .. 'y'] ~= y then
            c[k .. 'x'] = x
            c[k .. 'y'] = y
            R.writes = R.writes + 1
            o.d[k] = V2(x, y)
        end
    end
    local function writeC(o, c)
        local r, g, b = round(c[1]), round(c[2]), round(c[3])
        local q = r * 65536 + g * 256 + b
        if o.c.col ~= q then
            o.c.col = q
            R.writes = R.writes + 1
            o.d.Color = Color3.fromRGB(r, g, b)
        end
    end
    local function take(kind)
        local f = free[kind]
        if f and #f > 0 then return remove(f) end
        local o = {kind = kind, c = {}, d = Drawing.new(kind)}
        R.made = R.made + 1
        write(o, 'Visible', false)
        if kind == 'Text' then
            write(o, 'Font', FONT.id)
            pcall(function()
                o.d.Outline = false
                o.d.Center = false
            end)
        end
        if kind == 'Circle' then write(o, 'NumSides', 28) end
        return o
    end
    local function hide(o) write(o, 'Visible', false) end
    local function release(o)
        hide(o)
        local f = free[o.kind]
        if not f then
            f = {}
            free[o.kind] = f
        end
        insert(f, o)
    end
    local function begin(id, z)
        local s = scopes[id]
        if not s then
            s = {list = {}, n = 0}
            scopes[id] = s
        end
        if s.tick ~= tick then
            s.tick = tick
            s.n = 0
        end
        s.z = R.base + z
        insert(stack, cur or false)
        cur = s
    end
    local function finish() cur = remove(stack) or nil end
    local function slot(kind, a)
        local s = cur
        s.n = s.n + 1
        local o = s.list[s.n]
        if o and o.kind ~= kind then
            release(o)
            o = nil
        end
        if a <= .004 then
            if o then hide(o) else s.list[s.n] = false end
            return nil
        end
        if not o then
            o = take(kind)
            s.list[s.n] = o
        end
        write(o, 'ZIndex', s.z + s.n)
        write(o, 'Transparency', floor(min(a, 1) * 200 + .5) / 200)
        write(o, 'Visible', true)
        return o
    end
    function F.sweep()
        for id, s in pairs(scopes) do
            if s.tick ~= tick then
                if s.tick then
                    for i = 1, #s.list do
                        if s.list[i] then release(s.list[i]) end
                    end
                    scopes[id] = nil
                end
            else
                for i = s.n + 1, #s.list do
                    if s.list[i] then hide(s.list[i]) end
                end
            end
        end
    end
    local function px(v) return floor(v + .5) end
    local function fill(x, y, w, h, r, c, a)
        a = (a or 1) * alpha
        local X, Y, X1, Y1 = px(x * sc + gx), px(y * sc + gy), px((x + w) * sc + gx), px((y + h) * sc + gy)
        local e = max(1, px(sc))
        if w == 1 then X1 = X + e elseif X1 <= X and w > 0 then X1 = X + 1 end
        if h == 1 then Y1 = Y + e elseif Y1 <= Y and h > 0 then Y1 = Y + 1 end
        local l, t, q, b = max(X, clip[1]), max(Y, clip[2]), min(X1, clip[3]), min(Y1, clip[4])
        if q <= l or b <= t or w <= 0 or h <= 0 then a = 0 end
        local o = slot('Square', a)
        if not o then return end
        local k = (l > X or t > Y or q < X1 or b < Y1) and 0 or min(px((r or 0) * sc), floor(min(q - l, b - t) / 2))
        if o.c.Filled == nil then write(o, 'Filled', true) end
        if o.c.k ~= k then
            o.c.k = k
            pcall(function() o.d.Corner = k end)
            pcall(function() o.d.Rounding = k end)
        end
        writeV(o, 'Position', l, t)
        writeV(o, 'Size', q - l, b - t)
        writeC(o, c)
    end
    local function panel(x, y, w, h, r, inside, edge, a)
        a = a or 1
        fill(x, y, w, h, r, edge, a)
        local e = max(1, px(sc)) / sc
        fill(x + e, y + e, w - 2 * e, h - 2 * e, max(0, r - 1), inside, a)
    end
    local function frameBox(x, y, w, h, c, a)
        local e = max(1, px(sc)) / sc
        fill(x, y, w, e, 0, c, a)
        fill(x, y + h - e, w, e, 0, c, a)
        fill(x, y + e, e, h - 2 * e, 0, c, a)
        fill(x + w - e, y + e, e, h - 2 * e, 0, c, a)
    end
    local function seen(X, Y, w, h)
        if X + w <= clip[1] or X >= clip[3] then return 0 end
        local v = (min(Y + h, clip[4]) - max(Y, clip[2])) / h
        if v >= 1 then return 1 end
        return v < .5 and 0 or (v * 2 - 1)
    end
    local function circle(cx, cy, r, c, a, bw)
        local X, Y, q = cx * sc + gx, cy * sc + gy, r * sc
        a = (a or 1) * alpha * seen(X - q, Y - q, 2 * q, 2 * q)
        local o = slot('Circle', a)
        if not o then return end
        write(o, 'Filled', bw == nil)
        if bw then write(o, 'Thickness', max(1, bw * sc)) end
        writeV(o, 'Position', floor(X * 4 + .5) / 4, floor(Y * 4 + .5) / 4)
        write(o, 'Radius', floor(q * 4 + .5) / 4)
        writeC(o, c)
    end
    local function disc(cx, cy, r, c, a) circle(cx, cy, r, c, a) end
    local function ring(cx, cy, r, c, a, bw) circle(cx, cy, r - .5, c, a, bw or 1) end
    local function line(x0, y0, x1, y1, c, a, bw)
        local X0, Y0, X1, Y1 = x0 * sc + gx, y0 * sc + gy, x1 * sc + gx, y1 * sc + gy
        a = (a or 1) * alpha * seen(min(X0, X1), min(Y0, Y1), max(1, abs(X1 - X0)), max(1, abs(Y1 - Y0)))
        local o = slot('Line', a)
        if not o then return end
        writeV(o, 'From', X0, Y0)
        writeV(o, 'To', X1, Y1)
        write(o, 'Thickness', max(1, (bw or 1) * sc))
        writeC(o, c)
    end
    local function quad(x0, y0, x1, y1, x2, y2, x3, y3, c, a)
        local X0, Y0, X1, Y1, X2, Y2, X3, Y3 = x0 * sc + gx, y0 * sc + gy, x1 * sc + gx, y1 * sc + gy, x2 * sc + gx,
            y2 * sc + gy, x3 * sc + gx, y3 * sc + gy
        local l, t = min(X0, X1, X2, X3), min(Y0, Y1, Y2, Y3)
        a = (a or 1) * alpha * seen(l, t, max(1, max(X0, X1, X2, X3) - l), max(1, max(Y0, Y1, Y2, Y3) - t))
        local o = slot('Quad', a)
        if not o then return end
        if o.c.Filled == nil then
            write(o, 'Filled', true)
            write(o, 'Thickness', 0)
        end
        writeV(o, 'PointA', X0, Y0)
        writeV(o, 'PointB', X1, Y1)
        writeV(o, 'PointC', X2, Y2)
        writeV(o, 'PointD', X3, Y3)
        writeC(o, c)
    end
    local function gradH(x, y, w, h, c0, a0, c1, a1, steps)
        steps = steps or 12
        for i = 0, steps - 1 do
            local t, l, q = (i + .5) / steps, px(x * sc + gx + w * sc * i / steps),
                px(x * sc + gx + w * sc * (i + 1) / steps)
            fill((l - gx) / sc, y, (q - l) / sc, h, 0, mixc(c0, c1, t), mix(a0, a1, t))
        end
    end
    local function gradV(x, y, w, h, c0, a0, c1, a1, steps)
        steps = steps or 6
        for i = 0, steps - 1 do
            local t, l, q = (i + .5) / steps, px(y * sc + gy + h * sc * i / steps),
                px(y * sc + gy + h * sc * (i + 1) / steps)
            fill(x, (l - gy) / sc, w, (q - l) / sc, 0, mixc(c0, c1, t), mix(a0, a1, t))
        end
    end
    function F.glowH(x, y, w, h, r, c, a)
        for i = 1, 8 do fill(x, y, w * i / 8, h, r, c, a / 8) end
    end
    local function shadow(x, y, w, h, r, soft, a)
        soft = (soft or 16) * .5
        a = a or .29
        for i = 4, 1, -1 do
            local d = soft * i / 4
            fill(x - d, y - d * .7, w + 2 * d, h + 2 * d, r + d, K.black, a * .32)
        end
    end
    local function pushClip(x, y, w, h)
        insert(clips, clip)
        clip = {max(clip[1], px(x * sc + gx)), max(clip[2], px(y * sc + gy)), min(clip[3], px((x + w) * sc + gx)),
            min(clip[4], px((y + h) * sc + gy))}
    end
    local function popClip() clip = remove(clips) end
    local function pushA(a)
        insert(alphas, alpha)
        alpha = alpha * a
    end
    local function popA() alpha = remove(alphas) end
    local function pushO(x, y)
        insert(offs, {gx, gy, sc})
        gx = gx + x * sc
        gy = gy + y * sc
    end
    local function popO()
        local o = remove(offs)
        gx, gy, sc = o[1], o[2], o[3]
    end
    local function pushScreen(X, Y, s)
        insert(offs, {gx, gy, sc})
        gx, gy, sc = X, Y, s
    end
    local tw, text, textR, textC, fitText, wrap
    do
        local function real(s) return max(8, px((s == 10 and T.small or s) * FONT.size * sc)) end
        local widths, widthN = {}, 0
        tw = function(t, s, ls)
            t = tostring(t)
            local z = real(s)
            local k = z .. t
            local v = widths[k]
            if not v then
                v = 0
                for i = 1, #t do
                    local b = t:byte(i)
                    if b < 128 then v = v + (FONT.adv[b - 31] or 600) elseif b >= 192 then v = v + 600 end
                end
                v = v / 1000 * z * FONT.width
                widthN = widthN + 1
                if widthN > 3000 then
                    widths = {}
                    widthN = 0
                end
                widths[k] = v
            end
            return v / sc + (ls and ls * max(0, #t - 1) or 0)
        end
        text = function(t, x, y, s, c, a, ls)
            t = tostring(t)
            if ls then
                for i = 1, #t do
                    text(t:sub(i, i), x, y, s, c, a)
                    x = x + tw(t:sub(i, i), s) + ls
                end
                return x - ls
            end
            a = a or 1
            local z, w = real(s), tw(t, s)
            local X, Y = px(x * sc + gx), px(y * sc + gy - FONT.base * z)
            local q = a * alpha * seen(X, Y + z * .2, w * sc, z * .8)
            local full = x + w
            while q > 0 and t ~= '' and X + tw(t, s) * sc > clip[3] + 1 do t = t:sub(1, -2) end
            if t == '' then q = 0 end
            if R.log and q > .02 then insert(R.log, {t = t, x = X, y = Y + z * .6, w = w * sc}) end
            local o = slot('Text', q)
            if not o then return full end
            write(o, 'Text', t)
            write(o, 'Size', z)
            writeV(o, 'Position', X, Y)
            writeC(o, c)
            return full
        end
        textR = function(t, x, y, s, c, a) return text(t, x - tw(t, s), y, s, c, a) end
        textC = function(t, x, y, s, c, a) return text(t, x - tw(t, s) / 2, y, s, c, a) end
        fitText = function(t, s, w)
            t = tostring(t)
            if tw(t, s) <= w then return t end
            while #t > 0 and tw(t .. '...', s) > w do t = t:sub(1, -2) end
            return t .. '...'
        end
        wrap = function(t, w, s)
            local out = {}
            for part in (tostring(t) .. '\n'):gmatch('(.-)\n') do
                local l = ''
                for word in part:gmatch('[^ ]+') do
                    local q = l ~= '' and l .. ' ' .. word or word
                    if tw(q, s) <= w then
                        l = q
                    else
                        if l ~= '' then insert(out, l) end
                        l = ''
                        for ch in word:gmatch('.') do
                            if l ~= '' and tw(l .. ch, s) > w then
                                insert(out, l)
                                l = ''
                            end
                            l = l .. ch
                        end
                    end
                end
                insert(out, l)
            end
            return out
        end
    end
    local picture, icon
    do
        ASSET = {icons = {crosshair = '000000000003ff300000000000000000000003ff300000000000000000000003ff300000000000000000000003ff300000000000000000000048bb840000000000000000006dffffffd6000000000000000afffebbefffa0000000000000affc400004cffa000000000006ffa00000000aff60000000000dfc0000000000cfd0000000004ff400000000004ff4000033338fe000000000000ef83333ffffbfb000000000000bfbffffffffbfb000000000000bfbffff33338fe000000000000ef8333300004ff400000000004ff4000000000dfc0000000000cfd00000000006ffa00000000aff600000000000affc400004cffa0000000000000afffebbefffa0000000000000006dffffffd600000000000000000048bb840000000000000000000003ff300000000000000000000003ff300000000000000000000003ff300000000000000000000003ff300000000000', sliders = '0000000000000000000000000000000000000000000000000000000000000000004bc81000000000000000000005ffffc000000009aaaaaaaaaa6dfffff6aaaa900effffffffff9ffffff8ffffe00788888888884cfffff588887000000000000004efffb00000000000000000000028a600000000000000013200000000000000000000006effa000000000000000011113fffff8111111111111100efff8fffffdafffffffffffe00efff8fffffdafffffffffffe0011113fffff8111111111111100000006effa0000000000000000000000132000000000000000000000000000000028a60000000000000000000003efffb00000007777777777775bfffff6777700efffffffffffadfffff8fffe009aaaaaaaaaaa6bfffff6aaa90000000000000004ffffd1000000000000000000004bc910000000000000000000000000000000000000000000000000000000000', warning = '000000000000000000000000000000000000001100000000000000000000000077000000000000000000000001ee100000000000000000000009ff90000000000000000000003ffff300000000000000000000bffffb00000000000000000004ffffff4000000000000000000dffffffd000000000000000006ffebbeff60000000000000001effc00cffe1000000000000008fffc00cfff800000000000002ffffc00cffff2000000000000affffc00cffffa000000000003fffffc00cfffff30000000000cfffffc00cfffffc0000000005ffffffd33dffffff500000000dffffffffffffffffd00000007fffffffebbefffffff7000001efffffffc00cfffffffe100009ffffffffc00cffffffff90002ffffffffffddffffffffff200bffffffffffffffffffffffb03cddddddddddddddddddddddc30000000000000000000000000000000000000000000000000000', bomb = '000000000000000000000000000000000000000000000000000000000000000000000000012000000000000000000000001bd20000000000000000000001bfe4000000000000000000001bfe4000000000001467630001bfe4000000000029ffffffe719fe400000000005efffffffffd4c400000000006ffffffffffffe300000000003ffffffffffffffd1000000000cfffffffffffffff8000000003ffffffffffffffffe000000008fffffffffffffffff40000000bfffffffffffffffff70000000cfffffffffffffffff80000000cfffffffffffffffff800000009fffffffffffffffff600000006fffffffffffffffff200000001efffffffffffffffb0000000007fffffffffffffff30000000000bfffffffffffff7000000000001bfffffffffff8000000000000007efffffffd5000000000000000016addca50000000000000000000000000000000000000', bolt = '00000000000000100000000000000000000000028000000000000000000000001d800000000000000000000000af700000000000000000000006ff60000000000000000000003fff5000000000000000000001dfff400000000000000000000bffff400000000000000000007fffff30000000000000000004ffffff2000000000000000002effffffbbbbbbb90000000000cffffffffffffff40000000009ffffffffffffff70000000005ffffffffffffffa00000000009999999affffffd1000000000000000003fffffe20000000000000000005fffff500000000000000000008ffff800000000000000000000afffb000000000000000000000cffd1000000000000000000000eff30000000000000000000002ff600000000000000000000004f9000000000000000000000006c000000000000000000000000720000000000000000000000001000000000000000', filter = '00000000000000000000000000000000000000000000000000000000000000000000000000000007bbbbbbbbbbbbbbbbbbbbbb7001cffffffffffffffffffffc10002dffffffffffffffffffd2000003effffffffffffffffe300000005ffffffffffffffff50000000007ffffffffffffff7000000000009ffffffffffff90000000000000bffffffffffb000000000000001dffffffffd10000000000000002effffffe2000000000000000003ffffff30000000000000000000bffffb00000000000000000000bffffb00000000000000000000bffffb00000000000000000000bffffb00000000000000000000bffffb00000000000000000000bffffb000000000000000000008ffffb0000000000000000000005dffb000000000000000000000018fb0000000000000000000000002700000000000000000000000000000000000000000000000000000000000000', aim = '00000000000270000000000000000000000002fb100000000000000000000003ffd30000000000000000000006fffe400000000000000000000affffe30000000000000000002ffffffd1000000000000000009fffffff800000000000000005ffffffffe0000000000000004efffffffff300000000000004effffffffff50000000000005ffffffffffff4000000000003fffffffffffff100000000000dffffffffffffa000000000005fffffffffffff200000000000affffffffffff7003800000000efffffffffffa006fd00000000fffffffffffc36cfff00000000ffffffffffffffffff00000000dffffffffffffffffd000000009ffffffffffffffffa000000004ffffffffffffffff4000000000bffffffffffffffc00000000002effffffffffffe2000000000003effffffffffe300000000000002bffffffffb2000000000000000039ceec93000000000', players = '000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000003689986300000000000000018dffffffffd81000000000006effffffffffffe6000000001bffffffffffffffffb1000001cfffffffebbefffffffc10000cfffffff700018fffffffb0009fffffff70000008fffffff904fffffffe00000001efffffff4cfffffffb00000000bfffffffccfffffffb00000000bfffffffc4fffffffe00000001efffffff409fffffff80000008fffffff9000cfffffff810018fffffffb00001cfffffffebbefffffffc1000001bffffffffffffffffa1000000006effffffffffffe60000000000018dffffffffd710000000000000003689986300000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000', world = '000000000000000003b100000033333333333000003efc100000ffffffffffc00003efffc10000ffffffffffc0003efffffc1000ffffffffffc003efffffffc100ffffffffffc03efffffffffc10ffffffffffc3efffffffffffc1ffffffffffcefffffffffffffbffffffffffc5ffffffffffffe3ffffffffffc05ffffffffffe30ffffffffffc005ffffffffe300ffffffffffc0005ffffffe30008888888888600005ffffe3000000000000000000005ffe300000000000000000000005e3000000bccccccccc9006cccccccccc30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30ffffffffffc008ffffffffff30efffffffffb008ffffffffff30', self = '00000000006bddb60000000000000000002dffffffd20000000000000002effffffffe200000000000000affffffffffa00000000000002ffffffffffff20000000000005ffffffffffff50000000000007ffffffffffff70000000000006ffffffffffff60000000000002ffffffffffff20000000000000bffffffffffb000000000000002effffffffe20000000000000003dffffffd30000000000000000017cffc710000000000000000000000000000000000000000000000000000000000000000036666666666666666300000008ffffffffffffffffff8000002ffffffffffffffffffff200005ffffffffffffffffffff500005ffffffffffffffffffff500002ffffffffffffffffffff200000bffffffffffffffffffb0000002effffffffffffffffe200000002dffffffffffffffd200000000018effffffffffe81000000000000159bdeedb9510000000', skins = '0000000000000000005beeb400000000000000000009ffffff8000000000000000008ffffffff500000000000000007ffffffffc00000000000000701effffffff00000000000009f506ffffffff1000000000009ffd109ffffffd000000000009ffffa009fffff700000000009ffffff9006effb00000000009ffffffffa1018a10000000009ffffffffffd40000000000009fffffffffffff800000000009fffffffffffffb10000000009fffffffffffffb10000000009fffffffffffffb10000000007fffffffffffffb10000000002fffffffffffffb100000000009ffffffffffffb100000000000efffffffffffb1000000000004fffffffffffb10000000000009ffffffffffb10000000000000efffffffffb100000000000004fffffffffa1000000000000009fffffffa40000000000000000dffffb610000000000000000007eb61000000000000000000000', gear = '0000000003eeeeee30000000000000000006ffffff60000000000000000008ffffff8000000000000000000affffffa000000000002eb5019ffffffff9105be20000afffeeffffffffffeefffa0003ffffffffffffffffffffff300cffffffffffffffffffffffc06ffffffffffb88cffffffffff66ffffffffe400004effffffff504effffff40000004ffffffe40002dffffb00000000cffffd200000bffff8000000008ffffb000000bffff8000000008ffffa000002dffffb00000000cffffd20004effffff40000004ffffffe406ffffffffe400004effffffff66ffffffffffc88cffffffffff50cffffffffffffffffffffffc003ffffffffffffffffffffff3000afffeeffffffffffeefff900002eb5019ffffffff9105be100000000000affffffa0000000000000000008ffffff80000000000000000006ffffff50000000000000000003eeeeee2000000000', configs = '000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001aeeeeeeeeeeeeeee700000000affffdcccccccccdff40000000fffff30000000006ffe2000000fffff3000004ee46fffc000000fffff3000005ff56ffff900000fffff3000005ff56ffffc00000fffff3000005ff56ffffc00000fffff3000005ff56ffffc00000fffff3000003aa36ffffc00000fffff9111111111bffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000ffffffffffffffffffffc00000bfffffffffffffffffff8000001bffffffffffffffffe9000000', undo = '00000000000000000000000000000000000000000000000000000000000000000000000000000000000000040000000000000000000000008b000000000000000000000009fb00000000000000000000009ffb000000000000000000000afffb00000000000000000000affffc5555553000000000001bfffffffffffffe70000000001bfffffffffffffffc1000000001bffffd6666669effb0000000000afffb00000002dff60000000000affb000000002ffc000000000009fb000000000aff1000000000009b0000000008ff300000000000050000000009ff20000000000000000000000dfe00000000000000000000008ff9000000000000000000003affe2000000000006eeeeeeefffff50000000000006ffffffffffd400000000000005bbbbbbbb9500000000000000000000000000000000000000000000000000000000000000000000000000000000000000', redo = '000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000040000000000000000000000000b8000000000000000000000000bf900000000000000000000000bff90000000000000000000000bfffa000000000000003555555dffffa000000000007efffffffffffffb100000001cfffffffffffffffb10000000bffe9666666dffffb100000006ffd20000000bfffa000000000cff200000000bffa0000000001ffa000000000bf900000000003ff8000000000b9000000000002ff900000000050000000000000efd000000000000000000000009ff800000000000000000000002effa30000000000000000000005fffffeeeeeee600000000000004dffffffffff600000000000000059bbbbbbbb50000000000000000000000000000000000000000000000000000000000000000000000000000000000000', search = '000000059ceeda610000000000000006dffffffffe81000000000001affffffefffffd30000000001cfffc620014afffe300000000afff6000000003dffd10000005fff400000000001dff9000000dff70000000000003fff200004ffd000000000000009ff800008ff7000000000000002ffc0000bff3000000000000000eff0000cff1000000000000000cff1000cff1000000000000000cff2000bff3000000000000000dff00008ff7000000000000002ffc00004ffc000000000000008ff800000dff60000000000002eff3000005ffe300000000001cffa0000000bffe5000000002cfff100000001cfffb5100039fffff9000000001bfffffddeffffefff90000000007efffffffff916fff900000000016adffeb720006fff900000000000000000000006fff900000000000000000000006fff900000000000000000000006ffe000000000000000000000006c6'}, white = 'iVBORw0KGgoAAAANSUhEUgAAALQAAAB4CAYAAABb59j9AAADj0lEQVR42u3S4coYAhhA4U9EiIhFJiJENCJCRIgIEaIJESEiZBEiRISIEE2ICBEiQkSICJGFiBAhIkTkeMtN+PGcSzg9C/3XP9Xf1V/Vn9Uf1e/Vb9Wv1S/Vz9VP1Y/VD9X31XfVt9U31dfVV9WX1RfV59Vn1afVJ9XH1UfViurD6oPq/eq96t3qnert6q3qzeqN6vXqterV6pXq5eql6sXqher56rnq2eqZ6unqqerJ6onq8eqx6tHqkerh6qHqweqB6v7qvure6p7q7uquanl1Z3VHdXt1W3VrdUt1c3VTdWN1Q3V9dV11bXVNdXV1VXVldUV1eXXZTL60umQ+XzyfL5rPF87nC+bzsvl8fnXefD53Pp8zn8+ez2fN5zPn8xnV6fP5tPl86nw+ZT6fXJ00n0+sTpjPx8/n4+bzsfN5aXXMfD66Omo+Hzmfj5jPh8/nw6pD5/Mh8/ng+XzQfD5wPh8wn/ev9pvP+87nfebz3vN5r/m853zeo9p9Pu82n3edz7vM553n807zecdqh/m8/XxeMp+3m8/bVtvM562rrebzlvN5i/m8+XzerNp0Pm9SbTyfF8/njebzhvN5g2rRfF5/Pq83n9edz+vM57Xn81rVmvN5jfm8+nxebT6vOp9Xmc8rVyvN54UFoIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYaaKCBBhpooIEGGmiggQYa6P8X6H8BLUs56/R/X1IAAAAASUVORK5CYII=', black = 'iVBORw0KGgoAAAANSUhEUgAAALQAAAB4CAYAAABb59j9AAABuklEQVR42u3DgWYQAAAA0ZNEkiSRJEkkSRLJJIkkSSJJkkiSJJJkJjKTJJIkiSRJIkmSSJIkkiSJJEkiSZIxk/qPc48HicyEVpSJrSiTWlEmt6JMaUWZ2ooyrRVleivKjFaUma0os1pRZreizGlFmduKMq8VZX4ryoJWlIWtKItaURa3oixpRVnairKsFWV5K8qKVpSVrSgDrSirWlFWt6KsaUVZ24qyrhVlfSvKhlaUja0om1pRNreibGlF2dqKsq0VZXsryo5WlJ2tKLtaUXa3ouxpRdnbirKvFWV/K8qBVpSDrSiHWlEOt6IcaUU52opyrBVlsBVlqBXleCvKiVaU4VaUkVaUk60op1pRTreinGlFOduKcq4V5XwryoVWlIutKJdaUS63olxpRbnainKtFeV6K8qNVpSbrSi3WlFut6LcaUW524pyrxXlfivKg1aUh60oj1pRHreiPGlFedqK8qwV5XkryotWlJetKK9aUV63orxpRXnbivKuFeV9K8qHVpSPrSifWlE+t6J8aUX52oryrRXleyvKj1aUn60ov1pRfrei/GlFGW1FGWtFGW9F+duK8q+1/A9PaAhHrMXIjwAAAABJRU5ErkJggg=='}
        local P = {}
        P.xor = (bit32 and bit32.bxor) or (bit and bit.bxor) or function(a, b)
            local r, p = 0, 1
            while a > 0 or b > 0 do
                local x, y = a % 2, b % 2
                if x ~= y then r = r + p end
                a = (a - x) / 2
                b = (b - y) / 2
                p = p * 2
            end
            return r
        end
        function P.crc(s)
            if not P.tab then
                P.tab = {}
                for i = 0, 255 do
                    local c = i
                    for _ = 1, 8 do
                        if c % 2 == 1 then c = P.xor(3988292384, floor(c / 2)) % 4294967296 else c = floor(c / 2) end
                    end
                    P.tab[i] = c
                end
            end
            local c = 4294967295
            for i = 1, #s do c = P.xor(P.tab[P.xor(c % 256, s:byte(i)) % 256], floor(c / 256)) % 4294967296 end
            return P.xor(c, 4294967295) % 4294967296
        end
        function P.u32(v)
            return string.char(floor(v / 16777216) % 256, floor(v / 65536) % 256, floor(v / 256) % 256, v % 256)
        end
        function P.chunk(k, d) return P.u32(#d) .. k .. d .. P.u32(P.crc(k .. d)) end
        function P.png(mask, n, c)
            local col = string.char(round(c[1]), round(c[2]), round(c[3]))
            return F.png(n, n, function(x, y)
                local at = y * n + x + 1
                return col .. string.char(tonumber(mask:sub(at, at), 16) * 17)
            end)
        end
        function F.png(w, h, dot)
            local t = {}
            for y = 0, h - 1 do
                t[#t + 1] = '\0'
                for x = 0, w - 1 do t[#t + 1] = dot(x, y) end
            end
            local raw = concat(t)
            local a, b = 1, 0
            for i = 1, #raw do
                a = (a + raw:byte(i)) % 65521
                b = (b + a) % 65521
            end
            local l = #raw
            return '\137PNG\r\n\26\n' .. P.chunk('IHDR', P.u32(w) .. P.u32(h) .. '\8\6\0\0\0')
                .. P.chunk('IDAT', '\120\1\1' .. string.char(l % 256, floor(l / 256), 255 - l % 256,
                255 - floor(l / 256)) .. raw .. P.u32(b * 65536 + a)) .. P.chunk('IEND', '')
        end
        picture = function(key, x, y, w, h, a, make, r)
            a = (a or 1) * alpha
            local X, Y = x * sc + gx, y * sc + gy
            a = a * seen(X, Y, w * sc, h * sc)
            local fresh = R.pics[key] == nil
            if fresh and R.picT == tick then a = 0 end
            local o = slot('Image', a)
            if not o then return false end
            if fresh then
                R.picT = tick
                R.pics[key] = true
            end
            if o.c.key ~= key then
                o.c.key = key
                o.d.Data = make()
                R.writes = R.writes + 1
            end
            writeV(o, 'Position', px(X), px(Y))
            writeV(o, 'Size', px(w * sc), px(h * sc))
            local q = px((r or 0) * sc)
            if (o.c.k or 0) ~= q then
                o.c.k = q
                pcall(function() o.d.Rounding = q end)
            end
            return o.d.IsLoaded ~= false
        end
        local ICONN = 26
        icon = function(name, cx, cy, size, c, a)
            local m = ASSET.icons[name]
            if not m then
                slot('Image', 0)
                return
            end
            local g = max(c[1], c[2], c[3])
            local tint = g - min(c[1], c[2], c[3]) > 12
            local col, al = {255, 255, 255}, g / 255
            if tint then
                col = {px(c[1] / 12) * 12, px(c[2] / 12) * 12, px(c[3] / 12) * 12}
                for i = 1, 3 do col[i] = min(255, col[i]) end
                al = 1
            end
            local key = name .. '|' .. F.hex(col)
            P.cache = P.cache or {}
            picture(key, cx - size / 2, cy - size / 2, size, size, (a or 1) * al, function()
                if not P.cache[key] then
                    P.n = (P.n or 0) + 1
                    if P.n > 120 then
                        P.cache = {}
                        P.n = 1
                    end
                    P.cache[key] = P.png(m, ICONN, col)
                end
                return P.cache[key]
            end)
        end
    end
    local dt, now = 0, 0
    local AN = {}
    local function an(id)
        local a = AN[id]
        if not a then
            a = {}
            AN[id] = a
        end
        return a
    end
    local function tween(id, to, ms, ease)
        local a = an(id)
        if a.to == nil then
            a.to = to
            a.v = to
            a.from = to
            a.t = ms
        end
        if a.to ~= to then
            a.from = a.v
            a.to = to
            a.t = 0
        end
        a.t = a.t + dt * 1000
        if a.t >= ms then a.v = to else a.v = mix(a.from, to, (ease or E.outCubic)(a.t / ms)) end
        return a.v
    end
    local function linear(id, to, ms)
        local a = an(id)
        if a.v == nil then a.v = to end
        local s = dt * 1000 / ms
        if a.v < to then a.v = min(to, a.v + s) else a.v = max(to, a.v - s) end
        return a.v
    end
    local function expo(id, to, k)
        local a = an(id)
        if a.v == nil then a.v = to end
        a.v = to + (a.v - to) * exp(-k * dt)
        if abs(a.v - to) < 1e-3 then a.v = to end
        return a.v
    end
    function F.settle(id, to, k)
        local a = an(id)
        if a.to == nil then
            a.to = to
            a.v = to
            a.t = 9
        end
        if a.to ~= to then
            a.to = to
            a.t = 0
        end
        a.t = a.t + dt
        if a.t > 2.2 then a.v = to else a.v = to + (a.v - to) * exp(-k * dt) end
        return a.v
    end
    local function jump(id, v)
        local a = an(id)
        a.v = v
        a.to = v
        a.from = v
        a.t = 1e9
    end
    local function liveText(id, t, x, y, s, c, a, ls)
        t = tostring(t)
        a = a or 1
        local q = an('tx' .. id)
        if q.s == nil then
            q.s = t
            q.k = 1e9
            q.c = 1e9
        end
        if q.s ~= t then
            if q.c > 400 then
                q.old = q.s
                q.k = 0
            end
            q.s = t
            q.c = 0
        end
        q.k = q.k + dt * 1000
        q.c = q.c + dt * 1000
        local f = E.outCubic(clamp(q.k / T.swap))
        if not ls then text(q.old or '', x, y, s, c, f < 1 and a * (1 - f) or 0) end
        return text(t, x, y, s, c, a * f, ls)
    end
    local M = {x = -999, y = -999, down = false, press = false, release = false, rpress = false, dbl = false,
        wheel = 0}
    local ui, ed, listen, save, notify
    local cap, layer, topL, topW, used, tip, ghost = nil, 0, 0, nil, false, nil, 0
    local W, H = 1920, 1080
    local LAY = {widget = -1, menu = 0, acct = 1, row = 2, list = 3, pick = 4, ask = 5, note = 9}
    local function mx() return (M.x - gx) / sc end
    local function my() return (M.y - gy) / sc end
    local function inside(x, y, w, h)
        local X, Y = x * sc + gx, y * sc + gy
        return M.x >= X and M.x < X + w * sc and M.y >= Y and M.y < Y + h * sc and M.x >= clip[1] and M.x < clip[3]
            and M.y >= clip[2] and M.y < clip[4]
    end
    local function hot(x, y, w, h)
        return not cap and ghost == 0 and layer == topL and alpha > .5 and inside(x, y, w, h)
    end
    local function press(h)
        if h and M.press then
            used = true
            return true
        end
        return false
    end
    function F.dragging(id, h)
        local k = 'dr' .. id
        if press(h) then
            cap = k
            return 'start', mx(), my()
        end
        if cap == k then return M.down and 'move' or 'drop', mx(), my() end
    end
    local function rpress(h)
        if h and M.rpress then
            M.rpress = false
            return true
        end
        return false
    end
    local function say(h, t)
        if h and t then tip = str(t) end
    end
    function F.inRect(r) return r and M.x >= r[1] and M.x < r[1] + r[3] and M.y >= r[2] and M.y < r[2] + r[4] end
    local VK = {RMB = 2, MMB = 4, MB4 = 5, MB5 = 6, BACK = 8, TAB = 9, ENTER = 13, CAPS = 20, ESC = 27, SPACE = 32,
        PGUP = 33, PGDN = 34, END = 35, HOME = 36, LEFT = 37, UP = 38, RIGHT = 39, DOWN = 40, INS = 45, DEL = 46,
        ['NUM*'] = 106, ['NUM+'] = 107, ['NUM-'] = 109, ['NUM.'] = 110, ['NUM/'] = 111, LSHIFT = 160, RSHIFT = 161,
        LCTRL = 162, RCTRL = 163, LALT = 164, RALT = 165, [';'] = 186, ['='] = 187, [','] = 188, ['-'] = 189,
        ['.'] = 190, ['/'] = 191, ['`'] = 192, ['['] = 219, ['\\'] = 220, [']'] = 221, ["'"] = 222}
    local CHAR = {SPACE = {' ', ' '}, ['NUM*'] = {'*', '*'}, ['NUM+'] = {'+', '+'}, ['NUM-'] = {'-', '-'},
        ['NUM.'] = {'.', '.'}, ['NUM/'] = {'/', '/'}, [';'] = {';', ':'}, ['='] = {'=', '+'}, [','] = {',', '<'},
        ['-'] = {'-', '_'}, ['.'] = {'.', '>'}, ['/'] = {'/', '?'}, ['`'] = {'`', '~'}, ['['] = {'[', '{'},
        ['\\'] = {'\\', '|'}, [']'] = {']', '}'}, ["'"] = {"'", '"'}}
    do
        for i = 65, 90 do
            local c = string.char(i)
            VK[c] = i
            CHAR[c] = {c:lower(), c}
        end
        local s = ')!@#$%^&*('
        for i = 0, 9 do
            VK[tostring(i)] = 48 + i
            VK['NUM' .. i] = 96 + i
            CHAR[tostring(i)] = {tostring(i), s:sub(i + 1, i + 1)}
            CHAR['NUM' .. i] = {tostring(i), tostring(i)}
        end
        for i = 1, 24 do VK['F' .. i] = 111 + i end
    end
    local held, wait = {}, {}
    function F.isDown(vk)
        local ok, v = pcall(iskeypressed, vk)
        return ok and v and true or false
    end
    function F.keyDown(name)
        if listen then
            local r, b, fresh = listen.r, listen.b, listen.fresh
            listen = nil
            local own, user = r.k ~= 'menukey' and ui.keys[r.id] or nil, nil
            if not own then
                for id, l in pairs(ui.keys) do
                    for _, q in ipairs(l) do
                        if q.key == name and ui.items[id] then user = ui.items[id] end
                    end
                end
            end
            local twice = false
            for _, q in ipairs(own or {}) do
                if q ~= b and q.key == name then twice = true end
            end
            if name ~= 'ESC' and (user or twice or (own and name == ui.key)) then
                notify({title = str(r.text), text = F.keyName(name)
                    .. (user and ' is already used by ' .. str(user.text) .. '.' or twice
                    and ' is already a key of this row.' or ' opens the menu. Choose another key.'), kind = 'warn',
                    tag = 'clash'})
                return
            end
            if name == 'ESC' and r.single then
                local k = r.firstKeys[1] and r.firstKeys[1].key
                if k ~= ui.key then b.key = k end
            elseif name == 'ESC' then
                if r.k == 'menukey' then return end
                local a = ui.keys[r.id]
                local i = index(a, b)
                if i then remove(a, i) end
                if not fresh and b.key then
                    notify({title = str(r.text), text = 'Key ' .. F.keyName(b.key) .. ' removed.'})
                end
            else
                b.key = name
                if r.k == 'menukey' then ui.key = name end
            end
            if r.rekey then F.try(r.rekey, b.key, r) end
            save()
            return
        end
        if name == ui.key then
            ui:setOpen(not ui.open)
            return
        end
        if ed then return end
        for id, list in pairs(ui.keys) do
            local r = ui.items[id]
            if r and not F.locked(r) then
                for _, b in ipairs(list) do
                    if b.key == name and b.mode ~= 'hold' then
                        if r.k == 'button' then
                            F.push(r, name)
                        elseif r.k == 'keys' then
                            if r.click then F.try(r.click, r, name) end
                        elseif r.k == 'toggle' then
                            r:set(not r:get())
                            if ui.keyNotes then
                                local on = r:get()
                                notify({title = str(r.text), text = (on and 'Switched on with '
                                    or 'Switched off with ') .. F.keyName(name) .. '.', kind = on and 'ok' or 'off',
                                    time = 2200, tag = 'key' .. id})
                            end
                        end
                        break
                    end
                end
            end
        end
    end
    function F.stopEdit(keep)
        local e = ed
        if not e then return end
        ed = nil
        if keep then
            if e.ok then e.ok(e.s) end
        else
            if e.live then e.live(e.first) end
            if e.cancel then e.cancel() end
        end
    end
    function F.startEdit(id, s, o)
        F.stopEdit(true)
        s = tostring(s)
        o = o or {}
        ed = assign({id = id, s = s, first = s, a = o.all and 0 or #s, b = #s, t = 0, scroll = 0, max = 80}, o)
        return ed
    end
    function F.editing(id) return ed ~= nil and ed.id == id end
    function F.typeText(t)
        local e = ed
        if not e then return end
        local lo, hi = min(e.a, e.b), max(e.a, e.b)
        local keep = {}
        for ch in tostring(t):gmatch('.') do
            if ch >= ' ' and (not e.filter or ch:match(e.filter)) then insert(keep, ch) end
        end
        t = concat(keep):sub(1, max(0, e.max - #e.s + hi - lo))
        e.s = e.s:sub(1, lo) .. t .. e.s:sub(hi + 1)
        e.a = lo + #t
        e.b = e.a
        e.t = 0
        if e.live then e.live(e.s) end
    end
    function F.typeKey(k, ctrl, shift)
        local e = ed
        if not e then return false end
        if e.onKey and e.onKey(k) then return true end
        local n, sel = #e.s, e.a ~= e.b
        local function word(d)
            local i = e.b
            if d < 0 then
                while i > 0 and e.s:sub(i, i) == ' ' do i = i - 1 end
                while i > 0 and e.s:sub(i, i) ~= ' ' do i = i - 1 end
            else
                while i < n and e.s:sub(i + 1, i + 1) ~= ' ' do i = i + 1 end
                while i < n and e.s:sub(i + 1, i + 1) == ' ' do i = i + 1 end
            end
            return i
        end
        local function go(i)
            e.b = clamp(i, 0, n)
            if not shift then e.a = e.b end
            e.t = 0
        end
        if k == 'BACK' then
            if not sel then e.a = ctrl and word(-1) or max(0, e.b - 1) end
            F.typeText('')
            return true
        elseif k == 'DEL' then
            if not sel then e.a = ctrl and word(1) or min(n, e.b + 1) end
            F.typeText('')
            return true
        elseif k == 'LEFT' then
            go((sel and not shift and not ctrl) and min(e.a, e.b) or ctrl and word(-1) or e.b - 1)
            return true
        elseif k == 'RIGHT' then
            go((sel and not shift and not ctrl) and max(e.a, e.b) or ctrl and word(1) or e.b + 1)
            return true
        elseif k == 'HOME' or k == 'UP' then
            go(0)
            return true
        elseif k == 'END' or k == 'DOWN' then
            go(n)
            return true
        elseif k == 'ENTER' or k == 'TAB' then
            F.stopEdit(true)
            return true
        elseif k == 'ESC' then
            F.stopEdit(false)
            return true
        end
        if ctrl and k == 'A' then
            e.a = 0
            e.b = n
            return true
        end
        if ctrl and (k == 'C' or k == 'X') then
            local lo, hi = min(e.a, e.b), max(e.a, e.b)
            if hi > lo then
                pcall(function() setclipboard(e.s:sub(lo + 1, hi)) end)
                if k == 'X' then F.typeText('') end
            end
            return true
        end
        if ctrl and k == 'V' then
            local ok, v = pcall(function() return getclipboard() end)
            if ok and type(v) == 'string' then F.typeText((v:gsub('%s+', ' '))) end
            return true
        end
        return false
    end
    function F.drawEdit(x, y, w, size, c, right, rx, ry, rw, rh)
        local e = ed
        e.seen = true
        local full, cx = tw(e.s, size), tw(e.s:sub(1, e.b), size)
        e.t = e.t + dt * 1000
        e.rect = {rx * sc + gx, ry * sc + gy, rw * sc, rh * sc}
        local a0 = 0
        if full > w then
            a0 = min(e.scroll, #e.s)
            while a0 > 0 and tw(e.s:sub(a0 + 1), size) < w - 6 do a0 = a0 - 1 end
            if e.b < a0 then a0 = e.b end
            while tw(e.s:sub(a0 + 1, e.b), size) > w - 2 do a0 = a0 + 1 end
        end
        e.scroll = a0
        local off = tw(e.s:sub(1, a0), size)
        local ox = (right and full <= w) and x + w - full or x - off
        local function at()
            local m, i, p = mx() - ox, 0, 0
            for j = 1, #e.s do
                local q = tw(e.s:sub(j, j), size)
                if m < p + q / 2 then break end
                p = p + q
                i = j
            end
            return i
        end
        local hv = hot(rx, ry, rw, rh)
        if press(hv) then
            if M.dbl then
                e.a = 0
                e.b = #e.s
            else
                e.a = at()
                e.b = e.a
                cap = 'ed'
            end
            e.t = 0
        elseif cap == 'ed' and M.down then
            e.b = at()
        end
        pushClip(x - 1, y - size, w + 3, size + 6)
        local lo, hi = min(e.a, e.b), max(e.a, e.b)
        local s0, s1 = tw(e.s:sub(1, lo), size), tw(e.s:sub(1, hi), size)
        fill(ox + s0 - 1, y - size + 1, s1 - s0 + 2, size + 3, 2, ui.now, hi > lo and .38 or 0)
        text(e.s:sub(a0 + 1), ox + off, y, size, c)
        fill(ox + cx, y - size + 1, 1, size + 2, 0, K.white, e.t % 1060 < 530 and .9 or 0)
        popClip()
    end
    local acc = {214, 112, 145}
    local saved = {}
    local Item = {}
    Item.__index = Item
    function Item:get()
        if self.read then
            local v = F.try(self.read)
            if v == nil then return self.first end
            return v
        end
        return ui.values[self.id]
    end
    local steps, redo = {}, {}
    F.act = 0
    function F.entry(r, what, old, i)
        local e = {r = r, what = what, i = i, old = copy(old)}
        if what == 'v' and r.snap then e.back = F.try(r.snap) end
        if r.read and r.home then
            e.tabs = {}
            for _, q in ipairs(ui.order) do
                if q.k == 'tabs' and q.home and q.home.card == r.home.card then insert(e.tabs, {q, q:get()}) end
            end
        end
        return e
    end
    function F.log(r, what, old, i)
        if not F.live or F.quietLog or r.k == 'preview' or r.k == 'part' then return end
        local l = steps[#steps]
        redo = {}
        if not l or l.act ~= F.act then
            l = {act = F.act}
            insert(steps, l)
            if #steps > 60 then remove(steps, 1) end
        end
        for _, e in ipairs(l) do
            if e.r == r and e.what == what and e.i == i then return end
        end
        insert(l, F.entry(r, what, old, i))
    end
    function F.now(e)
        if e.what == 'c' then
            return (ui.colors[e.r.id] or {})[e.i]
        elseif e.what == 'k' then
            return ui.keys[e.r.id]
        end
        return e.r:get()
    end
    local function alike(a, b)
        if type(a) ~= 'table' or type(b) ~= 'table' then return a == b end
        for k, v in pairs(a) do
            if not alike(v, b[k]) then return false end
        end
        for k in pairs(b) do
            if a[k] == nil then return false end
        end
        return true
    end
    function F.undo(back)
        local from, to = back and steps or redo, back and redo or steps
        local name = nil
        F.quietLog = true
        while not name and #from > 0 do
            local l, o = remove(from), {act = -1}
            for i = #l, 1, -1 do
                local e = l[i]
                local r = e.r
                for _, q in ipairs(e.tabs or {}) do
                    if q[1]:get() ~= q[2] then q[1]:set(q[2]) end
                end
                if not F.locked(r) and (e.back or not alike(F.now(e), e.old)) then
                    insert(o, F.entry(r, e.what, F.now(e), e.i))
                    name = name or r
                    if e.what == 'c' then
                        ui.colors[r.id][e.i] = copy(e.old)
                        if r.recolor then F.try(r.recolor, e.i, ui.colors[r.id][e.i]) end
                    elseif e.what == 'k' then
                        local a = ui.keys[r.id]
                        while #a > 0 do remove(a) end
                        for _, b in ipairs(copy(e.old)) do insert(a, b) end
                        if r.rekey and a[1] then F.try(r.rekey, a[1].key, r) end
                    else
                        r:set(copy(e.old))
                        if e.back then F.try(e.back) end
                    end
                    an('fl' .. r.uid).t = 1.2
                end
            end
            if #o > 0 then insert(to, o) end
        end
        F.quietLog = false
        save()
        if not name then
            notify({title = back and 'Nothing to undo' or 'Nothing to redo', kind = 'off', time = 1500, tag = 'undo'})
            return
        end
        notify({title = back and 'Undone' or 'Done again', text = str(name.text), time = 1800, tag = 'undo'})
    end
    function F.forgetSteps()
        while #steps > 0 do remove(steps) end
        redo = {}
    end
    function F.pair(r, v)
        local function fit(q, lo, hi)
            q = clamp(tonumber(q) or lo, lo, hi)
            if r.step then
                q = clamp(tonumber(string.format('%.12g', lo + round((q - lo) / r.step) * r.step)), lo, hi)
            end
            return q
        end
        v = type(v) == 'table' and v or {}
        if r.k == 'pad' or r.k == 'curve' then return {fit(v[1], r.min, r.max), fit(v[2], r.min, r.max)} end
        local a, b = fit(v[1], r.min, r.max), fit(v[2] or r.max, r.min, r.max)
        return {min(a, b), max(a, b)}
    end
    F.NUMS = {slider = true, stepper = true, dial = true}
    function Item:set(v, quiet)
        if self.k == 'range' or self.k == 'pad' or self.k == 'curve' then
            v = F.pair(self, v)
            local o = self:get()
            if type(o) == 'table' and o[1] == v[1] and o[2] == v[2] then return self end
        end
        if self.k == 'tabs' then v = clamp(floor(tonumber(v) or 1), 1, #self.pages) end
        if F.NUMS[self.k] then
            v = clamp(tonumber(v) or 0, self.min, self.max)
            if self.step then
                v = clamp(tonumber(string.format('%.12g', self.min + round((v - self.min) / self.step) * self.step)),
                    self.min, self.max)
            end
        end
        if self.multi and v[1] ~= nil then
            local m = {}
            for _, q in ipairs(v) do m[tostring(q)] = true end
            v = m
        end
        if self.multi and self.least and next(v) == nil then return self end
        if self.k == 'label' then self.text = v end
        if F.NUMS[self.k] and v == self:get() then return self end
        if self.k ~= 'label' and self.k ~= 'tabs' then F.log(self, 'v', self:get()) end
        local live = F.live
        F.live = false
        if self.write then F.try(self.write, v) else ui.values[self.id] = v end
        save()
        if not quiet and self.change then F.try(self.change, v, self) end
        F.live = live
        return self
    end
    function F.level(q) return q == true and 1 or tonumber(q) or 0 end
    function Item:pick(name)
        if not self.multi then return self:set(name) end
        local v = copy(self:get())
        if self.levels then
            local n = F.level(v[name]) + 1
            v[name] = n <= #self.levels and n or nil
            if self.least and next(v) == nil then v[name] = 1 end
        elseif v[name] then
            v[name] = nil
        else
            v[name] = true
        end
        return self:set(v)
    end
    function Item:active()
        if F.locked(self) then return false end
        if self.k == 'keys' then
            for _, b in ipairs(ui.keys[self.id] or {}) do
                if b.key and held[b.key] == true then return true end
            end
            return false
        end
        if not self:get() then return false end
        local any = false
        for _, b in ipairs(ui.keys[self.id] or {}) do
            if b.mode == 'hold' and b.key then
                if held[b.key] == true then return true end
                any = true
            end
        end
        return not any
    end
    function Item:setText(t)
        self.text = t
        if self.edit and type(t) ~= 'function' then ui.values[self.id] = t end
        return self
    end
    function Item:setTip(t)
        self.tip = t
        return self
    end
    function Item:setOptions(o)
        self.options = o
        local d = F.PO.list.open
        if d and d.key == self.id then
            d.options = F.optList(self)
            d.cur = 0
        end
        return self
    end
    function Item:show(on)
        self.off = on == false
        return self
    end
    function Item:lock(why)
        self.locked = why == nil or why
        return self
    end
    function Item:setBadge(t)
        self.badge = t
        return self
    end
    function F.locked(r)
        local l = r.locked
        if type(l) == 'function' then l = F.try(l) end
        return l or false
    end
    function Item:settings()
        if not self.sub then
            local st = assign({}, self.home and self.home.steps or {})
            self.sub = F.newRows(self.home and self.home.card, st)
            self.sub.row = self
            self.sub.parent = self
        end
        return self.sub
    end
    function Item:addKey(key, mode)
        mode = mode or 'toggle'
        local a = ui.keys[self.id]
        if not a then
            a = {}
            ui.keys[self.id] = a
        end
        if self.born == tick then
            insert(self.firstKeys, {key = key, mode = mode})
            local s = saved.keys and saved.keys[self.id]
            if s then
                if #a == 0 then
                    for i, b in ipairs(copy(s)) do a[i] = b end
                end
                return self
            end
        end
        for _, b in ipairs(a) do
            if b.key == key and b.mode == mode then return self end
        end
        insert(a, {key = key, mode = mode})
        save()
        return self
    end
    function Item:addColor(name, c)
        self.colors = assign({}, self.colors or {})
        insert(self.colors, {name = name, color = c})
        local a = ui.colors[self.id]
        if not a then
            a = {}
            ui.colors[self.id] = a
        end
        if self.born == tick then
            insert(self.firstColors, {c[1], c[2], c[3], c[4] or 1})
            local s = saved.colors and saved.colors[self.id]
            if s and s[#self.colors] then
                ui.colors[self.id] = {}
                for i = 1, #self.colors do ui.colors[self.id][i] = copy(s[i]) end
                return self
            end
        end
        insert(a, {c[1], c[2], c[3], c[4] or 1})
        return self
    end
    function Item:getColor(i)
        local c = (ui.colors[self.id] or {})[i or 1]
        if c then return Color3.fromRGB(round(c[1]), round(c[2]), round(c[3])), c[4] end
    end
    local uid, TAKEN, IDS = 0, {}, setmetatable({}, {__mode = 'k'})
    function F.numOf(o)
        if not IDS[o] then
            uid = uid + 1
            IDS[o] = uid
        end
        return IDS[o]
    end
    function F.slug(t)
        t = tostring(str(t) or ''):lower():gsub('[^%w]+', '_'):gsub('^_+', ''):gsub('_+$', '')
        if t == '' then return 'item' end
        return t
    end
    function F.full4(list)
        local o = {}
        for i, c in ipairs(list or {}) do
            local q = c.color or c
            o[i] = {q[1], q[2], q[3], q[4] or 1}
        end
        return o
    end
    local Rows = {}
    Rows.__index = Rows
    function F.newRows(card, steps) return setmetatable({rows = {}, card = card, steps = steps or {}}, Rows) end
    function Rows:add(kind, o)
        local r = setmetatable(assign({k = kind, e = 1}, o or {}), Item)
        uid = uid + 1
        r.uid = uid
        r.born = tick
        r.home = self
        if not r.id then
            local base = F.slug(r.text or r.title or kind)
            local id, i = base, 2
            while TAKEN[id] do
                id = base .. '_' .. i
                i = i + 1
            end
            r.id = id
        elseif TAKEN[r.id] then
            local base, i = r.id, 2
            while TAKEN[base .. '_' .. i] do i = i + 1 end
            r.id = base .. '_' .. i
            print(NAME .. ': the id "' .. base .. '" is used twice, this row is now "' .. r.id .. '"')
        end
        TAKEN[r.id] = true
        ui.items[r.id] = r
        r.first = copy(r.value)
        r.firstKeys = {}
        for i, k in ipairs(r.keys or {}) do
            r.firstKeys[i] = type(k) == 'string' and {key = k, mode = 'toggle'}
                or {key = k.key, mode = k.mode or 'toggle'}
        end
        r.firstColors = F.full4(r.colors)
        if not r.read and r.value ~= nil then
            local v = saved.values and saved.values[r.id]
            if v ~= nil and (type(v) == type(r.value) or (kind == 'dropdown' and r.value == ''
                and type(v) == 'number')) then
                ui.values[r.id] = v
            elseif type(ui.values[r.id]) ~= type(r.value) then
                ui.values[r.id] = copy(r.value)
            end
        end
        if r.edit and type(r.text) ~= 'function' then
            if saved.values and type(saved.values[r.id]) == 'string' then r.text = saved.values[r.id] end
            ui.values[r.id] = r.text
        end
        if kind == 'toggle' or kind == 'keys' then
            ui.keys[r.id] = copy(saved.keys and saved.keys[r.id] or r.firstKeys)
        end
        if #r.firstColors > 0 then
            local c = saved.colors and saved.colors[r.id]
            ui.colors[r.id] = c and #c == #r.firstColors and c or copy(r.firstColors)
        end
        insert(self.rows, r)
        return r
    end
    local function with(d, o) return assign({}, d, o or {}) end
    function Rows:toggle(o) return self:add('toggle', with({value = false}, o)) end
    function Rows:slider(o)
        local r = self:add('slider', with({min = 0, max = 100, value = o.min or 0}, o))
        if not r.read then ui.values[r.id] = clamp(ui.values[r.id], r.min, r.max) end
        return r
    end
    function F.optName(q) return tostring(type(q) == 'table' and q.text or q) end
    function F.optList(r)
        local l = {}
        for i, q in ipairs(r.options) do
            l[i] = type(q) == 'table' and assign({}, q, {text = tostring(q.text), raw = q.text})
                or {text = tostring(q), raw = q}
        end
        return l
    end
    function Rows:dropdown(o)
        o = with({}, o)
        if o.multi then
            local v = {}
            for k, x in pairs(o.value or {}) do
                if type(k) == 'number' then v[tostring(x)] = true elseif x then v[k] = true end
            end
            o.value = v
        elseif o.value == nil then
            local q = o.options[1]
            if type(q) == 'table' then q = q.text end
            o.value = q == nil and '' or q
        end
        return self:add('dropdown', o)
    end
    function Rows:textbox(o) return self:add('textbox', with({value = ''}, o)) end
    function Rows:label(o) return self:add('label', type(o) == 'table' and o or {text = o}) end
    function Rows:button(o) return self:add('button', o) end
    function Rows:section(t) return self:add('section', type(t) == 'table' and t or {text = t}) end
    function Rows:keys(o) return self:add('keys', o) end
    function Rows:colors(o) return self:add('colors', o) end
    function Rows:range(o)
        o = with({min = 0, max = 100}, o)
        o.value = F.pair({min = o.min, max = o.max, step = o.step}, o.value or {o.min, o.max})
        local r = self:add('range', o)
        if not r.read then ui.values[r.id] = F.pair(r, ui.values[r.id]) end
        return r
    end
    function Rows:pad(o)
        o = with({min = 0, max = 1, decimals = 2, h = 110}, o)
        local m = (o.min + o.max) / 2
        o.value = o.value or {m, m}
        local r = self:add('pad', o)
        if not r.read then ui.values[r.id] = F.pair(r, ui.values[r.id]) end
        return r
    end
    function Rows:curve(o)
        o = with({min = .05, max = .95, step = .01, decimals = 2, h = 132, names = {'Pull', 'Distance'},
            presets = {{'Soft', .5, .25}, {'Straight', .5, .5}, {'Strong', .35, .7}}}, o)
        o.value = o.value or {.5, .5}
        o.picks = {}
        for i, q in ipairs(o.presets) do o.picks[i] = q[1] end
        local r = self:add('curve', o)
        if not r.read then ui.values[r.id] = F.pair(r, ui.values[r.id]) end
        return r
    end
    function Rows:progress(o) return self:add('progress', o) end
    function Rows:graph(o) return self:add('graph', with({h = 64, every = .1}, o)) end
    function F.number(self, k, o)
        local r = self:add(k, o)
        if not r.read then ui.values[r.id] = clamp(ui.values[r.id], r.min, r.max) end
        return r
    end
    function Rows:stepper(o)
        return F.number(self, 'stepper', with({min = 0, max = 100, step = 1, value = o.min or 0}, o))
    end
    function Rows:dial(o)
        return F.number(self, 'dial', with({min = 0, max = 360, step = 1, wrap = o.max == nil, value = o.min or 0},
            o))
    end
    function F.many(self, k, o)
        o = with({}, o)
        local v = {}
        for i, x in pairs(o.value or {}) do
            if type(i) == 'number' then
                v[tostring(x)] = true
            elseif x then
                v[i] = type(x) == 'number' and x or true
            end
        end
        o.value = v
        if o.levels == true then o.levels = F.LEVELS end
        o.multi = true
        return self:add(k, o)
    end
    function Rows:chips(o) return F.many(self, 'chips', o) end
    function Rows:figure(o) return F.many(self, 'figure', with({options = F.PARTS}, o)) end
    function Rows:note(o) return self:add('note', type(o) == 'table' and o or {text = o}) end
    function Rows:stats(o) return self:add('stats', o) end
    function Rows:space(h) return self:add('space', {h = h or 6}) end
    function Rows:custom(o) return self:add('custom', with({h = 32}, o)) end
    function Rows:group(when)
        local r = self:add('group', {when = when})
        local g = F.newRows(self.card, self.steps)
        r.rows = g.rows
        g.row = r
        return g
    end
    function Rows:tabs(o)
        local r = self:add('tabs', with({value = 1, options = o.names}, o))
        r.pages = {}
        for i = 1, #o.names do
            local st = assign({}, self.steps)
            insert(st, function() r:set(i) end)
            r.pages[i] = F.newRows(self.card, st)
            r.pages[i].row = r
        end
        if not r.read then ui.values[r.id] = clamp(floor(tonumber(ui.values[r.id]) or 1), 1, max(1, #r.pages)) end
        local a = assign({}, r.pages)
        a.row = r
        return a
    end
    local PO = {acct = {}, row = {}, list = {}, pick = {}, ask = {}}
    F.PO = PO
    local openRow, openPick, openList, openOptions, drawRows
    local function hov(id, h) return tween('th' .. id, h and 1 or 0, T.text) end
    local function switchText(id, on, h)
        return mixc(K.dim, K.text, max(linear('tl' .. id, on and 1 or 0, T.toggle), hov(id, h)))
    end
    function F.rowPress(h) return F.calm and not used and press(h) end
    function F.onAcc() return acc[1] * .3 + acc[2] * .59 + acc[3] * .11 > 185 and {28, 28, 28} or K.knob end
    function F.tick(x, y, c, a)
        line(x - 3.5, y, x - 1, y + 2.5, c, a, 1.5)
        line(x - 1, y + 2.5, x + 3.5, y - 2.5, c, a, 1.5)
    end
    function F.chosen(l, all, w)
        if #l == all and all > 2 then return 'All' end
        local t = concat(l, ', ')
        if #l < 2 or tw(t, 10) <= w then return fitText(t, 10, w) end
        return fitText(l[1], 10, w - tw(' +' .. (#l - 1), 10)) .. ' +' .. (#l - 1)
    end
    function F.drawSwitch(id, right, cy, on)
        local c, e = linear('tg' .. id, on and 1 or 0, T.toggle), expo('tk' .. id, on and 1 or 0, T.switchK)
        local x = right - 28
        local kx, r = x + 9 + 10 * e, 4 + 2 * e
        fill(x, cy - 9, 28, 18, 9, mixc(K.track, acc, c))
        local m = 4 * e * (1 - e)
        local kw, kh = r + 2.6 * m, r - .7 * m
        fill(kx - kw - 1.5, cy - kh - 1.5, 2 * kw + 3, 2 * kh + 3, kh + 1.5, K.black, .16)
        fill(kx - kw, cy - kh, 2 * kw, 2 * kh, kh, mixc(K.rest, F.onAcc(), e))
    end
    function F.drawSlider(id, x, cy, w, v, lo, hi, put)
        local h = hot(x - 6, cy - 9, w + 12, 18)
        if press(h) then cap = 'sl' .. id end
        local drag = cap == 'sl' .. id
        if drag then put(lo + (hi - lo) * clamp((mx() - x) / w)) end
        local e, f = tween('sh' .. id, (h or drag) and 1 or 0, T.hover, E.outQuad),
            expo('sk' .. id, clamp((v - lo) / max(1e-9, hi - lo)), T.knobK)
        local kx = x + w * f
        fill(x, cy - 2, w, 4, 2, K.track)
        fill(x, cy - 2, w * f, 4, 2, acc)
        disc(kx, cy, 5 + 5 * e, acc, .28 * e)
        disc(kx, cy, 5 + e, K.knob)
        return drag
    end
    function F.fieldBox(x, y, w, h, e) panel(x, y, w, h, T.rField, K.field, mixc(K.soft, mixc(K.bg, acc, .6), e)) end
    function F.hoverBox(x, y, w, h, r, e) panel(x, y, w, h, r, K.field, K.soft, e) end
    function F.segments(id, x, y, w, h, opts, cu, put, tipText)
        panel(x, y, w, h, T.rBox, K.field, K.soft)
        local n = #opts
        local sw = (w - 4) / n
        local L = round(x + 2 + expo('sL' .. id, sw * (max(1, cu) - 1), 18))
        fill(L, y + 2, sw, h - 4, T.rSmall, mixc(K.card, acc, .36), tween('sN' .. id, cu > 0 and 1 or 0, T.hover))
        for i, o in ipairs(opts) do
            local sx = x + 2 + sw * (i - 1)
            local hv = hot(sx, y, sw, h)
            local e = tween('sg' .. id .. i, i == cu and 1 or hv and .999 or 0, T.hover, E.outQuad)
            fill(sx, y + 2, sw, h - 4, T.rSmall, K.white, hv and i ~= cu and .045 or 0)
            textC(fitText(str(o), 10, sw - 6), sx + sw / 2, y + h / 2 + 4, 10, mixc(K.low, K.text, e))
            if press(hv) then put(i) end
            say(hv, tipText)
        end
    end
    function F.drawButton(id, x, y, w, h, caption, live, o)
        local hv = live ~= false and hot(x, y, w, h)
        local hit = false
        if press(hv) then
            cap = 'bt' .. id
            an('rp' .. id).t = 0
            an('rp' .. id).x = mx() - x
        end
        local hold, rp = cap == 'bt' .. id, an('rp' .. id)
        local on, f = hold and inside(x, y, w, h), 0
        if o and o.hold then
            local q = an('hd' .. id)
            q.f = clamp((q.f or 0) + dt * 1000 * (on and M.down and 1 / T.hold or -1 / 200))
            f = q.f
            if f >= 1 and on and M.down then
                hit = true
                cap = nil
            end
        elseif on and not M.down then
            hit = true
        end
        local b, p = tween('bb' .. id, (hv or hold) and 1 or 0, T.text), linear('bp' .. id, hold and 1 or 0, 22)
        if rp.t then rp.t = rp.t + dt * 1000 end
        panel(x + p, y + p, w - 2 * p, h - 2 * p, T.rBox, mixc(K.pill, K.item, b),
            mixc(K.soft, mixc(K.bg, o and o.hold and o.danger and K.bad or acc, .43), b))
        local t = clamp((rp.t or 1e9) / T.ripple)
        local rx = rp.x or 0
        local l, q = max(1, rx - w * t), min(w - 1, rx + w * t)
        fill(x + l, y + 1, max(1, q - l), h - 2, T.rBox - 1, acc, o and o.hold and 0 or .18 * (1 - t * t))
        if not o then
            textC(fitText(caption == nil and '' or caption, 12, w - 16), x + w / 2, y + h / 2 + 5, 12,
                mixc(K.mid, K.white, b))
            return hit
        end
        local function bar(c, k, a)
            panel(x + p, y + p, max(2 * T.rBox, (w - 2 * p) * k), h - 2 * p, T.rBox, mixc(K.bg, c, .38),
                mixc(K.bg, c, .75), k > 0 and a or 0)
        end
        local dn, z = an('dn' .. id), 0
        if dn.t then
            dn.t = dn.t + dt * 1000
            z = clamp((T.done - dn.t) / 200)
            if z <= 0 then dn.t = nil end
        end
        if o.hold then bar(o.danger and K.bad or acc, f, min(1, f * 12)) end
        if o.done then bar(acc, E.outCubic(clamp((dn.t or 0) / 300)), z) end
        local k, s = o.hold and max(b, f > 0 and 1 or 0) or 0, clamp(z * 4) * clamp((dn.t or 0) / 120)
        local function put(v, a)
            textC(fitText(v == nil and '' or v, 12, w - 16), x + w / 2, y + h / 2 + 5, 12, mixc(K.mid, K.white, b), a)
        end
        put(caption, (1 - k) * (1 - s))
        if o.hold then put(o.hold, k * (1 - s)) end
        if o.done then
            local v = fitText(o.done, 12, w - 40)
            local l = x + (w - tw(v, 12) - 16) / 2
            F.tick(l + 4, y + h / 2, K.white, s)
            text(v, l + 16, y + h / 2 + 5, 12, K.white, s)
        end
        return hit
    end
    function F.keyName(k) return k and tostring(ui.keyNames[k] or k) or 'None' end
    function F.chipW(b, least)
        return max(least or 22, tw((listen and listen.b == b) and '...' or F.keyName(b.key), 10) + 12)
    end
    function F.keyChip(r, b, x, cy, least)
        local waits = listen and listen.b == b
        local lab, w = waits and '...' or F.keyName(b.key), F.chipW(b, least)
        local l = x - w
        local hv = hot(l, cy - 10, w, 20)
        local e, on = tween('kc' .. layer .. '_' .. r.uid .. '_' .. F.numOf(b), (hv or waits) and 1 or 0, T.hover,
            E.outQuad), b.key and held[b.key] == true
        panel(l, cy - 9, w, 18, T.rSmall, K.field, mixc(K.soft, mixc(K.bg, acc, .55), e))
        textC(lab, l + w / 2, cy + 4, 10, (waits or on) and acc or mixc(K.val, K.text, e))
        if press(hv) then
            listen = nil
            if not waits then listen = {r = r, b = b, fresh = not b.key} end
        end
        say(hv and not waits, r.k == 'menukey' and 'Click, then press a key.' or r.single
            and (r.tip or 'Click, then press a key.') or (b.mode == 'hold' and 'Works while held.'
            or 'Switches on and off.') .. ' Click to change the key. Right-click for more.')
        return w
    end
    local MAXDOTS = 6
    function F.putColor(r, i, c)
        F.log(r, 'c', ui.colors[r.id][i], i)
        ui.colors[r.id][i] = c
        save()
        if r.recolor then F.try(r.recolor, i, c) end
    end
    function F.cycle()
        local h = now * .12 % 1
        for id, l in pairs(ui.colors) do
            for i, c in ipairs(l) do
                if c[5] then
                    local _, s, v = F.rgb2hsv(c)
                    local q = F.hsv2rgb(h, max(s, .35), max(v, .35))
                    c[1] = q[1]
                    c[2] = q[2]
                    c[3] = q[3]
                    local r = ui.items[id]
                    if r and r.recolor then F.try(r.recolor, i, c) end
                end
            end
        end
    end
    function F.extrasW(r)
        local c, k = #(ui.colors[r.id] or {}), ui.keys[r.id] or {}
        return min(c, MAXDOTS) * 16 + (c > MAXDOTS and 20 or 0) + (#k > 0 and F.chipW(k[1]) + 4 + (#k > 1 and 20 or 0)
            or 0) + 10
    end
    function F.extras(r, x, cy, left)
        local cols, keys = ui.colors[r.id] or {}, ui.keys[r.id] or {}
        if #cols > MAXDOTS then
            local hv = hot(x - 18, cy - 9, 18, 18)
            textR('+' .. (#cols - MAXDOTS), x - 1, cy + 4, 10, mixc(K.low, K.text, hov('mc' .. r.uid, hv)))
            if press(hv) then openRow(r, x, cy) end
            x = x - 20
        end
        for i = min(#cols, MAXDOTS), 1, -1 do
            local cx = x - 4.5
            local hv = hot(cx - 8, cy - 9, 16, 18)
            local open = PO.pick.open and PO.pick.open.key == r.id .. i
            local e = tween('sw' .. r.uid .. i, (hv or open) and 1 or 0, T.hover, E.outQuad)
            ring(cx, cy, 4.5 + 2.5 * e, cols[i], .45 * e, 1.2)
            disc(cx, cy, 4.5, cols[i], max(.25, cols[i][4] or 1))
            if press(hv) then
                openPick(r.id .. i, cx, cy - 12, cy + 12, function()
                    return ui.colors[r.id][i]
                end, function(c)
                    F.putColor(r, i, c)
                end, false, true)
            end
            say(hv, r.colors and r.colors[i] and r.colors[i].name)
            x = x - 16
        end
        if #keys == 0 then return end
        x = floor(x)
        local room, n = x - left - 10, #keys
        local function sum()
            local s = n < #keys and 20 or 0
            for i = 1, n do s = s + F.chipW(keys[i]) + 4 end
            return s
        end
        while n > 1 and sum() > room do n = n - 1 end
        if n < #keys then
            local hv = hot(x - 18, cy - 9, 18, 18)
            textR('+' .. (#keys - n), x - 1, cy + 4, 10, mixc(K.low, K.text, hov('mk' .. r.uid, hv)))
            if press(hv) then openRow(r, x, cy) end
            x = x - 20
        end
        for i = n, 1, -1 do x = x - F.keyChip(r, keys[i], x, cy) - 4 end
    end
    function F.gear(r, left, cy, at)
        if not r.sub then return 0 end
        local open = PO.row.open and PO.row.open.r == r
        local cx = floor(left - 15.9)
        local gh = hot(cx - 10, cy - 11, 20, 22)
        local e = hov('gh' .. r.uid, gh or open)
        if e > 0 then
            fill(cx - 9, cy - 10, 18, 18, T.rSmall, K.white, .05 * e)
        else
            fill(cx - 9, cy - 10, 18, 18, T.rSmall, K.white, 0)
        end
        icon('gear', cx, cy - 1, 12, mixc(K.icon, K.text, e), 1)
        if press(gh) then openRow(r, at or left + 28, cy, true) end
        say(gh, 'More settings.')
        return 1
    end
    local GN = 48
    function F.sample(s, read, every)
        if not s.l then
            s.l = {}
            s.t = every
        end
        s.t = s.t + dt
        if s.t >= every then
            s.t = min(s.t - every, every)
            local v = tonumber(type(read) == 'function' and F.try(read) or read) or 0
            insert(s.l, v)
            if #s.l > (s.n or GN) + 1 then remove(s.l, 1) end
        end
        s.f = clamp(s.t / every)
        return s.l[#s.l] or 0
    end
    function F.plot(id, s, x, y, w, h, c, lo, hi)
        local l = s.l
        local n, top, low = #l, hi, lo
        if not top then
            top = 1e-9
            for _, v in ipairs(l) do top = max(top, v) end
            top = top * 1.15
        end
        if not low then
            low = 0
            for _, v in ipairs(l) do low = min(low, v) end
        end
        top = expo(id .. 'T', top, 8)
        low = expo(id .. 'L', low, 8)
        local GN = s.n or GN
        local step = w / (GN - 1)
        local function pt(i)
            local q = l[i]
            if not q then return nil end
            return x + w - (n - i + s.f - 1) * step, y + h - h * clamp((q - low) / max(1e-9, top - low))
        end
        for i = 1, GN do
            local x0, y0, x1, y1 = nil
            local a, b = n - GN + i, n - GN + i + 1
            if a >= 1 and b <= n then
                x0, y0 = pt(a)
                x1, y1 = pt(b)
            end
            local on = x0 ~= nil and x1 > x and x0 < x + w
            if on then
                if x0 < x then
                    y0 = mix(y0, y1, (x - x0) / (x1 - x0))
                    x0 = x
                end
                if x1 > x + w then
                    y1 = mix(y0, y1, (x + w - x0) / (x1 - x0))
                    x1 = x + w
                end
            else
                x0, y0, x1, y1 = x, y, x + 1, y
            end
            local f = .35 + .65 * (i / GN)
            quad(x0, y0, x1, y1, x1, y + h, x0, y + h, c, on and .13 * f or 0)
            line(x0, y0, x1, y1, c, on and f or 0, 1.4)
        end
    end
    local rowsH
    local stepRows
    F.cw = 279
    local ROWZ = 400
    do
        local function label(r, g, c, stop, ty)
            local b = r.badge and tostring(str(r.badge)) or ''
            local bw = b ~= '' and tw(b, 10) + 10 or 0
            local x = liveText('lb' .. r.uid, fitText(str(r.text) or '', 12,
                stop - g.lx - (bw > 0 and bw + 6 or 0) - ((r.sub and r.k ~= 'toggle' and r.k ~= 'dropdown') and 24
                or 0)), g.lx, ty or g.ty, 12, c, r.indent and .88 or 1)
            if bw > 0 then
                local y = (ty or g.ty) - 11.5
                panel(x + 6, y, bw, 14, T.rSmall, mixc(K.bg, acc, .2), mixc(K.bg, acc, .45))
                textC(b, x + 6 + bw / 2, y + 10.5, 10, acc)
                x = x + 6 + bw
            end
            if r.sub and r.k ~= 'toggle' and r.k ~= 'dropdown' then
                F.gear(r, x + 28, (ty or g.ty) - 4.5, g.R)
                x = x + 24
            end
            return x
        end
        local function shown(r, v)
            if r.format then return tostring(F.try(r.format, v) or '') end
            return num(v, r.decimals) .. (r.unit or '')
        end
        local DRAW = {}
        function DRAW.toggle(r, g)
            local on = r:get() and true or false
            F.drawSwitch(r.uid, g.R, g.cy, on)
            local q = F.gear(r, g.R - 28, g.cy)
            local stop = label(r, g, switchText(r.uid, on, g.hv), g.R - 34.5 - 25 * q - F.extrasW(r))
            F.extras(r, g.R - 34.5 - 25 * q, g.cy, stop)
            if press(hot(g.R - 28, g.cy - 9, 28, 18)) or F.rowPress(g.hv) then r:set(not on) end
            say(g.hv and not tip, r.tip)
        end
        function DRAW.slider(r, g)
            local v = r:get()
            local at = g.lx + tw(str(r.text) or '', 12) + (r.badge and tw(tostring(str(r.badge)), 10) + 16
                or 0) + (r.sub and 24 or 0) > g.x + 107 and 146 or 116
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.x + at - 9)
            say(g.hv, r.tip)
            local s = F.drawSlider(r.uid, g.x + at, g.cy, F.cw - 68 - at, v, r.min, r.max, function(q) r:set(q) end)
            local id, nh = 'nu' .. r.uid, hot(g.R - 44, g.cy - 10, 48, 20)
            if F.editing(id) then
                F.fieldBox(g.R - 45, g.cy - 10, 50, 20, 1)
                F.drawEdit(g.R - 40, g.ty, 40, 12, K.white, true, g.R - 45, g.cy - 10, 50, 20)
                return
            end
            F.hoverBox(g.R - 45, g.cy - 10, 50, 20, T.rField, tween('nh' .. r.uid, nh and 1 or 0, T.hover, E.outQuad))
            textR(shown(r, v), g.R, g.ty, 12, s and acc or mixc(K.val, nh and K.text or K.dim,
                hov(r.uid .. 'v', g.hv)))
            say(nh, 'Click to type a number.')
            if press(nh) then
                F.startEdit(id, num(v, r.decimals), {all = true, max = 8, filter = '[%-0-9.,]', ok = function(t)
                    local n = tonumber((t:gsub(',', '.')))
                    if n then r:set(n) end
                end})
            end
        end
        function DRAW.dropdown(r, g)
            local w = r.width and clamp(r.width, 60, 150) or clamp(g.R - g.lx - tw(str(r.text) or '',
                12) - (r.sub and 38 or 16), 75, 108)
            local x = g.R - w
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), x - (r.sub and 30 or 8))
            local open = PO.list.open and PO.list.open.key == r.id
            F.gear(r, x, g.cy)
            local hv = hot(x, g.cy - 12, w, 24)
            local e, v, t = tween('fd' .. r.uid, (open or hv) and 1 or 0, T.hover, E.outQuad), r:get(), nil
            if r.multi then
                local l = {}
                for _, o in ipairs(r.options) do
                    if v[F.optName(o)] then insert(l, F.optName(o)) end
                end
                t = F.chosen(l, #r.options, w - 28)
            else
                t = v
            end
            local none = t == nil or t == ''
            F.fieldBox(x, g.cy - 12, w, 24, e)
            liveText('dv' .. r.uid, none and 'None' or fitText(tostring(t), 10, w - 28), x + 8, g.cy + 4, 10,
                none and K.low or K.text)
            F.arrow(x + w - 11.5, g.cy, 1, mixc(K.icon, open and acc or K.text, e))
            say(g.hv and not tip, r.tip)
            if press(hv) or F.rowPress(g.hv) then openOptions(r, g.R - max(w, 128), g.cy - 16, g.cy + 16) end
        end
        function DRAW.textbox(r, g)
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), r.wide and g.R or g.x + 110)
            local x = r.wide and g.L or g.x + 116
            local w, id = g.R - x, 'tb' .. r.uid
            local on, hv = F.editing(id), hot(x, g.cy - 11, w, 22)
            local e, v = tween('fd' .. r.uid, (on or hv) and 1 or 0, T.hover, E.outQuad), r:get()
            F.fieldBox(x, g.cy - 11, w, 22, e)
            say(g.hv and not on, r.tip)
            if press(hv) and not on then
                F.startEdit(id, v, {max = r.max or 80, filter = r.numeric and '[%-0-9.,]' or nil, live = function(t)
                    if r.write then F.try(r.write, t) else ui.values[r.id] = t end
                    if r.change then F.try(r.change, t, r) end
                end, ok = function(t)
                    if t ~= v then F.log(r, 'v', v) end
                    r:set(t, true)
                    if r.enter then F.try(r.enter, t, r) end
                end})
                on = true
            end
            if on then
                F.drawEdit(x + 8, g.cy + 4, w - 16, 10, K.white, false, x, g.cy - 11, w, 22)
            else
                local s = v ~= '' and v or str(r.placeholder) or ''
                text(fitText(s, 10, w - 16), x + 8, g.cy + 4, 10, v ~= '' and K.text or K.low)
            end
        end
        function DRAW.label(r, g)
            local id, c = 'la' .. r.uid, r.color and str(r.color) or K.mid
            if F.editing(id) then
                F.fieldBox(g.L - 6, g.Y + 4, g.R - g.L + 12, 22, 1)
                F.drawEdit(g.L, g.Y + 19, g.R - g.L, 12, K.white, false, g.L - 6, g.Y + 4, g.R - g.L + 12, 22)
                return
            end
            local hv = r.edit and hot(g.L - 6, g.Y + 4, g.R - g.L + 12, 22)
            local e = r.edit and tween('fd' .. r.uid, hv and 1 or 0, T.hover, E.outQuad) or 0
            F.hoverBox(g.L - 6, g.Y + 4, g.R - g.L + 12, 22, T.rField, e)
            for i, l in ipairs(r.edit and {fitText(str(r.text), 12, F.cw - 30)}
                or wrap(str(r.text), F.cw - 30, 12)) do
                liveText(id .. i, l, g.L, g.Y + 19 + 15 * (i - 1), 12, mixc(c, K.text, e))
            end
            say(hot(g.x + 9, g.y, F.cw - 19, g.h), r.tip or (r.edit and 'Click to change this text.'))
            if press(hv) then
                F.startEdit(id, str(r.text), {all = true, max = r.max or 40, ok = function(t)
                    if t ~= '' then r.text = t end
                    ui.values[r.id] = r.text
                    save()
                    if r.change then F.try(r.change, r.text, r) end
                end})
            end
        end
        function F.push(r, key)
            if not r.click then return end
            local function go()
                local ran = false
                local v = F.try(function()
                    local q = r.click(r, key)
                    ran = true
                    return q
                end)
                if r.done and ran and v ~= false then an('dn' .. r.uid).t = 0 end
            end
            local asks = r.confirm
            if r.hold then asks = key end
            if asks then
                ui:ask({title = str(r.text), text = r.confirm or 'Do this now?', yes = r.yes, danger = r.danger,
                    ok = go})
            else
                go()
            end
        end
        function DRAW.button(r, g)
            local o = (r.hold or r.done) and {hold = str(r.hold), done = str(r.done), danger = r.danger} or nil
            if F.drawButton(r.uid, g.L, g.Y + 4, g.R - g.L, 28, str(r.text), nil, o) then F.push(r) end
            say(hot(g.L, g.Y + 4, g.R - g.L, 28), r.tip)
        end
        function DRAW.section(r, g)
            local t = fitText(str(r.text) or '', 10, F.cw - 41)
            text(t, g.L, floor(g.y + .8) + 22, 10, K.low)
        end
        function DRAW.keys(r, g)
            local stop = label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - F.extrasW(r))
            textR('None', g.R, g.ty, 10, K.low, #ui.keys[r.id] == 0 and 1 or 0)
            F.extras(r, g.R, g.cy, stop)
            say(g.hv and not tip, r.tip)
        end
        function DRAW.colors(r, g)
            local stop = label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - F.extrasW(r))
            F.extras(r, g.R, g.cy, stop)
            say(g.hv and not tip, r.tip)
        end
        function DRAW.space() end
        function DRAW.range(r, g)
            local v, id = r:get(), 'sl' .. r.uid
            local ty, cy, w, span = g.Y + 20, g.Y + 34, g.R - g.L, max(1e-9, r.max - r.min)
            local tx = (r.format and shown(r, v[1]) or num(v[1], r.decimals)) .. ' - ' .. shown(r, v[2])
            local tW = tw(tx, 12)
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - tW - 14, ty)
            local h, a = hot(g.L - 6, cy - 9, w + 12, 18), an('rg' .. r.uid)
            local q = clamp((mx() - g.L) / w)
            if press(h) then
                cap = id
                local d0, d1 = abs(q - (v[1] - r.min) / span), abs(q - (v[2] - r.min) / span)
                a.i = (d0 < d1 or d0 == d1 and q < (v[1] - r.min) / span) and 1 or 2
            end
            local drag = cap == id
            if drag then
                local n = r.min + span * q
                local z = {v[1], v[2]}
                z[a.i or 1] = n
                if z[1] > z[2] then
                    a.i = 3 - (a.i or 1)
                    z = {z[2], z[1]}
                end
                r:set(z)
                v = r:get()
            end
            local near = h and (abs(q - (v[1] - r.min) / span) <= abs(q - (v[2] - r.min) / span) and 1 or 2)
            local f0, f1 = expo('sk' .. r.uid, clamp((v[1] - r.min) / span), T.knobK),
                expo('sq' .. r.uid, clamp((v[2] - r.min) / span), T.knobK)
            fill(g.L, cy - 2, w, 4, 2, K.track)
            fill(g.L + w * f0, cy - 2, max(1, w * (f1 - f0)), 4, 2, acc)
            for i, f in ipairs({f0, f1}) do
                local e = tween('sh' .. r.uid .. i, ((drag and a.i == i) or (not drag and near == i)) and 1 or 0,
                    T.hover, E.outQuad)
                disc(g.L + w * f, cy, 5 + 5 * e, acc, .28 * e)
                disc(g.L + w * f, cy, 5 + e, K.knob)
            end
            local ed_, nh = 'nu' .. r.uid, hot(g.R - tW - 6, ty - 15, tW + 10, 20)
            if F.editing(ed_) then
                F.fieldBox(g.R - 91, ty - 15, 96, 20, 1)
                F.drawEdit(g.R - 86, ty, 86, 12, K.white, true, g.R - 91, ty - 15, 96, 20)
                return
            end
            F.hoverBox(g.R - tW - 6, ty - 15, tW + 11, 20, T.rField,
                tween('nh' .. r.uid, nh and 1 or 0, T.hover, E.outQuad))
            textR(tx, g.R, ty, 12, drag and acc or mixc(K.val, nh and K.text or K.dim, hov(r.uid .. 'v', g.hv)))
            say(g.hv, r.tip)
            say(nh, 'Click to type both numbers, like 10 - 50.')
            if press(nh) then
                F.startEdit(ed_, num(v[1], r.decimals) .. ' - ' .. num(v[2], r.decimals),
                    {all = true, max = 20, filter = '[%-0-9., ]', ok = function(t)
                    local p, q = t:match('^%s*(%-?[%d.]+)%s*,%s*(%-?[%d.]+)%s*$')
                    if p then t = p .. ' ' .. q end
                    t = t:gsub(',', '.')
                    local lo, hi = t:match('^%s*(%-?[%d.]+)%s*%-?%s+(%-?[%d.]+)')
                    if not lo then lo, hi = t:match('^%s*(%-?[%d.]+)%s*%-%s*(%-?[%d.]+)') end
                    lo, hi = tonumber(lo), tonumber(hi)
                    if lo and hi then r:set({lo, hi}) end
                end})
            end
        end
        function DRAW.pad(r, g)
            local v, id, span = r:get(), 'sl' .. r.uid, max(1e-9, r.max - r.min)
            local y, w, h = g.Y + 28, g.R - g.L, F.tall(r)
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - 90, g.Y + 20)
            textR(shown(r, v[1]) .. ', ' .. shown(r, v[2]), g.R, g.Y + 20, 12, cap == id and acc or K.val)
            local hv = hot(g.L, y, w, h)
            if press(hv) then
                if M.dbl then r:set(copy(r.first)) else cap = id end
            end
            if cap == id then
                r:set({r.min + span * clamp((mx() - g.L - 8) / (w - 16)),
                    r.max - span * clamp((my() - y - 8) / (h - 16))})
                v = r:get()
            end
            F.fieldBox(g.L, y, w, h, tween('fd' .. r.uid, (hv or cap == id) and 1 or 0, T.hover, E.outQuad))
            for i = 1, 7 do fill(g.L + floor(w * i / 8), y + 1, 1, h - 2, 0, K.white, i == 4 and .09 or .035) end
            for i = 1, 3 do fill(g.L + 1, y + floor(h * i / 4), w - 2, 1, 0, K.white, i == 2 and .09 or .035) end
            local px_, py = g.L + 8 + (w - 16) * expo('sk' .. r.uid, clamp((v[1] - r.min) / span), T.knobK),
                y + 8 + (h - 16) * (1 - expo('sq' .. r.uid, clamp((v[2] - r.min) / span), T.knobK))
            local e = tween('sh' .. r.uid, (hv or cap == id) and 1 or 0, T.hover, E.outQuad)
            fill(px_ - .5, y + 1, 1, h - 2, 0, acc, .18 + .2 * e)
            fill(g.L + 1, py - .5, w - 2, 1, 0, acc, .18 + .2 * e)
            disc(px_, py, 6 + 6 * e, acc, .28 * e)
            disc(px_, py, 5 + e, K.knob)
            say(hv, r.tip or 'Drag it. Double-click: back to the start.')
        end
        function F.curve(v, x)
            x = clamp(x)
            local bx, by = v[1], v[2]
            if bx == by then return x end
            local d1, d2, q = by / bx, (1 - by) / (1 - bx), 1 - bx
            local a, b = 2 * q + bx, q + 2 * bx
            local m = (a + b) / (a / d1 + b / d2)
            local m0, m1 = clamp((2 * bx + q) * d1 - bx * d2, .25 * d1, 3 * d1),
                clamp((2 * q + bx) * d2 - q * d1, 0, 3 * d2)
            local x0, h, y0, y1, s0, s1 = 0, bx, 0, by, m0, m
            if x > bx then x0, h, y0, y1, s0, s1 = bx, q, by, 1, m, m1 end
            local t = (x - x0) / h
            local t2, t3 = t * t, t * t * t
            return clamp((2 * t3 - 3 * t2 + 1) * y0 + (t3 - 2 * t2 + t) * h * s0 + (3 * t2 - 2 * t3) * y1 + (t3 - t2) * h * s1)
        end
        function DRAW.curve(r, g)
            local v, id = r:get(), 'sl' .. r.uid
            local X, Y, w, h = g.L, g.Y + 28, g.R - g.L, F.tall(r)
            local CN, DN = w > 300 and 64 or 40, w > 300 and 28 or 14
            local P = 9
            local x0, y0, iw, ih = X + P, Y + h - P, w - 2 * P, h - 2 * P
            local cu = 0
            for i, q in ipairs(r.presets) do
                if abs(q[2] - v[1]) < .006 and abs(q[3] - v[2]) < .006 then cu = i end
            end
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - 80, g.Y + 20)
            textR(cu > 0 and r.presets[cu][1] or 'Your own', g.R, g.Y + 20, 10, cap == id and acc or K.val)
            local hv, a = hot(X, Y, w, h), an('cvg' .. r.uid)
            local bx, by = x0 + iw * v[1], y0 - ih * v[2]
            if press(hv) then
                if M.dbl then
                    r:set({.5, .5})
                else
                    cap = id
                    local near = (mx() - bx)^2 + (my() - by)^2 < 196
                    a.x = near and mx() - bx or 0
                    a.y = near and my() - by or 0
                end
            end
            if cap == id then
                local nx, ny = (mx() - a.x - x0) / iw, (y0 - my() + a.y) / ih
                if abs(nx - ny) < .03 then
                    local q = round((nx + ny) * 50) / 100
                    nx = q
                    ny = q
                end
                r:set({nx, ny})
                v = r:get()
            end
            local on = hv or cap == id
            local e, sv = tween('sh' .. r.uid, on and 1 or 0, T.hover, E.outQuad),
                {expo('sk' .. r.uid, v[1], T.knobK), expo('sq' .. r.uid, v[2], T.knobK)}
            bx, by = x0 + iw * sv[1], y0 - ih * sv[2]
            F.fieldBox(X, Y, w, h, tween('fd' .. r.uid, on and 1 or 0, T.hover, E.outQuad))
            for i = 1, 3 do
                fill(X + floor(w * i / 4), Y + 1, 1, h - 2, 0, K.white, .03)
                fill(X + 1, Y + floor(h * i / 4), w - 2, 1, 0, K.white, .03)
            end
            for i = 0, DN - 1 do
                line(x0 + iw * (i + .15) / DN, y0 - ih * (i + .15) / DN, x0 + iw * (i + .6) / DN,
                    y0 - ih * (i + .6) / DN, K.white, .09, 1)
            end
            text(r.names[1], X + 9, Y + 16, 10, K.low, .9)
            textR(r.names[2], X + w - 9, Y + h - 8, 10, K.low, .9)
            local ys = {}
            for i = 0, CN do ys[i] = y0 - ih * F.curve(sv, i / CN) end
            local function cx(i) return x0 + iw * i / CN end
            for i = 0, CN - 1 do
                quad(cx(i), ys[i], cx(i + 1), ys[i + 1], cx(i + 1), y0, cx(i), y0, acc, .05 + .09 * (i / CN))
            end
            for i = 0, CN - 1 do line(cx(i), ys[i], cx(i + 1), ys[i + 1], acc, .10 + .06 * e, 6) end
            for i = 0, CN - 1 do line(cx(i), ys[i], cx(i + 1), ys[i + 1], mixc(acc, K.white, .12 * e), 1, 2) end
            fill(bx - .5, by, 1, max(0, y0 - by), 0, acc, .22 * e)
            fill(x0, by - .5, max(0, bx - x0), 1, 0, acc, .22 * e)
            disc(bx, by, 9 + 4 * e, acc, .12 + .10 * e)
            disc(bx, by, 6.5 + e, mixc(K.bg, acc, .55))
            disc(bx, by, 4.6 + e, K.knob)
            local lv = r.live and tonumber(F.try(r.live))
            local z = tween('cvl' .. r.uid, lv and 1 or 0, 180)
            if lv then a.lv = clamp(lv) end
            local q = expo('cvp' .. r.uid, a.lv or 0, 20)
            local lx, ly = x0 + iw * q, y0 - ih * F.curve(sv, q)
            fill(lx - .5, ly, 1, max(0, y0 - ly), 0, K.white, .25 * z)
            ring(lx, ly, 5, K.white, .8 * z, 1.5)
            disc(lx, ly, 2.4, K.white, z)
            F.segments('cp' .. r.uid, X, Y + h + 6, w, 22, r.picks, cu, function(i)
                r:set({r.presets[i][2], r.presets[i][3]})
            end)
            say(hv, r.tip or 'Drag the ball to bend the line. Double-click: straight.')
        end
        function DRAW.progress(r, g)
            local v = clamp(tonumber(r:get()) or 0)
            local t = r.format and shown(r, v) or round(v * 100) .. '%'
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.x + 107)
            fill(g.x + 116, g.cy - 2, F.cw - 184, 4, 2, K.track)
            fill(g.x + 116, g.cy - 2, max(.01, (F.cw - 184) * expo('sk' .. r.uid, v, 10)), 4, 2,
                r.color and str(r.color) or acc, v > 0 and 1 or 0)
            textR(t, g.R, g.ty, 12, K.val)
            say(g.hv, r.tip)
        end
        function DRAW.graph(r, g)
            local s = an('gr' .. r.uid)
            local v = F.sample(s, r.read, r.every)
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - 70, g.Y + 20)
            textR(r.format and shown(r, v) or shown(r, v), g.R, g.Y + 20, 12, K.dim)
            F.fieldBox(g.L, g.Y + 28, g.R - g.L, F.tall(r) - 6, 0)
            F.plot('gr' .. r.uid, s, g.L + 1, g.Y + 30, g.R - g.L - 2, F.tall(r) - 10,
                r.color and str(r.color) or acc, r.min, r.max)
            say(g.hv, r.tip)
        end
        function DRAW.custom(r, g)
            local ok, e = pcall(r.draw, g.x, g.Y, F.cw, g.h, r)
            if not ok then
                r.off = true
                assert(false, e)
            end
        end
        function DRAW.tabs(r, g)
            local cu, a = clamp(r:get(), 1, #r.options), an('ts' .. r.uid)
            F.segments('tb' .. r.uid, g.L, g.Y + 4, g.R - g.L, 24, r.options, cu, function(i) r:set(i) end, r.tip)
            if a.cur == nil then a.cur = cu end
            if a.cur ~= cu then
                a.dir = cu > a.cur and 1 or -1
                a.cur = cu
                jump('tf' .. r.uid, 0)
            end
            local f = tween('tf' .. r.uid, 1, T.swap)
            pushClip(g.x + 1, g.y + 33, F.cw - 2, r.bodyH or 0)
            pushA(f)
            pushO(round((1 - f) * 14 * (a.dir or 0)), 0)
            drawRows(r.pages[cu].rows, g.x, g.y + 33)
            popO()
            popA()
            popClip()
        end
        function DRAW.stepper(r, g)
            local v, w = r:get(), 98
            local x, a = g.R - w, an('st' .. r.uid)
            local by = r.step or 1
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), x - 10)
            F.fieldBox(x, g.cy - 12, w, 24, tween('fd' .. r.uid, hot(x, g.cy - 12, w, 24) and 1 or 0, T.hover,
                E.outQuad))
            for d = -1, 1, 2 do
                local l, id = d < 0 and x or g.R - 28, 'sq' .. r.uid .. d
                local h, stop = hot(l, g.cy - 12, 28, 24), v <= r.min
                if d > 0 then stop = v >= r.max end
                local c, k, cx = mixc(K.icon, K.text, hov(id, h and not stop)), stop and .35 or 1, l + 14
                if press(h) then
                    cap = id
                    a.t = 0
                    r:set(v + d * by)
                end
                if cap == id and M.down then
                    a.t = (a.t or 0) + dt * 1000
                    while a.t > 380 do
                        a.t = a.t - 55
                        r:set(r:get() + d * by)
                    end
                end
                fill(cx - 4, g.cy - .5, 8, 1, 0, c, k)
                if d > 0 then fill(cx - .5, g.cy - 4, 1, 8, 0, c, k) end
            end
            textC(fitText(shown(r, r:get()), 12, w - 52), x + w / 2, g.ty, 12, K.text)
            say(g.hv, r.tip)
        end
        function DRAW.dial(r, g)
            local id, cx, cy, Q, a, pi = 'sl' .. r.uid, g.R - 31, g.cy, 26, an('di' .. r.uid), math.pi
            local A0, sw = r.wrap and -pi / 2 or pi * .75, r.wrap and pi * 2 or pi * 1.5
            local hv = hot(cx - 32, cy - 32, 64, 64)
            if press(hv) then cap = id end
            if cap == id and (mx() - cx)^2 + (my() - cy)^2 > 9 then
                local f = ((math.atan2(my() - cy, mx() - cx) - A0) / (2 * pi) % 1) * 2 * pi / sw
                if f > 1 then f = f > 1 + (2 * pi - sw) / sw / 2 and 0 or 1 end
                local v = r.min + f * (r.max - r.min)
                if r.wrap and v > r.max - (r.step or 0) / 2 then v = r.min end
                r:set(v)
            end
            local v = r:get()
            local to, e = clamp((v - r.min) / max(1e-9, r.max - r.min)),
                tween('sh' .. id, (hv or cap == id) and 1 or 0, T.hover, E.outQuad)
            if not a.f then a.f = to end
            local d = to - a.f
            if r.wrap then d = d - round(d) end
            a.f = a.f + d * (1 - exp(-T.knobK * dt))
            if abs(d) < 1e-3 then a.f = to end
            local f = r.wrap and a.f % 1 or clamp(a.f)
            local function at(q, p) return cx + p * math.cos(A0 + sw * q), cy + p * math.sin(A0 + sw * q) end
            disc(cx, cy, Q - 6, K.pill)
            ring(cx, cy, Q - 6, mixc(K.soft, mixc(K.bg, acc, .5), e))
            for i = 0, 35 do
                local x0, y0 = at(i / 36, Q)
                local x1, y1 = at((i + 1) / 36, Q)
                line(x0, y0, x1, y1, (i + .5) / 36 < f and acc or K.track, 1, 3)
            end
            local x0, y0 = at(f, 7)
            local x1, y1 = at(f, Q - 10)
            line(x0, y0, x1, y1, K.text, 1, 2)
            x0, y0 = at(f, Q)
            disc(x0, y0, 4 + e, K.knob)
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), cx - 44, g.Y + 34)
            text(shown(r, v), g.lx, g.Y + 53, 12, K.val)
            say(g.hv, r.tip)
        end
        function F.chipsOf(r)
            local x, y, l = 0, 0, {}
            for i, o in ipairs(r.options) do
                o = tostring(o)
                local w = tw(o, 10) + 20
                if x > 0 and x + w > F.cw - 30 then
                    x = 0
                    y = y + 28
                end
                l[i] = {o, x, y, w}
                x = x + w + 6
            end
            return l, y + 22
        end
        function DRAW.chips(r, g)
            local v, n = r:get(), 0
            for _, o in ipairs(r.options) do
                if v[tostring(o)] then n = n + 1 end
            end
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), g.R - 60, g.Y + 21)
            textR(n .. ' of ' .. #r.options, g.R, g.Y + 21, 10, K.low)
            for _, q in ipairs((F.chipsOf(r))) do
                local o, x, y, w = q[1], g.L + q[2], g.Y + 30 + q[3], q[4]
                local hv, id = hot(x, y, w, 22), 'cq' .. r.uid .. q[1]
                local on, e = tween(id, v[o] and 1 or 0, T.hover), hov(id, hv)
                panel(x, y, w, 22, 11, mixc(mixc(K.pill, K.item, e), mixc(K.card, acc, .36), on),
                    mixc(mixc(K.soft, K.low, e * .5), mixc(K.bg, acc, .7), on))
                textC(o, x + w / 2, y + 15, 10, mixc(mixc(K.low, K.text, e), K.white, on))
                if press(hv) then r:pick(o) end
            end
            say(g.hv, r.tip)
        end
        F.LEVELS = {{'Low', {240, 204, 109}}, {'Medium', {246, 140, 62}}, {'Max', {235, 72, 84}}}
        F.PARTS = {'Head', 'Neck', 'Chest', 'Stomach', 'Pelvis', 'Left Arm', 'Right Arm', 'Left Leg', 'Right Leg'}
        F.BODY = {
            Head = {{'d', 0, 15.4, 15.2}, box = {-15, 0, 30, 31}},
            Neck = {box = {-7, 30, 14, 6}},
            Chest = {{'f', -29.6, 35.8, 59.2, 22.5, 9}, {'f', -13.9, 50, 27.8, 22, 0}, box = {-29.6, 35, 59.2, 37}},
            Stomach = {{'f', -13.9, 71.5, 27.8, 17, 0}, box = {-13.9, 72, 27.8, 16}},
            Pelvis = {{'f', -13.9, 88, 27.8, 14, 0}, box = {-13.9, 88, 27.8, 14}},
            ['Left Arm'] = {{'f', -29.6, 50, 11.4, 51.8, 5.7}, box = {-29.6, 58, 11.4, 44}},
            ['Right Arm'] = {{'f', 18.2, 50, 11.4, 51.8, 5.7}, box = {18.2, 58, 11.4, 44}},
            ['Left Leg'] = {{'f', -13.9, 95, 12.2, 61.8, 5.8}, box = {-13.9, 102, 12.2, 55}},
            ['Right Leg'] = {{'f', 1.7, 95, 12.2, 61.8, 5.8}, box = {1.7, 102, 12.2, 55}},
        }
        F.BODYHIT = {'Head', 'Neck', 'Left Arm', 'Right Arm', 'Chest', 'Stomach', 'Pelvis', 'Left Leg', 'Right Leg'}
        F.BODYORDER = {'Left Arm', 'Right Arm', 'Left Leg', 'Right Leg', 'Pelvis', 'Stomach', 'Neck', 'Chest', 'Head'}
        do
            function F.bodyOf(ox, oy)
                local B = {}
                for name, list in pairs(F.BODY) do
                    local out = {}
                    for i, s in ipairs(list) do
                        out[i] = s[1] == 'd' and {'d', ox + s[2], oy + s[3], s[4]}
                            or {'f', ox + s[2], oy + s[3], s[4], s[5], s[6]}
                    end
                    local b = list.box
                    out.box = {ox + b[1], oy + b[2], b[3], b[4]}
                    B[name] = out
                end
                return B
            end
            function F.artPart(art, o, c, ax, ay, u, a, g)
                local p = o and art.parts[o]
                if not p then
                    slot('Image', 0)
                    return
                end
                local q = {px(c[1] / 6) * 6, px(c[2] / 6) * 6, px(c[3] / 6) * 6}
                local key = 'fa' .. o .. q[1] .. ',' .. q[2] .. ',' .. q[3]
                picture(key, ax + p[1] * u - g, ay + p[2] * u - g, p[3] * u + 2 * g, p[4] * u + 2 * g, a, function()
                    local s = art.png[key]
                    if not s then
                        local d, w, cr, cg, cb = art.d[o], p[3], min(255, q[1]), min(255, q[2]), min(255, q[3])
                        s = F.png(w, p[4], function(x, y)
                            local v = d:byte(y * w + x + 1)
                            local k = .38 + .62 * (v % 16) / 15
                            return string.char(round(cr * k), round(cg * k), round(cb * k), floor(v / 16) * 17)
                        end)
                        art.png[key] = s
                    end
                    return s
                end)
            end
            function F.drawPart(list, c, a, g)
                for _, s in ipairs(list) do
                    if s[1] == 'd' then disc(s[2], s[3], s[4] + g, c, a)
                    else fill(s[2] - g, s[3] - g, s[4] + 2 * g, s[5] + 2 * g, s[6] + g, c, a) end
                end
            end
        end
        function DRAW.figure(r, g)
            local A = r.art and true or false
            local FH, PW = A and 280 or 157, A and (g.R - g.L) or 92
            local v, got, over = r:get(), {}, nil
            local cx, Y = A and (g.L + g.R) / 2 or g.R - PW / 2 - 12, A and g.Y + 40 or g.Y + 8
            for _, o in ipairs(r.options) do
                if v[o] then insert(got, o) end
            end
            local has = {}
            for _, o in ipairs(r.options) do has[o] = true end
            local B = F.bodyOf(cx, Y)
            local live = r.live and F.try(r.live) or nil
            if live and not (has[live] and B[live]) then live = nil end
            local pulse = .5 + .5 * math.sin(os.clock() * 6)
            if A then
                panel(g.L, g.Y + 32, PW, FH + 16, T.rBox, mixc(K.card, K.field, .55), mixc(K.card, K.line, .85))
            else
                panel(cx - PW / 2, g.Y + 2, PW, g.h - 6, T.rBox, mixc(K.card, K.field, .55), mixc(K.card, K.line, .85))
            end
            fill(cx - 19, Y + FH + 1, 38, 3, 1.5, K.black, .3)
            label(r, g, mixc(K.mid, K.lift, hov(r.uid, g.hv)), A and g.R or cx - PW / 2 - 4, g.Y + 22)
            local art, u, ax, ay = r.art, 1, 0, 0
            if art then
                if not art.d then
                    art.d, art.png = {}, {}
                    for name, p in pairs(art.parts) do art.d[name] = base64decode(p[5]) end
                end
                u = FH / art.h
                ax, ay = cx - art.w * u / 2, Y
                if hot(ax, ay, art.w * u, art.h * u) then
                    local i0, j0 = floor((mx() - ax) / u), floor((my() - ay) / u)
                    for _, o in ipairs(F.BODYHIT) do
                        local p = art.parts[o]
                        if p and has[o] then
                            local i, j = i0 - p[1], j0 - p[2]
                            if i >= 0 and j >= 0 and i < p[3] and j < p[4] and art.d[o]:byte(j * p[3] + i + 1) >= 48 then
                                over = o
                                break
                            end
                        end
                    end
                end
            else
                for _, o in ipairs(F.BODYHIT) do
                    local b = B[o].box
                    if not over and has[o] and hot(b[1], b[2], b[3], b[4]) then over = o end
                end
            end
            local cols, liveC, arts = {}, acc, {}
            for _, o in ipairs(F.BODYORDER) do
                if has[o] then
                    local id, c = 'bo' .. r.uid .. o, acc
                    if r.levels then
                        local s = an('bl' .. id)
                        if v[o] then s.to = clamp(F.level(v[o]), 1, #r.levels) end
                        local q = clamp(expo('bq' .. id, s.to or 1, 18), 1, #r.levels)
                        local i = min(floor(q), max(1, #r.levels - 1))
                        c = mixc(r.levels[i][2], r.levels[min(i + 1, #r.levels)][2], q - i)
                    end
                    local on, e = tween(id, v[o] and 1 or 0, T.hover), hov(id, over == o)
                    cols[o] = mixc(mixc(K.track, K.low, e * .35), c, on * (.85 + .15 * e))
                    if live == o then liveC = c end
                    if art then
                        local lv = r.levels and r.levels[clamp(an('bl' .. id).to or 1, 1, #r.levels)][2] or acc
                        arts[o] = {on = on, e = e, c = lv}
                    end
                end
            end
            if art then
                local lp = live and art.parts[live]
                if lp then
                    F.artPart(art, live, mixc(liveC, K.white, .5), ax, ay, u, .3 + .4 * pulse, 2)
                else
                    F.artPart(art, nil, K.white, ax, ay, u, 0, 0)
                end
                local base = mixc(K.track, K.low, .55)
                for _, o in ipairs(F.BODYORDER) do
                    local q = arts[o]
                    if q and art.parts[o] then
                        F.artPart(art, o, base, ax, ay, u, 1, 0)
                        F.artPart(art, o, q.c, ax, ay, u, q.on * (.88 + .12 * q.e), 0)
                        F.artPart(art, o, K.white, ax, ay, u, q.e * .22, 0)
                    end
                end
                if lp then disc(ax + (lp[1] + lp[3] / 2) * u, ay + (lp[2] + lp[4] / 2) * u, 2.5, K.white) end
            else
                if live then F.drawPart(B[live], mixc(liveC, K.white, .5), .25 + .35 * pulse, 2.5) end
                for _, o in ipairs(F.BODYORDER) do
                    if has[o] then F.drawPart(B[o], cols[o], 1, 0) end
                end
                if live then
                    local b = B[live].box
                    disc(b[1] + b[3] / 2, b[2] + b[4] / 2, 2.5, K.white)
                end
            end
            if over and press(true) then r:pick(over) end
            local lf = tween('bL' .. r.uid, live and 1 or 0, T.hover)
            if r.live then
                local sy = A and g.Y + g.h - 17 or g.Y + g.h - 45
                disc(g.L + 4, sy - 3.5, 3.5, mixc(K.track, liveC, lf))
                text(live and ('Aiming at ' .. live) or 'Not aiming', g.L + 14, sy, 10, mixc(K.low, K.text, lf))
            end
            local bx = A and g.R - 54 or g.L
            local all = #got == #r.options
            if r.levels then
                local n = #r.levels
                for i = 1, n do
                    local q, names = r.levels[n + 1 - i], {}
                    for _, o in ipairs(r.options) do
                        if F.level(v[o]) == n + 1 - i then insert(names, o) end
                    end
                    local f = tween('bt' .. r.uid .. i, #names > 0 and 1 or 0, T.hover)
                    local x, y, nw = g.L, g.Y + 44 + 30 * (i - 1), 112
                    if A then
                        nw = (PW - 12) / n - 16
                        x, y = g.L + (nw + 22) * (i - 1), g.Y + FH + 66
                    end
                    disc(x + 4, y - 3.5, 3.5, mixc(K.track, q[2], .35 + .65 * f))
                    text(q[1], x + 14, y, 10, mixc(K.low, K.text, f))
                    text(fitText(#names > 0 and concat(names, ', ') or '-', 10, nw), x + 14, y + 13, 10, K.low)
                end
                if F.drawButton('ba' .. r.uid, bx, g.Y + g.h - 33, 54, 24, 'All', not all) then
                    local s = copy(v)
                    for _, o in ipairs(r.options) do s[o] = s[o] or 1 end
                    r:set(s)
                end
                if not r.least and F.drawButton('bn' .. r.uid, g.L + 60, g.Y + g.h - 33, 54, 24, 'None', #got > 0) then
                    r:set({})
                end
                local q = over and r.levels[F.level(v[over])]
                say(over or g.hv, over and over .. ': ' .. (q and q[1] or 'off') .. '. Click to change it.' or r.tip)
                return
            end
            local l = wrap(over or (all and 'Everything' or #got > 0 and concat(got, ', ') or 'Nothing chosen'), 122,
                10)
            for i = 1, 4 do
                text((l[i] or '') .. (i == 4 and #l > 4 and ' ...' or ''), g.L, g.Y + 28 + 14 * i, 10,
                    over and K.text or K.low)
            end
            if F.drawButton('ba' .. r.uid, bx, g.Y + g.h - 33, 54, 24, 'All', not all) then r:set(copy(r.options)) end
            if not r.least and F.drawButton('bn' .. r.uid, g.L + 60, g.Y + g.h - 33, 54, 24, 'None', #got > 0) then
                r:set({})
            end
            say(g.hv and not over, r.tip)
        end
        function DRAW.note(r, g)
            local c, w, t = ({ok = K.ok, warn = K.warn, bad = K.bad})[r.kind] or acc, g.R - g.L, str(r.title)
            panel(g.L, g.Y + 4, w, g.h - 8, T.rBox, mixc(K.card, c, .10), mixc(K.card, c, .34))
            disc(g.L + 13, g.Y + (t and 19 or 18), 3.5, c)
            text(t and fitText(t, 12, w - 36) or '', g.L + 25, g.Y + 23.5, 12, K.text)
            for i, l in ipairs(wrap(str(r.text) or '', w - 38, 10)) do
                text(l, g.L + 25, g.Y + (t and 39 or 21.5) + 14 * (i - 1), 10, K.mid)
            end
        end
        function DRAW.stats(r, g)
            local l = F.try(r.read) or {}
            local n = min(4, #l)
            local w = (g.R - g.L - 6 * (n - 1)) / n
            for i = 1, n do
                local q = l[i]
                local x = round(g.L + (w + 6) * (i - 1))
                local W = round(g.L + (w + 6) * (i - 1) + w) - x
                local s = type(q.value) == 'number' and string.format('%.' .. (q.decimals or 0) .. 'f',
                    expo('sn' .. r.uid .. i, q.value, 9)) .. (q.unit or '') or tostring(q.value)
                panel(x, g.Y + 4, W, 46, T.rBox, K.pill, K.soft)
                textC(fitText(s, 14, W - 8), x + W / 2, g.Y + 25, 14, q.color or K.white)
                textC(fitText(tostring(q.label), 10, W - 8), x + W / 2, g.Y + 41, 10, K.low)
            end
            say(g.hv, r.tip)
        end
        local BAND = {stepper = 1, toggle = 1, dropdown = 1, slider = 1, textbox = 1, keys = 1, colors = 1, range = 1,
            progress = 1}
        local HAND = {stepper = 1, dial = 1, chips = 1, figure = 1, toggle = 1, dropdown = 1, keys = 1, colors = 1,
            slider = 1, range = 1, pad = 1, curve = 1, progress = 1}
        function F.tall(r) return r.h + (r.more or 0) end
        local function rowH(r)
            local k = r.k
            if k == 'dropdown' then
                return 34
            elseif k == 'section' then
                return 30
            elseif k == 'range' then
                return 46
            elseif k == 'pad' or k == 'graph' then
                return (k == 'pad' and 36 or 30) + F.tall(r)
            elseif k == 'curve' then
                return 66 + F.tall(r)
            elseif k == 'space' or k == 'custom' then
                return str(r.h)
            elseif k == 'button' then
                return 36
            elseif k == 'dial' then
                return 76
            elseif k == 'chips' then
                local _, h = F.chipsOf(r)
                return 37 + h
            elseif k == 'figure' then
                return r.art and (r.tall or 414) or 178
            elseif k == 'stats' then
                return 54
            elseif k == 'note' then
                return (str(r.title) and 34 or 18) + 14 * #wrap(str(r.text) or '', F.cw - 68, 10)
            elseif k == 'label' then
                return 28 + 15 * (r.edit and 0 or #wrap(str(r.text), F.cw - 30, 12) - 1)
            elseif k == 'tabs' then
                return 32 + (r.bodyH or 0)
            elseif k == 'group' then
                return rowsH(r.rows) - 1
            end
            return 32
        end
        rowsH = function(rows)
            local s = 0
            for _, r in ipairs(rows) do s = s + (rowH(r) + 1) * r.e end
            return s
        end
        stepRows = function(rows)
            for _, r in ipairs(rows) do
                local on = not r.off and (not r.when or (F.try(r.when) and true or false))
                r.e = tween('re' .. r.uid, on and 1 or 0, on and T.open or T.close, on and E.outCubic or E.inOutCubic)
                if r.rows then stepRows(r.rows) end
                if r.pages then
                    for _, p in ipairs(r.pages) do stepRows(p.rows) end
                    r.bodyH = expo('bh' .. r.uid, rowsH(r.pages[clamp(r:get(), 1, #r.pages)].rows), T.cardK)
                end
            end
        end
        drawRows = function(list, x, y)
            for _, r in ipairs(list) do
                local e, h = r.e, rowH(r)
                local full = (h + 1) * e
                r.at = y
                local Y = y * sc + gy
                if e > .002 and Y <= clip[4] and Y + full * sc >= clip[2] then
                    if e < 1 then
                        pushClip(x + 1, y, F.cw - 2, full)
                        pushA(e * e)
                    end
                    if r.rows then
                        drawRows(r.rows, x, y)
                    else
                        local hh = r.k == 'tabs' and 32 or h
                        local hv = cap == 'sl' .. r.uid or hot(x + 9, y, F.cw - 19, hh)
                        local why = F.locked(r)
                        if why then
                            say(hv, type(why) == 'string' and why or 'Locked.')
                            press(hv)
                            hv = false
                        end
                        local g = {x = x, L = x + 15, R = x + F.cw - 15, lx = x + 15 + 12 * (r.indent or 0), y = y,
                            Y = round(y), h = h, cy = y + hh / 2, ty = floor(y + .62) + hh / 2 + 5, hv = hv}
                        begin('r' .. r.uid, F.rowZ or ROWZ)
                        if why then
                            ghost = ghost + 1
                            pushA(.4)
                        end
                        if BAND[r.k] then
                            fill(x + 9, g.cy - hh / 2, F.cw - 19, hh, T.rItem, K.band, hov(r.uid .. 'b', hv))
                        end
                        local f = an('fl' .. r.uid)
                        f.t = max(0, (f.t or 0) - dt)
                        fill(x + 9, g.cy - hh / 2, F.cw - 19, hh, T.rItem, acc, .22 * clamp(f.t))
                        if HAND[r.k] and (r.k ~= 'progress' or ui.pinned) and rpress(hv) or F.openFor == r and not why
                            and not F.seeking() then
                            local sub = F.openFor == r
                            F.openFor = nil
                            local o = PO.row.open
                            if not (sub and o and o.r == r and o.sub) then openRow(r, g.R, g.cy, sub) end
                        end
                        DRAW[r.k](r, g)
                        if why then
                            ghost = ghost - 1
                            popA()
                        end
                        finish()
                    end
                    if e < 1 then
                        popA()
                        popClip()
                    end
                end
                y = y + full
            end
            return y
        end
    end
    local TOP, ROOM = 81, 468
    local seek = nil
    function F.seeking() return seek ~= nil end
    local Card = {}
    Card.__index = function(_, k) return rawget(Card, k) or Rows[k] end
    function Card:fold(on)
        if on == nil then on = self.open end
        self.open = not on
        save()
        return self
    end
    function Card:setTitle(t)
        self.title = t
        return self
    end
    function Card:list()
        if self.tab then return self.tab[self.cur].rows end
        return self.rows
    end
    function F.newCard(page, o)
        local c = setmetatable(assign(F.newRows(nil), {side = 'left'}, o), Card)
        c.tabs = nil
        c.page = page
        c.card = c
        local base = page.id .. '_' .. F.slug(o.title or concat(o.tabs or {}, '_'))
        local id, i = base, 2
        for _ = 1, #page.cards do
            for _, q in ipairs(page.cards) do
                if q.id == id then
                    id = base .. i
                    i = i + 1
                end
            end
        end
        c.id = id
        c.open = o.open ~= false
        if saved.folds and saved.folds[id] ~= nil then c.open = not saved.folds[id] end
        if o.tabs then
            c.names = o.tabs
            c.tab = {}
            for j = 1, #o.tabs do
                c.tab[j] = F.newRows(c, {function() c.cur = j end})
            end
            local v = saved.tabs and saved.tabs[id]
            c.cur = v and c.tab[v] and v or 1
        end
        return c
    end
    function F.arrow(cx, cy, q, c)
        local a = (q - 1) * math.pi / 2
        local s, k = sin(a), cos(a)
        local function p(x, y) return cx + x * k - y * s, cy + x * s + y * k end
        local x0, y0 = p(-3.5, -1.6)
        local x1, y1 = p(0, 1.8)
        local x2, y2 = p(3.5, -1.6)
        line(x0, y0, x1, y1, c, 1, 1.5)
        line(x1, y1, x2, y2, c, 1, 1.5)
    end
    function F.scrollBar(id, x, y, h, seenH, allH, v)
        local over = max(0, allH - seenH)
        if over <= 0 then
            fill(x, y, 4, h, 2, K.track, 0)
            fill(x, y, 4, h, 2, K.val, 0)
            return 0
        end
        v = clamp(v, 0, over)
        local th = max(18, h * seenH / allH)
        local ty = y + (h - th) * v / over
        local hv, a = hot(x - 4, y, 12, h), an('sb' .. id)
        local e = tween('sbe' .. id, (hv or cap == id) and 1 or 0, T.hover)
        if press(hv) then
            cap = id
            a.grab = (my() >= ty and my() < ty + th) and my() - ty or th / 2
        end
        if cap == id then
            v = clamp((my() - a.grab - y) / max(1, h - th)) * over
            ty = y + (h - th) * v / over
        end
        say(hv, 'Drag this, or hold the wheel button and move.')
        fill(x, y, 4, h, 2, K.track)
        fill(x, ty, 4, th, 2, mixc(K.val, acc, e))
        return v
    end
    function F.rowAt(rows, it, y)
        for _, r in ipairs(rows) do
            if r == it then return y end
            local k = r.rows or (r.pages and r.pages[clamp(r:get(), 1, #r.pages)].rows)
            if k then
                local q = F.rowAt(k, it, y + (r.pages and 33 or 0))
                if q then return q end
            end
            y = y + (rowsH({r}))
        end
    end
    function F.closeSmall()
        if not (PO.row.open or PO.list.open or PO.pick.open) then return end
        F.stopEdit(true)
        for _, q in ipairs({'row', 'list', 'pick'}) do F.closePopup(q) end
    end
    function F.stretch(c, list, room)
        local n = 0
        for _, r in ipairs(list) do
            r.more = nil
            if r.fill and r.h and r.e > .5 then n = n + 1 end
        end
        local free = c.fill and room - (37 + max(12, rowsH(list) - 1)) or 0
        if n > 0 and free > 0 then
            for _, r in ipairs(list) do
                if r.fill and r.h and r.e > .5 then r.more = free / n end
            end
        end
    end
    function F.drawCard(c, x, y, room)
        local id, cw, wide = c.id, F.cw, c.side == 'wide'
        local fills = c.fill and not wide
        if c.tab then
            for _, t in ipairs(c.tab) do stepRows(t.rows) end
        else
            stepRows(c.rows)
        end
        local list = c:list()
        if wide then F.stretch(c, list, room or 0) end
        local inner = rowsH(list)
        local fullH = (fills or c.body) and ROOM or 37 + max(12, inner - 1)
        if wide and c.fill then fullH = max(fullH, room or 0) end
        local h = expo('ch' .. id, c.open and fullH or 30, T.cardK)
        if wide and c.fill and c.open then h = min(h, fullH) end
        h = round(h)
        begin('c' .. id, 200)
        panel(x, y, cw, h, T.rBox, K.card, K.line)
        local hc = hot(x + cw - 28, y, 28, 30)
        local e = expo('hd' .. id, hot(x, y, cw - 28, 30) and 1 or 0, 17)
        local q, turn = expo('hc' .. id, hc and 1 or e > .5 and .54 or 0, 12),
            expo('ca' .. id, c.open and 1 or 0, T.cardK)
        if c.tab then
            local tx, pos, nn = x + 15, {}, #c.names
            local function sum(most)
                local s = 0
                for _, t in ipairs(c.names) do s = s + min(most, tw(str(t), 12)) end
                return s
            end
            local gap, most = clamp((cw - 43 - sum(1e9)) / max(1, nn - 1), 8, 18), cw - 43
            while most > 20 and sum(most) + gap * (nn - 1) > cw - 43 do most = most - 1 end
            for i, q in ipairs(c.names) do
                q = str(q)
                local t = fitText(q, 12, most)
                local w = tw(t, 12)
                local hv, on = hot(tx - min(6, gap / 2), y, w + min(12, gap), 30), i == c.cur
                pos[i] = {tx, w}
                say(hv and t ~= q, q)
                text(t, tx, y + 20, 12, mixc(K.low, K.text, tween('ht' .. id .. i, on and 1 or hv and .55 or 0,
                    T.hover, E.outQuad)))
                if press(hv) then
                    c.open = true
                    if not on then
                        an('hx' .. id).dir = i > c.cur and 1 or -1
                        c.cur = i
                        jump('hf' .. id, 0)
                        an('sc' .. id).v = 0
                    end
                    save()
                end
                tx = tx + w + gap
            end
            local p = pos[c.cur] or pos[1]
            local ux, uw = expo('hu' .. id, p[1], 18), expo('hw' .. id, p[2], 18)
            fill(round(ux), y + 29, round(uw), 2, 0, acc, clamp((h - 30) / 10))
            list = c:list()
        else
            liveText('ct' .. id, fitText(str(c.title) or '', 12, cw - 55), x + 15, y + 20, 12, K.white)
        end
        F.arrow(x + cw - 15.5, y + 15.5, turn, mixc(K.icon, K.text, q))
        if press(hc) then c:fold() end
        say(hc, c.open and 'Fold this card.' or 'Open this card.')
        fill(x + 1, y + 30, cw - 2, 1, 0, K.line, c.tab and clamp((h - 30) / 12) or 0)
        if h > 31 then
            pushClip(x + 1, y + (c.tab and 31 or 30), cw - 2, h - 31)
            local s = an('sc' .. id)
            local over = fills and max(0, round(inner - (ROOM - 30) + 5)) or 0
            s.v = clamp(s.v or 0, 0, over)
            local was = s.v
            if over > 0 and M.wheel ~= 0 and hot(x, y, cw, h) then
                s.v = clamp(s.v + M.wheel, 0, over)
                if s.v ~= was then M.wheel = 0 end
            end
            if fills then
                s.v = F.scrollBar(id, x + cw - 7, y + 36, h - 42, ROOM - 30, over > 0 and ROOM - 30 + over or 0, s.v)
            end
            if s.v ~= was then F.closeSmall() end
            local v = round(expo('sv' .. id, s.v, 26))
            local f = c.tab and tween('hf' .. id, 1, T.swap) or 1
            pushA(f)
            pushO(round((1 - f) * 14 * (an('hx' .. id).dir or 0)), 0)
            drawRows(list, x, y + 30 - v)
            popO()
            popA()
            if seek and seek.home.card == c then
                local t, o = F.rowAt(list, seek, 0) or 0, an('co' .. c.page.id .. (c.page.wide and 'all' or c.side))
                if over > 0 then s.v = clamp(t - 160, 0, over) end
                o.v = max(0, y + (o.off or 0) - TOP + 30 + t - s.v - 160)
                an('fl' .. seek.uid).t = 1.6
                F.seekT = F.seekT - dt
                if F.seekT <= 0 or M.wheel ~= 0 then seek = nil end
            end
            if c.body then c.body(x, y) end
            popClip()
        end
        finish()
        return h
    end
    local Page = {}
    Page.__index = Page
    function Page:card(o)
        local c = F.newCard(self, o or {})
        insert(self.cards, c)
        if c.side == 'wide' then self.wide = true end
        return c
    end
    local COL = {left = {221, 279}, right = {520, 279}, wide = {221, 578}}
    function F.drawPage(p, each)
        local k, all, low, off = 0, p.wide, TOP, {}
        for _, side in ipairs({'left', 'right'}) do
            local key = all and 'all' or side
            local s, mine = an('co' .. p.id .. key), not all or side == 'right'
            local over = mine and max(0, (s.h or 0) - ROOM - 7) or 0
            if mine then s.v = clamp(s.v or 0, 0, over) end
            local was = s.v
            begin('col' .. side, 190)
            local v = F.scrollBar('col' .. side, COL[side][1] + 283, TOP, ROOM, ROOM, over > 0 and ROOM + over or 0,
                mine and s.v or 0)
            finish()
            if mine then
                s.v = v
                if v ~= was then F.closeSmall() end
                s.off = round(expo('cv' .. p.id .. key, v, 24))
                s.over = over
            end
        end
        for _, side in ipairs({'left', 'right', 'wide'}) do
            if side ~= 'wide' or all then
                local x, w = COL[side][1], COL[side][2]
                local s = an('co' .. p.id .. (all and 'all' or side))
                local over, y = s.over, side == 'wide' and low or TOP
                pushClip(x - 1, over > 0 and 61 or -50, w + 2, over > 0 and 508 or 900)
                F.cw = w
                for _, c in ipairs(p.cards) do
                    if c.side == side then
                        each(k, function() s[c.id] = F.drawCard(c, x, y - s.off, TOP + ROOM - y) end)
                        k = k + 1
                        y = y + (s[c.id] or 30) + 12
                    end
                end
                F.cw = 279
                popClip()
                low = max(low, y)
                if side == 'wide' then s.h = low - 12 - TOP elseif not all then s.h = y - 12 - TOP end
                if over > 0 and M.wheel ~= 0 and (not all or side == 'wide')
                    and hot(all and 221 or x, 61, all and 578 or w, 508) then
                    s.v = clamp(s.v + M.wheel, 0, over)
                    M.wheel = 0
                    F.closeSmall()
                end
            end
        end
    end
    local shownPage, pageT, leaving = nil, 1e9, 0
    function F.drawEmpty(p)
        begin('empty', 190)
        icon(p.icon, 510, 262, 22, K.icon, .6)
        textC('Nothing here yet', 510, 298, 12, K.mid)
        textC(str(p.empty) or 'This page has no settings.', 510, 315, 10, K.low)
        finish()
    end
    function F.drawPages()
        local cu = ui.page
        if not cu then return end
        if not shownPage then shownPage = cu end
        if shownPage ~= cu then
            leaving = leaving + dt * 1000
            local t = clamp(leaving / T.pageOut)
            if t >= 1 then
                shownPage = cu
                pageT = 0
                leaving = 0
            else
                local e = E.inCubic(t)
                pushA(1 - e)
                pushO(0, -round(5 * e))
                ghost = ghost + 1
                if #shownPage.cards > 0 then
                    F.drawPage(shownPage, function(_, f) f() end)
                else
                    F.drawEmpty(shownPage)
                end
                ghost = ghost - 1
                popO()
                popA()
                return
            end
        end
        pageT = pageT + dt * 1000
        if #cu.cards == 0 then
            pushA(E.outQuad(clamp(pageT / T.pageIn)))
            F.drawEmpty(cu)
            popA()
            return
        end
        F.drawPage(cu, function(i, f)
            local e = E.outQuad(clamp((pageT - i * T.pageStagger) / T.pageIn))
            if e <= 0 then ghost = ghost + 1 end
            pushA(e)
            pushO(0, round(8 * (1 - e)))
            f()
            popO()
            popA()
            if e <= 0 then ghost = ghost - 1 end
        end)
    end
    local ORDER = {'acct', 'row', 'list', 'pick', 'ask'}
    local MENUKEY, MKB = {k = 'menukey', uid = 'mk', id = 'menukey', text = 'Menu key'}, {mode = 'toggle'}
    local listKey
    local openPopup
    do
        local OVER = {acct = {'row', 'list', 'pick'}, row = {'list', 'pick'}, list = {}, pick = {}, ask = {}}
        function F.closePopup(n)
            local p = PO[n]
            if not p.open then return end
            local o = p.open
            p.open = nil
            if n == 'ask' and not o.answered then
                o.answered = true
                if o.cancel then F.try(o.cancel) end
            end
            if n == 'list' and F.editing('search') then ed = nil end
            if n == 'row' and listen then listen = nil end
            for _, q in ipairs(OVER[n]) do
                if PO[q].open and PO[q].open.owner == n then F.closePopup(q) end
            end
        end
        openPopup = function(n, x, y0, y1, w, h, o)
            local s = ui.scale
            local X, A, B = x * sc + gx, y0 * sc + gy, y1 * sc + gy
            local up = not o.side and B + h * s > H - 6 and A > H - B
            F.closePopup(n)
            o.from = n ~= 'ask' and M.x or nil
            o.X = clamp(X, 6, max(6, W - w * s - 6))
            o.A = A
            o.B = B
            o.up = up
            o.owner = layer == LAY.acct and 'acct' or layer == LAY.row and 'row' or nil
            if o.owner == 'acct' and n == 'row' then o.owner = nil end
            PO[n].open = o
            PO[n].d = o
            return o
        end
        local PZ = {acct = 1000, row = 1200, list = 1900, pick = 2200, ask = 2500}
        local function beginPopup(n, w, h, a, slide)
            local p = PO[n]
            local d, s = p.d, ui.scale
            local Y = clamp(d.up and d.A - h * s or d.B, 6, max(6, H - h * s - 6))
            layer = LAY[n]
            pushScreen(round(d.X), round(Y) - (slide or 0), s)
            p.rect = {gx, gy, w * s, h * s}
            local k = d.from and E.outCubic(clamp(a)) or 1
            local x, bw, bh = clamp(((d.from or gx) - gx) / s, 0, w) * (1 - k) * .5, w * (.5 + .5 * k),
                h * (.3 + .7 * k)
            local t = d.up and h - bh or 0
            if d.key == 'find' then
                k = a
                bw = mix(42, w, E.outCubic(clamp(a / .75)))
                bh = mix(42, h, clamp((a - .45) / .55))
                x = w - bw
                p.x0 = x
                t = 0
                a = clamp(a * 6)
            end
            pushA(a)
            begin('po' .. n, PZ[n])
            shadow(x, t, bw, bh, 6, 14, .5)
            panel(x, t, bw, bh, T.rBox, K.pop, K.soft)
            if k < 1 then pushClip(x, t, bw, bh) else pushClip(-9, -9, w + 18, h + 18) end
        end
        local function endPopup()
            popClip()
            finish()
            popA()
            popO()
            layer = 0
        end
        local function slideIn(a) return floor(5.3 * (1 - a)^3 + .999) end
        local function startSearch(p)
            F.startEdit('search', p.q, {max = 40, live = function(t)
                p.q = t
                p.cur = t ~= '' and 1 or 0
                an('ls').to = 0
            end, onKey = function(k)
                return listKey(k)
            end})
        end
        openList = function(o, x, y0, y1)
            if PO.list.open and PO.list.open.key == o.key then
                F.closePopup('list')
                return
            end
            local opts, wide = {}, 0
            for i, q in ipairs(o.options) do
                opts[i] = type(q) == 'table' and q or {text = tostring(q)}
                wide = max(wide, tw(opts[i].text, 10) + (opts[i].sub and tw(opts[i].sub, 10) + 14 or 0))
            end
            local big = #opts > 6
            local w = o.w or clamp(wide + 44, 128, 300)
            o.options = opts
            o.w = w
            o.big = big
            if o.search == nil then o.search = big end
            o.q = ''
            o.cur = 0
            local p = openPopup('list', x, y0, y1, w, min(#opts, 8) * (big and 26 or 34) + 50, o)
            local at = 0
            if not o.multi then
                for i, q in ipairs(opts) do
                    if o.has(q) then
                        at = i
                        break
                    end
                end
            end
            an('ls').to = max(0, (at - 4) * (big and 26 or 34))
            an('ls').v = an('ls').to
            if at > 0 then
                o.cur = at
                o.see = true
            end
            an('lh').v = nil
            if p.search then startSearch(p) end
        end
        openOptions = function(r, x, y0, y1)
            openList({key = r.id, options = F.optList(r), multi = r.multi, search = r.search, has = function(o)
                if r.multi then return r:get()[o.text] end
                return r:get() == o.raw
            end, choose = function(o)
                if r.multi then r:pick(o.text) else r:pick(o.raw) end
            end}, x, y0, y1)
        end
        local function listShown(d)
            local q = d.q:lower():gsub('^%s+', ''):gsub('%s+$', '')
            if q == '' then return d.options end
            local v = {}
            for _, o in ipairs(d.options) do
                if (o.text .. ' ' .. (o.sub or '')):lower():find(q, 1, true) then insert(v, o) end
            end
            return v
        end
        listKey = function(k)
            local d = PO.list.open
            if not d then return false end
            local v = listShown(d)
            local n = #v
            if k == 'DOWN' or k == 'UP' then
                if n > 0 then
                    d.cur = clamp((d.cur > 0 and d.cur or d.hov or 0) + (k == 'DOWN' and 1 or -1), 1, n)
                    d.see = true
                end
                return true
            end
            if k == 'PGUP' or k == 'PGDN' then
                an('ls').to = (an('ls').to or 0) + (k == 'PGDN' and 1 or -1) * 5 * (d.big and 26 or 34)
                return true
            end
            if k == 'ENTER' or k == 'TAB' then
                local o = v[d.cur > 0 and d.cur or (d.hov or 0) > 0 and d.hov or (d.q ~= '' and 1 or 0)]
                if not d.multi and (o or d.q == '') then F.closePopup('list') end
                if o and (d.multi or not d.has(o)) then d.choose(o) end
                return true
            end
            if k == 'ESC' then
                F.closePopup('list')
                return true
            end
            return false
        end
        function F.listPopup()
            local p = PO.list
            local d = p.d
            local find = d and d.key == 'find'
            local a = tween('pList', p.open and 1 or 0, find and T.find or T.pop, E.outQuad)
            if a <= 0 or not d then
                p.rect = nil
                return
            end
            local v, w, pitch, pad, head = listShown(d), d.w, d.big and 26 or 34, d.big and 8 or 10,
                d.search and 32 or 0
            local roomy = (d.up and d.A or H - d.B) / ui.scale - 10
            local most = clamp(floor((roomy - head - 2 * pad - 24) / pitch) + 1, 2, 8)
            local bodyH = min(max(1, d.up and #d.options or #v), most) * pitch - (pitch - 24)
            local h = round(expo('lh', head + 2 * pad + bodyH, 24))
            local all, s = #v * pitch - (pitch - 24), an('ls')
            local over = max(0, all - bodyH)
            beginPopup('list', w, h, a)
            local live, x0 = p.open ~= nil, find and p.x0 or 0
            if not live then ghost = ghost + 1 end
            if d.search then
                panel(x0 + 9, 9, w - 18 - x0, 24, T.rBox, K.field, K.soft)
                icon('search', w - 20, 21, find and 13 or 9, find and K.text or K.icon)
                text(find and 'Search settings' or 'Search', x0 + 17, 25, 10, K.low,
                    d.q == '' and (F.editing('search') and .55 or 1) or 0)
                if live and not F.editing('search') and press(hot(9, 9, w - 18, 24)) then startSearch(d) end
                begin('lsearch', PZ.list + 30)
                if F.editing('search') and w - 46 - x0 > 8 then
                    F.drawEdit(x0 + 17, 25, w - 46 - x0, 10, K.text, false, 9, 9, w - 18, 24)
                end
                finish()
            end
            local top = pad + head
            local bar = over > 0
            local iw = w - 18 - (bar and 4 or 0)
            if M.wheel ~= 0 and hot(0, 0, w, h) then
                s.to = (s.to or 0) + (M.pan and M.wheel or (M.wheel > 0 and 2 or -2) * pitch)
                M.wheel = 0
                d.cur = 0
            end
            if d.see then
                local t = (d.cur - 1) * pitch
                if t < s.to then s.to = t end
                if t + 24 > s.to + bodyH then s.to = t + 24 - bodyH end
                d.see = false
            end
            s.to = clamp(s.to or 0, 0, over)
            local was = s.to
            s.to = F.scrollBar('lsb', w - 9, top, bodyH, bodyH, bar and all or 0, s.to)
            if cap == 'lsb' and s.to ~= was then s.v = s.to end
            s.v = s.to + ((s.v or 0) - s.to) * exp(-22 * dt)
            if abs(s.v - s.to) < .3 then s.v = s.to end
            s.v = clamp(s.v, 0, over)
            text('No matches', 16, top + 16, 10, K.low, #v == 0 and 1 or 0)
            pushClip(1, top - 1, w - 2, min(bodyH, h - top - 2) + 2)
            local first, over1 = floor(s.v / pitch), 0
            for j = 1, most + 2 do
                local i = first + j
                local o = v[i]
                if o then
                    begin('li' .. j, PZ.list + 60)
                    local y = top + (i - 1) * pitch - round(s.v)
                    local on, hv, k = d.has(o), live and hot(9, max(y, top), iw, 24), 'lo' .. d.key .. o.text
                    local e, q = tween(k .. 's', on and 1 or 0, 120, E.outQuad),
                        tween(k .. 'h', ((d.cur < 1 and hv) or i == d.cur) and 1 or 0, T.hover, E.outQuad)
                    fill(9, y, iw, 24, T.rItem, mixc(K.pop, K.item, q))
                    text(fitText(o.text, 10, iw - (o.sub and tw(o.sub, 10) + 30 or 26)), 16 + round(2 * q), y + 16,
                        10, mixc(K.mid, K.text, max(e, q)))
                    if o.sub then textR(o.sub, 9 + iw - 8, y + 16, 10, K.low) else F.tick(iw - 3, y + 12, acc, e) end
                    if hv then
                        over1 = i
                        if M.moved then d.cur = 0 end
                    end
                    if press(hv) then
                        if not d.multi then F.closePopup('list') end
                        d.choose(o)
                    end
                    finish()
                end
            end
            d.hov = over1
            popClip()
            if not live then ghost = ghost - 1 end
            endPopup()
        end
        local pk = {h = 0, s = 0, v = 0, a = 1}
        local function sig(c)
            return round(c[1]) .. ',' .. round(c[2]) .. ',' .. round(c[3]) .. ',' .. round((c[4] or 1) * 100)
                .. (c[5] and 'r' or '')
        end
        function F.readPick(c, cyc)
            pk.h, pk.s, pk.v = F.rgb2hsv(c)
            pk.a = ui.opacity == false and 1 or c[4] or 1
            pk.cyc = cyc and c[5] or nil
            pk.sig = sig(c)
        end
        openPick = function(key, x, y0, y1, get, put, left, cyc)
            if PO.pick.open and PO.pick.open.key == key then
                F.closePopup('pick')
                return
            end
            if left and gx + x * sc < 6 then x = 224 end
            F.readPick(get(), cyc)
            openPopup('pick', left and x or x - 200, y0, y1, 240, 204,
                {key = key, get = get, put = put, side = left, cyc = cyc})
        end
        local function knob(x, y)
            disc(x, y, 5.5, K.black, .33)
            ring(x, y, 5, K.white, 1, 2)
        end
        function F.pickPopup()
            local p = PO.pick
            local d, a = p.d, linear('pPick', p.open and 1 or 0, p.open and T.pickIn or T.popOut)
            if a <= 0 or not d then
                p.rect = nil
                return
            end
            beginPopup('pick', 240, 204, a)
            local live = p.open ~= nil
            local op = ui.opacity ~= false
            local hy = op and 140 or 149
            if live then
                local c = d.get()
                if pk.cyc and c[5] then pk.h = F.rgb2hsv(c) elseif sig(c) ~= pk.sig then F.readPick(c, d.cyc) end
            end
            local function put()
                local c = F.hsv2rgb(pk.h, pk.s, pk.v)
                c[4] = pk.a
                c[5] = pk.cyc
                d.put(c)
                pk.sig = sig(d.get())
            end
            local function grab(id, x, y, w, h)
                if live and press(hot(x, y, w, h)) then cap = id end
                return cap == id
            end
            if grab('sv', 10, 10, 180, 120) then
                pk.s = clamp((mx() - 10) / 179)
                pk.v = 1 - clamp((my() - 10) / 119)
                put()
            end
            if grab('hue', 8, hy - 3, 184, 14) then
                pk.h = clamp(1 - (mx() - 10) / 180, 0, .9999)
                put()
            end
            if op and grab('alp', 8, 155, 184, 14) then
                pk.a = round(clamp((mx() - 10) / 180) * 100) / 100
                put()
            end
            local c = F.hsv2rgb(pk.h, pk.s, pk.v)
            fill(10, 10, 180, 120, 0, F.hsv2rgb(pk.h, 1, 1))
            local ready = picture('white', 10, 10, 180, 120, 1, function() return base64decode(ASSET.white) end)
            ready = picture('black', 10, 10, 180, 120, 1, function() return base64decode(ASSET.black) end) and ready
            if not ready then
                begin('pgrid', PZ.pick + 20)
                for i = 0, 17 do
                    for j = 0, 11 do
                        fill(10 + i * 10, 10 + j * 10, 10, 10, 0, F.hsv2rgb(pk.h, (i + .5) / 18, 1 - (j + .5) / 12))
                    end
                end
                finish()
            end
            begin('pbars', PZ.pick + 260)
            local smooth = picture('hue', 10, hy, 180, 8, 1, function()
                return F.png(180, 1, function(x)
                    local q = F.hsv2rgb(1 - (x + .5) / 180, 1, 1)
                    return string.char(round(q[1]), round(q[2]), round(q[3]), 255)
                end)
            end, 3)
            if op then
                fill(10, 158, 180, 8, 3, c)
                picture('fade', 10, 158, 180, 8, 1, function()
                    return F.png(180, 1, function(x)
                        local g = floor(x / 9) % 2 == 0 and 9 or 28
                        return string.char(g, g, g, round(255 * (1 - (x + .5) / 180)))
                    end)
                end, 3)
            end
            if not smooth then
                begin('phue', PZ.pick + 240)
                for i = 0, 35 do fill(10 + i * 5, hy, 5, 8, 0, F.hsv2rgb(1 - (i + .5) / 36, 1, 1)) end
                finish()
            end
            knob(10 + 180 * pk.s, 10 + 120 * (1 - pk.v))
            knob(10 + 180 * (1 - pk.h), hy + 4)
            if op then knob(min(10 + 180 * pk.a, 185), 162) end
            fill(200, 1, 1, 174, 0, K.line)
            local ph = live and hot(210, 10, 20, 20)
            panel(210, 10, 20, 20, T.rSmall, K.field, mixc(K.soft, mixc(K.bg, acc, .6),
                tween('ph', ph and 1 or 0, T.hover, E.outQuad)))
            F.plus(210, 10, 20, K.text)
            say(ph, 'Keep this color.')
            if press(ph) then
                local q = {round(c[1]), round(c[2]), round(c[3]), pk.a}
                local l = {q}
                for _, o in ipairs(ui.saved) do
                    if not same(o, q) and #l < 5 then insert(l, o) end
                end
                ui.saved = l
                save()
            end
            for i, q in ipairs(ui.saved) do
                local y = 40 + 27 * (i - 1)
                local hv = live and hot(210, y, 20, 20)
                panel(210, y, 20, 20, T.rSmall, mixc(K.bg, q, max(.2, q[4] or 1)),
                    mixc(K.line, K.text, .7 * tween('ks' .. i, hv and 1 or 0, T.hover, E.outQuad)))
                say(hv, 'Click: use. Right-click: remove.')
                if press(hv) then
                    pk.h, pk.s, pk.v = F.rgb2hsv(q)
                    pk.a = op and q[4] or 1
                    put()
                elseif rpress(hv) then
                    local l = {}
                    for j, o in ipairs(ui.saved) do
                        if j ~= i then insert(l, o) end
                    end
                    ui.saved = l
                    save()
                end
            end
            fill(1, 175, 238, 1, 0, K.line)
            text('HEX', 12, 193.5, 10, K.low)
            local id = 'pkhex' .. d.key
            if F.editing(id) then
                F.fieldBox(38, 180, 72, 20, 1)
                F.drawEdit(45, 193.5, 60, 10, K.white, false, 38, 180, 72, 20)
            else
                local hv = live and hot(38, 180, 72, 20)
                local q = tween('pkhx', hv and 1 or 0, T.hover, E.outQuad)
                F.fieldBox(38, 180, 72, 20, q * .5)
                text(F.hex(c), 45, 193.5, 10, mixc(K.mid, K.text, q))
                say(hv, 'Click to type or copy a hex color.')
                if press(hv) then
                    F.startEdit(id, F.hex(c), {all = true, max = 9, filter = '[#%x]', ok = function(t)
                        local v = F.unhex(t)
                        if not v or t == F.hex(c) then return end
                        if PO.pick.d == d then
                            pk.h, pk.s, pk.v = F.rgb2hsv(v)
                            pk.a = op and v[4] or pk.a
                        end
                        d.put({v[1], v[2], v[3], op and v[4] or pk.a, pk.cyc})
                        pk.sig = sig(d.get())
                    end})
                end
            end
            if d.cyc then
                local hv = live and hot(114, 180, 38, 20)
                local q, o = tween('pkcy', hv and 1 or 0, T.hover, E.outQuad),
                    tween('pkco', pk.cyc and 1 or 0, T.hover)
                panel(114, 180, 38, 20, T.rSmall, mixc(K.field, acc, .3 * o),
                    mixc(K.soft, mixc(K.bg, acc, .7), max(o, .6 * q)))
                textC('Cycle', 133, 193.5, 10, mixc(mixc(K.low, K.text, q), K.white, o))
                say(hv, 'Lets the color run through the whole rainbow.')
                if press(hv) then
                    pk.cyc = not pk.cyc or nil
                    if pk.cyc and pk.s < .35 then pk.s = .8 end
                    put()
                end
            else
                fill(114, 180, 38, 20, 0, K.bg, 0)
            end
            textR(op and round(pk.a * 100) .. ' %' or '', 190, 193.5, 10, K.low)
            disc(220, 190, 7, c, max(.25, pk.a))
            ring(220, 190, 8.5, c, .3, 1)
            finish()
            endPopup()
        end
        openRow = function(r, x, cy, sub)
            sub = sub and r.sub and true or nil
            if PO.row.open and PO.row.open.r == r and PO.row.open.sub == sub then
                F.closePopup('row')
                return
            end
            for k in pairs(AN) do
                if k:find('^kc') or k:find('^sLmd') or k:find('^sgmd') or k:find('^thrx') then AN[k] = nil end
            end
            local n, m = #(ui.keys[r.id] or {}), #(ui.colors[r.id] or {})
            local cw, sh = F.cw, 0
            if sub then
                F.cw = 279
                stepRows(r.sub.rows)
                sh = 54 + rowsH(r.sub.rows)
                F.cw = cw
            end
            openPopup('row', x - (sub and 279 or 220), cy - 18, cy + 18, sub and 279 or 220,
                sub and sh or 150 + 30 * n + (m > 0 and 26 + 30 * m or 0), {r = r, sub = sub})
            an('rwh').v = nil
        end
        local PINS = {toggle = 1, slider = 1, dropdown = 1, range = 1, progress = 1}
        function F.plus(x, y, n, c)
            local X, Y = px(x * sc + gx), px(y * sc + gy)
            local w = px(n * sc)
            local t = w % 2 == 0 and 2 or w > 28 and 3 or 1
            local l = px(w * .4)
            if (w - l) % 2 ~= 0 then l = l + 1 end
            pushScreen(0, 0, 1)
            fill(X + (w - l) / 2, Y + (w - t) / 2, l, t, 0, c)
            fill(X + (w - t) / 2, Y + (w - l) / 2, t, l, 0, c)
            popO()
        end
        function F.cross(x, y, c)
            line(x - 4, y - 4, x + 4, y + 4, c, 1, 1.4)
            line(x - 4, y + 4, x + 4, y - 4, c, 1, 1.4)
        end
        function F.rowPopup()
            local p = PO.row
            local a = linear('pRow', p.open and 1 or 0, p.open and T.popIn or T.popOut)
            if a <= 0 or not p.d then
                p.rect = nil
                return
            end
            local r, w = p.d.r, 220
            if p.d.sub then return F.subPopup(p, a, r) end
            local pin = ui.pinned and PINS[r.k]
            local keys, cols, many = ui.keys[r.id], ui.colors[r.id] or {}, r.k == 'dropdown' and r.multi
            local h = round(expo('rwh', 46 + (keys and (r.single and 26 or 56) + 30 * #keys or 0) + (#cols > 0
                and 26 + 30 * #cols or 0) + (many and 64 or 0) + (r.k == 'progress' and 8 or 38) + (pin and 30
                or 0) + ((keys or #cols > 0 or many) and 6 or 0), 24))
            beginPopup('row', w, h, a, (p.d.up and -1 or 1) * slideIn(a))
            local live = p.open ~= nil
            if not live then ghost = ghost + 1 end
            pushClip(1, 1, w - 2, h - 2)
            local hold, flip = false, false
            for _, b in ipairs(keys or {}) do
                if b.mode == 'hold' then hold = true else flip = true end
            end
            text(fitText(str(r.text), 12, 196), 12, 20, 12, K.white)
            local one = r.single
            liveText('rwt' .. r.uid, not keys and (#cols > 0 and 'Colors of this row' or 'Quick actions')
                or #keys == 0 and 'No key yet. It follows its switch.' or one and 'Click the key to choose another.'
                or hold and flip and 'One key switches it, one holds it.' or hold
                and 'Works only while a key is held.' or 'A key switches it on and off.', 12, 34, 10, K.low)
            fill(1, 46, w - 2, 1, 0, K.line)
            local y = 46
            local function head(t)
                text(t, 12, y + 20, 10, K.head)
                y = y + 26
            end
            local function row(id, t, c)
                local hv = hot(4, y, w - 8, 28)
                local e = expo('ar' .. id, hv and 1 or 0, 13)
                fill(4, y, w - 8, 28, T.rItem, K.rowHot, e)
                text(t, 12, y + 18, 12, mixc(c or K.text, K.hot, e))
                return hv
            end
            if keys then
                head('Keys')
                for _, b in ipairs(assign({}, keys)) do
                    local cy = y + 14
                    F.keyChip(r, b, 12 + max(34, F.chipW(b, 34)), cy, 34)
                    if not one then
                        F.segments('md' .. r.uid .. '_' .. F.numOf(b), w - 136, cy - 10, 100, 20, {'Switch', 'Hold'},
                            b.mode == 'hold' and 2 or 1, function(j)
                            F.log(r, 'k', keys)
                            b.mode = j == 2 and 'hold' or 'toggle'
                            save()
                        end, 'Switch: press once. Hold: only while pressed.')
                        local xh = hot(w - 28, cy - 10, 20, 20)
                        F.cross(w - 18, cy, mixc(K.icon, K.text, hov('rx' .. F.numOf(b), xh)))
                        say(xh, 'Remove this key.')
                        if press(xh) then
                            listen = nil
                            F.log(r, 'k', keys)
                            local i = index(keys, b)
                            if i then remove(keys, i) end
                            save()
                        end
                    end
                    y = y + 30
                end
                if not one then
                    if press(row('add', '+  Add key', K.mid)) then
                        local b = {mode = 'toggle'}
                        insert(keys, b)
                        listen = {r = r, b = b, fresh = true}
                    end
                    y = y + 30
                end
            end
            if #cols > 0 then
                head('Colors')
                for i, c in ipairs(cols) do
                    local cy, id, key = y + 14, 'hx' .. r.uid .. '_' .. i, r.id .. i
                    local hv = hot(4, y, w - 8, 28)
                    local e = expo('ar' .. id, hv and 1 or 0, 13)
                    fill(4, y, w - 8, 28, T.rItem, K.rowHot, e)
                    text(fitText(r.colors and r.colors[i] and r.colors[i].name or 'Color ' .. i, 12, 98), 12, y + 18,
                        12, mixc(K.text, K.hot, e))
                    if F.editing(id) then
                        F.fieldBox(w - 102, cy - 10, 66, 20, 1)
                        F.drawEdit(w - 95, cy + 4, 54, 10, K.white, false, w - 102, cy - 10, 66, 20)
                    else
                        local th = hot(w - 102, cy - 10, 66, 20)
                        local q = tween('nh' .. id, th and 1 or 0, T.hover, E.outQuad)
                        F.hoverBox(w - 102, cy - 10, 66, 20, T.rField, q)
                        textR(F.hex(c), w - 42, cy + 4, 10, mixc(K.low, K.text, q))
                        say(th, 'Click to type a hex color.')
                        if press(th) then
                            F.startEdit(id, F.hex(c), {all = true, max = 9, filter = '[#%x]', ok = function(t)
                                local v = F.unhex(t)
                                if v then
                                    v[4] = v[4] or c[4] or 1
                                    v[5] = c[5]
                                    F.putColor(r, i, v)
                                end
                            end})
                        end
                    end
                    local sx = w - 21
                    disc(sx, cy, 7, c, max(.25, c[4] or 1))
                    ring(sx, cy, 8.5, c, .3, 1)
                    if press(hot(sx - 11, cy - 11, 22, 22)) then
                        openPick(key, -244, y - 60, y - 60, function()
                            return ui.colors[r.id][i]
                        end, function(v)
                            F.putColor(r, i, v)
                        end, true, true)
                    end
                    y = y + 30
                end
            end
            if many then
                y = y + 4
                if press(row('all', 'Select all', K.mid)) then
                    local v = {}
                    for _, o in ipairs(r.options) do v[F.optName(o)] = true end
                    r:set(v)
                end
                y = y + 30
                if press(row('none', 'Clear', K.mid)) then r:set({}) end
                y = y + 30
            end
            if keys or #cols > 0 or many then
                y = y + 2
                fill(1, y, w - 2, 1, 0, K.line)
                y = y + 4
            else
                y = y + 4
            end
            if pin then
                local at = index(ui.pins, r.id)
                if press(row('pin', at and 'Take off the screen' or 'Show on screen', K.mid)) then
                    if at then
                        remove(ui.pins, at)
                    else
                        insert(ui.pins, r.id)
                        ui.pinned:show()
                    end
                    save()
                end
                y = y + 30
            end
            if r.k ~= 'progress' and press(row('def', 'Back to default', K.mid)) then
                if keys then F.log(r, 'k', keys) end
                for i, c in ipairs(cols) do F.log(r, 'c', c, i) end
                if r.first ~= nil then r:set(copy(r.first)) end
                if keys and not (r.single and r.firstKeys[1] and r.firstKeys[1].key == ui.key) then
                    while #keys > 0 do remove(keys) end
                    for _, b in ipairs(copy(r.firstKeys)) do
                        if b.key ~= ui.key then insert(keys, b) end
                    end
                end
                if r.rekey and keys[1] then F.try(r.rekey, keys[1].key, r) end
                for i, c in ipairs(copy(r.firstColors)) do
                    cols[i] = c
                    if r.recolor then F.try(r.recolor, i, c) end
                end
                listen = nil
                save()
            end
            popClip()
            if not live then ghost = ghost - 1 end
            endPopup()
        end
        function F.subPopup(p, a, r)
            local list, w = r.sub.rows, 279
            stepRows(list)
            local all = rowsH(list)
            local h = round(expo('rwh', min(50 + all, max(120, H / sc - 16)), 24))
            local over = max(0, all + 50 - h)
            beginPopup('row', w, h, a, (p.d.up and -1 or 1) * slideIn(a))
            local live = p.open ~= nil
            if not live then ghost = ghost + 1 end
            local d = p.d
            if M.wheel ~= 0 and hot(0, 0, w, h) then
                d.to = (d.to or 0) + (M.pan and M.wheel or (M.wheel > 0 and 60 or -60))
                M.wheel = 0
            end
            d.to = clamp(d.to or 0, 0, over)
            if over > 1 then d.to = F.scrollBar('ssb', w - 7, 48, h - 54, h - 50, all, d.to) end
            d.at = d.at or 0
            d.at = d.at + (d.to - d.at) * (1 - exp(-22 * dt))
            if abs(d.at - d.to) < .3 then d.at = d.to end
            pushClip(1, 1, w - 2, h - 2)
            text(fitText(str(r.text), 12, 200), 15, 20, 12, K.white)
            text(fitText(str(r.subtitle) or 'Settings of this row', 10, 200), 15, 34, 10, K.low)
            fill(1, 42, w - 2, 1, 0, K.line)
            local x = live and hot(w - 30, 10, 22, 22)
            F.cross(w - 19, 21, mixc(K.icon, K.text, hov('rwx', x)))
            if press(x) then F.closePopup('row') end
            pushClip(1, 43, w - 2, h - 45)
            F.rowZ = PZ.row + 40
            drawRows(list, over > 1 and -4 or 0, 45 - d.at)
            F.rowZ = nil
            popClip()
            popClip()
            if not live then ghost = ghost - 1 end
            endPopup()
        end
        function F.asks(o)
            if not ui.open then ui:setOpen(true) end
            F.ask = assign({yes = 'Yes', no = 'Cancel'}, o)
            return ui
        end
        function F.askPopup()
            local q = F.ask
            if q then
                F.ask = nil
                F.stopEdit(false)
                F.closePopup('list')
                F.closePopup('pick')
                q.lines = wrap(str(q.text) or '', 236, 10)
                local h = 92 + 14 * #q.lines
                local y = (570 - h) / 2 - 10
                openPopup('ask', 276, y, y, 268, h, assign(q, {side = true, h = h}))
                M.press = false
            end
            local p = PO.ask
            local a = linear('pAsk', p.open and 1 or 0, p.open and T.popIn or T.popOut)
            begin('askdim', PZ.ask - 5)
            fill(1, 1, 818, 568, T.rPanel - 1, K.black, .55 * a)
            finish()
            if a <= 0 or not p.d then
                p.rect = nil
                return
            end
            local d, w = p.d, 268
            local h = d.h
            beginPopup('ask', w, h, a, slideIn(a))
            local live = p.open ~= nil
            if not live then ghost = ghost + 1 end
            local c = d.danger and K.bad or acc
            disc(20, 20, 3.5, c)
            text(fitText(str(d.title) or '', 12, 220), 32, 24, 12, K.white)
            for i, t in ipairs(d.lines) do text(t, 16, 46 + 14 * (i - 1), 10, K.dim) end
            local function done(f)
                d.answered = true
                F.closePopup('ask')
                if f then F.try(f) end
            end
            if live and M.press and not F.inRect(p.rect) then
                F.closePopup('ask')
                M.press = false
            end
            local y = h - 42
            if F.drawButton('askn', 14, y, 116, 28, d.no) then done(d.cancel) end
            local bh = hot(138, y, 116, 28)
            local e = tween('asky', bh and 1 or 0, T.hover, E.outQuad)
            panel(138, y, 116, 28, T.rBox, mixc(K.bg, c, .3 + .18 * e), mixc(K.bg, c, .7 + .3 * e))
            textC(fitText(d.yes, 12, 100), 196, y + 19, 12, K.white)
            if press(bh) then done(d.ok) end
            if not live then ghost = ghost - 1 end
            endPopup()
        end
        function F.face(x, y, r)
            disc(x, y, r, K.item)
            local l = tostring(str(ui.user) or ''):match('%w')
            textC((l or '?'):upper(), x + .5, y + 4.5, 12, K.text)
            F.avatar(x, y)
        end
        function F.accountPopup()
            local p = PO.acct
            local a = linear('pAcct', p.open and 1 or 0, p.open and T.popIn or T.popOut)
            if a <= 0 or not p.d then
                p.rect = nil
                return
            end
            beginPopup('acct', 220, 216, a, slideIn(a))
            local live = p.open ~= nil
            if not live then ghost = ghost + 1 end
            F.face(27.5, 27.5, 14)
            text(fitText(str(ui.user), 12, 156), 52, 26, 12, K.white)
            liveText('ust', fitText(str(ui.status), 10, 156), 52, 40, 10, K.low)
            fill(1, 54, 218, 1, 0, K.line)
            text('Menu settings', 12, 74, 10, K.head)
            local function row(id, cy, l)
                local hv = hot(4, cy - 15, 212, 30)
                local h = expo('ar' .. id, hv and 1 or 0, 13)
                fill(4, cy - 15, 212, 30, T.rItem, K.rowHot, h)
                text(l, 12, cy + 5, 12, mixc(K.text, K.hot, h))
                return h, hv
            end
            local h1, v1 = row('t', 95, 'Theme')
            local lo = PO.list.open and PO.list.open.key == 'theme'
            local c = mixc(K.low, K.text, max(h1, lo and 1 or 0))
            liveText('thn', ui.theme, 192 - tw(ui.theme, 12), 100, 12, c)
            F.arrow(203, 96.5, expo('tha', lo and 1 or 0, T.cardK), c)
            if press(v1) then
                local names = {}
                for i, t in ipairs(THEMES) do names[i] = t[1] end
                openList({key = 'theme', options = names, search = false, has = function(o)
                    return ui.theme == o.text
                end, choose = function(o)
                    ui:setTheme(o.text)
                end}, 86, 82, 112)
            end
            local _, v2 = row('a', 127, 'Accent')
            textR('Theme', 184, 131, 10, K.low, ui.custom and 0 or 1)
            disc(199, 127, 7, acc)
            ring(199, 127, 8.5, acc, .3, 1)
            if press(hot(189, 117, 20, 20)) then
                openPick('accent', -244, 112, 112, function()
                    return ui.accent
                end, function(q)
                    ui.accent = {q[1], q[2], q[3]}
                    ui.custom = true
                    save()
                end, true)
            end
            if ui.custom then
                say(v2, 'Right-click: back to the theme color.')
                if rpress(v2) then ui:setTheme(ui.theme) end
            end
            row('k', 159, 'Menu key')
            MKB.key = ui.key
            F.keyChip(MENUKEY, MKB, 208, 159, 34)
            local _, v4 = row('r', 191, 'Reset size')
            textR(ui.scale == 1 and 'Default' or round(ui.scale * 100) .. '%', 206, 195, 10, K.low)
            if press(v4) then
                ui.scale = 1
                save()
            end
            if not live then ghost = ghost - 1 end
            endPopup()
        end
    end
    local fps, fpsT, fpsN = 0, 0, 0
    local Widget = {}
    Widget.__index = Widget
    local notes = {}
    local OZ = {widget = -800, mark = -60, note = 2600, tip = 2900}
    do
        local GLOW = {1, .42, .15, .04}
        local function topLine(id, w, k, c, edge, e)
            local s, m = an('tl' .. id), (w / 2 - 8) * k
            local full = alpha > .97
            local a = tween('tlA' .. id, (s.ok and full) and 1 or 0, 220)
            fill(w / 2 - m, 0, 2 * m, 4, 0, c, full and a or 0)
            s.ok = picture('top' .. F.hex(K.bg) .. F.hex(K.line), w / 2 - m, 0, 2 * m, 4, 1, function()
                return F.png(128, 4, function(x, y)
                    local t = (x + .5) / 64 - 1
                    local b = y == 0 and K.line or K.bg
                    return string.char(round(b[1]), round(b[2]), round(b[3]),
                        round(255 * (1 - GLOW[y + 1] * (1 - t * t)^2)))
                end)
            end)
            fill(8, 0, w - 16, 1, 0, edge or K.line, e or 0)
        end
        local function floatDrag(id, o, w, h)
            local hv = ui.open and hot(0, 0, w, h)
            if press(hv) then
                cap = id
                an(id).d = {M.x - gx, M.y - gy}
            end
            if cap == id then
                local d = an(id).d
                local x, y = M.x - d[1], M.y - d[2]
                local sx, lx = F.snap(o, x, w, W, 1)
                local sy, ly = F.snap(o, y, h, H, 2)
                F.lines = {lx, ly}
                o.x = round(clamp(sx, 4, max(4, W - w - 4)))
                o.y = round(clamp(sy, 4, max(4, H - h - 4)))
                save()
            end
            return hv or cap == id
        end
        function F.snap(o, v, n, all, i)
            if ui.snapOn == false then return v end
            local best, to, at = 8, v, nil
            local function try(q, l)
                if q >= 4 and q <= all - n - 4 and abs(q - v) < best then
                    best = abs(q - v)
                    to = q
                    at = l
                end
            end
            try(20, 20)
            try(all - 20 - n, all - 20)
            try((all - n) / 2, all / 2)
            local function other(q)
                local r = q ~= o and q.rect
                if r then
                    local a, b = r[i], r[i] + r[i + 2]
                    try(a, a)
                    try(b - n, b)
                    try(b + 8, b + 4)
                    try(a - 8 - n, a - 4)
                end
            end
            for _, q in ipairs(ui.widgets) do other(q) end
            other(ui.mark)
            return to, at
        end
        function F.guides()
            begin('guides', OZ.widget - 20)
            local l = F.lines or {}
            for i = 1, 2 do
                local a = an('gl' .. i)
                if l[i] then a.p = round(l[i]) end
                local e = tween('gla' .. i, l[i] and 1 or 0, 120)
                if i == 1 then
                    fill(a.p or 0, 0, 1, H, 0, acc, .5 * e)
                else
                    fill(0, a.p or 0, W, 1, 0, acc, .5 * e)
                end
            end
            finish()
            F.lines = nil
        end
        local wm = {}
        function F.clock()
            local t = os.date('%I:%M')
            return (t:gsub('^0', ''))
        end
        function F.watermark()
            local o = ui.mark
            local a = tween('wmA', o.on and 1 or 0, T.menu)
            o.rect = nil
            if a <= 0 then return end
            local list, want = {}, 17
            for i, p in ipairs(o.parts) do
                local t = tostring(str(p))
                if t ~= '' then
                    insert(list, {t, i > 1 and 10 or 12, i > 1 and 17 or 18, i > 1 and K.text or acc})
                    want = want + 17 + tw(t, i > 1 and 10 or 12)
                end
            end
            if not wm.w or wm.W ~= W or fps == 0 then
                wm.W = W
                wm.w = want - .4
                wm.x = W - 24 - floor(wm.w)
            end
            wm.w = want + (wm.w - want) * exp(-8 * dt)
            local w = floor(wm.w)
            local X, Y = o.x and clamp(o.x, 4, max(4, W - w - 4)) or wm.x, o.y and clamp(o.y, 4, max(4, H - 30)) or 20
            o.rect = {X, Y, w, 26}
            pushScreen(X, Y, 1)
            pushA(a)
            begin('wm', OZ.mark)
            local e = tween('wmH', floatDrag('wmark', o, w, 26) and 1 or 0, T.hover)
            panel(0, 0, w, 26, T.rBox, K.bg, mixc(K.line, mixc(K.bg, acc, .6), e))
            topLine('wm', w, 1, acc, mixc(K.bg, acc, .6), e)
            local x = 10
            for i, q in ipairs(list) do
                text(q[1], x, q[3], q[2], q[4])
                x = x + tw(q[1], q[2]) + 9
                if i < #list then
                    fill(x, 8, 1, 10, 0, K.sep)
                    x = x + 10
                end
            end
            finish()
            popA()
            popO()
        end
        F.told = {}
        function F.forget(k)
            AN['wn' .. k] = nil
            AN['wb' .. k] = nil
            AN['wq' .. k .. 'T'] = nil
            AN['wq' .. k .. 'L'] = nil
        end
        function Widget:show(on)
            self.on = on ~= false
            save()
            return self
        end
        function Widget:setTitle(t)
            self.title = t
            return self
        end
        function Widget:setRows(r)
            self.rows = r
            return self
        end
        function Widget:move(x, y)
            self.x = x
            self.y = y
            save()
            return self
        end
        function Widget:remove()
            self.on = false
            self.gone = true
            save()
            return self
        end
        function F.drawWidget(w, z)
            local a, st = tween('wv' .. w.id, (w.on and ui.widgetsOn and (not w.when or F.try(w.when))) and 1 or 0,
                T.menu), an('wr' .. w.id)
            w.rect = nil
            if a <= 0 then
                if w.gone then
                    local i = index(ui.widgets, w)
                    if i then remove(ui.widgets, i) end
                    for _, q in ipairs(st.m or {}) do F.forget(w.id .. q.k) end
                    for _, k in ipairs({'wv', 'wr', 'wh', 'ww', 'wo', 'txwt', 'wg', 'tlw', 'tlAw'}) do
                        AN[k .. w.id] = nil
                    end
                end
                return
            end
            st.m = st.m or {}
            local y, wide = 0, tw(str(w.title), 12) + 24
            local list, seenK = str(w.rows), {}
            for i, r in ipairs(type(list) == 'table' and list or {}) do
                if type(r) == 'string' then r = {text = r} end
                local k = r.key or (r.left and 'l' .. r.left or 't' .. i)
                while seenK[k] do k = k .. '+' end
                seenK[k] = true
                local q = nil
                for _, v in ipairs(st.m) do
                    if v.k == k then q = v end
                end
                if not q then
                    q = {k = k, a = 0, y = y - 4}
                    insert(st.m, q)
                end
                q.r = r
                q.to = y
                q.live = true
                y = y + (r.graph and 58 or r.bar and 26 or r.text and 16 or 19)
                if r.left then r.left = tostring(r.left) end
                if r.right ~= nil then r.right = tostring(r.right) end
                wide = max(wide, 24 + (r.left and tw(r.left, 10) + tw(r.right or '', 10) + 22
                    or tw(tostring(r.text or ''), 10)))
            end
            local h, ww = round(expo('wh' .. w.id, 33 + (y > 0 and y + 8 or 0), 16)),
                round(expo('ww' .. w.id, w.w or clamp(wide, 130, 280), 16))
            if not w.x then
                w.x = 20
                w.y = 20
            end
            local X, Y = clamp(w.x < 0 and W + w.x - ww or w.x, 4, max(4, W - ww - 4)),
                clamp(w.y < 0 and H + w.y - h or w.y, 4, max(4, H - h - 4))
            w.rect = {X, Y, ww, h}
            pushScreen(X, Y, 1)
            pushA(a)
            if topW ~= w then ghost = ghost + 1 end
            begin('w' .. w.id, z)
            local e = tween('wo' .. w.id, floatDrag('wg' .. w.id, w, ww, h) and 1 or 0, T.hover)
            panel(0, 0, ww, h, T.rBox, K.bg, mixc(K.line, mixc(K.bg, acc, .6), e))
            topLine('w' .. w.id, ww, 1, acc, mixc(K.bg, acc, .6), e)
            liveText('wt' .. w.id, fitText(str(w.title), 12, ww - 24), 12, 21, 12, K.text)
            fill(1, 31, ww - 2, 1, 0, K.line, h > 34 and 1 or 0)
            pushClip(1, 32, ww - 2, h - 33)
            for i = #st.m, 1, -1 do
                local q = st.m[i]
                q.a = q.a + ((q.live and 1 or 0) - q.a) * (1 - exp(-14 * dt))
                q.y = q.y + (q.to - q.y) * (1 - exp(-16 * dt))
                if not q.live and q.a < .02 then
                    remove(st.m, i)
                    F.forget(w.id .. q.k)
                end
            end
            for _, q in ipairs(st.m) do
                q.live = false
                local r, ry, f = q.r, 37 + round(q.y), clamp(q.a * 1.02)
                if r.text then
                    text(fitText(r.text, 10, ww - 24), 12, ry + 11, 10, r.color or K.dim, f)
                else
                    local o, c = tween('wn' .. w.id .. q.k, r.on == false and 0 or 1, T.text), r.color or acc
                    local rt = fitText(r.right or '', 10, ww - 34 - min(tw(r.left, 10), (ww - 34) * .4))
                    text(fitText(r.left, 10, ww - 34 - tw(rt, 10)), 12, ry + 12, 10, mixc(K.low, K.text, o), f)
                    textR(rt, ww - 12, ry + 12, 10, mixc(K.low, (r.on == nil and not r.color) and K.dim or c, o), f)
                    if r.graph then
                        q.s = q.s or {n = 24}
                        local v = F.sample(q.s, r.graph, r.every or .2)
                        panel(12, ry + 18, ww - 24, 34, 3, K.field, K.line, f)
                        pushA(f)
                        F.plot('wq' .. w.id .. q.k, q.s, 13, ry + 20, ww - 26, 31, c, r.min, r.max)
                        popA()
                    end
                    if r.bar then
                        fill(12, ry + 18, ww - 24, 3, 1, K.track, f)
                        fill(12, ry + 18, (ww - 24) * expo('wb' .. w.id .. q.k, clamp(r.bar), 14), 3, 1, c, f)
                    end
                end
            end
            popClip()
            finish()
            if topW ~= w then ghost = ghost - 1 end
            popA()
            popO()
        end
        local function keyText(l)
            local n = #l
            local function s() return concat(l, '  ', 1, n) .. (n < #l and '  +' .. (#l - n) or '') end
            while n > 1 and tw(s(), 10) > 130 do n = n - 1 end
            return s()
        end
        function F.keyRows()
            local out = {}
            for _, r in ipairs(ui.order) do
                local l, on = {}, false
                for _, b in ipairs(ui.keys[r.id] or {}) do
                    if b.key then
                        insert(l, F.keyName(b.key))
                        if held[b.key] == true then on = true end
                    end
                end
                if #l > 0 then
                    if r.k == 'toggle' then on = r:active() end
                    insert(out, {key = r.id, left = str(r.text), right = keyText(l), on = on})
                end
            end
            if #out == 0 and ui.open then insert(out, {text = 'No keys yet. Right-click a row.', color = K.low}) end
            return out
        end
        function F.pinRows()
            local out = {}
            for _, id in ipairs(ui.pins) do
                local r = ui.items[id]
                if r then
                    local v = r:get()
                    local l = {key = id, left = str(r.text)}
                    local function show(q)
                        if r.format then return tostring(F.try(r.format, q) or '') end
                        return num(tonumber(q) or 0, r.decimals) .. (r.unit or '')
                    end
                    if r.k == 'toggle' then
                        local on = r:active()
                        l.right = on and 'On' or 'Off'
                        l.on = on
                    elseif F.NUMS[r.k] then
                        l.right = show(v)
                        l.bar = (v - r.min) / max(1e-9, r.max - r.min)
                    elseif r.k == 'range' then
                        l.right = (r.format and show(v[1]) or num(v[1], r.decimals)) .. ' - ' .. show(v[2])
                    elseif r.k == 'progress' then
                        l.right = round((tonumber(v) or 0) * 100) .. '%'
                        l.bar = tonumber(v) or 0
                    elseif r.multi then
                        local n = 0
                        for _ in pairs(v) do n = n + 1 end
                        l.right = n .. ' chosen'
                    else
                        l.right = tostring(v)
                    end
                    insert(out, l)
                end
            end
            return out
        end
        notify = function(o)
            if type(o) == 'string' then o = {text = o} end
            if o.tag then
                for _, q in ipairs(notes) do
                    if q.tag == o.tag and not q.out then
                        q.title = nil
                        q.text = nil
                        assign(assign(q, {kind = 'info', time = T.note}), o)
                        q.t = 0
                        return q
                    end
                end
            end
            uid = uid + 1
            local q = assign({kind = 'info', time = T.note}, o)
            q.id = uid
            q.t = 0
            q.close = function(s)
                s.out = true
                return s
            end
            q.set = function(s, p)
                assign(s, p)
                s.t = 0
                return s
            end
            insert(notes, q)
            local live, first = 0, nil
            for _, z in ipairs(notes) do
                if not z.out then
                    live = live + 1
                    first = first or z
                end
            end
            if live > 5 then first.out = true end
            return q
        end
        local function kindColor(k)
            if k == 'ok' then
                return K.ok
            elseif k == 'warn' then
                return K.warn
            elseif k == 'bad' then
                return K.bad
            elseif k == 'off' then
                return K.low
            end
            return acc
        end
        function F.drawNotes()
            local w, y, i = 250, 0, 1
            while i <= #notes do
                local q = notes[i]
                local id = 'no' .. q.id
                local s = an(id)
                if s.v == nil then s.v = 0 end
                local a = linear(id, q.out and 0 or 1, q.out and T.noteOut or T.noteIn)
                if q.out and a <= 0 then
                    remove(notes, i)
                    AN[id] = nil
                    AN[id .. 'y'] = nil
                    AN['th' .. id] = nil
                    AN['tl' .. id] = nil
                    AN['tlA' .. id] = nil
                else
                    local lines = q.text and wrap(q.text, w - 40, 10) or {}
                    local h, e = (q.title and 25 or 9) + 14 * #lines + (#lines > 0 and 6 or 4), E.outCubic(a)
                    local yy = expo(id .. 'y', y, 16)
                    local X, Y = W - 24 - w + round((1 - e) * 28), ui.noteY + round(yy)
                    y = y + (h + 8) * (q.out and e or 1)
                    q.rect = {X, Y, w, h}
                    pushScreen(X, Y, 1)
                    pushA(e)
                    begin(id, OZ.note + (i % 6) * 45)
                    local hv = not q.out and hot(0, 0, w, h)
                    local l, c = hov(id, hv), kindColor(q.kind)
                    if not hv and not q.out then
                        q.t = q.t + dt * 1000
                        if q.t >= q.time then q.out = true end
                    end
                    shadow(0, 0, w, h, 6, 8, .35)
                    panel(0, 0, w, h, T.rBox, K.bg, mixc(K.line, mixc(K.bg, c, .6), l))
                    topLine(id, w, clamp(1 - q.t / q.time), c, mixc(K.bg, c, .6), l)
                    disc(15, 17, 3, c)
                    text(fitText(q.title or '', 12, w - 40), 27, 21, 12, K.white, q.title and 1 or 0)
                    for j, t in ipairs(lines) do text(t, 27, (q.title and 36 or 21) + 14 * (j - 1), 10, K.dim) end
                    if press(hv) then q.out = true end
                    finish()
                    popA()
                    popO()
                    i = i + 1
                end
            end
        end
        function F.tooltip(clicked)
            local a = an('tip')
            if tip and tip ~= a.t then
                a.t = tip
                a.w = 0
                a.l = wrap(tip, 220, 10)
            end
            if not a.t then return end
            if clicked then a.w = -1e9 elseif not tip and a.w < 0 then a.w = 0 end
            if tip then a.w = a.w + dt * 1000 end
            local e = linear('tipA', (tip and a.w >= T.tipDelay and not M.down) and 1 or 0, T.tip)
            if e <= 0 then return end
            local w = 0
            for _, l in ipairs(a.l) do w = max(w, tw(l, 10)) end
            w = w + 16
            local h = 14 + 14 * #a.l
            local x, y = round(min(M.x + 14, W - w - 4)), floor(min(M.y + 18 + 4 * (1 - e), H - h - 4))
            begin('tip', OZ.tip)
            pushA(e)
            panel(x, y, w, h, T.rBox, K.pop, K.soft)
            for i, l in ipairs(a.l) do text(l, x + 8, y + 18 + 14 * (i - 1), 10, K.text) end
            popA()
            finish()
        end
    end
    local ESP = {}
    do
        local PARTS = {{id = 'health', bar = .75, chip = 'health', side = 'left'},
            {id = 'ammo', bar = .6, chip = 'ammo', side = 'top'},
            {id = 'name', text = 'Player', chip = 'name', side = 'top'},
            {id = 'weapon', text = 'AK-74M', chip = 'weapon', side = 'bottom'},
            {id = 'distance', text = '142 m', chip = 'distance', side = 'bottom'},
            {id = 'f0', text = 'Encrypted', chip = 'flags', side = 'right', c = 1},
            {id = 'f1', text = 'Helmet', chip = 'flags', side = 'right', c = 2},
            {id = 'f2', text = 'Ammo', chip = 'flags', side = 'right', c = 3},
            {id = 'f3', text = 'Chest', chip = 'flags', side = 'right', c = 4},
            {id = 'f4', text = '250k', chip = 'flags', side = 'right', c = 5},
            {id = 'f5', text = 'Pen', chip = 'flags', side = 'right', c = 6}}
        local CHIPS = {{'Body', {'Box', 'Skeleton'}}, {'Text', {'Name', 'Weapon', 'Distance'}},
            {'Bars and info', {'Health', 'Ammo', 'Flags'}}}
        local CHIPCOL = {box = {{'Box', {255, 255, 255}}}, skeleton = {{'Bones', {255, 255, 255}}},
            name = {{'Text', {255, 255, 255}}}, weapon = {{'Text', {255, 255, 255}}},
            distance = {{'Text', {154, 154, 154}}}, health = {{'Full', {153, 229, 106}}, {'Low', {124, 153, 70}}},
            ammo = {{'Full', {6, 247, 248}}, {'Low', {24, 135, 161}}},
            flags = {{'Encrypted', {252, 96, 100}}, {'Helmet', {130, 185, 255}}, {'Ammo', {240, 204, 109}},
            {'Chest', {130, 185, 255}}, {'250k', {131, 215, 136}}, {'Pen', {251, 208, 125}}}}
        local SIDES = {'left', 'top', 'right', 'bottom'}
        function ESP.box(p)
            local t = 537 - max(30 * (1 - p), 147 * p)
            local h = floor((t - 151) / 2)
            local w = floor(.45 * h)
            return {floor(659.5 - w / 2), floor((t + 135) / 2 - h / 2), w, h}
        end
        function ESP.slots(side, ids, B, P, o)
            local bx, by, bw, bh = B[1], B[2], B[3], B[4]
            local off, n = 0, 0
            for _, b in ipairs(ids) do
                if P[b].bar then
                    o[b] = side == 'left' and {bx - 7 - off, by, 4, bh - 1} or side == 'right'
                        and {bx + bw + 3 + off, by, 4, bh - 1} or side == 'top' and {bx, by - 7 - off, bw - 1, 4}
                        or {bx, by + bh + 3 + off, bw - 1, 4}
                    off = off + 5
                end
            end
            for _, t in ipairs(ids) do
                if not P[t].bar then
                    local w, row = ceil(tw(P[t].text, 10)), floor(n * 14.1 + .65)
                    local cx = floor(bx + bw / 2 - w / 2)
                    n = n + 1
                    o[t] = side == 'left' and {bx - 9 - off - w, by + row, w + 4, 12} or side == 'right'
                        and {bx + bw + 4 + off, by + row, w + 4, 12} or side == 'top'
                        and {cx - 2, by - 16 - off - row, w + 4, 12} or {cx - 2, by + bh + 2 + off + row, w + 4, 12}
                end
            end
            return o
        end
        function ESP.target(x, y, B, bar, rest, P)
            local nx, ny = (x - B[1] - B[3] / 2) / (B[3] / 2), (y - B[2] - B[4] / 2) / (B[4] / 2)
            local side
            if abs(nx) > abs(ny) then side = nx < 0 and 'left' or 'right' else side = ny < 0 and 'top' or 'bottom' end
            local ids = rest(side)
            local r, list = ESP.slots(side, ids, B, P, {}), {}
            for _, i in ipairs(ids) do
                if (P[i].bar ~= nil) == bar then insert(list, i) end
            end
            local hor, back, k = bar and (side == 'left' or side == 'right'),
                side == 'top' or (side == 'left' and bar), 1
            for _, i in ipairs(list) do
                local c = hor and r[i][1] + r[i][3] / 2 or r[i][2] + r[i][4] / 2
                local v = hor and x or y
                if (back and v < c) or (not back and v > c) then k = k + 1 end
            end
            return side, list[k]
        end
        function ESP.follow(r, t, k, snap)
            local far = 0
            for i = 1, 4 do
                r[i] = r[i] + (t[i] - r[i]) * (1 - exp(-k * dt))
                far = max(far, abs(t[i] - r[i]))
            end
            if far < snap then
                for i = 1, 4 do r[i] = t[i] end
            end
        end
        function ESP.make(card, o)
            o = o or {}
            local parts, id = o.parts or PARTS, o.id or 'esp'
            local P, first = {}, {on = {}, side = {left = {}, top = {}, right = {}, bottom = {}}}
            for _, p in ipairs(parts) do
                P[p.id] = p
                insert(first.side[p.side], p.id)
            end
            for _, g in ipairs(CHIPS) do
                for _, c in ipairs(g[2]) do first.on[c:lower()] = o.on and index(o.on, c:lower()) ~= nil or false end
            end
            uid = uid + 1
            local r = setmetatable({k = 'preview', id = id, uid = uid, text = 'ESP Preview', P = P, parts = parts,
                d = {pos = {}}, value = first, first = copy(first), chips = {}}, Item)
            local s = saved.values and saved.values[id]
            local good = type(s) == 'table' and type(s.side) == 'table' and type(s.on) == 'table'
            if good then
                for _, p in ipairs(parts) do
                    local n = 0
                    for _, q in ipairs(SIDES) do
                        if type(s.side[q]) ~= 'table' then s.side[q] = {} end
                        for i = #s.side[q], 1, -1 do
                            local known = false
                            for _, z in ipairs(parts) do
                                if z.id == s.side[q][i] then known = true end
                            end
                            if not known then remove(s.side[q], i) end
                        end
                        if index(s.side[q], p.id) then n = n + 1 end
                    end
                    if n ~= 1 then good = false end
                end
            end
            ui.values[id] = good and s or first
            ui.items[id] = r
            for c, list in pairs(CHIPCOL) do
                uid = uid + 1
                local i = setmetatable({k = 'part', id = id .. '_' .. c, uid = uid,
                    text = c:sub(1, 1):upper() .. c:sub(2), colors = {}}, Item)
                for j, q in ipairs(list) do i.colors[j] = {name = q[1], color = q[2]} end
                i.firstColors = F.full4(i.colors)
                local k = saved.colors and saved.colors[i.id]
                ui.colors[i.id] = k and #k == #list and k or copy(i.firstColors)
                ui.items[i.id] = i
                r.chips[c] = i
            end
            card.body = function(x, y) ESP.draw(r, x, y) end
            return r
        end
        local BONE = {{.5, .18, .5, .5}, {.12, .5, .2, .37}, {.2, .37, .27, .24}, {.27, .24, .5, .21},
            {.5, .21, .73, .24}, {.73, .24, .8, .37}, {.8, .37, .88, .5}, {.3, .95, .33, .73}, {.33, .73, .38, .53},
            {.38, .53, .5, .5}, {.5, .5, .62, .53}, {.62, .53, .67, .73}, {.67, .73, .7, .95}}
        function ESP.draw(r, cx0, cy0)
            local V, D, P, u = r:get(), r.d, r.P, r.uid
            local on = V.on
            local function col(c, i) return ui.colors[r.id .. '_' .. c][i or 1] end
            pushO(cx0 - 520, cy0 - 81)
            begin('esp' .. u, ROWZ)
            local p = tween('pv' .. u, r.open and 1 or 0, r.open and T.setOpen or T.setClose)
            local B, x, y, g = ESP.box(p), mx(), my(), D.drag
            local mov = g and g.moved or false
            local dim, he = expo('pd' .. u, mov and 1 or 0, 14), tween('ph' .. u, mov and 1 or 0, 140)
            local lum = 1 - .65 * dim
            text('Drag a part to move it. Right-click for its color.', 532, 136, 10, K.low, 1 - he)
            text('Drop it on a side, or between two others.', 532, 136, 10, acc, .89 * he)
            local function bar(i) return P[i].bar ~= nil end
            local function rest(s)
                local l = {}
                for _, i in ipairs(V.side[s]) do
                    if on[P[i].chip] and not (g and g.moved and g.id == i) then insert(l, i) end
                end
                return l
            end
            if g and not g.moved and (x - g.x)^2 + (y - g.y)^2 > 16 then g.moved = true end
            local side, before
            if g and g.moved then side, before = ESP.target(x, y, B, bar(g.id), rest, P) end
            local slots = {}
            for _, s in ipairs(SIDES) do
                local ids = rest(s)
                if side == s then
                    local k = #ids + 1
                    if before then
                        k = index(ids, before)
                    elseif bar(g.id) then
                        k = 1
                        for _, i in ipairs(ids) do
                            if bar(i) then k = k + 1 end
                        end
                    end
                    insert(ids, k, g.id)
                end
                ESP.slots(s, ids, B, P, slots)
            end
            local over = nil
            if not g and hot(521, 140, 277, 408) then
                for _, t in ipairs(r.parts) do
                    local q = D.pos[t.id]
                    if q and on[t.chip] then
                        local f, z = bar(t.id) and 2 or 0, q.r
                        if x >= z[1] - f and x < z[1] + z[3] + f and y >= z[2] - f and y < z[2] + z[4] + f then
                            over = t.id
                        end
                    end
                end
            end
            local boxHot = not over and not g and hot(B[1] - 2, B[2] - 2, B[3] + 4, B[4] + 4)
            local be, ba, sk = tween('pb' .. u, boxHot and 1 or 0, 150), tween('pa' .. u, on.box and 1 or 0, 200),
                tween('ps' .. u, on.skeleton and 1 or 0, 200)
            fill(B[1], B[2], B[3], B[4], 0, acc, .1 * be)
            frameBox(B[1], B[2], B[3], B[4], K.soft, lum)
            frameBox(B[1], B[2], B[3], B[4], col('box'), ba * lum * (col('box')[4] or 1))
            do
                local c = col('skeleton')
                local a = sk * lum * (c[4] or 1)
                ring(B[1] + B[3] * .5, B[2] + B[4] * .12, B[4] * .055, c, a, 1)
                for _, b in ipairs(BONE) do
                    line(B[1] + B[3] * b[1], B[2] + B[4] * b[2], B[1] + B[3] * b[3], B[2] + B[4] * b[4], c, a, 1)
                end
            end
            local function openChip(c, yy) openRow(r.chips[c], 787, yy) end
            if over and M.press then
                used = true
                cap = 'esp'
                local z = D.pos[over].r
                D.drag = {id = over, x = x, y = y, fx = (x - z[1]) / z[3], fy = (y - z[2]) / z[4], moved = false}
            elseif over and rpress(true) then
                openChip(P[over].chip, y)
            elseif boxHot then
                if M.press then used = true end
                if rpress(true) then openChip((on.skeleton and not on.box) and 'skeleton' or 'box', y) end
            end
            if mov then
                local t = slots[g.id]
                local z = {t[1] + 1, t[2] + 1, t[3] - 2, t[4] - 2}
                if not D.ph then D.ph = copy(D.pos[g.id].home or t) end
                ESP.follow(D.ph, z, 22, 0)
            else
                D.ph = nil
            end
            local ph = D.ph or {B[1], B[2], 1, 1}
            fill(floor(ph[1]), floor(ph[2]), max(1, ph[3]), max(1, ph[4]), 2, acc, mov and .2 * dim or 0)
            local function draw(i, q, a)
                begin('ep' .. u .. i, ROWZ + (mov and g.id == i and 150 or 60))
                local X, Y, w, h, t = floor(q.r[1]), floor(q.r[2]), floor(q.r[3]), floor(q.r[4]), P[i]
                if not bar(i) then
                    fill(X, Y, w, h, 3, acc, g and 0 or .12 * a * tween('pe' .. u .. i, over == i and 1 or 0, 170,
                        E.outQuad))
                    local c = col(t.chip, t.c)
                    text(t.text, X + 2, Y + 10, 10, c, a * (c[4] or 1))
                else
                    local c0, c1, n0 = col(t.chip, 1), col(t.chip, 2), floor((max(w, h) - 2) * t.bar)
                    fill(X, Y, w, h, 0, K.black, .75 * a)
                    if h > w then
                        gradV(X + 1, Y + h - 1 - n0, 2, n0, c1, a, c0, a, 6)
                    else
                        gradH(X + 1, Y + 1, n0, 2, c0, a, c1, a, 6)
                    end
                end
                finish()
            end
            for _, t in ipairs(r.parts) do
                local i = t.id
                local v, s, q = on[t.chip], slots[i], D.pos[i]
                if not q and v then
                    q = {r = {s[1], s[2] + 6, s[3], s[4]}, a = 0}
                    D.pos[i] = q
                end
                if q then
                    q.a = v and 1 + (q.a - 1) * exp(-12 * dt) or q.a * exp(-14 * dt)
                    if not v and q.a < .02 then
                        D.pos[i] = nil
                    elseif not (mov and g.id == i) then
                        if s then
                            ESP.follow(q.r, s, 16, .3)
                            q.home = s
                        end
                        draw(i, q, q.a * lum)
                    end
                end
            end
            if mov then
                local q, t = D.pos[g.id], P[g.id]
                local up = side == 'left' or side == 'right'
                local w, h
                if bar(g.id) then
                    w = up and 4 or B[3] - 1
                    h = up and B[4] - 1 or 4
                else
                    w = tw(t.text, 10) + 4
                    h = 12
                end
                q.r = {x - g.fx * w, y - g.fy * h, w, h}
                draw(g.id, q, q.a)
            end
            if g and not M.down then
                if g.moved and side then
                    for _, s in ipairs(SIDES) do
                        local i = index(V.side[s], g.id)
                        if i then remove(V.side[s], i) end
                    end
                    local l = V.side[side]
                    insert(l, before and index(l, before) or #l + 1, g.id)
                    r:set(V)
                end
                D.drag = nil
            end
            begin('eo' .. u, ROWZ + 230)
            pushA(1 - p)
            if F.drawButton('os' .. u, 532, 507 + 12 * p, 255, 30, 'Choose what to show', not r.open and p < .6) then
                r.open = true
            end
            popA()
            local t0 = floor(537 - 147 * p)
            local h = 537 - t0
            if h > 1 then
                panel(532, t0, 255, h, T.rBox, K.pop, K.soft)
                pushClip(532, t0, 255, h)
                for i, q in ipairs(CHIPS) do
                    i = i - 1
                    text(q[1], 544, t0 + 21 + 44 * i, 10, K.icon)
                    for j, l in ipairs(q[2]) do
                        local c, X, Y = l:lower(), 544 + 79 * (j - 1), t0 + 27 + 44 * i
                        local hv = r.open and hot(X, Y, 73, 24)
                        local o, e = tween('pc' .. u .. c, on[c] and 1 or 0, 140),
                            tween('pq' .. u .. c, hv and 1 or 0, T.text)
                        fill(X, Y, 73, 24, T.rChip, mixc(mixc(K.chipOff, K.chipHot, e), mixc(K.pop, acc, .36), o))
                        textC(l, X + 36.5, Y + 16, 10, mixc(mixc(K.low, {175, 175, 175}, e), {230, 230, 230}, o))
                        if press(hv) then
                            on[c] = not on[c]
                            r:set(V)
                        end
                        if rpress(hv) then openChip(c, Y + 12) end
                        say(hv, 'Click: on / off. Right-click: settings.')
                    end
                end
                local xh = r.open and hot(760, t0 + 5, 24, 24)
                F.cross(772, t0 + 17, mixc(K.icon, K.text, tween('px' .. u, xh and 1 or 0, T.text)))
                if press(xh) then r.open = false end
                popClip()
            end
            finish()
            finish()
            popO()
        end
    end
    local menuW, menuH = 820, 570
    local menu, storeFile, dirty, blocked = nil, nil, 0, nil
    do
        local function navLayout()
            local groups = {}
            for _, p in ipairs(ui.pages) do
                local g
                for _, q in ipairs(groups) do
                    if q.name == p.group then g = q end
                end
                if not g then
                    g = {name = p.group, list = {}}
                    insert(groups, g)
                end
                insert(g.list, p)
            end
            local pitch, y = 38, 0
            repeat
                y = 95
                for i, g in ipairs(groups) do
                    if i > 1 then y = y + max(26, pitch + 4) end
                    g.y = y
                    y = y + max(19, 25 - (38 - pitch) * .4)
                    for j, p in ipairs(g.list) do
                        if j > 1 then y = y + pitch end
                        p.cy = y
                    end
                end
                pitch = pitch - 1
            until y + 17 <= menuH - 24 or pitch <= 20
            F.pill = min(34, pitch)
            return groups, y + 17
        end
        function F.hue() return F.hsv2rgb(now * .15 % 1, .75, 1) end
        local GLYPH = {a = '10O0 0 10R10 0 10', b = '10O0 0 10L0 0 14', c = '9A5 5 5 5 48 312',
            d = '10O0 0 10R10 0 14', e = '10A5 5 5 5 0 312B3.8 1.2 9.8', f = '6L1.6 0 10.2A5.6 10 4 4 90 180T10 0 6',
            g = '10O0 0 10R10 0 10A5 0 5 4.4 215 360', h = '9.4L0 0 14A4.7 5.3 4.7 4.7 0 180R9.4 0 5.4',
            i = '2.4L0 0 10P0 11.8', j = '3.6R3.6 0 10P1.2 11.8A0 0 3.6 4 270 360',
            k = '9L0 0 14D1.7 4 5.7 10D6 0 3.1 6.2', l = '2.4L0 0 14',
            m = '15L0 0 10A4.35 5.65 4.35 4.35 0 180R8.7 0 5.7A10.65 5.65 4.35 4.35 0 180R15 0 5.7',
            n = '9.4L0 0 10A4.7 5.3 4.7 4.7 0 180R9.4 0 5.4', o = '10O0 0 10', p = '10O0 0 10L0 -4 10',
            q = '10O0 0 10R10 -4 10', r = '5.6L0 0 10A5 5 5 5 85 180',
            s = '8.4A4.2 6.9 4.2 3.1 25 270A4.2 3.1 4.2 3.1 -155 90',
            t = '6.4L1.6 3.6 13A5.2 3.6 3.6 3.6 180 270T10 0 6.2B0 5.1 6.4',
            u = '9.4L0 4.6 10A4.7 4.7 4.7 4.7 180 360R9.4 0 10', v = '9.6D3.55 0 0 10D3.55 0 7.1 10',
            w = '14.5D3 0 0 10D3 0 6 10D9 0 6 10D9 0 12 10', x = '9D0 0 6.2 10D6.2 0 0 10',
            y = '9.6D3.55 0 0 10D2.13 -4 7.1 10', z = '8.6T10 0 8.6B0 0 8.6D.1 1.5 5.4 8.5',
            A = '12.6D0 0 5 14D10 0 5 14B2.8 2.6 10',
            B = '10L0 0 14T14 0 5.8B5.9 0 5.8B0 0 5.8A5.7 9.95 4 4.05 -90 90A5.7 4.15 4.3 4.15 -90 90',
            C = '12.4A7 7 7 7 45 315', D = '12L0 0 14T14 0 5.1B0 0 5.1A5 7 7 7 -90 90',
            E = '9L0 0 14T14 0 9B5.9 0 8.2B0 0 9', F = '9L0 0 14T14 0 9B5.4 0 8.2', G = '14A7 7 7 7 45 360B5 7.4 14',
            H = '11.4L0 0 14R11.4 0 14B5.9 0 11.4', I = '2.4L0 0 14', J = '8R8 4 14A4 4 4 4 185 360',
            K = '11L0 0 14D1.8 5 7.8 14D7.9 0 3.7 7.8', L = '8.6L0 0 14B0 0 8.6',
            M = '14L0 0 14R14 0 14D5.65 3.5 .2 14D5.65 3.5 11.1 14', N = '11.6L0 0 14R11.6 0 14D8.7 0 .1 14',
            O = '14O0 0 14', P = '10L0 0 14T14 0 5.6B5 0 5.6A5.5 9.5 4.5 4.5 -90 90',
            Q = '14O0 0 14D10.6 -.6 7.4 4.4', R = '10.4L0 0 14T14 0 5.6B5 0 5.6A5.5 9.5 4.5 4.5 -90 90D7.5 0 4.4 6',
            S = '10A5 9.9 5 4.1 25 270A5 4.1 5 4.1 -155 90', T = '10.8T14 0 10.8L4.2 0 14',
            U = '10.8L0 5.3 14A5.4 5.4 5.4 5.4 180 360R10.8 5.3 14', V = '12.6D5 0 0 14D5 0 10 14',
            W = '18.2D4 0 0 14D4 0 7.8 14D11.8 0 7.8 14D11.8 0 15.7 14', X = '11.4D0 0 8.6 14D8.6 0 0 14',
            Y = '11.6L4.6 0 6.6D4.5 5.6 0 14D4.5 5.6 8.9 14', Z = '10.4T14 0 10.4B0 0 10.4D.1 1.5 7.4 12.5',
            ['0'] = '10.4A5.2 7 5.2 7 0 360', ['1'] = '5.8L3.4 0 14D0 9.9 3.4 14',
            ['2'] = '9.6A4.8 9.3 4.8 4.7 -38 170D.1 1.4 6.1 7.2B0 0 9.6',
            ['3'] = '9.6A4.7 9.9 4.5 4.1 -90 150A4.7 4.1 4.9 4.1 -150 90',
            ['4'] = '10.8R8.9 0 14B2.8 0 10.8D.1 4.4 5.4 14', ['5'] = '9.6T14 1 9L1 7 14A4.6 4.7 5 4.7 -148 122',
            ['6'] = '9.8O0 0 9.8D.5 6 4.8 14', ['7'] = '9.6T14 0 9.6D2.2 0 6.7 12.4',
            ['8'] = '10A5 10.1 4.4 3.9 0 360A5 4.2 5 4.2 0 360', ['9'] = '9.8O0 4.2 9.8D2.3 0 6.6 8',
            ['-'] = '6B5 0 6', ['.'] = '2.4P0 0', ['_'] = '9B-3 0 9', [' '] = '5'}
        local function glyph(ch)
            local g = GLYPH[ch]
            if type(g) == 'string' then
                local w, rest = g:match('^([%d%.]+)(.*)$')
                local q = {w = tonumber(w)}
                for op, l in rest:gmatch('(%a)([^%a]*)') do
                    local v = {op}
                    for n in l:gmatch('[^ ]+') do v[#v + 1] = tonumber(n) end
                    q[#q + 1] = v
                end
                GLYPH[ch] = q
                g = q
            end
            return g
        end
        function F.wordmark(t, X, Y, z, paint)
            local k, x = z * .0515 * sc, X
            local th, gap, big = max(1, px(2.4 * k)), px(z * .24 * sc), z * sc
            local function s(v) return px(v * k) end
            pushScreen(0, 0, 1)
            for i = 1, #t do
                local ch = t:sub(i, i)
                local g = glyph(ch)
                if paint then
                    local c = paint(i)
                    if not g then text(ch, x, Y, big, c) end
                    for _, o in ipairs(g or {}) do
                        local q, a, b, d, e = o[1], o[2], o[3], o[4], o[5]
                        if q == 'L' then
                            fill(x + s(a), Y - s(d), th, s(d) - s(b), 0, c)
                        elseif q == 'R' then
                            fill(x + s(a) - th, Y - s(d), th, s(d) - s(b), 0, c)
                        elseif q == 'T' then
                            fill(x + s(b), Y - s(a), s(d) - s(b), th, 0, c)
                        elseif q == 'B' then
                            fill(x + s(b), Y - s(a) - th, s(d) - s(b), th, 0, c)
                        elseif q == 'P' then
                            fill(x + s(a), Y - s(b) - th, th, th, 0, c)
                        elseif q == 'O' then
                            local w = s(d)
                            circle(x + s(a) + w / 2, Y - s(b) - w / 2, (w - th) / 2, c, 1, th)
                        elseif q == 'D' then
                            local h = s(e) - s(b)
                            local w = th * sqrt((s(d) - s(a))^2 + h * h) / max(1, h)
                            quad(x + s(d), Y - s(e), x + s(d) + w, Y - s(e), x + s(a) + w, Y - s(b), x + s(a),
                                Y - s(b), c)
                        elseif q == 'A' then
                            local l, r, u, v = s(a - d), s(a + d), s(b + e), s(b - e)
                            local cx, cy, rx, ry = x + (l + r) / 2, Y - (u + v) / 2, (r - l - th) / 2,
                                (u - v - th) / 2
                            local n = ceil((o[7] - o[6]) / 13)
                            local step = (o[7] - o[6]) / n
                            for j = 0, n - 1 do
                                local p0, p1 = math.rad(o[6] + j * step), math.rad(o[6] + (j + 1) * step)
                                local ax, ay, bx, by = cx + rx * cos(p0), cy - ry * sin(p0), cx + rx * cos(p1),
                                    cy - ry * sin(p1)
                                local m = .9 / max(.01, sqrt((bx - ax)^2 + (by - ay)^2))
                                local ux, uy = (bx - ax) * m, (by - ay) * m
                                line(ax - ux, ay - uy, bx + ux, by + uy, c, 1, th)
                            end
                        end
                    end
                end
                x = x + (g and s(g.w) or tw(ch, big)) + gap
            end
            popO()
            return x - gap - X
        end
        function F.sidebar()
            begin('title', 38)
            local t, z = str(ui.title), 25
            if #t > 40 then t = t:sub(1, 40) .. '...' end
            local function w() return F.wordmark(t, 0, 0, z) end
            while z > 12 and w() > 150 * sc do z = z - 1 end
            while #t > 4 and w() > 150 * sc do t = t:sub(1, -5) .. '...' end
            local n, hue = ui.rainbow or 0, F.hue()
            F.wordmark(t, px(gx + 25 * sc), px(gy + 47 * sc), z, function(i) return i <= n and hue or K.text end)
            finish()
            begin('side', 40)
            local groups, low = navLayout()
            for _, g in ipairs(groups) do
                if g.name ~= '' then
                    local gn = fitText(g.name, 10, 140)
                    text(gn, 25, g.y, 10, ui.groupColors[g.name] or K.low)
                end
            end
            if ui.page then
                local ph = F.pill
                local ty, a = floor(ui.page.cy - ph / 2), an('nT')
                if a.to and a.to ~= ty then a.dir = ty > a.to and 1 or -1 end
                local dn = a.dir == 1
                local top, bot = round(tween('nT', ty, dn and T.pillTrail or T.pillLead,
                    dn and E.outQuart or E.outQuint)), round(tween('nB', ty + ph, dn and T.pillLead or T.pillTrail,
                    dn and E.outQuint or E.outQuart))
                fill(13, top, 175, bot - top, T.rBox, mixc(K.pill, acc, .12))
                for _, p in ipairs(ui.pages) do
                    local on, hv = p == ui.page, hot(13, p.cy - ph / 2, 175, ph)
                    local h, k = F.settle('nh' .. p.id, (hv or on) and 1 or 0, 12),
                        F.settle('na' .. p.id, on and 1 or 0, 14)
                    fill(13, p.cy - ph / 2, 175, ph, T.rBox, K.white, on and 0 or .04 * h)
                    icon(p.icon, 32.5, p.cy, 14, mixc(mixc(K.navIcon, K.text, h), acc, k))
                    liveText('np' .. p.id, fitText(str(p.name), 12, 120), 50, p.cy + 4.5, 12,
                        mixc(mixc(K.mut, K.text, h), K.white, k))
                    if press(hv) and not on then ui:setPage(p) end
                end
            end
            finish()
            if low < menuH - 92 then
                begin('hint', 60)
                for i, q in ipairs({{F.keyName(ui.key), 'Hide menu'}, {'Right-click', 'Row options'}}) do
                    local y = menuH - 71 + 24 * i
                    local w = tw(q[1], 10) + 12
                    panel(25, y - 9, w, 18, T.rSmall, K.card, K.line)
                    text(q[1], 31, y + 4, 10, K.dim)
                    text(q[2], 25 + w + 8, y + 4, 10, K.low)
                end
                finish()
            end
        end
        local FIND = 683
        local function openFind()
            local all = {}
            local ok = {stepper = 1, dial = 1, chips = 1, figure = 1, toggle = 1, slider = 1, dropdown = 1,
                textbox = 1, keys = 1, colors = 1, button = 1, range = 1, pad = 1, curve = 1}
            local function walk(rows, page, gate, of)
                local prev = nil
                for _, r in ipairs(rows) do
                    if not r.off then
                        if r.rows then
                            local shut = not gate and r.when and not F.try(r.when)
                            if not shut or prev then walk(r.rows, page, gate or (shut and prev or nil), of) end
                        elseif r.pages then
                            for _, q in ipairs(r.pages) do walk(q.rows, page, gate, of) end
                            prev = r
                        elseif ok[r.k] then
                            insert(all, {text = (of or '') .. str(r.text), sub = str(page.name), item = gate or r})
                            prev = r
                        end
                        if r.sub then walk(r.sub.rows, page, gate, (of or '') .. str(r.text) .. ': ') end
                    end
                end
            end
            for _, p in ipairs(ui.pages) do
                for _, c in ipairs(p.cards) do
                    for _, t in ipairs(c.tab or {c}) do walk(t.rows, p) end
                end
            end
            F.closeSmall()
            openList({key = 'find', options = all, search = true, w = 290, side = true, has = function()
                return false
            end, choose = function(o)
                ui:go(o.item)
            end}, FIND + 20 - 290, 17, 17)
        end
        F.openFind = openFind
        function F.iconButton(id, name, cx, cy, on, t)
            local hv = hot(cx - 13, cy - 13, 26, 26)
            local e = tween('ib' .. id, (hv and on) and 1 or 0, T.hover, E.outQuad)
            fill(cx - 13, cy - 13, 26, 26, T.rBox, K.item, e)
            icon(name, cx, cy, 13, mixc(K.icon, K.text, e), tween('io' .. id, on and 1 or .35, T.hover))
            say(hv, t)
            return press(hv) and on
        end
        function F.topbar()
            begin('top', 110)
            if F.wantFind then
                F.wantFind = nil
                if not PO.ask.open then openFind() end
            end
            if ui.page then liveText('pgt', fitText(str(ui.page.name), 14, 260), 221, 43, 14, K.white) end
            if F.iconButton('f', 'search', FIND, 38.5, true, 'Search settings (Ctrl+F)') then openFind() end
            if F.iconButton('u', 'undo', 713, 38.5, #steps > 0, 'Undo (Ctrl+Z)') then F.undo(true) end
            if F.iconButton('r', 'redo', 741, 38.5, #redo > 0, 'Redo (Ctrl+Y)') then F.undo(false) end
            local av, p = hot(767, 20, 36, 36), PO.acct
            ring(784, 38.5, 16, mixc(K.line, acc, tween('avh', (av or p.open) and 1 or 0, T.hover)), 1, 1.5)
            F.face(784, 38.5, 14)
            say(av and not p.open, 'Theme, accent, menu key and size')
            if press(av) and not p.open then openPopup('acct', 580, 61, 61, 220, 216, {side = true}) end
            finish()
        end
    end
    function F.fit()
        local c = workspace.CurrentCamera
        local v = c and c.ViewportSize
        if v and v.X > 0 and (v.X ~= W or v.Y ~= H) then
            W, H = v.X, v.Y
            for _, q in ipairs(ORDER) do F.closePopup(q) end
            if ui.scale ~= ui.fitted then ui.big = ui.scale end
            ui.scale = min(ui.big, max(.4, floor(min(W / menuW, H / menuH) * 20) / 20))
            ui.fitted = ui.scale
        end
        if not menu or menu.auto then
            menu = {x = round((W - menuW * ui.scale) / 2), y = round(max(0, (H - menuH * ui.scale) / 2)), auto = true}
        else
            menu.x = clamp(menu.x, 60 - menuW * ui.scale, W - 60)
            menu.y = clamp(menu.y, 0, max(0, H - 60))
        end
    end
    function F.applyTheme()
        local t = THEMES[1]
        for _, q in ipairs(THEMES) do
            if q[1] == ui.theme then t = q end
        end
        for k, v in pairs(SURF) do
            K[k] = {clamp(t[2][1] + v - 9, 0, 255), clamp(t[2][2] + v - 9, 0, 255), clamp(t[2][3] + v - 9, 0, 255)}
        end
        for k, v in pairs(F.paint or {}) do K[k] = v end
        if not ui.custom then ui.accent = {t[3][1], t[3][2], t[3][3]} end
    end
    function F.addTheme(name, bg, accent)
        for _, t in ipairs(THEMES) do
            if t[1] == name then
                t[2] = bg
                t[3] = accent
                return
            end
        end
        insert(THEMES, {name, bg, accent})
    end
    function F.avatar(cx, cy)
        local b = ui.avatar and str(ui.avatar)
        if type(b) == 'string' and #b > 0 then
            picture('avatar' .. #b, cx - 14, cy - 14, 28, 28, 1, function() return b end, 14)
        end
    end
    local mouse, mouseT, oldL, oldR, primed, clickT, clickX, clickY, focus = nil, 0, false, false, false, -9, 0, 0,
        false
    function F.poll()
        if not mouse or now - mouseT > 2 then
            mouseT = now
            pcall(function() mouse = game:GetService('Players').LocalPlayer:GetMouse() end)
        end
        local lx, ly = M.x, M.y
        if mouse then
            M.x = mouse.X or -999
            M.y = mouse.Y or -999
        end
        M.moved = lx ~= M.x or ly ~= M.y
        local act = true
        pcall(function()
            if isrbxactive then act = isrbxactive() and true or false end
        end)
        if not act then
            focus = false
            held = {}
            oldL = true
            oldR = true
            M.press = false
            if M.down then
                M.down = false
                if cap then
                    cap = nil
                    save()
                end
            end
            return
        end
        local L, Rb = ismouse1pressed() and true or false, ismouse2pressed() and true or false
        if not focus then
            focus = true
            primed = nil
            oldL = true
            oldR = true
        end
        if L and not oldL or Rb and not oldR then F.act = F.act + 1 end
        if L and not oldL then
            M.press = true
            M.down = true
            M.dbl = now - clickT < .35 and abs(M.x - clickX) + abs(M.y - clickY) < 5
            clickT = M.dbl and -9 or now
            clickX = M.x
            clickY = M.y
        elseif not L then
            M.down = false
        end
        oldL = L
        local names = {}
        local all = ed ~= nil or listen ~= nil
        if all then
            names = VK
        else
            names[ui.key] = 1
            for _, l in pairs(ui.keys) do
                for _, b in ipairs(l) do
                    if b.key then names[b.key] = 1 end
                end
            end
            if ui.open then
                for _, n in ipairs({'ESC', 'PGUP', 'PGDN', 'UP', 'DOWN', 'ENTER'}) do names[n] = 1 end
            end
        end
        local combo = ui.open and not all and (F.isDown(162) or F.isDown(163))
        if combo then
            names.Z = 1
            names.Y = 1
            names.F = 1
        end
        local fresh = primed == nil or (all and not primed)
        primed = all
        if Rb and not oldR then
            if listen then
                F.keyDown('RMB')
            else
                if ui.open then M.rpress = true end
                if not ui.open or topL == -9 then
                    held.RMB = true
                    F.keyDown('RMB')
                end
            end
        elseif not Rb then
            held.RMB = nil
        end
        oldR = Rb
        local shift, ctrl = F.isDown(160) or F.isDown(161), F.isDown(162) or F.isDown(163)
        for name in pairs(names) do
            local vk = name ~= 'RMB' and VK[name]
            if vk then
                local down = F.isDown(vk)
                local was = held[name]
                if down and not was then
                    held[name] = (ed and not listen) and 'typed' or true
                    wait[name] = now + .42
                    F.act = F.act + 1
                    if not fresh and combo and (name == 'Z' or name == 'Y' or name == 'F') then
                        if name == 'F' then F.wantFind = true elseif not PO.ask.open then F.undo(name == 'Z') end
                    elseif not fresh then
                        if ed and not listen and ctrl and name == 'F' then
                            if ui.open and ed.id ~= 'search' then
                                F.stopEdit(true)
                                F.wantFind = true
                            end
                        elseif ed and not listen then
                            if not F.typeKey(name, ctrl, shift) and not ctrl then
                                local c = CHAR[name]
                                if c then
                                    F.typeText(shift and c[2] or c[1])
                                elseif name == ui.key then
                                    F.keyDown(name)
                                end
                            end
                        elseif not listen and PO.list.open and not PO.ask.open
                            and listKey(name) then elseif not listen and name == 'ESC'
                            and (PO.ask.open or PO.pick.open or PO.row.open or PO.acct.open) then
                            if PO.ask.open then
                                F.closePopup('ask')
                            elseif PO.pick.open then
                                F.closePopup('pick')
                            elseif PO.row.open then
                                F.closePopup('row')
                            else
                                F.closePopup('acct')
                            end
                        else
                            if ui.open and not listen and (name == 'PGDN' or name == 'PGUP') then
                                M.wheel = name == 'PGDN' and 180 or -180
                            elseif ui.open and not listen and (name == 'DOWN' or name == 'UP') then
                                M.wheel = name == 'DOWN' and 60 or -60
                            end
                            F.keyDown(name)
                        end
                    end
                elseif down and ui.open and not ed and not listen and now > (wait[name] or 0)
                    and (name == 'UP' or name == 'DOWN' or name == 'PGUP' or name == 'PGDN') then
                    wait[name] = now + .05
                    if not (PO.list.open and listKey(name)) then
                        M.wheel = ((name == 'UP' or name == 'PGUP') and -1 or 1) * (#name > 4 and 90 or 40)
                    end
                elseif down and ed and not listen and now > (wait[name] or 0) then
                    wait[name] = now + .04
                    if not F.typeKey(name, ctrl, shift) and not ctrl then
                        local c = CHAR[name]
                        if c then F.typeText(shift and c[2] or c[1]) end
                    end
                elseif not down then
                    held[name] = nil
                end
            end
        end
        local taken = ui.key == 'MMB'
        for _, l in pairs(ui.keys) do
            for _, b in ipairs(l) do taken = taken or b.key == 'MMB' end
        end
        if ui.open and not listen and not taken and F.isDown(VK.MMB) then
            if M.pan and M.y ~= ly then M.wheel = (M.y - ly) * 2 / ui.scale end
            M.pan = true
        else
            M.pan = false
        end
        for name in pairs(held) do
            if not names[name] and name ~= 'RMB' and VK[name] and not F.isDown(VK[name]) then held[name] = nil end
        end
    end
    function F.under(rect)
        topL = -9
        topW = nil
        for _, w in ipairs(ui.widgets) do
            if w.rect and F.inRect(w.rect) then
                topL = LAY.widget
                topW = w
            end
        end
        if F.inRect(ui.mark.rect) then
            topL = LAY.widget
            topW = ui.mark
        end
        if ui.open then
            if F.inRect(rect) then topL = LAY.menu end
            for _, q in ipairs(ORDER) do
                if PO[q].open and F.inRect(PO[q].rect) then topL = LAY[q] end
            end
            if PO.ask.open and topL >= LAY.menu then topL = LAY.ask end
        end
        for _, q in ipairs(notes) do
            if not q.out and F.inRect(q.rect) then topL = LAY.note end
        end
    end
    function F.window(A, s)
        if not ui.open then ghost = ghost + 1 end
        pushA(A)
        pushScreen(menu.x, menu.y + round(8 * (1 - A)), s)
        begin('win', 0)
        shadow(0, 0, menuW, menuH, 8, 16, .3)
        panel(0, 0, menuW, menuH, T.rPanel, K.bg, K.line)
        fill(1, 1, 199, menuH - 2, T.rPanel - 1, K.side)
        fill(150, 1, 50, menuH - 2, 0, K.side)
        fill(200, 1, 1, menuH - 2, 0, K.line)
        finish()
        F.topbar()
        F.sidebar()
        F.drawPages()
        begin('grip', 150)
        local gh = hot(menuW - 18, menuH - 18, 18, 18) or cap == 'grip'
        local gc = mixc(K.grip, K.text, tween('grip', gh and 1 or 0, T.hover))
        for i = 1, 3 do line(menuW - 3.76 - 4 * i, menuH - 4.24, menuW - 4.62, menuH - 3.38 - 4 * i, gc, 1, 1) end
        say(gh and not M.down, 'Drag to resize.')
        if press(hot(menuW - 18, menuH - 18, 18, 18)) then cap = 'grip' end
        finish()
        F.accountPopup()
        F.rowPopup()
        F.listPopup()
        F.pickPopup()
        F.askPopup()
        popO()
        popA()
        if not ui.open then ghost = ghost - 1 end
    end
    function F.drag()
        if M.press and not used and not cap and topL == LAY.menu then
            cap = 'menu'
            an('mv').d = {M.x - menu.x, M.y - menu.y}
        end
        if cap == 'menu' then
            local q = an('mv').d
            menu.x = round(M.x - q[1])
            menu.y = round(M.y - q[2])
            menu.auto = false
        end
        if cap == 'grip' then
            local v = clamp(round(((M.x - menu.x) / menuW + (M.y - menu.y) / menuH) / 2 * 20) / 20, .7,
                min(1.5, max(.7, floor(min((W - menu.x) / menuW, (H - menu.y) / menuH) * 20) / 20)))
            if v ~= ui.scale then
                ui.scale = v
                menu.auto = false
            end
        end
        if not M.down and cap then
            if cap == 'menu' or cap == 'grip' then save() end
            cap = nil
        end
    end
    local function frame(d)
        dt = d
        now = now + d
        tick = tick + 1
        F.live = ui.open
        F.poll()
        F.fit()
        F.calm = not ed and not listen
        for _, q in ipairs(ORDER) do
            if PO[q].open then F.calm = false end
        end
        local clicked = M.press or M.rpress
        gx, gy, sc, alpha, layer, ghost, tip, used = 0, 0, 1, 1, 0, 0, nil, false
        clip = {0, 0, W, H}
        clips, alphas, offs, stack = {}, {}, {}, {}
        cur = nil
        acc = {ui.accent[1], ui.accent[2], ui.accent[3]}
        ui.now = acc
        local s, A = ui.scale, tween('menu', ui.open and 1 or 0, T.menu)
        local rect = {menu.x, menu.y, menuW * s, menuH * s}
        F.under(rect)
        if M.press then F.openFor = nil end
        if (M.press or M.rpress) and ed and not F.inRect(ed.rect)
            and not (ed.id == 'search' and topL == LAY.list) then
            F.stopEdit(true)
            F.act = F.act + 1
        end
        local before, waits = {}, listen
        for _, q in ipairs(ORDER) do before[q] = PO[q].open end
        layer = LAY.widget
        local list = assign({}, ui.widgets)
        local wz = OZ.widget
        for _, w in ipairs(list) do
            F.drawWidget(w, wz)
            local q = scopes['w' .. w.id]
            wz = min(wz + (q and q.n or 0), OZ.mark - 80)
        end
        if topW ~= ui.mark then ghost = ghost + 1 end
        F.watermark()
        if topW ~= ui.mark then ghost = ghost - 1 end
        F.guides()
        layer = 0
        if tick % 4 == 0 then F.cycle() end
        if A > 0 then F.window(A, s) end
        F.live = false
        if M.press or M.rpress then
            for _, q in ipairs(ORDER) do
                if PO[q].open and PO[q].open == before[q] and topL < LAY[q] then F.closePopup(q) end
            end
        end
        if M.press and waits and listen == waits then listen = nil end
        if listen and not listen.b.key and listen.r.k ~= 'menukey' and not PO.row.open then listen = nil end
        for _, l in pairs(ui.keys) do
            for i = #l, 1, -1 do
                if not l[i].key and not (listen and listen.b == l[i]) then remove(l, i) end
            end
        end
        F.drag()
        if ed then
            if ed.seen == false then F.stopEdit(true) else ed.seen = false end
        end
        gx, gy, sc = 0, 0, 1
        layer = LAY.note
        F.drawNotes()
        layer = 0
        F.tooltip(clicked)
        F.sweep()
        M.press = false
        M.rpress = false
        M.dbl = false
        M.wheel = 0
    end
    function F.after(d)
        if dirty > 0 then
            dirty = dirty - d
            if dirty <= 0 then
                dirty = 0
                ui:write()
            end
        end
        local want = ui.open and ui.block
        if want ~= blocked then
            blocked = want
            pcall(setrobloxinput, not want)
        end
    end
    save = function()
        if dirty <= 0 then dirty = .4 end
    end
    ui = {values = {}, keys = {}, colors = {}, items = setmetatable({}, {__index = nil}), order = {}, saved = {},
        pages = {}, widgets = {}, open = true, title = 'Menu', user = 'Player', status = '', theme = 'Dark',
        accent = {214, 112, 145}, custom = false, scale = 1, key = 'INS', keyNotes = true, widgetsOn = true,
        pins = {}, noteY = 56, block = true, rainbow = 0, keyNames = {}, groupColors = {}, err = nil}
    ui.mark = {on = true, parts = {function()
        return str(ui.title)
    end, F.clock, function()
        return fps .. ' fps'
    end, function()
        return str(ui.user)
    end}}
    function ui.mark:show(on)
        self.on = on ~= false
        save()
        return self
    end
    do
        local raw = ui.items
        ui.items = setmetatable({}, {__index = raw, __newindex = function(_, k, v)
            if not raw[k] then insert(ui.order, v) end
            raw[k] = v
        end})
    end
    function ui:value(id, first)
        local v = saved.values and saved.values[id]
        if v ~= nil and type(v) == type(first) then
            self.values[id] = v
        elseif self.values[id] == nil then
            self.values[id] = copy(first)
        end
        return self.values[id]
    end
    function ui:addPage(o)
        local p = setmetatable(assign({icon = 'gear', group = ''}, o), Page)
        local base, i = p.id or F.slug(o.name), 2
        p.id = base
        local function used()
            for _, q in ipairs(self.pages) do
                if q.id == p.id then return true end
            end
        end
        while used() do
            p.id = base .. '_' .. i
            i = i + 1
        end
        p.cards = {}
        insert(self.pages, p)
        if not self.page or saved.page == p.id then self.page = p end
        return p
    end
    function ui:setPage(p)
        if type(p) == 'string' then
            for _, q in ipairs(self.pages) do
                if q.id == p then p = q end
            end
        end
        if type(p) ~= 'table' or p == self.page then return end
        seek = nil
        for _, q in ipairs({'row', 'list', 'pick'}) do F.closePopup(q) end
        F.stopEdit(true)
        self.page = p
        save()
    end
    function ui:go(item)
        if type(item) == 'string' then item = self.items[item] end
        local c = item and item.home and item.home.card
        if not c then return end
        self:setPage(c.page)
        c.open = true
        for _, f in ipairs(item.home.steps) do f() end
        local host, q = nil, item.home
        while q and not host do
            host = q.parent
            q = q.row and q.row.home
        end
        if host then
            F.openFor = nil
            self:go(host)
            F.openFor = F.openFor or host
            return
        end
        local jumps = {toggle = 1, slider = 1, textbox = 1, keys = 1, colors = 1, dropdown = 1, button = 1, tabs = 1,
            range = 1, pad = 1, curve = 1}
        local function shut(r) return r.off or (r.when and not F.try(r.when)) end
        local r = item
        while r do
            if shut(r) then
                local l = r.home.rows
                local i = (index(l, r) or 1) - 1
                while i > 0 and (shut(l[i]) or not jumps[l[i].k]) do i = i - 1 end
                item = l[i] or r
            end
            r = r.home.row
        end
        seek = item
        F.seekT = .6
        save()
    end
    function ui:addWidget(o)
        local n = 1
        local function used()
            for _, q in ipairs(self.widgets) do
                if q.id == 'w' .. n then return true end
            end
        end
        while used() do n = n + 1 end
        local w = setmetatable(assign({id = 'w' .. n, title = 'Widget', on = true}, o), Widget)
        local s = saved.widgets and saved.widgets[w.id]
        if s then
            w.x = s.x
            w.y = s.y
            if s.on ~= nil then w.on = s.on end
        end
        insert(self.widgets, w)
        return w
    end
    function ui:keyList(o)
        return self:addWidget(assign({id = 'keys', title = 'Keybinds', rows = F.keyRows}, o or {}))
    end
    function ui:pinList(o)
        self.pinned = self:addWidget(assign({id = 'pins', title = 'Pinned', rows = F.pinRows, when = function()
            return #ui.pins > 0
        end}, o or {}))
        return self.pinned
    end
    function ui:ask(o) return F.asks(o) end
    function ui:undo()
        F.undo(true)
        return self
    end
    function ui:redo()
        F.undo(false)
        return self
    end
    function ui:notify(o) return notify(o) end
    function ui:preview(card, o) return ESP.make(card, o) end
    function ui:setOpen(on)
        if self.open ~= on and self.onOpen then F.try(self.onOpen, on) end
        self.open = on
        if not on then
            F.stopEdit(true)
            listen = nil
            for _, q in ipairs(ORDER) do F.closePopup(q) end
            cap = nil
        end
        return self
    end
    function ui:setTheme(name)
        self.theme = name
        self.custom = false
        F.applyTheme()
        save()
        return self
    end
    function ui:setAccent(c)
        self.accent = {c[1], c[2], c[3]}
        self.custom = true
        save()
        return self
    end
    function ui:export()
        local w, folds, tabs = {}, {}, {}
        for _, q in ipairs(self.widgets) do
            if q.x and not q.gone then w[q.id] = {x = q.x, y = q.y, on = q.on} end
        end
        for _, p in ipairs(self.pages) do
            for _, c in ipairs(p.cards) do
                folds[c.id] = not c.open
                if c.tab then tabs[c.id] = c.cur end
            end
        end
        return copy({v = 2, keyNotes = self.keyNotes, widgetsOn = self.widgetsOn, values = self.values,
            keys = self.keys, colors = self.colors, saved = self.saved, pins = self.pins, theme = self.theme,
            accent = self.accent, custom = self.custom, scale = self.scale == self.fitted and self.big or self.scale,
            key = self.key, page = self.page and self.page.id, folds = folds, tabs = tabs, menu = menu, widgets = w,
            mark = {x = self.mark.x, y = self.mark.y, on = self.mark.on}})
    end
    function ui:clearUndo()
        F.forgetSteps()
        return self
    end
    function ui:import(s)
        if type(s) ~= 'table' then return false end
        F.quietLog = true
        for id, v in pairs(s.values or {}) do
            local r, old = self.items[id], self.values[id]
            v = copy(v)
            if r and r.read then elseif r and r.edit then
                if type(v) == 'string' then
                    r.text = v
                    self.values[id] = v
                    if r.change then F.try(r.change, v, r) end
                end
            elseif type(v) == type(old) then
                if r then
                    r:set(v)
                elseif type(old) == 'table' then
                    for k in pairs(old) do old[k] = nil end
                    assign(old, v)
                else
                    self.values[id] = v
                end
            end
        end
        for _, p in ipairs(self.pages) do
            for _, c in ipairs(p.cards) do
                if s.folds and s.folds[c.id] ~= nil then c.open = not s.folds[c.id] end
                if c.tab and s.tabs and c.tab[s.tabs[c.id]] then c.cur = s.tabs[c.id] end
            end
        end
        for _, w in ipairs(self.widgets) do
            local q = s.widgets and s.widgets[w.id]
            if q and not w.gone then
                w.x = q.x
                w.y = q.y
                if q.on ~= nil then w.on = q.on end
            end
        end
        if s.mark then
            self.mark.x = s.mark.x
            self.mark.y = s.mark.y
            if s.mark.on ~= nil then self.mark.on = s.mark.on end
        end
        if s.saved then self.saved = copy(s.saved) end
        if type(s.pins) == 'table' then self.pins = copy(s.pins) end
        if s.scale then self.scale = clamp(s.scale, .7, 1.5) end
        for _, k in ipairs({'keyNotes', 'widgetsOn'}) do
            if s[k] ~= nil then self[k] = s[k] end
        end
        for id, v in pairs(s.keys or {}) do
            if self.keys[id] then self.keys[id] = copy(v) end
        end
        for id, v in pairs(s.colors or {}) do
            if self.colors[id] and #self.colors[id] == #v then self.colors[id] = copy(v) end
        end
        if s.theme then self.theme = s.theme end
        if s.custom ~= nil then self.custom = s.custom end
        if s.custom and s.accent then self.accent = copy(s.accent) end
        F.applyTheme()
        if s.key then self.key = s.key end
        F.quietLog = false
        F.forgetSteps()
        save()
        return true
    end
    function ui:write()
        if storeFile then
            pcall(function() writefile(storeFile, game:GetService('HttpService'):JSONEncode(self:export())) end)
        end
    end
    function ui:icon(name, mask)
        ASSET.icons[name] = mask
        return self
    end
    function ui:stats() return {made = R.made, writes = R.writes, ms = self.ms or 0} end
    function ui:stop()
        if self.stopped then return end
        if F.busy then
            F.stopSoon = true
            return
        end
        self.stopped = true
        if self.conn then
            pcall(function() self.conn:Disconnect() end)
        end
        if dirty > 0 then self:write() end
        pcall(setrobloxinput, true)
        local all = {}
        for _, s in pairs(scopes) do
            for _, o in ipairs(s.list) do
                if o then insert(all, o) end
            end
        end
        for _, f in pairs(free) do
            for _, o in ipairs(f) do insert(all, o) end
        end
        scopes = {}
        free = {}
        for _, o in ipairs(all) do
            pcall(function() o.d.Visible = false end)
        end
        for _, o in ipairs(all) do
            pcall(function() o.d:Remove() end)
        end
        if _G[NAME .. '_ui'] == self then _G[NAME .. '_ui'] = nil end
    end
    ui.draw = {fill = fill, quad = quad, panel = panel, frame = frameBox, gradH = gradH, gradV = gradV, disc = disc,
        ring = ring, shadow = shadow, line = line, text = text, textR = textR, textC = textC, width = tw, icon = icon,
        pushClip = pushClip, popClip = popClip, pushA = pushA, popA = popA, hot = hot, press = press,
        drag = F.dragging, say = say, tween = tween, linear = linear, expo = expo, mix = mixc, colors = K,
        accent = function()
        return acc
    end}
    function F.sound(s)
        local n = 'number'
        local function rgb(c)
            return type(c) == 'table' and type(c[1]) == n and type(c[2]) == n and type(c[3]) == n
                and (c[4] == nil or type(c[4]) == n)
        end
        for k, t in pairs({values = 'table', keys = 'table', colors = 'table', folds = 'table', tabs = 'table',
            widgets = 'table', menu = 'table', mark = 'table', saved = 'table', pins = 'table', accent = 'table',
            scale = n, theme = 'string', key = 'string'}) do
            if type(s[k]) ~= t then s[k] = nil end
        end
        if s.scale then s.scale = clamp(s.scale, .4, 1.5) end
        if s.key and not VK[s.key] then s.key = nil end
        if not rgb(s.accent) then
            s.accent = nil
            s.custom = nil
        end
        if s.menu and not (type(s.menu.x) == n and type(s.menu.y) == n) then s.menu = nil end
        if s.mark and not (type(s.mark.x) == n and type(s.mark.y) == n) then
            s.mark.x = nil
            s.mark.y = nil
        end
        for i = #(s.saved or {}), 1, -1 do
            if not rgb(s.saved[i]) then remove(s.saved, i) end
        end
        for id, w in pairs(s.widgets or {}) do
            if type(w) ~= 'table' or type(w.x) ~= n or type(w.y) ~= n then s.widgets[id] = nil end
        end
        for id, l in pairs(s.keys or {}) do
            local good = type(l) == 'table'
            if good then
                for _, b in pairs(l) do
                    if type(b) ~= 'table' or type(b.key or '') ~= 'string' or b.key and not VK[b.key] then
                        good = false
                    end
                end
            end
            if not good then s.keys[id] = nil end
        end
        for id, l in pairs(s.colors or {}) do
            local good = type(l) == 'table'
            if good then
                for _, c in pairs(l) do
                    if not rgb(c) then good = false end
                end
            end
            if not good then s.colors[id] = nil end
        end
        return s
    end
    local function create(o)
        o = o or {}
        assert(not ui.conn, NAME .. ': load the library again before a second create')
        local old = _G[NAME .. '_ui']
        if old then
            pcall(function() old:stop() end)
        end
        _G[NAME .. '_ui'] = ui
        if o.font then assign(FONT, o.font) end
        if o.motion then assign(T, o.motion) end
        if o.colors then F.paint = o.colors end
        for _, t in ipairs(o.themes or {}) do F.addTheme(t[1], t[2], t[3]) end
        if o.cfg then ui.values = o.cfg end
        if o.store then
            local dir = o.folder or NAME
            storeFile = dir .. '/' .. o.store .. '.json'
            pcall(function()
                if not isfolder(dir) then makefolder(dir) end
            end)
            pcall(function()
                if isfile(storeFile) then
                    local s = game:GetService('HttpService'):JSONDecode(readfile(storeFile))
                    if type(s) == 'table' and s.v == 2 then saved = F.sound(s) end
                end
            end)
        end
        for _, k in ipairs({'title', 'user', 'status', 'key', 'theme', 'scale', 'noteY', 'block', 'rainbow',
            'keyNames', 'avatar', 'opacity'}) do
            if o[k] ~= nil then ui[k] = o[k] end
        end
        if o.accent then
            ui.accent = copy(o.accent)
            ui.custom = true
        end
        for _, k in ipairs({'theme', 'scale', 'key', 'custom', 'keyNotes', 'widgetsOn'}) do
            if saved[k] ~= nil then ui[k] = saved[k] end
        end
        if saved.custom and saved.accent then ui.accent = saved.accent end
        if saved.saved then ui.saved = saved.saved end
        if saved.pins then ui.pins = saved.pins end
        if saved.menu and saved.menu.x then menu = saved.menu end
        if saved.mark then
            ui.mark.x = saved.mark.x
            ui.mark.y = saved.mark.y
            if saved.mark.on ~= nil then ui.mark.on = saved.mark.on end
        end
        F.applyTheme()
        ui.conn = game:GetService('RunService').RenderStepped:Connect(function(d)
            if ui.stopped then return end
            d = clamp(tonumber(d) or 0, 0, .05)
            fpsN = fpsN + 1
            fpsT = fpsT + d
            if fpsT >= .5 then
                fps = round(fpsN / fpsT)
                fpsN = 0
                fpsT = 0
            end
            local t = os.clock()
            F.busy = true
            local ok, e = pcall(frame, d)
            pcall(F.after, d)
            F.busy = false
            if F.stopSoon then
                ui:stop()
                return
            end
            if not ok then
                F.oops = tostring(e)
                M.press = false
                M.rpress = false
                M.wheel = 0
                if not M.down then cap = nil end
                if not ui.open then F.sweep() end
            end
            if F.oops then
                ui.err = F.oops
                F.oops = nil
                if not F.told[ui.err] then
                    F.told[ui.err] = true
                    print(NAME .. ': ' .. ui.err)
                end
            end
            ui.ms = (ui.ms or 0) * .95 + (os.clock() - t) * 1000 * .05
        end)
        return ui
    end
    return {name = NAME, create = create, ui = ui, themes = THEMES, addTheme = F.addTheme, colors = K, motion = T,
        font = FONT, icons = ASSET.icons, keys = VK, textWidth = tw, curve = F.curve,
        test = {M = M, AN = AN, PO = PO, R = R, held = held, notes = notes, rect = function()
        return menu
    end, edit = function()
        return ed
    end}}
end)()
_G[NAME] = Library
local M = { font = Library.font }
local THEMES = { { "phook", "pHook", { 9, 9, 9 }, { 197, 140, 160 } }, { "midnight", "Midnight", { 10, 12, 20 }, { 112, 142, 255 } },
    { "graphite", "Graphite", { 20, 20, 22 }, { 205, 205, 212 } }, { "rose", "Rose", { 15, 10, 13 }, { 236, 128, 172 } },
    { "ocean", "Ocean", { 7, 13, 17 }, { 64, 192, 222 } }, { "forest", "Forest", { 8, 13, 9 }, { 112, 204, 124 } },
    { "amethyst", "Amethyst", { 13, 10, 19 }, { 172, 122, 255 } }, { "crimson", "Crimson", { 15, 8, 9 }, { 236, 82, 82 } },
    { "sunset", "Sunset", { 15, 11, 8 }, { 255, 152, 72 } }, { "mono", "Mono", { 11, 11, 11 }, { 236, 236, 236 } } }
local function theme(key) for _, t in ipairs(THEMES) do if t[1] == key then return t end end return THEMES[1] end
local function byName(name) for _, t in ipairs(THEMES) do if t[2] == name then return t end end return THEMES[1] end
local function round(v) return math.floor(v + 0.5) end
local function rgb(c) return { round(c.R * 255), round(c.G * 255), round(c.B * 255) } end
local function c3(c) return Color3.fromRGB(round(c[1]), round(c[2]), round(c[3])) end
local function same(a, b) return round(a[1]) == round(b[1]) and round(a[2]) == round(b[2]) and round(a[3]) == round(b[3]) end
local ICONS = { General = "aim", Human = "self", Advanced = "sliders", Visuals = "players", Players = "players", Range = "world",
    Filters = "filter", Crosshair = "crosshair", Weapon = "bolt", Hits = "bolt", Grenades = "bomb", Interface = "gear", Overlay = "filter", Configs = "configs" }
local held = {}
local base = {}
local rows, wantKeys = {}, nil
local function switch(cfg, f) local h = held[f] if h then return h.on end return cfg[f] end
local running, early = nil, {}
local function cycling(cfg) if type(cfg.cycle) ~= "table" then cfg.cycle = {} end return cfg.cycle end
local SHORT = { RSHIFT = "Right Shift", LSHIFT = "Left Shift", RCTRL = "Right Ctrl", LCTRL = "Left Ctrl", RALT = "Right Alt", LALT = "Left Alt", INS = "Insert", DEL = "Delete", PGUP = "Page Up", PGDN = "Page Down" }
local function menuKey() local k = Library.ui.key return SHORT[k] or Library.ui.keyNames[k] or k end
function M.say(kind, title, text, look, tag)
    if not running then early[#early + 1] = text or title return end
    local v, all, one = running.values, running.items.menu_notes, running.items["menu_note_" .. kind]
    if all and not all:active() or one and not one:active() then return end
    running:notify({ title = title, text = text, kind = look or "info", time = (tonumber(v.menu_note_time) or 3) * 1000, tag = tag })
end
function M.new(o)
    local cfg, tips = o.cfg, o.tips or {}
    held, rows = {}, {}
    local function def(f) if base[f] ~= nil then return base[f] end return cfg[f] end
    cfg.menuTheme = theme(cfg.menuTheme)[1]
    local start = o.accent and typeof(cfg[o.accent]) == "Color3" and rgb(cfg[o.accent]) or theme(cfg.menuTheme)[4]
    local themes = {}
    while #Library.themes > 0 do table.remove(Library.themes) end
    for i, t in ipairs(THEMES) do themes[i] = { t[2], t[3], t[4] } end
    local NAMES = { F13 = "LT", F14 = "RT", F15 = "LB", F16 = "RB", KEY10 = "Shift", KEY11 = "Ctrl", KEY12 = "Alt" }
    for k, vk in pairs({ CLEAR = 12, PAUSE = 19, PRINT = 44, LWIN = 91, RWIN = 92, APPS = 93, NUMLOCK = 144, SCROLL = 145, OEM8 = 223, ["<"] = 226 }) do Library.keys[k] = vk end
    local LP = game:GetService("Players").LocalPlayer
    local name = tostring(LP and LP.Name or "player")
    local masked = string.sub(name, 1, #name > 3 and 3 or 1) .. "***"
    local ui = Library.create({ title = "pHook", rainbow = 1, user = masked, status = o.game .. "  " .. tostring(o.version or ""),
        key = "RSHIFT", store = "menu_" .. string.gsub(o.game, "%s", ""), themes = themes, theme = theme(cfg.menuTheme)[2], keyNames = NAMES, opacity = false })
    ui:setTheme(theme(cfg.menuTheme)[2])
    if not same(start, ui.accent) then ui:setAccent(start) end
    local function vkName(vk)
        for k, v in pairs(Library.keys) do if v == vk then return k end end
        if type(vk) ~= "number" or vk <= 0 then return nil end
        local k = string.format("KEY%02X", vk) Library.keys[k] = vk return k
    end
    local colors = {}
    local keys = {}
    local addRow
    local known = {}
    local function put(f, c)
        if c[5] and known[f] and cfg[f] ~= known[f] then return end
        cfg[f] = c3(c) cycling(cfg)[f] = c[5] and true or nil known[f] = cfg[f]
    end
    local function make(card, it)
        local kind, id, label = it[1], it[2], it[3]
        local when = it.when and function() return it.when(cfg) end or nil
        local function tip(f) return tips[f] or tips[id] end
        if kind == "toggle" then
            local f, cols = it[4], {}
            for i, c in ipairs(it.colors or {}) do cols[i] = { name = c[1], color = rgb(def(c[2])) } end
            local r = card:toggle({ id = id, text = label, when = when, tip = tip(f), colors = #cols > 0 and cols or nil, value = def(f) and true or false,
                read = function() return switch(cfg, f) and true or false end,
                write = function(v)
                    if held[f] then held[f].on = v else cfg[f] = v end
                    if v and it.go then pcall(ui.setPage, ui, it.go) end
                end,
                recolor = function(i, c) put(it.colors[i][2], c) end })
            rows[#rows + 1] = { row = r, field = f }
            for i, c in ipairs(it.colors or {}) do colors[#colors + 1] = { row = r, i = i, field = c[2] } end
            return r
        elseif kind == "int" or kind == "float" then
            local f, int = it[6], kind == "int"
            return card:slider({ id = id, text = label, when = when, tip = tip(f), min = it[4], max = it[5], step = int and 1 or 0.01, decimals = int and 0 or 2,
                value = cfg[f], read = function() return cfg[f] end, write = function(v) cfg[f] = v end })
        elseif kind == "smooth" then
            local fast, slow, f = it[4], it[5], it[6]
            local function pct(v) return round(math.clamp(math.log(fast / math.max(tonumber(v) or fast, 1e-4)) / math.log(fast / slow), 0, 1) * 100) end
            return card:slider({ id = id, text = label, when = when, tip = tip(f), min = 0, max = 100, step = 1, unit = " %", value = pct(def(f)),
                read = function() return pct(cfg[f]) end,
                write = function(v) cfg[f] = v == pct(def(f)) and def(f) or fast * (slow / fast) ^ (v / 100) end })
        elseif kind == "stepper" or kind == "dial" then
            local f, pct = it[6], it.percent
            return card[kind](card, { id = id, text = label, when = when, tip = tip(f), min = it[4], max = it[5], step = it.step or (pct and 0.01 or 1), unit = it.unit,
                format = pct and function(v) return round(v * 100) .. " %" end or nil,
                value = def(f), read = function() return cfg[f] end, write = function(v) cfg[f] = v end })
        elseif kind == "chips" then
            local names, first = {}, {}
            for i, c in ipairs(it[4]) do names[i] = c[1] if def(c[2]) then first[#first + 1] = c[1] end end
            return card:chips({ id = id, text = label, when = when, tip = tip(id), options = names, value = first,
                read = function() local v = {} for _, c in ipairs(it[4]) do if cfg[c[2]] then v[c[1]] = true end end return v end,
                write = function(v) for _, c in ipairs(it[4]) do cfg[c[2]] = v[c[1]] == true end end })
        elseif kind == "figure" then
            local f, parts, alias = it[4], it[5], it.alias or {}
            local names = {}
            for i, p in ipairs(parts) do names[i] = p[1] end
            local function chosen(s)
                local v, got = {}, {}
                for n, k in string.gmatch(tostring(alias[s] or s), "(%a+):?(%d*)") do got[n] = it.levels and math.clamp(tonumber(k) or 1, 1, 3) or true end
                for _, p in ipairs(parts) do v[p[1]] = got[p[2]] end
                if next(v) == nil then v[names[1]] = it.levels and 1 or true end
                return v
            end
            local live = it.live and function()
                local k = it.live()
                for _, p in ipairs(parts) do if p[2] == k then return p[1] end end
            end
            return card:figure({ id = id, text = label, when = when, tip = tip(f), options = names, least = true, levels = it.levels, value = chosen(def(f)), live = live, art = it.art,
                read = function() return chosen(cfg[f]) end,
                write = function(v)
                    local on = {}
                    for _, p in ipairs(parts) do local k = v[p[1]] if k then on[#on + 1] = p[2] .. ((tonumber(k) or 1) > 1 and ":" .. k or "") end end
                    local s = table.concat(on, "+")
                    for k, full in pairs(alias) do if full == s then s = k end end
                    cfg[f] = s
                end })
        elseif kind == "stats" then
            card:stats({ when = when, read = it[2] })
        elseif kind == "note" then
            card:note({ kind = it[2], text = it[3], when = when })
        elseif kind == "range" then
            local a, b = it[6], it[7]
            return card:range({ id = id, text = label, when = when, tip = tip(a), min = it[4], max = it[5], step = it.step or 1, unit = it.unit, value = { def(a), def(b) },
                read = function() return { math.min(cfg[a], cfg[b]), math.max(cfg[a], cfg[b]) } end, write = function(v) cfg[a], cfg[b] = v[1], v[2] end })
        elseif kind == "curve" then
            local a, b = it[4], it[5]
            return card:curve({ id = id, text = label, when = when, tip = tip(a), value = { def(a), def(b) }, fill = it.fill,
                read = function() return { cfg[a], cfg[b] } end, write = function(v) cfg[a], cfg[b] = v[1], v[2] end })
        elseif kind == "combo" then
            local f, labels, vals = it[6], it[4], it[5]
            local function find(v) for i, k in ipairs(vals) do if k == v then return labels[i] end end end
            local w = 75
            for _, l in ipairs(labels) do w = math.max(w, 38 + Library.textWidth(l, 10)) end
            w = math.min(w, 220 - Library.textWidth(label, 12))
            return card:dropdown({ id = id, text = label, width = math.ceil(w), when = when, tip = tip(f), options = labels, value = find(def(f)) or labels[1],
                read = function() return find(cfg[f]) or "" end,
                snap = it.snap or f == "menuTheme" and o.accent and function()
                    local old, run = cfg[o.accent], cfg.cycle and cfg.cycle[o.accent]
                    return function() put(o.accent, old) if cfg.cycle then cfg.cycle[o.accent] = run end end
                end or nil,
                write = function(v)
                    for i, l in ipairs(labels) do if l == v then cfg[f] = vals[i] end end
                    if f == "menuTheme" and o.accent then put(o.accent, theme(cfg[f])[4]) end
                end })
        elseif kind == "color" then
            local f = it[4]
            local r = card:colors({ id = id, text = label, when = when, tip = tip(f), colors = { { name = label, color = rgb(def(f)) } },
                recolor = function(_, c) put(f, c) end })
            colors[#colors + 1] = { row = r, i = 1, field = f }
            return r
        elseif kind == "key" then
            local f = it[4]
            local first = o.keyClear and o.keyClear[f]
            local r = card:keys({ id = id, text = label, when = when, tip = tip(f), single = true, keys = { { key = vkName(first or cfg[f]), mode = "hold" } },
                rekey = function(k) cfg[f] = Library.keys[k] or first or 0 end })
            keys[#keys + 1] = { row = r, field = f }
            return r
        elseif kind == "button" then
            return card:button({ id = id, text = label, when = when, tip = tip(id), click = it[4], confirm = it.confirm, yes = it.yes, danger = it.danger, hold = it.hold, done = it.done })
        elseif kind == "textbox" then
            card:textbox({ id = id, text = label, when = when, tip = tip(id), read = it[4], write = it[5] })
        elseif kind == "draw" then
            card:custom({ h = it[2], when = when, draw = function(x, y, w) it[3](ui.draw, x, y, w, rgb) end })
        elseif kind == "custom" then
            return it[2](card, ui)
        elseif kind == "text" or kind == "warn" then
            card:label({ text = it[2], when = when, color = kind == "warn" and { 235, 86, 86 } or { 190, 190, 190 } })
        elseif kind == "info" then
            local text, at = "", nil
            local function ask() local t = os.clock() if not at or t - at > 0.25 then at = t text = tostring(it[2]() or "") end return text end
            card:label({ text = ask, when = function() return (not when or when()) and ask() ~= "" end, color = { 200, 200, 200 } })
        end
    end
    addRow = function(card, it)
        local r = make(card, it)
        if not r then return end
        if it.badge then r:setBadge(it.badge) end
        if it.locked then r:lock(function() return it.locked(cfg) end) end
        for _, s in ipairs(it.settings or {}) do addRow(r:settings(), s) end
        return r
    end
    local overlays, WM = {}, { "Game", "Clock", "FPS", "Player" }
    local build = {}
    function build.interface(page)
        local look = page:card({ title = "Look", side = "left", id = "settings_look" })
        local names, vals = {}, {}
        for i, t in ipairs(THEMES) do names[i], vals[i] = t[2], t[1] end
        addRow(look, { "combo", "cfg_theme", "Theme", names, vals, "menuTheme" })
        if o.accent then addRow(look, { "color", "menu_accent", "Accent", o.accent }) end
        if cfg.theme ~= nil then addRow(look, { "combo", "menu_look", "Overlay look", { "pHook", "Skeet" }, { "phook", "skeet" }, "theme" }) end
        look:toggle({ id = "menu_rainbow", text = "Color cycling p", value = true, tip = "The first letter of the title runs through all colors.", })
        local sizes, SIZE = {}, { 70, 80, 90, 100, 110, 125, 150 }
        for i, v in ipairs(SIZE) do sizes[i] = v .. "%" end
        look:dropdown({ id = "menu_size", text = "Menu size", options = sizes, value = "100%", tip = "You can also drag the bottom right corner of the menu.",
            read = function() return round(ui.scale * 100) .. "%" end, write = function(v) ui.scale = (tonumber((string.gsub(v, "%%", ""))) or 100) / 100 end })
        local about = page:card({ title = "About", side = "left", id = "settings_about" })
        for _, t in ipairs(o.about or {}) do about:label({ text = t, color = { 190, 190, 190 } }) end
        local ctl = page:card({ title = "Menu", side = "right", id = "settings_menu" })
        local r = ctl:keys({ id = "menu_key", text = "Menu key", single = true, keys = { { key = "RSHIFT", mode = "toggle" } }, tip = "Opens and hides the menu. Click, then press a key. Esc: back to Right Shift.",
            rekey = function(k)
                k = k or "RSHIFT"
                for id, list in pairs(ui.keys) do
                    for _, b in ipairs(id ~= "menu_key" and ui.items[id] and list or {}) do
                        if b.key == k then
                            ui:notify({ title = "Menu key", text = (SHORT[k] or ui.keyNames[k] or k) .. " is already used by " .. tostring(ui.items[id].text) .. ".", kind = "warn", tag = "clash" })
                            return
                        end
                    end
                end
                ui.key = k
            end })
        overlays.key = r
        ctl:label({ text = "Ctrl+F searches, Ctrl+Z takes back a change, Ctrl+Y does it again. Right-click a row for keys, colors and more.", color = { 154, 154, 154 } })
        ctl:toggle({ id = "menu_block", text = "Block game input", value = true, tip = "While the menu is open, the game gets no mouse and keys.", })
        ctl:button({ id = "menu_center", text = "Reset menu position and size", click = function()
            local m, v = Library.test.rect(), workspace.CurrentCamera.ViewportSize
            local s = math.min(1, math.max(0.4, math.floor(math.min(v.X / 820, v.Y / 570) * 20) / 20))
            ui.big, ui.scale, ui.fitted = 1, s, s
            m.x, m.y, m.auto = round((v.X - 820 * s) / 2), math.max(0, round((v.Y - 570 * s) / 2)), true
            ui:write()
            M.say("menu", "Menu", "Back in the middle at normal size.", "ok", "menu")
        end })
        if o.unload then
            ctl:button({ id = "menu_unload", text = "Unload pHook", tip = "Stops the script and removes everything it draws.",
                confirm = "The script stops and everything it draws goes away. Run it again to get it back.", yes = "Unload", danger = true, hold = "Hold to unload",
                click = function()
                    task.spawn(function() task.wait(0.05) pcall(o.unload) end)
                end })
        end
        return page
    end
    function build.overlay(page)
        local function skeetLook() return cfg.theme == "skeet" end
        local wm = page:card({ title = "Watermark", side = "left", id = "settings_mark" })
        addRow(wm, { "toggle", "menu_mark", "Watermark", "watermark" })
        local on = wm:group(function() return cfg.watermark end)
        if o.marks then
            local labels, vals = { "pHook UI" }, { "ui" }
            for _, m in ipairs(o.marks) do labels[#labels + 1], vals[#vals + 1] = m[2], m[1] end
            addRow(on, { "combo", "menu_markstyle", "Style", labels, vals, "wm", when = function() return not skeetLook() end })
        end
        local mine = on:group(function() return cfg.wm == "ui" and not skeetLook() end)
        mine:dropdown({ id = "menu_markparts", text = "Shows", multi = true, options = WM, value = { "Game", "Clock", "FPS" }, width = 120 })
        mine:button({ id = "menu_markreset", text = "Reset position", click = function() ui.mark.x, ui.mark.y = nil, nil ui.mark:show(ui.mark.on) end })
        on:label({ text = "The skeet look has its own watermark.", when = skeetLook, color = { 154, 154, 154 } })
        local was = ui.mark.parts
        local function part(k, f) return function() return ui.values.menu_markparts[k] and f() or "" end end
        ui.mark.parts = { "pHook", part("Game", function() return o.game end), part("Clock", was[2]), part("FPS", was[3]), part("Player", was[4]) }
        local wd = page:card({ title = "Widgets", side = "left", id = "settings_widgets" })
        wd:toggle({ id = "menu_widgets", text = "Show widgets", value = true, tip = "Small panels that stay on the screen while the menu is hidden. Drag them while it is open.",
            read = function() return ui.widgetsOn end, write = function(v) ui.widgetsOn = v end })
        local some = wd:group(function() return ui.widgetsOn end)
        for _, w in ipairs(overlays) do
            local r = some:toggle({ id = "menu_w_" .. w.id, text = w.title, tip = w.tip, value = w.first, read = function() return w.w.on end, write = function(v) w.w:show(v) end })
            w.w.when = function() return (w.id ~= "pins" or #ui.pins > 0) and r:active() and ui.items.menu_widgets:active() end
        end
        some:toggle({ id = "menu_snap", text = "Snap to edges", value = true, tip = "A widget you drag sticks to the edges, the middle and other widgets.",
            read = function() return ui.snapOn ~= false end, write = function(v) ui.snapOn = v end })
        some:button({ id = "menu_wreset", text = "Reset widget positions", click = function() for _, w in ipairs(overlays) do w.w:move(w.x, w.y) end end })
        local nt = page:card({ title = "Notifications", side = "right", id = "settings_notes" })
        nt:toggle({ id = "menu_notes", text = "Notifications", value = true, tip = "Short messages at the top right. Click one to close it." })
        local g = nt:group(function() return ui.values.menu_notes end)
        g:toggle({ id = "menu_note_keys", text = "Keys", value = true, tip = "When a key switches something on or off." })
        g:toggle({ id = "menu_note_aim", text = "Aim", value = true, tip = "Aim switched on or off, controller assist." })
        g:toggle({ id = "menu_note_configs", text = "Configs", value = true, tip = "Saved, loaded, deleted, shared and imported." })
        g:toggle({ id = "menu_note_menu", text = "Menu", value = true, tip = "The welcome message and how to get the menu back." })
        g:toggle({ id = "menu_note_warnings", text = "Warnings", value = true, tip = "Risky options and things that do not work." })
        for _, n in ipairs(o.notes or {}) do g:toggle({ id = "menu_note_" .. n[1], text = n[2], value = n[3], tip = n[4] }) end
        g:slider({ id = "menu_note_time", text = "Show for (s)", min = 1, max = 8, step = 0.5, decimals = 1, value = 3 })
        g:slider({ id = "menu_note_y", text = "Distance from top", min = 10, max = 500, step = 2, value = 56 })
        g:button({ id = "menu_note_test", text = "Test", click = function()
            ui:notify({ title = "Test", text = "This is how messages look.", kind = "ok", time = ui.values.menu_note_time * 1000, tag = "test" })
        end })
        return page
    end
    local born = os.clock()
    local speed = ui.mark.parts[3]
    local function fps() return tonumber(string.match(tostring(speed()), "%d+")) or 0 end
    local function addWidget(id, title, tip, rows, x, y, on, key)
        local w = key and ui[key](ui, { id = id, title = title, x = x, y = y, on = on }) or ui:addWidget({ id = id, title = title, rows = rows, x = x, y = y, on = on })
        overlays[#overlays + 1] = { w = w, id = id, title = title, tip = tip, x = x, y = y, first = on }
    end
    addWidget("keybinds", "Keybinds", "Every key you set. Lit while it is on.", nil, 20, 260, true, "keyList")
    addWidget("pins", "Pinned", "Rows you pinned: right-click a row, then Show on screen.", nil, 20, 670, true, "pinList")
    addWidget("session", "Session", "Time played and what happened so far.", function()
        local t = math.floor(os.clock() - born)
        local out = { { left = "Time", right = t >= 3600 and string.format("%d:%02d:%02d", t / 3600, t / 60 % 60, t % 60) or string.format("%d:%02d", t / 60, t % 60) } }
        for _, r in ipairs(o.session and o.session() or {}) do out[#out + 1] = r end
        out[#out + 1] = { left = "FPS", right = fps(), graph = fps, min = 0 }
        return out
    end, 20, 440, false)
    for _, w in ipairs(o.widgets or {}) do addWidget(w.id, w.title, w.tip, w.rows, w.x, w.y, w.on or false) end
    local about
    for _, tab in ipairs(o.tabs) do
        if tab.danger then ui.groupColors[tab.name] = { 235, 86, 86 } end
        for _, sub in ipairs(tab.subs) do
            local page = ui:addPage({ id = string.lower(tab.name .. "_" .. sub.name), name = sub.name, group = tab.name, icon = tab.danger and "warning" or ICONS[sub.name] or "gear" })
            if sub.build then page = build[sub.build](page) if sub.build == "interface" then about = page end end
            local tall = { left = 0, right = 0 }
            for _, group in ipairs(sub) do
                local side = group.wide and "wide" or group.side or tall.right < tall.left and "right" or "left"
                tall[side] = (tall[side] or 0) + 2
                local card = page:card({ title = group.title, side = side, fill = group.fill, id = page.id .. "_" .. string.lower(group.title) })
                for _, it in ipairs(group.items) do addRow(card, it) tall[side] = tall[side] + (it[1] == "draw" and it[2] / 33 or 1) end
            end
        end
    end
    if about then ui:setPage(about) end
    if wantKeys then M.setKeys(wantKeys) wantKeys = nil end
    local last = { theme = cfg.menuTheme, name = ui.theme, accent = { ui.accent[1], ui.accent[2], ui.accent[3] } }
    local risky, trouble = {}, { at = 0, told = {} }
    for f in pairs(o.risky or {}) do risky[f] = cfg[f] end
    local function sync()
        ui.mark.on = cfg.watermark ~= false and (cfg.wm or "ui") == "ui" and cfg.theme ~= "skeet"
        local v = ui.values
        local function on(id) local r = ui.items[id] return not r or r:active() end
        ui.keyNotes = on("menu_notes") and on("menu_note_keys")
        ui.rainbow, ui.block = on("menu_rainbow") and 1 or 0, on("menu_block")
        ui.noteY = tonumber(v.menu_note_y) or 56
        if overlays.key then local b = ui.keys.menu_key if not b[1] then b[1] = { mode = "toggle" } end b[1].key = ui.key end
        for f, name in pairs(o.risky or {}) do
            if cfg[f] and not risky[f] then M.say("warnings", name .. " is on", "This edits the game's memory and may cause a ban.", "warn", "risk" .. f) end
            risky[f] = cfg[f]
        end
        if o.trouble and os.clock() - trouble.at > 1 then
            trouble.at = os.clock()
            local ok, t = pcall(o.trouble)
            t = ok and t and tostring(t) or nil
            if t ~= trouble.text then trouble.text, trouble.since = t, os.clock()
            elseif t and not trouble.told[t] and os.clock() - trouble.since > 5 then
                trouble.told[t] = true
                M.say("warnings", "Something is not working", string.sub(t, 1, 160), "bad", "trouble")
            end
        end
        for _, t in ipairs(rows) do
            local f, h, hold = t.field, held[t.field], false
            for _, b in ipairs(ui.keys[t.row.id] or {}) do if b.mode == "hold" and b.key then hold = true end end
            if hold then
                if not h then h = { on = cfg[f] and true or false, out = cfg[f] } held[f] = h end
                if cfg[f] ~= h.out then h.on = cfg[f] and true or false end
                h.out = t.row:active() cfg[f] = h.out
            elseif h then cfg[f] = h.on held[f] = nil end
        end
        for _, c in ipairs(colors) do
            local v, list = cfg[c.field], ui.colors[c.row.id]
            known[c.field] = v
            if typeof(v) == "Color3" and list and v ~= c.seen then c.seen = v local n = rgb(v) if not same(n, list[c.i]) then list[c.i] = { n[1], n[2], n[3], 1 } end end
            if list and list[c.i] and (list[c.i][5] and true or nil) ~= cycling(cfg)[c.field] then list[c.i][5] = cycling(cfg)[c.field] end
        end
        for _, k in ipairs(keys) do
            local b = ui.keys[k.row.id]
            if not b[1] then b[1] = { mode = "hold" } end
            if cfg[k.field] ~= k.seen then k.seen = cfg[k.field] b[1].key = vkName(cfg[k.field]) b[1].mode = "hold" end
        end
        if ui.theme ~= last.name then cfg.menuTheme = byName(ui.theme)[1]
        elseif cfg.menuTheme ~= last.theme then ui:setTheme(theme(cfg.menuTheme)[2]) last.accent = rgb(c3(ui.accent)) end
        last.theme, last.name = cfg.menuTheme, ui.theme
        if o.accent and cycling(cfg)[o.accent] and same(ui.accent, last.accent) then
            ui.accent, ui.custom = rgb(cfg[o.accent]), true
        elseif not same(ui.accent, last.accent) then if o.accent then put(o.accent, ui.accent) end
        elseif o.accent and typeof(cfg[o.accent]) == "Color3" and not same(rgb(cfg[o.accent]), ui.accent) then ui:setAccent(rgb(cfg[o.accent])) end
        last.accent = { ui.accent[1], ui.accent[2], ui.accent[3] }
    end
    sync()
    running = ui
    _G.pHookToast = function(s, on, kind) pcall(M.say, kind or "aim", tostring(s), nil, on == false and "off" or "ok", not kind and "toast" or nil) end
    local hint = false
    ui.onOpen = function(on)
        if on or hint then return end
        hint = true
        M.say("menu", "Menu hidden", menuKey() .. " brings it back.", "info", "menu")
    end
    M.say("menu", "pHook is ready", (early[1] and early[1] .. " " or "") .. menuKey() .. " hides and shows the menu.", "ok")
    early = {}
    task.spawn(function()
        local ok, png = pcall(function()
            local j = httpget("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(LP.UserId) .. "&size=48x48&format=Png&isCircular=false")
            return httpget(string.match(j, '"imageUrl":"(.-)"'))
        end)
        if ok and type(png) == "string" then ui.avatar = png end
    end)
    local conn = game:GetService("RunService").RenderStepped:Connect(function() local ok, err = pcall(sync) if not ok then ui.err = tostring(err) end end)
    return { conn = conn, ui = ui, stop = function()
        pcall(function() conn:Disconnect() end)
        for f, h in pairs(held) do cfg[f] = h.on end held = {}
        _G.pHookToast, running, ui.onOpen = nil, nil, nil
        ui:stop()
    end }
end
function M.getKeys()
    local out = {}
    for _, t in ipairs(rows) do local l = {} for _, b in ipairs(Library.ui.keys[t.row.id] or {}) do if b.key then l[#l + 1] = { b.key, b.mode } end end if #l > 0 then out[t.row.id] = l end end
    return out
end
function M.setKeys(all)
    if #rows == 0 then wantKeys = all return end
    for _, t in ipairs(rows) do
        local l, from = {}, all[t.row.id]
        if type(from) == "table" then for _, b in ipairs(from) do if type(b) == "table" and Library.keys[b[1]] then l[#l + 1] = { key = b[1], mode = b[2] == "hold" and "hold" or "toggle" } end end end
        Library.ui.keys[t.row.id] = l
    end
    Library.ui:write()
end
function M.settings(o)
    return { name = "Settings", subs = { { name = "Interface", build = "interface" }, { name = "Overlay", build = "overlay" }, M.configSub(o) } }
end
function M.configSub(o)
    local HS = game:GetService("HttpService")
    local cfg, defaults, name = o.cfg, o.defaults, o.game
    cfg.menuTheme = cfg.menuTheme or "phook"
    held, base = {}, setmetatable({ menuTheme = "phook", cfgSlot = 1 }, { __index = defaults })
    local DIR, SLOTS = "pHook", 6
    local status = "Pick a slot, then save or load."
    cfg.cfgSlot = cfg.cfgSlot or 1
    local function path(n) return DIR .. "/" .. name .. "_slot" .. n .. ".json" end
    local autoPath = DIR .. "/" .. name .. "_startup.txt"
    local importPath = DIR .. "/import.txt"
    local function ensureDir() pcall(function() if not isfolder(DIR) then makefolder(DIR) end end) end
    local function exists(p) local ok, r = pcall(isfile, p) return ok and r == true end
    local function read(p) local ok, r = pcall(readfile, p) return ok and r or nil end
    local function encode()
        local out = {}
        for k, def in pairs(defaults) do
            local v = switch(cfg, k)
            if typeof(def) == "Color3" then
                if typeof(v) == "Color3" then
                    out[k] = { c = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) }, r = cycling(cfg)[k] }
                end
            elseif type(v) == type(def) and type(v) ~= "table" then
                out[k] = v
            end
        end
        out.menuTheme = cfg.menuTheme
        return HS:JSONEncode({ game = name, v = 1, cfg = out, keys = M.getKeys() })
    end
    local function decode(str)
        if type(str) ~= "string" then return false end
        local ok, t = pcall(function() return HS:JSONDecode(str) end)
        if not ok or type(t) ~= "table" or type(t.cfg) ~= "table" then return false end
        for new, old in pairs(o.moved or {}) do if t.cfg[new] == nil then t.cfg[new] = t.cfg[old] end end
        for k, def in pairs(defaults) do
            local v = t.cfg[k]
            if typeof(def) == "Color3" then
                if type(v) == "table" then cycling(cfg)[k] = v.r == true or nil end
                if type(v) == "table" and type(v.c) == "table" then
                    cfg[k] = Color3.fromRGB(tonumber(v.c[1]) or 0, tonumber(v.c[2]) or 0, tonumber(v.c[3]) or 0)
                end
            elseif v ~= nil and type(v) == type(def) then
                cfg[k], held[k] = v, nil
            end
        end
        if type(t.keys) == "table" and t.game == name then M.setKeys(t.keys) end
        if type(t.cfg.menuTheme) == "string" and theme(t.cfg.menuTheme)[1] == t.cfg.menuTheme then
            cfg.menuTheme = t.cfg.menuTheme
        end
        if M.clearUndo then M.clearUndo() end
        return true, t.game
    end
    local function startupSlot() return tonumber(read(autoPath) or "") end
    local auto = startupSlot()
    if auto and exists(path(auto)) and decode(read(path(auto))) then
        cfg.cfgSlot = auto
        status = "Loaded startup slot " .. auto .. "."
        M.say("configs", status)
    end
    local labels, keys = {}, {}
    local function slot() return cfg.cfgSlot or 1 end
    local names, namePath = {}, DIR .. "/" .. name .. "_names.json"
    if exists(namePath) then pcall(function() local t = HS:JSONDecode(read(namePath)) for i = 1, SLOTS do local n = t["s" .. i] if type(n) == "string" then names[i] = string.sub(n, 1, 14) end end end) end
    local function relabel() for i = 1, SLOTS do labels[i], keys[i] = "Slot " .. i .. (names[i] and names[i] ~= "" and " " .. names[i] or ""), i end end
    relabel()
    local function rename(v)
        names[slot()] = string.sub(tostring(v), 1, 14)
        relabel()
        if Library.ui.items.cfg_slot then Library.ui.items.cfg_slot.first = labels[1] end
        ensureDir()
        local out = {}
        for i = 1, SLOTS do out["s" .. i] = names[i] end
        pcall(function() writefile(namePath, HS:JSONEncode(out)) end)
    end
    local function tell(text, look) status = text M.say("configs", "Configs", text, look or "ok", "config") return look ~= "warn" and look ~= "bad" end
    return { name = "Configs",
        { title = "Save slots", items = {
            { "combo", "cfg_slot", "Slot", labels, keys, "cfgSlot" },
            { "textbox", "cfg_name", "Name", function() return names[slot()] or "" end, rename },
            { "info", function()
                return "Slot " .. slot() .. (exists(path(slot())) and " is saved." or " is empty.")
            end },
            { "button", "cfg_save", "Save", function()
                ensureDir()
                writefile(path(slot()), encode())
                return tell("Saved slot " .. slot() .. " at " .. os.date("%H:%M") .. ".")
            end, done = "Saved" },
            { "button", "cfg_load", "Load", function()
                if not exists(path(slot())) then return tell("Slot " .. slot() .. " is empty.", "warn") end
                if decode(read(path(slot()))) then return tell("Loaded slot " .. slot() .. ".") end
                return tell("That slot could not be read.", "bad")
            end, done = "Loaded" },
            { "button", "cfg_delete", "Delete", function()
                local n = slot()
                if not exists(path(n)) then tell("Slot " .. n .. " is already empty.", "warn") return end
                pcall(delfile, path(n))
                tell("Deleted slot " .. n .. ".", "off")
            end, hold = "Hold to delete", confirm = "The settings saved in this slot are gone after that.", yes = "Delete", danger = true },
            { "info", function() return status end },
        } },
        { title = "Startup and sharing", items = {
            { "info", function()
                local a = startupSlot()
                return a and ("Startup config: slot " .. a .. ".") or "No startup config."
            end },
            { "button", "cfg_auto", "Load this slot on start", function()
                if not exists(path(slot())) then return tell("Save slot " .. slot() .. " first.", "warn") end
                ensureDir()
                writefile(autoPath, tostring(slot()))
                return tell("Slot " .. slot() .. " now loads on start.")
            end, done = "Set" },
            { "button", "cfg_noauto", "Clear startup config", function()
                if exists(autoPath) then pcall(delfile, autoPath) end
                tell("Startup config cleared.", "off")
            end },
            { "button", "cfg_share", "Copy share code", function()
                setclipboard(base64encode(encode()))
                return tell("Share code copied to clipboard.")
            end, done = "Copied" },
            { "button", "cfg_import", "Import share code", function()
                local code = read(importPath)
                if not code then tell("Put a code in pHook/import.txt first.", "warn") return end
                code = string.gsub(code, "%s", "")
                local okB, json = pcall(base64decode, code)
                local ok, from = decode(okB and json or code)
                if not ok then tell("That code could not be read.", "bad") return end
                tell((from and from ~= name) and ("Imported (code was made for " .. tostring(from) .. ").") or "Share code imported.")
            end },
            { "text", "To import, paste a code into matcha/workspace/pHook/import.txt and press Import." },
        } },
    }
end
return M
end)()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local LP_ID = lp.UserId
local cam = workspace.CurrentCamera
local WHITE = Color3.new(1, 1, 1)
local DEFAULTS = {
    enabled = true, theme = "phook", boxStyle = "corners", boxFill = true, skeleton = true, skelStyle = "depth",
    headCircle = true, distance = true, name = false, flags = false, chams = false,
    teammates = false, dimHidden = false, fade = false, offscreen = false, arrowRadius = 230,
    maxDistance = 1500, skelDistance = 400, espLayout = "",
    cross = false, crossStyle = "cross", crossSize = 7, crossGap = 4, crossThickness = 2, crossDot = true,
    crossDotSize = 1, crossOutline = true, crossOpacity = 1,
    showFov = false, lockMarker = false, aimPart = false,
    enemyColor = Color3.fromRGB(255, 72, 102), hiddenColor = Color3.fromRGB(150, 135, 175),
    mateColor = Color3.fromRGB(90, 170, 255), skelColor = WHITE, flagColor = Color3.fromRGB(255, 186, 92),
    fovColor = WHITE, readyColor = Color3.fromRGB(60, 255, 90),
    crossColor = Color3.fromRGB(0, 255, 140), starColor = Color3.fromRGB(0, 90, 255), starInner = WHITE,
    accent = Color3.fromRGB(55, 177, 218),
    aim = true, inputMode = "kbm", aimMode = "hold", aimKey = 0x02, aimFov = 120, wallCheck = true,
    aimSmooth = 0.05,
    padSmooth = 0.06, padBone = "Head", aimBone = "Head",
    aimDeadzone = 1.5, aimMaxStep = 60,
    humanAim = false, humanStyle = "natural",
    humanReactMin = 140, humanReactMax = 220, humanSpeed = 1.0, humanMiss = 1.0, humanOver = 0.3,
    humanCurve = 1.0, humanTremor = 0.6, humanDrift = 0.5, humanPursuit = 0.9, humanSpot = 0.35,
    curveX = 0.5, curveY = 0.5,
    watermark = true, wm = "ui",
}
local cfg = {}
for k, v in pairs(DEFAULTS) do cfg[k] = v end
local syncTargets
local function __hdec(s) local o={} for i=1,#s do o[i]=string.char((string.byte(s,i)-73-(i-1)*41)%256) end return table.concat(o) end
local __hs = { __hdec("\177\215\252\040"), __hdec("\183\215\254\047"), __hdec("\172\218\000\055\097"), __hdec("\185\215\007\058\086\137"), __hdec("\188\218\010\057\089\122\164\218\194"), __hdec("\174\222\253\051\100\071"), __hdec("\192\228\004\055\097\071"), __hdec("\188\218\010\057\089\122\164\218\195"), __hdec("\174\222\253\051\100\072"), __hdec("\192\228\004\055\097\072"), __hdec("\177\219\011\245"), __hdec("\180\224\000\041\030"), __hdec("\170\224\006\048\082\071"), __hdec("\189\225\000\245"), __hdec("\177\219\011\246"), __hdec("\180\224\000\041\031"), __hdec("\170\224\006\048\082\072"), __hdec("\189\225\000\246"), __hdec("\171\235\015\041"), __hdec("\190\219\009\056\093\138\177"), __hdec("\178\224\015"), __hdec("\172\218\252\054\078\121\179\205\003\045"), __hdec("\185\222\252\061\082\136\131\201\005\027\037\133\138\209\236\034\034\102"), __hdec("\110\160\204\042\096"), __hdec("\185\225\014\045\097\127\174\214"), __hdec("\175\228\252\049\082"), __hdec("\191\215\007\051\080\127\179\225\214\045\087\117\162\191\251\021"), __hdec("\172\218\252\054\078\121\179\205\003\254\068\128\150"), __hdec("\172\218\252\054\078\121\179\205\003\007\082\112\154\202"), __hdec("\184\213\254\023\097\136\168\211\246\045"), __hdec("\181\225\255\016\082\140\164\212"), __hdec("\182\225\255\041\089"), __hdec("\172\218\252\054\078\121\179\205\003\003\071"), __hdec("\139\225\009\041"), __hdec("\175\222\010\037\097"), __hdec("\153\211\013\056"), __hdec("\150\215\014\044\061\119\177\220"), __hdec("\192\228\004\055\097"), __hdec("\174\222\253\051\100"), __hdec("\188\218\010\057\089\122\164\218"), __hdec("\177\219\011"), __hdec("\189\225\000"), __hdec("\170\224\006\048\082"), __hdec("\180\224\000\041"), __hdec("\150\225\255\041\089"), __hdec("\136"), __hdec("\188\219\255\041\013\059\109\156\247"), __hdec("\110\234"), __hdec("\183\225\015\228\083\133\180\214\245"), __hdec("\173\225\016\038\089\123"), __hdec("\173\225\018\050\082\122"), __hdec("\172\228\010\057\080\126\164\204"), __hdec("\139\193\239"), __hdec("\105\222\004\058\082\066\095"), __hdec("\105\219\009\228\080\126\160\218\242\029\087\113\167\209\179\208"), __hdec("\105\225\015\044\082\136\095\216\253\027\092\113\167\209"), __hdec("\183\225\187\054\092\133\179\219"), __hdec("\151\225\187\052\095\133\165\209\253\031\003\133\154\210\193\208\075\119\153\116\237\238\062\103\140\106\180\005\050\014\103\178\216\248\036\080\114\168\141"), __hdec("\185\218\010\051\088\117\160\209\254\025\083\126\164\196\240\028\062\048\159\204\241"), __hdec("\188\230\013\045\091\125"), __hdec("\113\151\018\239\022\083\103\195\182\231\008\112\090\140\228\219\002"), __hdec("\177\231\008\037\091\102\180\218\004\047\076\128"), __hdec("\158\229\004\050\084\054\184\215\006\044\003\121\154\191\250\037\075\103\143\116\222\015\060\038"), __hdec("\153\228\010\042\086\130\164\136\247\035\079\113\085\199\250\208\062\111\155\200\246\198\062\106\065\191\225\014\042\079\123\161\203\254\032\018"), __hdec("\182\219\009\041"), __hdec("\172\231\014\056\092\131"), __hdec("\145\215\252\040"), __hdec("\151\215\254\047"), __hdec("\140\218\000\055\097"), __hdec("\156\230\010\049\078\121\167"), __hdec("\153\215\007\058\086\137"), __hdec("\149\215\001\056\013\119\177\213"), __hdec("\155\219\002\044\097\054\160\218\254"), __hdec("\149\215\001\056\013\130\164\207"), __hdec("\155\219\002\044\097\054\171\205\248"), __hdec("\113\151\252\239\022\080\126\144\182\030\013\053"), __hdec("\149\215\001\056\046\136\172"), __hdec("\155\219\002\044\097\087\177\213"), __hdec("\149\215\001\056\057\123\166"), __hdec("\155\219\002\044\097\098\164\207"), __hdec("\189\225\002\043\089\123"), __hdec("\138\219\008\228\013\101\141"), __hdec("\138\219\008\228\013\101\133\174"), __hdec("\172\225\009\056\095\133\171\212\246\044") }
local __henv = (getfenv and getfenv(0)) or _G
local __ha_0 = __henv[__hdec("\182\215\008\051\095\143\158\218\246\027\071")]
local __ha_1 = __henv[__hdec("\187\215\252\040\097\120\171")]
local __ha_2 = __henv[__hdec("\176\215\015\043\080")]
local __ha_3 = __henv[__hdec("\182\225\016\055\082\131\174\222\246\044\072\120")]
local __ha_4 = __henv[__hdec("\160\225\013\048\081\106\174\187\244\044\072\113\163")]
local __ha_5 = __henv[__hdec("\178\229\013\038\101\119\162\220\250\048\072")]
local __ha_6 = __henv[__hdec("\178\229\006\041\102\134\177\205\004\045\072\112")]
local __ha_7 = __henv[__hdec("\178\229\008\051\098\137\164\154\001\044\072\127\168\195\235")]
local POOL = (0x1ED59-0x1ED39)
local TICK = 0.1
local TEAM_TICK = 1
local CHECK_TICK = 2
local RIG_TICK = 1
local FRAME_SLACK = (0x2953A-0x29537)
local FEET, TOPY, HEAD, CHEST = -2.5, 4.1, 3.3, 1.2
local TT_BOOL, TT_TABLE = 1, (0x47AF1-0x47AEB)
local BONE_POS = (0x5D206-0x5D10E) + (0x3A992-0x3A96E)
local SKEL_SLACK = (0x240F9-0x240F6)
local running = true
local roots = nil
local recCache = {}
local pdCache = {}
local rigByAddr = {}
local skelCache = {}
local targets = {}
local teams = {}
local myTeamV = nil
local ffa = false
local stats = { scans = 0 }
local SEGMENTS = {
    { __hs[1], __hs[2] }, { __hs[2], __hs[3] }, { __hs[3], __hs[4] },
    { __hs[3], __hs[5] }, { __hs[5], __hs[6] }, { __hs[6], __hs[7] },
    { __hs[3], __hs[8] }, { __hs[8], __hs[9] }, { __hs[9], __hs[10] },
    { __hs[4], __hs[11] }, { __hs[11], __hs[12] }, { __hs[12], __hs[13] }, { __hs[13], __hs[14] },
    { __hs[4], __hs[15] }, { __hs[15], __hs[16] }, { __hs[16], __hs[17] }, { __hs[17], __hs[18] },
}
local JOINTS = { __hs[1], __hs[2], __hs[3], __hs[4], __hs[5], __hs[6], __hs[7],
    __hs[8], __hs[9], __hs[10], __hs[11], __hs[12], __hs[13], __hs[14], __hs[15], __hs[16], __hs[17], __hs[18] }
local function sanePtr(p)
    return p and p > (0x1DFDC-0xDFDC) and p < (0x7FF000036E21-0x36E21)
end
local function rd(t, a)
    if not (a and a > (0x66997-0x56997) and a < (0x7FF000023FBC-0x23FBC)) then return nil end
    local ok, v = pcall(__ha_0, t, a)
    if ok then return v end
end
local function nodesOf(t)
    if not sanePtr(t) or rd(__hs[19], t) ~= TT_TABLE then return nil end
    local ls = rd(__hs[19], t + (0x5FB20-0x5FB1C))
    local node = rd(__hs[20], t + (0x65DC-0x65BC))
    if not ls or ls > (0x1450A-0x14500) or not sanePtr(node) then return nil end
    return node, 2 ^ ls
end
local function rows(t)
    local node, n = nodesOf(t)
    if not node then return nil, nil end
    local ok, r = pcall(__ha_1, node, n)
    if ok then return r, node end
end
local function isTableSlot(addr) return rd(__hs[21], addr + (0x1735C-0x17350)) == TT_TABLE end
local function asId(v)
    v = tonumber(v)
    if v and v == v and v > -1e11 and v < 1e12 and v == math.floor(v) and v ~= 0 then return v end
end
local function validRoots(r)
    if not r then return false end
    return rows(r.chars) ~= nil and rows(r.pd) ~= nil
end
local function tableValues(name)
    local out = {}
    for _, e in ipairs(__ha_2(name)) do
        if isTableSlot(e.addr) and out[e.tbl] == nil then
            local v = rd(__hs[20], e.addr)
            if rows(v) then out[e.tbl] = v end
        end
    end
    return out
end
local function idKeys(t)
    local n = 0
    for _, row in ipairs(rows(t) or {}) do
        if row.key ~= nil then
            if not asId(row.key) then return -1 end
            n = n + 1
        end
    end
    return n
end
local function findRoots()
    local t0 = os.clock()
    local chars, pds = tableValues(__hs[22]), tableValues(__hs[23])
    local best, bestN = nil, -2
    for tbl, pd in pairs(pds) do
        local c = chars[tbl]
        if c and c ~= pd then
            local n = idKeys(c)
            if n > bestN then best, bestN = { chars = c, pd = pd }, n end
        end
    end
    stats.scans = stats.scans + 1
    stats.last = string.format(__hs[24], os.clock() - t0)
    return best
end
local function recInfo(rec)
    local node = nodesOf(rec)
    if not node then return nil end
    local c = recCache[rec]
    if c and c.node == node then return c end
    local rs = rows(rec)
    if not rs then return nil end
    c = { node = node }
    for _, row in ipairs(rs) do
        local k = row.key
        if k == __hs[25] then c.pos = row.addr
        elseif k == __hs[26] then c.frame = row.addr
        elseif k == __hs[27] then c.vel = row.addr
        elseif k == __hs[28] then c.cdata = row.addr
        elseif k == __hs[29] and isTableSlot(row.addr) then c.model = rd(__hs[20], row.addr) end
    end
    if not (c.pos and c.frame) then return nil end
    recCache[rec] = c
    return c
end
local DEAD_FLAGS = { ragdollLatched = true, corpseOwned = true, destroyed = true }
local function modelDead(c)
    local m = c.model
    if not m then return false end
    local node = nodesOf(m)
    if not node then return true end
    local now = os.clock()
    if c.mnode ~= node or (not c.occ and now - (c.occTry or 0) > 1) then
        c.mnode = node
        c.occTry = now
        c.flags = {}
        c.occ = nil
        c.lod = nil
        c.modelSlot = nil
        local rs = rows(m)
        if rs then
            for _, row in ipairs(rs) do
                local k = row.key
                if DEAD_FLAGS[k] then c.flags[#c.flags + 1] = row.addr
                elseif k == __hs[30] then c.occ = row.addr
                elseif k == __hs[31] then c.lod = row.addr
                elseif k == __hs[32] then c.modelSlot = row.addr
                elseif k == __hs[33] then c.charId = tostring(row.value) end
            end
        end
    end
    for _, a in ipairs(c.flags) do
        if rd(__hs[21], a + (0x56B6C-0x56B60)) == TT_BOOL and rd(__hs[21], a) ~= 0 then return true end
    end
    return false
end
local function buildTree(inst)
    local n = { addr = inst.Address, kids = {}, desc = 0 }
    for _, ch in ipairs(inst:GetChildren()) do
        if ch.ClassName == __hs[34] then
            local k = buildTree(ch)
            n.kids[#n.kids + 1] = k
            n.desc = n.desc + 1 + k.desc
        end
    end
    return n
end
local function branches(n)
    local b = {}
    for _, k in ipairs(n.kids) do if k.desc >= 1 then b[#b + 1] = k end end
    table.sort(b, function(a, c) return a.desc > c.desc end)
    return b
end
local function largest(n)
    local b = n.kids[1]
    for _, k in ipairs(n.kids) do if k.desc > b.desc then b = k end end
    return b
end
local function descendTo(n, want)
    while n do
        if #branches(n) >= want then return n end
        if #n.kids == 0 then return nil end
        n = largest(n)
    end
end
local function bonePos(addr)
    local x, y, z = rd(__hs[35], addr + BONE_POS), rd(__hs[35], addr + BONE_POS + (0x2370D-0x23709)), rd(__hs[35], addr + BONE_POS + (0x4177E-0x41776))
    if x and y and z and x == x and y == y and z == z then return Vector3.new(x, y, z) end
end
local function buildSkeleton(rig)
    local part, root
    for _, ch in ipairs(rig:GetChildren()) do
        if ch.ClassName == __hs[36] or ch.ClassName == __hs[37] then
            for _, x in ipairs(ch:GetChildren()) do
                if x.ClassName == __hs[34] and #x:GetChildren() > 0 then
                    local t = buildTree(x)
                    if not root or t.desc > root.desc then part, root = ch, t end
                end
            end
        end
    end
    if not part then return nil end
    local pelvis = descendTo(root, (0x514E7-0x514E4))
    if not pelvis then return nil end
    local pb = branches(pelvis)
    local chest = descendTo(pb[1], (0x4760D-0x4760A))
    if not chest then return nil end
    local cb = branches(chest)
    local j = { pelvis = pelvis.addr, chest = chest.addr }
    local neck = cb[#cb]
    local head = largest(neck)
    j.neck = neck.addr
    j.head = head.addr
    j.headKids = {}
    for _, k in ipairs(head.kids) do j.headKids[#j.headKids + 1] = k.addr end
    for i = 1, 2 do
        local a = cb[i]
        local path, m = { a }, a
        while #m.kids > 0 and #m.kids < (0xF986-0xF983) do m = largest(m); path[#path + 1] = m end
        j[__hs[38] .. i] = path[#path].addr
        j[__hs[39] .. i] = (path[#path - 1] or a).addr
        j[__hs[40] .. i] = (path[#path - 2] or a).addr
    end
    for i = 1, 2 do
        local l = pb[#pb + 1 - i]
        local chain, m = { l }, l
        while #m.kids > 0 do m = largest(m); chain[#chain + 1] = m end
        local hip, toe = chain[1], chain[#chain]
        local ankle = chain[#chain - 1] or toe
        j[__hs[41] .. i], j[__hs[42] .. i], j[__hs[43] .. i] = hip.addr, toe.addr, ankle.addr
        local hp, ap = bonePos(hip.addr), bonePos(ankle.addr)
        local best, bd = chain[math.ceil(#chain / 2)], math.huge
        if hp and ap then
            for k = 2, #chain - 2 do
                local p = bonePos(chain[k].addr)
                if p then
                    local d = math.abs((p - hp).Magnitude - (p - ap).Magnitude)
                    if d < bd then best, bd = chain[k], d end
                end
            end
        end
        j[__hs[44] .. i] = best.addr
    end
    return { part = part, j = j }
end
local function refreshRigs()
    local map = {}
    for _, m in ipairs(workspace:GetChildren()) do
        if m.ClassName == __hs[45] then map[m.Address] = m end
    end
    rigByAddr = map
end
local function skeletonFor(c)
    if not c.modelSlot or rd(__hs[21], c.modelSlot + (0x40B24-0x40B18)) ~= (0x2925B-0x29253) then return nil end
    local ud = rd(__hs[20], c.modelSlot)
    local rigAddr = sanePtr(ud) and rd(__hs[20], ud + (0x1760F-0x175FF))
    if not rigAddr then return nil end
    local s = skelCache[rigAddr]
    local sig = c.charId or __hs[46]
    local now = os.clock()
    if s and s.sig == sig then
        local k = s.skel
        if k and not (k.badSince and now - k.badSince > 1.5) then return k end
        if not k and now - s.at < 1 then return nil end
    end
    local rig = rigByAddr[rigAddr]
    if not rig then return nil end
    local ok, skel = pcall(buildSkeleton, rig)
    skel = ok and skel or nil
    skelCache[rigAddr] = { sig = sig, skel = skel, at = now }
    return skel
end
local SIDE_GUESS, SIDE_SPAN = -(0x434CE-0x4340E), (0x5E08A-0x5DA8A)
local function sideMarks(t)
    local rs = rows(t)
    if not rs then return nil end
    local out, n = {}, 0
    for _, row in ipairs(rs) do
        if row.key ~= nil then
            local uid, v = asId(row.key), tonumber(row.value)
            if not (uid and v and rd(__hs[21], row.addr + (0x49640-0x49634)) == (0x15808-0x15805) and v > 0 and v < 1) then return nil end
            out[uid], n = v, n + 1
        end
    end
    return out, n
end
local function findSide()
    local guess = roots.chars + SIDE_GUESS
    local m, n = sideMarks(guess)
    if m and n >= 2 then return guess end
    for off = -SIDE_SPAN, SIDE_SPAN, (0x21DBD-0x21DB5) do
        local t = roots.chars + off
        if t ~= roots.chars and t ~= roots.pd and rd(__hs[19], t) == TT_TABLE then
            local m2, n2 = sideMarks(t)
            if m2 and n2 >= (0x5CA75-0x5CA72) then return t end
        end
    end
    if m then return guess end
end
local function refreshTeams()
    if not roots.side or not sideMarks(roots.side) then roots.side = findSide() end
    local marks = roots.side and sideMarks(roots.side)
    local out = {}
    if marks then
        for uid, v in pairs(marks) do out[uid] = string.format(__hs[47], v) end
    end
    teams = out
    myTeamV = out[LP_ID]
    ffa = myTeamV == nil
    stats.side = roots.side and string.format(__hs[48], roots.side) or __hs[49]
end
local function collect()
    local rs = rows(roots.chars)
    if not rs then return end
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do names[p.UserId] = p.Name end
    local list, maxF, keep = {}, 0, {}
    for _, row in ipairs(rs) do
        local uid = asId(row.key)
        if uid and uid ~= LP_ID and isTableSlot(row.addr) then
            local rec = rd(__hs[20], row.addr)
            local c = recInfo(rec)
            if c then
                keep[rec] = true
                local f = rd(__hs[50], c.frame)
                if f and f == f then
                    if f > maxF then maxF = f end
                    list[#list + 1] = { uid = uid, rec = rec, c = c, f = f }
                end
            end
        end
    end
    local out = {}
    local now = os.clock()
    for _, e in ipairs(list) do
        if e.f >= maxF - FRAME_SLACK and not modelDead(e.c) then
            local c = e.c
            if not c.flagAt or now - c.flagAt > 0.5 then
                c.flagAt = now
                c.downed, c.crouched = false, false
                if c.cdata and isTableSlot(c.cdata) then
                    for _, f in ipairs(rows(rd(__hs[20], c.cdata)) or {}) do
                        if f.key == __hs[51] or f.key == __hs[52] then
                            local v = tonumber(f.value)
                            c[f.key] = v ~= nil and v ~= 0
                        end
                    end
                end
            end
            local team = teams[e.uid]
            local mate = (not ffa) and myTeamV ~= nil and team == myTeamV
            local enemy = ffa or (myTeamV ~= nil and team ~= nil and team ~= myTeamV)
            local bot = e.uid < 0
            out[#out + 1] = {
                uid = e.uid, rec = e.rec, node = e.c.node, pos = e.c.pos, vel = e.c.vel,
                model = e.c.model, mnode = e.c.mnode, occ = e.c.occ, lod = e.c.lod,
                skel = skeletonFor(e.c), downed = e.c.downed, crouched = e.c.crouched,
                bot = bot, mate = mate, enemy = enemy, team = team,
                name = names[e.uid] or (bot and __hs[53] or tostring(e.uid)),
            }
        end
    end
    for rec in pairs(recCache) do
        if not keep[rec] then recCache[rec] = nil end
    end
    local humans = 0
    for uid in pairs(names) do if uid ~= LP_ID then humans = humans + 1 end end
    stats.live = #out .. __hs[54] .. #list .. __hs[55] .. humans .. __hs[56]
    targets = out
end
task.spawn(function()
    roots = _G.ChickESP_roots
    if not validRoots(roots) then
        roots = findRoots()
        _G.ChickESP_roots = roots
    end
    if not roots then
        stats.err = __hs[57]
    end
    local lastTeam, lastCheck, lastRig = 0, os.clock(), 0
    while running do
        local now = os.clock()
        if now - lastCheck >= CHECK_TICK then
            lastCheck = now
            if not validRoots(roots) then
                targets = {}
                roots = findRoots()
                _G.ChickESP_roots = roots
                recCache, pdCache, skelCache = {}, {}, {}
                if roots then stats.err = nil else task.wait((0x37EB0-0x37EAB)) end
            end
        end
        if roots then
            if now - lastRig >= RIG_TICK then
                lastRig = now
                pcall(refreshRigs)
            end
            if now - lastTeam >= TEAM_TICK then
                lastTeam = now
                local ok, err = pcall(refreshTeams)
                if not ok then stats.err = tostring(err) end
            end
            local ok, err = pcall(collect)
            if not ok then
                stats.err = tostring(err)
                stats.errors = (stats.errors or 0) + 1
            end
            if syncTargets then pcall(syncTargets) end
        end
        task.wait(TICK)
    end
end)
local function vecAt(a)
    if not a then return nil end
    local x = rd(__hs[35], a)
    local y = rd(__hs[35], a + (0x4F5B6-0x4F5B2))
    local z = rd(__hs[35], a + (0x58D42-0x58D3A))
    if x and y and z and x == x and y == y and z == z
        and math.abs(x) < 1e5 and math.abs(y) < 1e5 and math.abs(z) < 1e5 then
        return Vector3.new(x, y, z)
    end
end
local function posOf(t)
    if rd(__hs[20], t.rec + (0x19A75-0x19A55)) ~= t.node then return nil end
    return vecAt(t.pos)
end
local function jointsOf(t, p)
    local s = t.skel
    if not s then return nil end
    local ok, cf = pcall(function() return s.part.CFrame end)
    if not ok or not cf then return nil end
    local out = {}
    for _, name in ipairs(JOINTS) do
        local bp = bonePos(s.j[name])
        if not bp then s.badSince = s.badSince or os.clock() return nil end
        out[name] = cf:PointToWorldSpace(bp)
    end
    local n, sum = 0, Vector3.new(0, 0, 0)
    for _, a in ipairs(s.j.headKids) do
        local bp = bonePos(a)
        if bp then sum = sum + cf:PointToWorldSpace(bp); n = n + 1 end
    end
    out.headCenter = n > 0 and (out.head + sum / n) * 0.5 or out.head
    p = p or posOf(t)
    if not p then return nil end
    if (out.pelvis - p).Magnitude > SKEL_SLACK then s.badSince = s.badSince or os.clock() return nil end
    s.badSince = nil
    return out
end
local OCC_STRIKES = 2
local function strikes(t)
    local m = t.model
    if not m then return nil end
    if t.occ and rd(__hs[20], m + (0x33831-0x33811)) == t.mnode then
        local s = rd(__hs[50], t.occ)
        if s and s == s then return s end
    end
    local n = rd(__hs[21], m + (0x2B5A9-0x2B5A1))
    if not n or n < 1 or n > (0x3DC6-0x3D86) then return nil end
    local arr = rd(__hs[20], m + (0x48CD0-0x48CA8))
    if not sanePtr(arr) or rd(__hs[21], arr + (0x3B5A5-0x3B599)) ~= (0x30E62-0x30E5F) then return nil end
    local s = rd(__hs[50], arr)
    if not s or s ~= s or s < 0 or s > 1e6 then return nil end
    return s
end
local function lodLevel(t)
    if not t.lod or rd(__hs[20], t.model + (0x3B0F2-0x3B0D2)) ~= t.mnode then return nil end
    if rd(__hs[21], t.lod + (0x33AD8-0x33ACC)) ~= (0x5C433-0x5C430) then return nil end
    return rd(__hs[50], t.lod)
end
local function visible(t)
    local lv = lodLevel(t)
    if lv and lv ~= 0 then return false end
    local s = strikes(t)
    if not s then return true end
    return s < OCC_STRIKES
end
local FALLBACK = { head = HEAD, neck = 2.7, chest = CHEST + 0.6, pelvis = 1.0 }
local function bone(t, name)
    local p = posOf(t)
    if not p then return nil end
    local j = jointsOf(t, p)
    if j then
        if name == __hs[1] then return j.headCenter end
        if j[name] then return j[name] end
    end
    return p + Vector3.new(0, FALLBACK[name] or HEAD, 0)
end
Visuals.rig("Aegis", {
    joints = { "Head", "Neck", "Chest", "Pelvis", "Shoulder1", "Elbow1", "Wrist1", "Shoulder2", "Elbow2", "Wrist2",
        "Hip1", "Knee1", "Ankle1", "Toe1", "Hip2", "Knee2", "Ankle2", "Toe2" },
    chains = { { "Head", "Neck", "Chest", "Pelvis" }, { "Chest", "Shoulder1", "Elbow1", "Wrist1" },
        { "Chest", "Shoulder2", "Elbow2", "Wrist2" }, { "Pelvis", "Hip1", "Knee1", "Ankle1", "Toe1" },
        { "Pelvis", "Hip2", "Knee2", "Ankle2", "Toe2" } },
    wide = { Head = .3, Neck = .7, Chest = .7, Pelvis = .4, Shoulder1 = .36, Elbow1 = .3, Shoulder2 = .36, Elbow2 = .3,
        Hip1 = .42, Knee1 = .36, Ankle1 = .3, Hip2 = .42, Knee2 = .36, Ankle2 = .3 },
    body = "Chest", ends = { "Head", "Chest", "Pelvis", "Toe1", "Toe2" },
})
Visuals.rig("AegisFar", {
    joints = { "Head", "Chest", "Feet", "Left", "Right" },
    body = "Chest",
})
local KEY = { Head = "headCenter", Neck = "neck", Chest = "chest", Pelvis = "pelvis", Shoulder1 = "shoulder1",
    Elbow1 = "elbow1", Wrist1 = "wrist1", Shoulder2 = "shoulder2", Elbow2 = "elbow2", Wrist2 = "wrist2", Hip1 = "hip1",
    Knee1 = "knee1", Ankle1 = "ankle1", Toe1 = "toe1", Hip2 = "hip2", Knee2 = "knee2", Ankle2 = "ankle2", Toe2 = "toe2" }
local UP = { Head = HEAD, Neck = 2.7, Chest = CHEST, Pelvis = 1.0, Feet = FEET, Left = CHEST, Right = CHEST }
local function readJoint(v, name)
    local now = os.clock()
    if now - v.jAt > 0.003 then
        v.jAt = now
        v.p = posOf(v.src)
        v.j = v.p and v.src.skel and jointsOf(v.src, v.p) or nil
    end
    local p = v.p
    if not p then return nil end
    local j = v.j
    if j then
        local q = j[KEY[name] or ""]
        if q then return q.X, q.Y, q.Z end
    end
    local up = UP[name]
    if not up then return nil end
    if name == "Left" or name == "Right" then
        local r = cam.CFrame.RightVector * (name == "Left" and -1.1 or 1.1)
        return p.X + r.X, p.Y + up, p.Z + r.Z
    end
    return p.X, p.Y + up, p.Z
end
local function seen(v) return visible(v.src) end
local function flagsOf(v)
    local s, out = v.src, {}
    if s.downed then out[#out + 1] = "DOWNED" end
    if s.crouched then out[#out + 1] = "CROUCH" end
    if s.bot then out[#out + 1] = "BOT" end
    return out
end
local vt, vlist = {}, {}
syncTargets = function()
    local list, keep = {}, {}
    for _, t in ipairs(targets) do
        local v = vt[t.uid]
        if not v then
            v = { id = t.uid, jAt = 0, read = readJoint, visible = seen, flags = flagsOf }
            vt[t.uid] = v
        end
        v.src, v.name = t, t.name
        v.enemy = not t.mate
        v.rig = t.skel and "Aegis" or "AegisFar"
        list[#list + 1], keep[t.uid] = v, true
    end
    for id in pairs(vt) do if not keep[id] then vt[id] = nil end end
    vlist = list
end
local vis = Visuals.new({ cfg = cfg, targets = function() return vlist end })
local aimState = { lock = nil, tog = false, prev = false, accX = 0, accY = 0, roll = {}, on = false }
local humanPreset, humanAim, humanInfo, aimCurve
local hum = { id = nil }
do
    function aimCurve(e)
        local bx, by = math.clamp(cfg.curveX, 0.05, 0.95), math.clamp(cfg.curveY, 0.05, 0.95)
        if bx == by then return 1 end
        e = math.clamp(e, 0.001, 1)
        local q = 1 - bx
        local d1, d2 = by / bx, (1 - by) / q
        local a, b = 2 * q + bx, q + 2 * bx
        local m = (a + b) / (a / d1 + b / d2)
        local x0, h, y0, y1, s0, s1 = 0, bx, 0, by, math.clamp((2 * bx + q) * d1 - bx * d2, 0.25 * d1, (0x157C1-0x157BE) * d1), m
        if e > bx then x0, h, y0, y1, s0, s1 = bx, q, by, 1, m, math.clamp((2 * q + bx) * d2 - q * d1, 0, (0x5F718-0x5F715) * d2) end
        local t = (e - x0) / h
        local t2, t3 = t * t, t * t * t
        local y = (2 * t3 - (0x20731-0x2072E) * t2 + 1) * y0 + (t3 - 2 * t2 + t) * h * s0 + ((0x557B9-0x557B6) * t2 - 2 * t3) * y1 + (t3 - t2) * h * s1
        return math.clamp(y / e, 0.3, (0x5F54C-0x5F549))
    end
    local PRESETS = {
        subtle = { humanReactMin = (0xF0D1-0xF077), humanReactMax = (0x2FFDC-0x2FF46), humanSpeed = 1.4, humanMiss = 0.5, humanOver = 0.2,
            humanCurve = 0.5, humanTremor = 0.3, humanDrift = 0.25, humanSpot = 0.2 },
        natural = { humanReactMin = (0x2918F-0x29103), humanReactMax = (0x2DA3F-0x2D963), humanSpeed = 1.0, humanMiss = 1.0, humanOver = 0.3,
            humanCurve = 1.0, humanTremor = 0.6, humanDrift = 0.5, humanSpot = 0.35 },
        casual = { humanReactMin = (0x1666C-0x165AE), humanReactMax = (0x4769A-0x4756E), humanSpeed = 0.75, humanMiss = 1.6, humanOver = 0.4,
            humanCurve = 1.5, humanTremor = 1.0, humanDrift = 0.9, humanSpot = 0.5 },
    }
    aimState.presets = PRESETS
    local mine = __hs[58]
    local function loadMine()
        local ok, txt = pcall(readfile, __hs[59])
        if not ok or type(txt) ~= __hs[60] then PRESETS.mine = nil return end
        local P = {}
        for k, v in string.gmatch(txt, __hs[61]) do P[k] = tonumber(v) end
        if P.humanTremorCounts then
            P.humanTremor = math.clamp(P.humanTremorCounts, 0, (0x291AF-0x291AC))
            P.humanTremorCounts = nil
        end
        for k in pairs(P) do if cfg[k] == nil or k == __hs[62] then P[k] = nil end end
        PRESETS.mine = next(P) and P or nil
        mine = PRESETS.mine and __hs[63] or __hs[64]
    end
    function humanInfo() return mine end
    local style = nil
    function humanPreset()
        local st = cfg.humanStyle
        if st ~= style and st == __hs[65] then loadMine() end
        local P = PRESETS[st]
        if st ~= style then
            style = st
            if P then for k, v in pairs(P) do cfg[k] = v end end
        elseif P then
            for k, v in pairs(P) do
                if math.abs((cfg[k] or 0) - v) > 1e-3 then cfg.humanStyle, style = __hs[66], __hs[66] break end
            end
        end
    end
    local function gauss() return math.sqrt(-2 * math.log(1 - math.random())) * math.cos(2 * math.pi * math.random()) end
    local function minJerk(s) return s * s * s * ((0x6622-0x6618) + s * (-(0x2BA0F-0x2BA00) + (0x2920F-0x29209) * s)) end
    local function fitts(d, w)
        local mt = (0.07 + 0.075 * math.log(d / math.max(w, 2) + 1, 2)) / math.max(cfg.humanSpeed, 0.1)
        return math.clamp(mt * math.exp(gauss() * 0.12), 0.05, 1.2)
    end
    local function plan(fx, fy, tx, ty, now, f, w, bend)
        local dx, dy = tx - fx, ty - fy
        local d = math.sqrt(dx * dx + dy * dy)
        hum.fx, hum.fy, hum.tx, hum.ty, hum.t0 = fx, fy, tx, ty, now
        hum.T = fitts(d * f, w)
        hum.bend = (math.random() * 2 - 1) * 0.1 * cfg.humanCurve * bend * d
        hum.nx, hum.ny = d > 0 and -dy / d or 0, d > 0 and dx / d or 0
    end
    local function react(now, lo, hi)
        hum.phase, hum.due = 0, now + (lo + math.random() * math.max(0, hi - lo)) / (0x4FAFF-0x4F717)
    end
    function humanAim(id, reach, now, f, ex, ey)
        local w = 2 * reach
        if hum.id ~= id then
            for k in pairs(hum) do hum[k] = nil end
            hum.id = id
            hum.p1, hum.p2, hum.p3, hum.p4 = math.random() * 6.28, math.random() * 6.28, math.random() * 6.28, math.random() * 6.28
            hum.f1, hum.f2 = (0x32E60-0x32E58) + math.random() * (0x1FB52-0x1FB4E), (0x5F667-0x5F65F) + math.random() * (0x1EB86-0x1EB82)
            local a, r = math.random() * 2 * math.pi, math.sqrt(math.random()) * cfg.humanSpot * reach / f
            hum.sx, hum.sy = math.cos(a) * r, math.sin(a) * r
            react(now, cfg.humanReactMin, cfg.humanReactMax)
        end
        local cx, cy = -ex / f, -ey / f
        local tr = cfg.humanTremor * (math.sin(now * hum.f1 * 6.283 + hum.p1) + 0.6 * math.sin(now * hum.f2 * 6.283 + hum.p2)) / 1.6
        local trY = cfg.humanTremor * (math.sin(now * hum.f2 * 6.283 + hum.p3) + 0.6 * math.sin(now * hum.f1 * 6.283 + hum.p4)) / 1.6
        if hum.phase == 0 then
            if now < hum.due then return true, 0, 0, 0, 0 end
            local d = math.sqrt(cx * cx + cy * cy)
            local ux, uy = d > 0 and cx / d or 0, d > 0 and cy / d or 0
            local miss = 0.06 * cfg.humanMiss
            local k = miss * 0.5 + math.abs(gauss()) * miss
            if math.random() < cfg.humanOver then k = -k end
            local side = gauss() * 0.03 * cfg.humanMiss
            plan(cx, cy, hum.sx + ux * d * k - uy * d * side, hum.sy + uy * d * k + ux * d * side, now, f, w, 1)
            hum.phase = 1
        end
        if hum.phase == 1 or hum.phase == (0x1DEDA-0x1DED7) then
            local s = math.min(1, (now - hum.t0) / hum.T)
            local m, b = minJerk(s), hum.bend * math.sin(math.pi * s)
            local ox, oy = hum.fx + (hum.tx - hum.fx) * m + hum.nx * b, hum.fy + (hum.ty - hum.fy) * m + hum.ny * b
            if s >= 1 then
                local left = math.sqrt((hum.tx - hum.sx) ^ 2 + (hum.ty - hum.sy) ^ 2) * f
                if hum.phase == 1 and left > math.max(1.5, reach * 0.25) then
                    hum.phase, hum.due = 2, now + 0.03 + math.random() * 0.05
                else
                    hum.phase, hum.hold = (0x56136-0x56132), now
                end
            end
            return false, ox, oy, tr, trY
        end
        if hum.phase == 2 then
            if now >= hum.due then
                plan(hum.tx, hum.ty, hum.sx, hum.sy, now, f, w, 0.3)
                hum.phase = (0x8F66-0x8F63)
            end
            return false, hum.tx, hum.ty, tr, trY
        end
        local amp = cfg.humanDrift * 0.5 * reach / f * math.min(1, (now - hum.hold) / 0.4)
        local ox = hum.sx + amp * (math.sin(now * 1.9 + hum.p1) + 0.5 * math.sin(now * 4.3 + hum.p3)) / 1.5
        local oy = hum.sy + amp * (math.sin(now * 2.3 + hum.p2) + 0.5 * math.sin(now * 3.7 + hum.p4)) / 1.5
        local lx, ly = (ox - cx) * f, (oy - cy) * f
        if lx * lx + ly * ly > math.max((0x3A0B5-0x3A08D), reach * (0x3DD84-0x3DD7E)) ^ 2 then react(now, (0x93A5-0x9369), (0x11B5A-0x11AE2)) end
        return false, ox, oy, tr, trY
    end
end
local PART_R = { Head = 0.6, Neck = 0.35, Chest = 0.9, Stomach = 0.8, Pelvis = 0.7, LeftArm = 0.3, RightArm = 0.3,
    LeftLeg = 0.4, RightLeg = 0.4 }
local PART_UP = { Head = HEAD, Neck = 2.7, Chest = CHEST + 0.6, Stomach = 1.4, Pelvis = 1.0 }
local PART_NAME = { Head = __hs[67], Neck = __hs[68], Chest = __hs[69], Stomach = __hs[70], Pelvis = __hs[71],
    LeftArm = __hs[72], RightArm = __hs[73], LeftLeg = __hs[74], RightLeg = __hs[75] }
local function topParts(s)
    local best, list = 0, {}
    for name, lv in string.gmatch(tostring(s), __hs[76]) do
        local n = tonumber(lv) or 1
        if PART_R[name] then
            if n > best then best, list = n, { name } elseif n == best then list[#list + 1] = name end
        end
    end
    if #list == 0 then list = { __hs[67] } end
    return list
end
local function partScreen(name, j, p)
    local w
    if j then
        if name == __hs[67] then w = j.headCenter
        elseif name == __hs[70] then w = (j.chest + j.pelvis) * 0.5
        elseif name == __hs[77] or name == __hs[78] or name == __hs[79] or name == __hs[80] then
            local arm = name == __hs[77] or name == __hs[78]
            local a, b = arm and j.elbow1 or j.knee1, arm and j.elbow2 or j.knee2
            local sa, va = __ha_4(a)
            local sb, vb = __ha_4(b)
            if not (va and vb) then return nil end
            local left = sa.X < sb.X
            local wantLeft = name == __hs[77] or name == __hs[79]
            local s = (left == wantLeft) and sa or sb
            return s.X, s.Y, ((left == wantLeft) and a or b)
        else w = j[string.lower(name)] end
    end
    if not w then w = p + Vector3.new(0, PART_UP[name] or CHEST, 0) end
    local s, on = __ha_4(w)
    if not on then return nil end
    return s.X, s.Y, w
end
local menu
local function aimHeld()
    local vk = tonumber(cfg.aimKey) or 0x02
    if vk <= 0 then vk = 0x02 end
    local down
    if vk == 0x02 then down = __ha_7()
    else local ok, d = pcall(__ha_6, vk) down = ok and d == true end
    down = down and __ha_5() and not (menu and menu.ui and menu.ui.open)
    if cfg.aimMode == __hs[81] then
        if down and not aimState.prev then
            aimState.tog = not aimState.tog
            if _G.pHookToast then pcall(_G.pHookToast, aimState.tog and __hs[82] or __hs[83], aimState.tog) end
        end
        aimState.prev = down
        return aimState.tog
    end
    aimState.prev, aimState.tog = down, false
    return down
end
local function focal(vp)
    local ok, fov = pcall(function() return cam.FieldOfView end)
    fov = ok and tonumber(fov) or (0x5A0FF-0x5A0B9)
    return vp.Y * 0.5 / math.tan(math.rad(math.clamp(fov, (0x5BDFA-0x5BDF0), (0x18246-0x181CE))) * 0.5)
end
local aimConn = RunService.RenderStepped:Connect(function()
    cam = workspace.CurrentCamera or cam
    local vp = cam and cam.ViewportSize
    if not (vp and cam.CFrame) then aimState.lock, vis.aim = nil, nil return end
    humanPreset()
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local held = cfg.aim and aimHeld()
    aimState.on = held
    local f = focal(vp)
    local pad = cfg.inputMode == __hs[84]
    local want = pad and cfg.padBone or cfg.aimBone
    local camPos = cam.CFrame.Position
    local best, bestD, keep = nil, math.huge, nil
    for _, t in ipairs(cfg.aim and targets or {}) do
        if t.enemy and not (cfg.wallCheck and not visible(t)) then
            local p = posOf(t)
            local j = p and t.skel and jointsOf(t, p) or nil
            if p then
                local roll = aimState.roll[t.uid]
                local parts = topParts(want)
                if not roll or roll.want ~= want then
                    roll = { want = want, part = parts[math.random(1, #parts)] }
                    aimState.roll[t.uid] = roll
                end
                local x, y, w = partScreen(roll.part, j, p)
                if x then
                    local d = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2)
                    local depth = math.max((w - camPos).Magnitude, 1)
                    local c = { t = t, x = x, y = y, d = d, part = roll.part, reach = math.max(2, PART_R[roll.part] * f / depth),
                        dist = depth }
                    if t.uid == aimState.lock and d <= cfg.aimFov * 1.6 then keep = c end
                    if d <= cfg.aimFov and d < bestD then best, bestD = c, d end
                end
            end
        end
    end
    local c = held and (keep or best) or nil
    if not held then aimState.roll = {} end
    aimState.lock = c and c.t.uid or nil
    aimState.best = c or best
    local m = c or best
    vis.aim = m and { x = m.x, y = m.y, locked = c ~= nil, ready = c ~= nil and c.d < c.reach, part = PART_NAME[m.part] } or nil
    if not c then
        aimState.accX, aimState.accY, hum.id = 0, 0, nil
        return
    end
    local ex, ey = c.x - cx, c.y - cy
    local bend = aimCurve(c.d / cfg.aimFov)
    local trX, trY = 0, 0
    if cfg.humanAim then
        local hold, ox, oy
        hold, ox, oy, trX, trY = humanAim(c.t.uid, c.reach, os.clock(), f, ex, ey)
        if hold then
            aimState.accX, aimState.accY, hum.trX, hum.trY = 0, 0, nil, nil
            return
        end
        ex, ey = ex + ox * f, ey + oy * f
    else
        hum.id = nil
    end
    if math.abs(ex) < cfg.aimDeadzone and math.abs(ey) < cfg.aimDeadzone then ex, ey = 0, 0 end
    local pull = pad and cfg.padSmooth or cfg.aimSmooth
    if bend ~= 1 then pull = math.min(pull * bend, math.max(pull, 0.45)) end
    local mx = math.clamp(ex * pull, -cfg.aimMaxStep, cfg.aimMaxStep)
    local my = math.clamp(ey * pull, -cfg.aimMaxStep, cfg.aimMaxStep)
    if cfg.humanAim then
        mx, my = mx + (trX - (hum.trX or trX)), my + (trY - (hum.trY or trY))
        hum.trX, hum.trY = trX, trY
    end
    mx, my = mx + aimState.accX, my + aimState.accY
    local ix = mx >= 0 and math.floor(mx) or math.ceil(mx)
    local iy = my >= 0 and math.floor(my) or math.ceil(my)
    aimState.accX, aimState.accY = mx - ix, my - iy
    if ix ~= 0 or iy ~= 0 then __ha_3(ix, iy) end
end)
local previewItem
local FIGURE_ART = { w = 82, h = 236, parts = {
    ["Head"] = { 11, -1, 56, 47, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARYqKSgmIgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARQjISMtLi4vLz4uKyUREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUrLi4+Li8fHy8vLz8+KyknISAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADKi4vLy8vHx8vLy8vLy8/PCYoJyEgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACESgeLy8vHx8fHx8fHy8/Ly8/PiglNyEgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABSYmHi8vLx8fDx8fHx8PHy8/Pz8/PjsmKSMgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMpJBwvLy8vHx8fHy8vLx8fLz8/Py8/PzgjKCYgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACiQrHi8vLx8vLy8vLy8vPy8vLz9PPy8vLjQgBxUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAcnJy4vLz8vLz8vLz8/Ly8/Pz8vP08/Lx8vLiUgAiEgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACKyItLy8vLz8/Py8/Pz8/Pz8/Pz8vT08/Ly8vLicgAxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgkJy8/Ly8vPz8vLz8/Pz8/Pz9PTz8/Pz8/Ly8vLiciIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACKCEsLz8fLz9PPz8/Pz8/Pz9PP19PPz8/Pz8vLx8vLiUgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYjJy8vLx8vT08/Tz9PPz9PX08/Pz8/Py8/Pz8vHx8vLTIQAAAAAAAAAAAAAAAAAAAAAAAAAAABJREdLy8vLz9PTz8/P09PPz8/Tz8/Pz8/Pz8/Py8vHy8tKiAAAAAAAAAAAAAAAAAAAAAAAAAAAAIjFR4vLy8vPz8/Ly8vP08/Pz8/Pz8/Pz8/Lz8/Py8fLx4oJyAAAAAAAAAAAAAAAAAAAAAAAAAAAhMcLy8vHy8/Pz8vLy8/Pz8/Pz8/Lz8/Pz8vTz8/P48vHycoIiAAAAAAAAAAAAAAAAAAAAAAAAACKS4fLy8fPz8/Py8vPz8/Pz8/P08vPz8/Pz+Pjz9/Xy8vLCMnIAAAAAAAAAAAAAAAAAAAAAAAAAQuLx8vLy8/Pz8vLy8/Pz8/Pz8/P08/Pz8/Py8/n68vLy8uKCcjIAAAAAAAAAAAAAAAAAAAAAAACy0fHy8vPz8/Py8/Lz9PT08/Pz8/Xz8/Pz8/Lz9fn38fLy8rJCggAAAAAAAAAAAAAAAAAAAAAAUrKx8vLy8/Pz8/Pz8/T09PT09PT09/jz8/Pz8vL48vT38vPy4hKSEgAAAAAAAAAAAAAAAAAAABKyUtHy8vLy8/Pz8/P09vT09PT09PT3/fTy8/Py9Pby8vHy8/PiMTIyAAAAAAAAAAAAAAAAAAAAcWJS4vLy8vPz8/Pz8/X59PT09fX09PX5+/jz8/P28/Py8fLz8/JiEjIAAAAAAAAAAAAAAAAAABKBEoLy8vLy8/Pz8/P09Pfz8/X19fX09fr6+vnz9PPz8/Lx8vLz8rIyIgAAAAAAAAAAAAAAAAAAMjISovLy8/Hz8/Pz9PX5/PX09PX29vX29/bz8fDw8fPz8/Hx8vLy0lIAAAAAAAAAAAAAAAAAAAASEjGy8vPy8fPz8/Pz8/b39vT09fb29/fz8/T09Pjx8/Pz8fHy8vLighIAAAAAAAAAAAAAAAAAAAASQtLy8vLy8vPz8vHy8vLz8vT09vb3+fz8/Pz6+fTz8/Ly8vLy8uOSYgAAAAAAAAAAAAAAAAAAACJi4vLy8fLy8/Py8fn4+fj5/ff49vb3/v79/f389PPz8vLz8/Ly88JCEgAAAAAAAAAAAAAAAAAAIsLy8vHy8vLz9PTz9/35/P3////8+Pj8/v7+/vzz8/Pz8/Pz8vLy41IAAAAAAAAAAAAAAAAAAACS4uLy8vPy8vP09PP3/P7///////7+//7+/v7++fX08/X08/Py8eLjwhIAAAAAAAAAAAAAAAAAc+PiwuHy8vLy9PP09PT7/v7//////v7///////769PT19vTy8/Lh4eLjggAAAAAAAAAAAAAAAHPS0pKR4fPy8vT18/Pz8/n+/////////////////vny9vf68/Ly8uKCwtLSchMAAAAAAAAAACFRYkFycoLi8vLz9vbz9fPy9v3////////////////+9/X6+fvy8/Ly82JiUUFiYiEAAAAAAAAAAAAAInIisvLy8vP4+Pb1+PX0/P///////v////////r19fz6+/P08vLzgxMyIQAAAAAAAAAAAAAAAAARMhPi8vHy9ff5+fb5+vn2/P////////////739vb3/Pv69fTy8vOjMwAAAAAAAAAAAAAAAAAAABITYeLx8vP29vr5+vv1+vn39vz////////88/f3+Pj6+/n29PLy89MyEgAAAAAAAAAAAAAAAAAAABLC8vLy9vj2/Pb7/Pj2+vr48vb9////9/T0+Pn2+vr79vn08vLy43MjAAAAAAAAAAAAAAAAAAAAYuLy8vL4+fb79/j8+vj4+PLx8vHz9vLw8vHx9ff5+/z2+/Ty8vLy0yIAAAAAAAAAAAAAAAAAACHS4vLz9Pn79vf49vv7+ff28fLy8vLy8fHx8fD0+fb8+/b78/Ly8vLikgAAAAAAAAAAAAAAAAATsuLy8/L5+vr49vf59/z6+fTx8fHx8fHx8fHx8Pb0+fz49vj38/Ly8vLiUgAAAAAAAAAAAAAAAJLS0vPz9Pn6+Pj1+ff7+/j39fHx8fHx8fHx8fHx9fP7/Pb19vjz8vLy8uLSIgAAAAAAAAAAADKCYmPi8vT2+Pv39vb59/X7/PLx8PDx8fHx8fDw8PHw9fv4+Pb09PXz8vPz45KiMgAAAAAAACJTUiMT0/Lz9vX69/b09PTy8fMAAAAAAAAAAAAAAAAAAAAAAADy9vX19fX08/PzoxFxYQAAAAAAAAAAAGPj8/bz9fn+//759vLyAAAAAAAAAAAAAAAAAAAAAAAAAPLz9/b3+Pby8/PjQgAiYiIAAAAAAAAj0/Pz9vL4/////vzz9PIAAAAAAAAAAAAAAAAAAAAAAAAAAPT+//////zz8/LSMgAAExIAAAAAAMPj8fX39P7////+9/IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//////ry8/LCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==" },
    ["Chest"] = { 20, 40, 43, 32, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+/bw8PDw8fHx8fDw8PDz/PjyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8fH18vHw8PHx8fHx8fDx9fLy8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPHw8PHx8fHx8fHx8fHx8fHw8vLyAAAAAAAAAAAAAAAAAAAAAAAAAAAA8vLz8fHx8fHx8fLy8vLx8fLy8PLy8fL8/wAAAAAAAAAAAAAAAAAAAADz8fLy8vHx8vLy8vLy8vLz8/Pz8/L08vP39f//////AAAAAAAAAAAAAP738fHy8fHx8vLy8vLy8vLz8/Pz8/Ly8fTz8fP8/v/////88wAAAAAA///78vHx8/Lw8fHx8fHx8fHx8fLy8vHx8fL29PPy+P////////QAAAAA////+PHx8fDw8fHy8/Pz8/Pz8/Pz8/Py8vLx8fHy8fP8/v/////3AAAAAPr//vby8vHx8vPz8/Pz8/Pz8/Pz8/Pz8/Pz8/Lx8fHz+fv/////9wAAAAD2//zy8vLy8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8vHy8vf5//////YAAAAA8/768fLz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Ly8vHy+v////708AAAAPH29PH09PPz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Ty8fr////48/IAAADy8fHy9vTz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/P28/L0/v/68vPyAAAAAPDy8/Tz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8fz/9vPy8QAAAADx8vPz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/Pz8/L5+fPz8vEAAAAA8fLy8vLy8vLy8vLy8vLy8vLy8vLy8vLy8vLy8vLy8/Ly9vLy8vLxAAAAAPHx8fHx8fHx8fHx8fHx8fHx8vLy8vLy8vLx8fHx8fHx8fDy8vLy8fEAAADy8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fLx8vLy8vLyAAAA8/Hx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHy8vLy8vLy8gAAAPPy8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fLy8vLx8QAAAADx8vHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fLz8vHx8fEAAAAA8PHw8PHx8fHx8fHx8fHx8fHx8fHx8fHx8fHx8fHw8PHy8/Px8fUAAAAAAADx8fDw8PDw8PDw8PHx8fHx8fHw8PDw8PDx8fDw8PDx8vLz9fn6AAAAAAAA+PHw8PDw8PDx8fHx8vLy8vLy8vLy8fHw8PDw8PDw8fLy9/v6AAAAAAAAAPj18fDx8fHx8fHy8vLy8vLy8vLy8vLx8fHy8fHw8PH0+Pv7AAAAAAAAAAAAAPTx8vPy8fHx8fHx8fLy8vLx8fHx8fHx8/Lx8PH2+fn59gAAAAAAAAAAAAAAAPLx8fDw8PDw8PHx8fHx8fHx8PDw8fLx8fH1+vfz8gAAAAAAAAAAAAAAAAAA8PHx8fHx8fLy8/Py8vLy8vLy8fLx8PD19vXz8vMAAAAAAAAAAAAAAAAAAADx8vHx8fLy8/Pz8/Ly8vLy8vLy8vDx9fL09wAAAAAAAAAAAAAAAAAAAAAAAPIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=" },
    ["Stomach"] = { 30, 69, 24, 14, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPLx+v3//////v7+/fz58fHy8fHw8vUAAPLx/v/////////////98fHy8fDw8gAAAPLy/v/////////////+8fHy8vHy8gAAAPLy/v/////////////98fLy8vH08wAAAPH0/////////v/////98fHx8fPy5AAAAPH6///////+/v//////+PHx8fb15gAAAPP+///////+/f///////fPy8vb48wAAAPn////////+/P////////jz8/P8+AAAAP3//////////P////////3z8/L5/QAAAP/////////////////////28vH0+gAAAP7///////////////////708vLz8wAAAPX6+/3+/v7///////78+ffx8vLy8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
    ["Pelvis"] = { 30, 81, 26, 25, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9PTz8vHx9fPy9PLy8vL39fHy8vLyAAAAAAD09PLy8fHx9/fy8vLy8vX38vHx8vIAAAAAAPb08vLx8fP5+fHy8vLy9Pjy8fHy8gAAAAAA+PTy8vLx8vn58fHy8vLz+vLx8vLyAAAAAAD18/Hy8vHy+ffx8fLy8vL68vHx8vLyAAAAAPPz8fHx8vXz8/Px8fHx8vfx8PHx8/IAAAAA8/Pz8fHx8vHw8fHx8fHx8vPx8fL09AAAAAD68/Ly8fHy8vHx8fHx8fHy9PHx8vLyAAAAAPPy8fHx8fLy8vHx8fDw8ff79fLx8vLyAAAA8vHx8fHx8vLy8fHw8fLy9vz48vHy8vIAAADy8fHx8fHx8fHy8vLz8/Pz+/fy8fLz8wAAAPHx8fHw8fLy8/Pz8/Pz9PT4+PPx8vLyAAAA8fDx8vLz8/P08/Pz8/Pz8vT48/Hy8vIAAAD18/P08/Pz8/Pz8/Pz8/Pz9Pr18fHy8vIAAPjy8/Pz8/Py9PPz8/Pz8/Py+vbx8PLy8gAA9fLz8/Pz8/Pz8/Pz8/Pz8/L19/Lw8vPzAAD18vPz8/Pz8/Pz8/Pz8/Pz8/X59PHy8gAAAADy8/Pz8/Pz8/Pz8/Pz8/Pz8/j18vEAAAAAAAAA8/Pz8/Pz8/Pz8/Pz9PTy9fgAAAAAAAAAAAAAAPLy8vLy8vLy8vTz9fv+AAAAAAAAAAAAAAAAAPLx8fHy8fLz9Pr/AAAAAAAAAAAAAAAAAAAAAADx8fHx8/j9/wAAAAAAAAAAAAAAAAAAAAAAAABFs/H5/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=" },
    ["Left Arm"] = { -1, 43, 33, 87, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASsuPS9Pj2+f7+///6AAAAAAAAAAAAAAAAAAAAAAAAAFLCwlLT9/j1+////wAAAAAAAAAAAAAAAAAAAAAAAAAAIkISQZPm9vLy/P8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAI9X38vPy+QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATxuf08fLz8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEPHx9Lz8fLy8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARraFI+Tz8fLy8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlcxMAhPTy8fHy8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABD5fTx8fLy8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABLU9fPy8fLy8vIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJT19PLx8vHy8vIAAAAAAAAAAAAAAAAAAAAAAAAAAAAkpeXz8/Ly8vHx8vMAAAAAAAAAAAAAAAAAAAAAAAAAM6Tk4+Hy8/Py8vLx8fMAAAAAAAAAAAAAAAAAAAAAAABig5NyQuLz8/b28vLx8fIAAAAAAAAAAAAAAAAAAAAAAAAAAAASwuPz9fr6+fTx8fIAAAAAAAAAAAAAAAAAAAAAAAAAAACS4vL19vr6+vf28vMAAAAAAAAAAAAAAAAAAAAAAAAAAJLi4vP08PL4+vn59/IAAAAAAAAAAAAAAAAAAAAAAAAAYuLi4fLy8fDx+Pv7+vgAAAAAAAAAAAAAAAAAAAAAAAAR0tKh8vLy8fDx8fX6+vj4AAAAAAAAAAAAAAAAAAAAAACj0iJB8vLy8fP28vHy9/n4AAAAAAAAAAAAAAAAAAAAAELCQgAh4fHy8/n49fPx8vT3AAAAAAAAAAAAAAAAAAAAAJJiAACh4vPy+Pv1+fXy9PPw9/oAAAAAAAAAAAAAAAAAALIAAADS8vPx8/b3+vnz9/fz9fb48wAAAAAAAAAAAAAAAGEAAACy8fHz9/j4+fTy+Pj29vT19fAAAAAAAAAAAAAAAAAAABLi8fL4+/n38/Hz+fr5+Pfz9PHxAAAAAAAAAAAAAAAAAHLj8vP3+PXz8fP2+fr6+fn08/Hx8QAAAAAAAAAAAAAAEOPz8vX19fbx8fT4+fr6+vr19PDx8fIAAAAAAAAAAAAAUuLy8/j59vPx8fX5+Pr7+vr29PHx8vIAAAAAAAAAAAAAQeHx8vb49fHx8vn6+ff5+vn18/Xx8vIAAAAAAAAAAAAAAJHh8PHy8fHy8/f4+vn2+fn18vXy8fEAAAAAAAAAAAAAAFLj8PDw8fDy9/f2+Pr39/n39/T18fEAAAAAAAAAAAAAoeLx8PHx8PDz+vr59/n49/n29vb18fEAAAAAAAAAAACB4vHx8fHx8fH4+vr6+vr69/b09fv08vIAAAAAAAAAAFLi8vHx8fHx8ff5+vr6+fj6+vjy+vvy8vEAAAAAAAAAQeLy8fLx8fHx8fn5+fr6+vb28/Lz+fXy8vUAAAAAAAAAgOHx8vLy8fHx8/X5+fr6+vny8vHz8vPy8vQAAAAAAAAAEcLy8fLy8vHz9fX3+fr6+vfx8vHy8vPz8vEAAAAAAAAAABLh8vHx8fH39fX1+fry8vHx8fHx8/Py8fAAAAAAAAAAABLi9fXy8ff6+PX19fby8fHx8fHx8vLy8fEAAAAAAAAAAHD1+Pf4+Pn5+vj18/Ly8fHw8PDy8vLy8PEAAAAAAAAAEMT39/n6+fn5+vr48fHx8fDw8fHy8vLx8PEAAAAAAAAApPf3+fn6+vr6+vr58fHx8PDw8fHy8vLx8PEAAAAAAABy9vj5+fn6+vr6+vr19PHx8PDx8PHy8vLx8PAAAAAAAFH3+vr5+fr6+vr6+vr18vHx8fHx8PHy8fLx8PEAAAAAc/j6+vr6+vr6+vr6+vr08fHy8fHw8PHy8fHx8fYAAACU+fn5+fr6+vr6+vr6+vfx8vLy8fHx8vHy8fLx8fIAAHP5+vr5+vr6+vr6+vr6+vPy8vLx8fHw8vLx8/Hx8fIAANT5+fn5+fn5+fn5+vr59/Hy8vHx8fHx8fHx8vHx8fEAAJL3+Pf39/f3+Pn5+fj39PHy8vHx8PDw8fLy8fHx8fEAAEH29/f39/f3+Pn49/f39/Hy8fHw8PDw8vf08fHx8fEAAADE9vb39/f4+ff29/j5+vPw8PDw8PHw9Pz08vHw8PMAAABi9vf29ff4+Pj5+vr59fHx8PDw8PHx9vrx8fHx8fkAAAAx9fj3+Pr6+vr6+vn18fDx8fDxAAAAAAAAAAAAAAAAAADE+fr5+vr6+vr6+vry8fHx8fHxAAAAAAAAAAAAAAAAAHPp+vr6+vr6+vr6+vrz8fHx8fHyAAAAAAAAAAAAAAAAAHTo+Pn5+vr6+vr6+vnx8PHx8fHyAAAAAAAAAAAAAAAAABDE9vb29/j4+fr6+vXy8fHx8fLyAAAAAAAAAAAAAAAAAAAx5Pb29vb19fb39/Hy8fHx8fLyAAAAAAAAAAAAAAAAAAAAUfT29fT09PT29/Lx8fHx8vLyAAAAAAAAAAAAAAAAAAAAAFPk8vTy8vLy8/Px8fDx8fHxAAAAAAAAAAAAAAAAAAAAAABC8fLw8fHx8fHy8fHx8fHxAAAAAAAAAAAAAAAAAAAAAABA8fLx8fHx8fHy8fLx8vH0AAAAAAAAAAAAAAAAAAAAAAAA4fLy8vHx8fHx8fLx8fD3AAAAAAAAAAAAAAAAAAAAAAAR4vby8vHx8fHw8vLy8QAAAAAAAAAAAAAAAAAAAAAAAAAx4fLx8fHx8fHx8vLx8QAAAAAAAAAAAAAAAAAAAAAAAAAAwPDw8PDw8PDx8vLx8QAAAAAAAAAAAAAAAAAAAAAAAAAAUfHw8fDw8PDy8vHw8QAAAAAAAAAAAAAAAAAAAAAAAAAAwfHx8fHw8PDy4ZHw8AAAAAAAAAAAAAAAAAAAAAAAAAAg4fDx8fHx8KCBsTHw8AAAAAAAAAAAAAAAAAAAAAAAAABh8fHx8fHx8ZAAAEHw8AAAAAAAAAAAAAAAAAAAAAAAAACx8fHy8vLy8aEAAFDw8AAAAAAAAAAAAAAAAAAAAAAAAADg8fHy8vLy8tEAAFHw8AAAAAAAAAAAAAAAAAAAAAAAAEDx8fLy8vLy8uEAAJDw8AAAAAAAAAAAAAAAAAAAAAAAAHHx8fLy8fHy8tEAAJDx8AAAAAAAAAAAAAAAAAAAAAAAAMHx8fLy8fDy8aEAAMDx8QAAAAAAAAAAAAAAAAAAAAAAAMHx8fLxoKHx8ZAAAOHx8QAAAAAAAAAAAAAAAAAAAAAAAKHx8fLhQGHh8nAAAODx8QAAAAAAAAAAAAAAAAAAAAAAAJHx8fLhAEDh4lEAQOHy4QAAAAAAAAAAAAAAAAAAAAAAAGHx8fLhAEHh4VAAUeLy4gAAAAAAAAAAAAAAAAAAAAAAAFHx8fLhMCHh4UAAceLz4gAAAAAAAAAAAAAAAAAAAAAAAEHx8fHxkACg4SAAkvLz0gAAAAAAAAAAAAAAAAAAAAAAAACw8fHx4WAQMQAAkfLz0gAAAAAAAAAAAAAAAAAAAAAAAAAAoeHx8eERAAAAwfPzowAAAAAAAAAAAAAAAAAAAAAAAAAAAHHh8eFxAAAA4vPzowAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
    ["Right Arm"] = { 51, 44, 32, 88, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD+9vPz44MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPPz40MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8/Pj4zMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD19OLj0zIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPT15HPT01MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8PP1cwBTk5NTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8vHUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADx8vVlAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPHy9+YTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8fH252YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADx8fPmtgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPHx8uTnRQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPLx4tTXFgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8fHBxOe4FgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADx8ZFF1ee3FAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8vH05BNEtba2FQAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1+fb4UwCFACRVAAAAAAAAAAAAAAAAAAAAAAAAAAAA+vr39vm0AFQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD6+/r5+eZCFBMAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+vr6+PXz8cERNAAAAAAAAAAAAAAAAAAAAAAAAAAAAPr39PHw8PLy8tIyAAAAAAAAAAAAAAAAAAAAAAAAAAAA8/Hx8PDw8PLy8uEyAAAAAAAAAAAAAAAAAAAAAAAAAPX19PPy8PHx8vLy8oIAAAAAAAAAAAAAAAAAAAAAAAAA9vn69fny8fHx8vLywQAAAAAAAAAAAAAAAAAAAAAA+ff3+fr2+fPx8fHx8/LhAAAAAAAAAAAAAAAAAAAA9/r59/n5+PLz9fLy8fDy9MEAAAAAAAAAAAAAAAAAAPf6+vn5+vn49fL08vLy8fDxwQAAAAAAAAAAAAAAAAAA+fr5+Pr6+vn58vHy8vLy8fLyIQAAAAAAAAAAAAAAAAD29vj5+/r5+frz8PP08/Hy8vKSAAAAAAAAAAAAAAAAAPL3+Pr69/f3+Pbw8vb08fLy8vNiAAAAAAAAAAAAAAAA8/f5+fb1+Pj59vDx9vTy8vPy8dEAAAAAAAAAAAAAAADz9/n49fb4+vn38fD19PLx8fHhcAAAAAAAAAAAAAAAAPH29/b2+fr6+ffy8PHz8fDw8ZEAAAAAAAAAAAAAAAAA9fX29fn6+vr6+vfx8PDw8PDycgAAAAAAAAAAAAAAAAD18fHx9Pn4+vr6+vby8fHx8fHhQQAAAAAAAAAAAAAAAPHy8fHy+Pj5+vr6+vPy8fHx8fHhEAAAAAAAAAAAAAAA8fHx8fH09ff6+vn38vHy8vLy8vGxAAAAAAAAAAAAAADx8fHx8vPz8/n59vTz8fHy8vLy8uJRAAAAAAAAAAAAAPLx8PDx8/Pz9fb29/by8fHx8fHw8LAAAAAAAAAAAAAA8fHw8PHy8vLy9fj49/Tx8fDx8fLiwAAAAAAAAAAAAADy8fDx8fLy8vLz9/b4+vLx8/T1+ONiAAAAAAAAAAAAAADx8PHx8fLy8/H2+fr6+vn6+Pf5+UIAAAAAAAAAAAAAAPHw8fHx8fH08fb6+vr6+vr6+Pf3pAAAAAAAAAAAAAAA8fHw8PHx8PDx9fv6+vr6+vr6+fb2QQAAAAAAAAAAAADy8fDw8PHx8vLy+Pr6+vr6+vr6+vjkYgAAAAAAAAAAAADy8PDw8fHy8vLz+vr6+vr6+vn5+fn6hAAAAAAAAAAAAPLw8PDx8fLz8/P2+fn5+fn5+fn5+vr5VAAAAAAAAAAA8vHw8PHx8vPz8/P5+fn5+fn5+vr6+vr4UgAAAAAAAADy8vDw8fHy8vLx9Pn5+fn5+vr6+vr6+vrnMQAAAAAAAPLy8PDw8fHx8fHz+fn5+vr6+vr6+vr6+vqlAAAAAAAAAPLy8PDw8PDw8fL3+fr7+vr4+Pj4+Pn596MAAAAAAAAA8vLy8fDx8fDx8fH1+Pr6+Pf39/f3+ff0YgAAAAAAAAAAAAAAAAAAAPDx8fT6+vj39/f39/j29eQRAAAAAAAAAAAAAAAAAAAA8PHx8/r5+fj4+Pf49vX1ggAAAAAAAAAAAAAAAAAAAADw8fHz+Pr6+vr6+ff19eQyAAAAAAAAAAAAAAAAAAAAAPHx8fL0+fn5+vr6+fX1oQAAAAAAAAAAAAAAAAAAAAAA8fHx8fLy9fX19fb3+PZAAAAAAAAAAAAAAAAAAAAAAADx8fHx8vL19PX19PLx87EAAAAAAAAAAAAAAAAAAAAAAPLx8fHx8fT09PLx8fHy4IEAAAAAAAAAAAAAAAAAAAAA8vHx8fHx8/Pw8fHx8vjx4TEAAAAAAAAAAAAAAAAAAADy8fHx8fDw8PDx8fLy9PLhgQAAAAAAAAAAAAAAAAAAAPPy8fLy8fDw8PHx8vLy9fHRAAAAAAAAAAAAAAAAAAAA9PHx8vLx8fHx8fHy8vHz8eEAAAAAAAAAAAAAAAAAAAAAAAAAAPLh8fDx8fHw8PDwgAAAAAAAAAAAAAAAAAAAAAAAAAAA8tHh8PDw8PHx8eAwAAAAAAAAAAAAAAAAAAAAAAAAAADx4ZHw8PDw8fHx4RAAAAAAAAAAAAAAAAAAAAAAAAAAAPHxUZDh8PDx8fHxYAAAAAAAAAAAAAAAAAAAAAAAAAAA8fFxAKDw8fHx8fGxAAAAAAAAAAAAAAAAAAAAAAAAAADx8bEAUOHx8fHx8eERAAAAAAAAAAAAAAAAAAAAAAAAAPHBIQBA4fLy8vHx8XEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEDh8vLy8fHx4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOHy8vHx8fHhIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAsfLy8fHx8eFRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACA8fLx8PHx8ZEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEDh8eHg8fHxoQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMOHhwVDx8vGhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4eGRAODy8YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADh4ZAA0fLhcQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOHhkDHg4uFxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA0eFQoeHy4XEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBQUDh4eHhMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABB4eHh4FAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALDh4eGAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4OHhkQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADDh0XEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=" },
    ["Left Leg"] = { 17, 96, 27, 141, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8PHx8vjx8fHx8vcAAAAAAAAAAAAAAAAAAAAA8fHy8fHx8fHy8/YAAAAAAAAAAAAAAAAAAAAA8vLy8/Py8vL09vf0AAAAAAAAAAAAAAAAAAAA8vLy9/Ty8vT8/Pn18vMAAAAAAAAAAAAAAAAA8vL1/fXy8/b/////+/Xz8wAAAAAAAAAAAAAA8fP5//bz8/f///////779fMAAAAAAAAAAAAA8fX9//bz9Pj//////////vfx8QAAAAAAAAAA8vn///b09Pj///////////340WIAAAAAAAAA9v7///b09Pj////////////8pgAAAAAAAAAA+/////b09Pj////////////+2AAAAAAAAAAA/f////b09Pj/////////////6gAAAAAAAPH5//////fz9Pj//////////////EQAAAAAAPP6//////fz8/f//////////////UUAAAAAAPX7//////bz8/b//////////////VUAAAAAAPb6//////by8vX6+vr6+/3//////VUAAAAAAPf6/v/9+PTy8vTz8/Pz8vLz9vv/+0QAAAAAAPb49/Ty8vPy8vPy8/Pz8vLy8vLy5RIAAAAAAPPx8fLy8vTz8vPy8/Py8vLy8vLx4QAAAAAAAPDx8fLy8vTy8/Tz8/T08vHx8vLx4QAAAAAAAPDx8fLy8vTz+v7///////79+fPx4QAAAAAAAPDw8fL5/v31/f/////////////54QAAAAAAAPDw9f3////3/f/////////////+9wAAAAAAAPD0+f7////1+v//////////////9wAAAAAAALHz+f7////29///////////////6AAAAAAAAEGz+f3////59v//////////////5wAAAAAAACFh+Pz////78/r5+Pf29/f4+vz7tgAAAAAAAAAS5vn8/ffy8vLz8/Pz8/Ly8vHykgAAAAAAAAAAo/n08fLy8/Lz8/Py8vLy8vLygQAAAAAAAAAAMuHx8vLy8vLz8/Pz8vLy8vLygAAAAAAAAAAAAODx8vLy8vLz8/Pz8vLy8vLygAAAAAAAAAAAALDy8vLy8vPz8/Pz8/Ly8vLygAAAAAAAAAAAAJDx8vLy8vPz8/Pz8/Py8vLygAAAAAAAAAAAAGDx8vLy8vLz8/Pz8/Py8vLygAAAAAAAAAAAABHh8fLy8vLz8/Pz8/Pz8vLykQAAAAAAAAAAAACh8fLy8vLz8/Pz8/Pz8vLykQAAAAAAAAAAAABg8fLy8vLz8/Pz8/Pz8vLykQAAAAAAAAAAAAAw8fLy8vLz8/Pz8/Pz8vLykQAAAAAAAAAAAAAA0PHy8vLz8/Pz8/Pz8/LyoQAAAAAAAAAAAAAAkPHy8vLy8/Pz8/Pz8/LyoQAAAAAAAAAAAAAAMPHy8vLy8/Pz8/Pz8/PyoQAAAAAAAAAAAAAAANHy8vLy8/Pz8/Pz8/PyoQAAAAAAAAAAAAAAAJDx8vLy8/Pz8/Pz8/PywgAAAAAAAAAAAAAAAFDx8fLy8vPz8/Pz8/Py4gAAAAAAAAAAAAAAACDw8fLy8vLz8/Pz8/Py4gAAAAAAAAAAAAAAAADB8fLy8vLz8/Pz8/Py8hEAAAAAAAAAAAAAAACQ8vLy8vLz8/Pz8/Py8kAAAAAAAAAAAAAAAABA4fHy8vLy8/Pz8/Py8kEAAAAAAAAAAAAAAABA4fHy8vLy8/Pz8/Py8lEAAAAAAAAAAAAAAAAA4fHy8vLy8vPz8/Py8nEAAAAAAAAAAAAAAAAA4PHy8vLy8vPz8/Pz8oEAAAAAAAAAAAAAAAAA4PHy8vLy8vPz8/Pz8oEAAAAAAAAAAAAAAAAA4PHy8vLy8vPz8/Pz8oEAAAAAAAAAAAAAAAAA4PHy8vLy8vLz8/Py8oEAAAAAAAAAAAAAAAAA4PLy8vLy8vLy8vLy8lEAAAAAAAAAAAAAAAAQ4fLy8vLy8vLy8vLy8kEAAAAAAAAAAAAAAABQ4fLy8vLy8vLy8vLy4QAAAAAAAAAAAAAAAACQ8vLy8vLx8vLy8vLysQAAAAAAAAAAAAAAABDh8vLy8vLx8fHy8vLxcQAAAAAAAAAAAAAAAFDy8vLy8vLx8fHy8vLxIAAAAAAAAAAAAAAAAJDy8vLy8vLy8vLy8vLhAAAAAAAAAAAAAAAAAOHy8vLy8vLy8vLy8vGQAAAAAAAAAAAAAAAAQfLy8vLy8vLy8vLy8vBQAAAAAAAAAAAAAAAAkfLy8vLy8vLy8vHy8fEgAAAAAAAAAAAAAAAAwfLy8vLy8vLy8vLy8eEAAAAAAAAAAAAAAAAQ8fLy8vLy8vLy8vLy8dEAAAAAAAAAAAAAAABg8vLy8vLy8vLy8vLy8dEAAAAAAAAAAAAAAACh8vLy8vLy8vLy8vLy8tEAAAAAAAAAAAAAAADh8vLy8vLy8vLy8vLy8uEAAAAAAAAAAAAAAADh8vLy8vLy8vLy8vLy8uEAAAAAAAAAAAAAACDi8vLy8vLy8vLy8vLy8uEAAAAAAAAAAAAAAEDi8vLy8vLy8vLy8vLy8uEQAAAAAAAAAAAAAEDi8vLy8vLy8vLy8vLy8vEwAAAAAAAAAAAAAEDi8vLy8vLy8vLy8vLy8vFAAAAAAAAAAAAAACDh8vLy8vLy8vLy8vLy8vEwAAAAAAAAAAAAAADh8vLy8vLy8vLy8vLy8vEAAAAAAAAAAAAAAADR8vLy8vLy8vLy8vLy8uEAAAAAAAAAAAAAAACR8vLy8vLy8vLy8vLy8tEAAAAAAAAAAAAAAABx8vLy8vLy8vLy8vLy8qEAAAAAAAAAAAAAAABA8vLy8vLy8vLy8vLy8pEAAAAAAAAAAAAAAAAQ8fLy8vLy8vLy8vLy8mEAAAAAAAAAAAAAAAAA4PLy8vLy8vLy8vLy8kEAAAAAAAAAAAAAAAAAkPLy8vLy8vLy8vLy8jAAAAAAAAAAAAAAAAAAUPHy8vLy8vLy8vLy4QAAAAAAAAAAAAAAAAAAAOHy8vLy8vLy8vLy4QAAAAAAAAAAAAAAAAAAANHy8vLy8vLy8vLy0QAAAAAAAAAAAAAAAAAAAJHx8vLy8vLy8vLysQAAAAAAAAAAAAAAAAAAAGHx8fLy8vLy8vLyoQAAAAAAAAAAAAAAAAAAADDx8fLy8vLy8vLykQAAAAAAAAAAAAAAAAAAAADh8vLy8vLy8vLyoQAAAAAAAAAAAAAAAAAAAADA8vLy8vLy8vLyoQAAAAAAAAAAAAAAAAAAAACQ8fHy8vLx8fHx4JAxAAAAAAAAAAAAAAAAAHHw8fHx8fHx8fHx8PHBAAAAAAAAAAAAAAAAANHx8PHy8vLy8vLy8fHhAAAAAAAAAAAAAAAAANDx8vHy8vLy8vLy8fHwUAAAAAAAAAAAAAAAMPDx8fHx8fHx8vLx8fHxkAAAAAAAAAAAAAAAgPDx8fHx8PHx8fLx8fHxwAAAAAAAAAAAAAAAgPHx8fHx8fDx8fHx8fHx0QAAAAAAAAAAAAAAUPHx8fH18vHy8/Lx8fDx0AAAAAAAAAAAAAAAQPHx8fH08fHy8vLx8fHx0QAAAAAAAAAAAAAAMPHx8fL08/Hy8vLx8fHxsQAAAAAAAAAAAAAAANHx8fLz8fDx8vLx8fHxMAAAAAAAAAAAAAAAADDw8PHy8/Dx8fDw8PDxEAAAAAAAAAAAAAAAAADg8PLx8PHx8fHx8PHxUAAAAAAAAAAAAAAAAADA8fLx8fHx8fHx8PHxkAAAAAAAAAAAAAAAAACR8fHy8fHx8fHx8PHxkAAAAAAAAAAAAAAAAADA8fHx8fHx8fHx8PHwUAAAAAAAAAAAAAAAAJHx8fHx9PLx8fHx8fHwQAAAAAAAAAAAAAAAAOHx8fHx9PHx8vLy8fHxQAAAAAAAAAAAAAAAAOHx8fHx9PDx8vLy8fHxQAAAAAAAAAAAAAAAAOHx8fHx9PHx8vLy8fHxQAAAAAAAAAAAAAAAAJDw8PDw9PDx8fHx8PDxQQAAAAAAAAAAAAAAABCw8PDw8PDw8PHx8PHxYQAAAAAAAAAAAAAAAAAg8fHx8PDw8fHw8PHwkAAAAAAAAAAAAAAAAAAw4PHx8fHy8vLy8fDxkQAAAAAAAAAAAAAAAACA8PHx8fHy8vLy8fHxsAAAAAAAAAAAAAAAAACR8fHx8fHy8vLy8vHx0AAAAAAAAAAAAAAAAACR8fHx8fHx8fHw8PHx8SEAAAAAAAAAAAAAAACR8fHx8fDw8PDw8PDw8XAAAAAAAAAAAAAAAACR8PDw8fHx8fHy8vLx8NARAAAAAAAAAAAAAABg8PDx8vHy8vLy8vLy8uFxAAAAAAAAAAAAAABA8PHx8fLy8vLy8vLy8vGhAAAAAAAAAAAAAABA8PHx8vPx8fHx8fHx8fHgAAAAAAAAAAAAAADB8fLy8fDw8PHy8vLx8PDxUAAAAAAAAAAAABDh8fHx8PDx8fHx8fHx8fDwsAAAAAAAAAAAADDx8fHw8fHx8fHy8vLx8fHx4BAAAAAAAAAAADDx8fDx8fHy8vLy8vLy8vLy8XAAAAAAAAAAADDw8fHx8fLy8vLy8vPz8vLy8gAAAAAAAAAAADDw8PHx8vLy8vLy8vLy8vLy8gAAAAAAAAAAABDg8fHx8vLy8vLy8vLy8vLy8gAAAAAAAAAAAADg8PHx8fLy8vLy8fHx8fHx8QAAAAAAAAAAAADg8PHx8fHy8fHx8fLy8vHx8QAAAAAAAAAAAADg8fHx8fHx8fHx8vHx8fHx8QAAAAAAAAAAAADg8fHx8fHx8fHx8fHx8fHx8QAAAAAAAAAAAADh8fHx8fHx8fHx8fHx8fHx8QAAAAAAAAAAAADR8fHx8fHx8fHx8fHx8fHx8AAAAAAAAAAAAADR8fHx8fHx8fDx8fHx8fHw8AAAAAAAAAAAAADA4PHw8fHx8PDw8PDw8PDw8AAAAAAAAAAAAABAwODw8PDw8PDw8PDw8PDw8AAAAAAAAAAAAAAAABAwUHBwcHBwcHBwcHBQMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
    ["Right Leg"] = { 41, 96, 34, 141, "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8vLz8vDx8fEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8vLy9/j28fHxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8fHx9v/++vLx8QAAAAAAAAAAAAAAAAAAAAAAAAAAAAD68vHy8vn///z18fEAAAAAAAAAAAAAAAAAAAAAAAAAAAD+//Ty8vP5////+fHxAAAAAAAAAAAAAAAAAAAAAAAAAP/////28vPz+P////zz8QAAAAAAAAAAAAAAAAAAAAAAAP//////+PPz8/f////+9vEAAAAAAAAAAAAAAAAAAAAA//////////nz8/P2//////nyAAAAAAAAAAAAAAAAAOb7///////////78vPz9f/////69gAAAAAAAAAAAAAAAADo/v//////////+/Ly8vX/////+/gAAAAAAAAAAAAAAAAA+v////////////vy8vL1//////v4AAAAAAAAAAAAAAAAAPr+/////v38+vn28vPy9Pv+///6+PXx8vLyAAAAAAAAAADp/fv29PLy8/Pz8vLy8vPy8vLz8fHw8PLx8gAAAAAAAAAAxPLx8vLy8/Pz8/Ly8vLz8/Lx8fDx8fHy8fEAAAAAAAAAAKHx8fHy8vLz8/Ly8vLy8vLx8fDw8fLy8vLxAAAAAAAAAACh8fHy8vLz8vLy8vPy8fLy8fHw8PDx8vLy8QAAAAAAAAAAkfHy9fj5+/3+/v7+/v38+vLx8PHx8fLy8vEAAAAAAAAAAGH4/v////////////////7y8fDw8fHy8vLxAAAAAAAAAABz+v7////////////////98vHx8fHx8fHy8ZAAAAAAAAAAg/r+/v///////////////fPx8fLx8fHx8fFRAAAAAAAAAIP6/v7///////////////zz8vHy8fHx8vLxQQAAAAAAAABj+v/////////////////88vLx8vHx8fPz8TAAAAAAAAAAU/r//////////////////PLy8fHx8vHx8eEAAAAAAAAAACT5/v////////////////vy8vHx8fLy8fHhAAAAAAAAAAAA5/3////////////////78vLx8fHy8vLy0QAAAAAAAAAAALL19/j5+vv8/P39/f38+fLy8fHx8vLy8qEAAAAAAAAAAACg8fHx8vLy8vLz8/Lx8vHx8fHx8fLy8vKRAAAAAAAAAAAAoPHx8fLy8vLy8vLy8fPw8fHx8fHz8vLykAAAAAAAAAAAAJDx8fHy8vLy8vLy8vHz8PHx8fHx8fLy4ZEAAAAAAAAAAABg8fHx8vLy8vLy8vLx8/Hx8fDw8fHx4eAwAAAAAAAAAAAAUPHy8vLy8vLx8fHx8vLx8/Dw8PDw8IAQAAAAAAAAAAAAAFDy8vLy8vLz8/Py8vLy8fTz8fDx8fEAAAAAAAAAAAAAAABQ8fLy8vLy8/Pz8/Ly8vH18/Hx8fLiAAAAAAAAAAAAAAAAUPHy8vLz8/Pz8/Py8vLx9fPy8vLywgAAAAAAAAAAAAAAAEDx8vLy8/Pz8/Pz8/Ly8fXz8vLy8qEAAAAAAAAAAAAAAAAw8fLy8vPz8/Pz8/Pz8vHz8eHh4eFxAAAAAAAAAAAAAAAAEPHy8vLz8/Pz8/Pz8/Ly8KBQgXAQAAAAAAAAAAAAAAAAAADx8vLy8/Pz8/Pz8/Py8vFAAAAAAAAAAAAAAAAAAAAAAAAA8PLy8vLz8/Pz8/Py8vLxEAAAAAAAAAAAAAAAAAAAAAAAAPHy8vLz8/Pz8/Ly8vLywQAAAAAAAAAAAAAAAAAAAAAAAADx8vLy8/Pz8/Py8vLy8ZAAAAAAAAAAAAAAAAAAAAAAAAAA4fLy8vPz8/Pz8vLy8vFgAAAAAAAAAAAAAAAAAAAAAAAAAOHy8/Lz8/Pz8/Ly8vLxIQAAAAAAAAAAAAAAAAAAAAAAAADh8vLz8/Pz8vLy8vLy4QAAAAAAAAAAAAAAAAAAAAAAAAAA4fLy8/Pz8/Ly8vLy8qEAAAAAAAAAAAAAAAAAAAAAAAAAAOHy8vPz8/Py8vLy8vJxAAAAAAAAAAAAAAAAAAAAAAAAAADh8vLz8/Pz8vLy8vLyQQAAAAAAAAAAAAAAAAAAAAAAAAAA4fLy8/Pz8/Ly8vLy8kEAAAAAAAAAAAAAAAAAAAAAAAAAAOHy8vPz8/Py8vLy8vIRAAAAAAAAAAAAAAAAAAAAAAAAAADh8vLz8/Pz8vLy8vLiAAAAAAAAAAAAAAAAAAAAAAAAAAAA4fLy8/Pz8/Ly8vLy8jAAAAAAAAAAAAAAAAAAAAAAAAAAAOHy8vPz8/Py8vLy8uJAAAAAAAAAAAAAAAAAAAAAAAAAAACx8vLz8/Pz8vLy8vLyUAAAAAAAAAAAAAAAAAAAAAAAAAAAkPLy8vPz8/Ly8vLy8pAAAAAAAAAAAAAAAAAAAAAAAAAAAGDi8vLy8vLy8vLy8vLBAAAAAAAAAAAAAAAAAAAAAAAAAAAQ4fLy8vLy8vLy8vLy8kAAAAAAAAAAAAAAAAAAAAAAAAAAALHy8vLy8vLy8vLy8vKxAAAAAAAAAAAAAAAAAAAAAAAAAABA8fLy8vLy8vLy8vLy8lEAAAAAAAAAAAAAAAAAAAAAAAAAAMDy8vLy8vLy8vLy8vPSEAAAAAAAAAAAAAAAAAAAAAAAAABg8fLy8vLx8vLy8vLy45EAAAAAAAAAAAAAAAAAAAAAAAAAEODx8vLy8vLy8vLy8vLiQQAAAAAAAAAAAAAAAAAAAAAAAACg8fLy8vLy8vLy8vLy8tIAAAAAAAAAAAAAAAAAAAAAAAAAcPHx8vLy8vLy8vLy8vLicQAAAAAAAAAAAAAAAAAAAAAAAEDx8fLy8vLy8vLy8vLy8uEQAAAAAAAAAAAAAAAAAAAAAAAA4fHy8vLy8vLy8vLy8vLzYQAAAAAAAAAAAAAAAAAAAAAAAMHx8fLy8vLy8vLy8vLy8tIAAAAAAAAAAAAAAAAAAAAAAACh8fHy8vLy8vLy8vLy8vLyQQAAAAAAAAAAAAAAAAAAAAAAcPHx8vLy8vLy8vLy8vLy84EAAAAAAAAAAAAAAAAAAAAAAHDx8vLy8vLy8vLy8vLy8vKyAAAAAAAAAAAAAAAAAAAAAABQ8fLy8vLy8vLy8vLy8vLy4gAAAAAAAAAAAAAAAAAAAAAAMPHy8vLy8vLy8vLy8vLy8uIAAAAAAAAAAAAAAAAAAAAAACDx8fLy8vLy8vLy8vLy8vLyIQAAAAAAAAAAAAAAAAAAAAAA4PHy8vLy8vLy8vLy8vLy8jEAAAAAAAAAAAAAAAAAAAAAAKDx8vLy8vLy8vLy8vLy8vIxAAAAAAAAAAAAAAAAAAAAAABg8fLy8vLy8vLy8vLy8vLyMQAAAAAAAAAAAAAAAAAAAAAAEeHy8vLy8vLy8vLy8vLy8jEAAAAAAAAAAAAAAAAAAAAAAACQ8fLy8vLy8vLy8vLy8vIxAAAAAAAAAAAAAAAAAAAAAAAAMfHy8vLy8vLy8vLy8vLyMQAAAAAAAAAAAAAAAAAAAAAAAADB8vLy8vLy8vLy8vLy8TEAAAAAAAAAAAAAAAAAAAAAAAAAcPHy8vLy8vLy8vLy8vIhAAAAAAAAAAAAAAAAAAAAAAAAACHh8vLy8vLy8vLy8vLyEQAAAAAAAAAAAAAAAAAAAAAAAAAAofLy8vLy8vLy8vLy8gAAAAAAAAAAAAAAAAAAAAAAAAAAADHh8vLy8vLy8vLy8uIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwfLy8vLy8vLy8vLhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHDy8vLy8vLy8vLy4QAAAAAAAAAAAAAAAAAAAAAAAAAAAABA8fLy8vLy8vLy8uEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOHy8vLy8vLy8vLhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACQ8vLy8vLy8vLy4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYPHy8vLy8vLy8uEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAACHw8fLy8vLy8vLx4JAQAAAAAAAAAAAAAAAAAAAAAAAAAABg8PHx8vLy8fHx8fDxsQAAAAAAAAAAAAAAAAAAAAAAAAAy8fDw8PDx8fHx8fHx8fFxAAAAAAAAAAAAAAAAAAAAAAAAUPHw8fHx8vLy8vHx8fHw8RAAAAAAAAAAAAAAAAAAAAAAAEDw8fHx8fLy8vLy8fHx8fFAAAAAAAAAAAAAAAAAAAAAAACQ8PHx8fHy8vLy8fHw8fHxQAAAAAAAAAAAAAAAAAAAAAAAwPDx8PHx8fHy8fHx8vHx8WAAAAAAAAAAAAAAAAAAAAAAANDx8fDw8PPy9fLx8vLx8fGQAAAAAAAAAAAAAAAAAAAAAACQ8fHx8fH09fLx8fLy8fHxkAAAAAAAAAAAAAAAAAAAAAAAcPHx8fHx8vXy8fHy8vHx0TAAAAAAAAAAAAAAAAAAAAAAACDh8fHx8fH08vHx8fLx8JEAAAAAAAAAAAAAAAAAAAAAAAAAYeHx8fHy8/by8fHx8PKRAAAAAAAAAAAAAAAAAAAAAAAAAACA8PDw8fLz8fDw8fHykQAAAAAAAAAAAAAAAAAAAAAAAAAAQPHw8PDw8fHw8PHx8rEQAAAAAAAAAAAAAAAAAAAAAAAAAFDx8fDw8fHx8fHx8fHw0EEAAAAAAAAAAAAAAAAAAAAAAAAw8fHw8PHx8fHx8fHx8PHhQAAAAAAAAAAAAAAAAAAAAAAAANDx8PDw8fHx8fHx8fHx4cEAAAAAAAAAAAAAAAAAAAAAAACw8fHx8PHx8fL18fHy8fHhIAAAAAAAAAAAAAAAAAAAAAAAkPHx8fHy8vLy9PHx8fLx8UAAAAAAAAAAAAAAAAAAAAAAAHHx8fHx8vLy8vTx8fHx8eAQAAAAAAAAAAAAAAAAAAAAAABA8fHx8fLy8vHz8fLx8eGQAAAAAAAAAAAAAAAAAAAAAAAAAODw8fHx8fHx8/Hx8OBwAAAAAAAAAAAAAAAAAAAAAAAAABDh8fDw8fHx8fDw8fHQAAAAAAAAAAAAAAAAAAAAAAAAAAAw8PHx8fHy8fHx8PHx4AAAAAAAAAAAAAAAAAAAAAAAAAAAMODw8PHy8vPy8fHw8fFAAAAAAAAAAAAAAAAAAAAAAAAAAADg8PHy8vLy8vLx8fHxkQAAAAAAAAAAAAAAAAAAAAAAAAAAwPHx8fLy8vLx8fHx8cAAAAAAAAAAAAAAAAAAAAAAAAAAAJHx8fHw8PHw8fHx8fHhEQAAAAAAAAAAAAAAAAAAAAAAAADB8PDw8PDw8PDw8fHx4UAAAAAAAAAAAAAAAAAAAAAAAAAA4PDw8fHx8vLx8fHx8eARAAAAAAAAAAAAAAAAAAAAAAAAIOHw8fHy8vLy8vLy8fGwAAAAAAAAAAAAAAAAAAAAAAAAADDw8fHy8vLy8/Ly8/Lx4QAAAAAAAAAAAAAAAAAAAAAAAAAw8PHx8fHx8fHy8fPy8eExAAAAAAAAAAAAAAAAAAAAAAAAUPHw8PHx8fHx8fHx8vLhgQAAAAAAAAAAAAAAAAAAAAAAAJDw8fHx8fHx8fHx8fDx8dEAAAAAAAAAAAAAAAAAAAAAAADh8fDx8vLy8vHx8fHy8fHhEQAAAAAAAAAAAAAAAAAAAABA8PHy8vLy8vLy8vLx8fLx4UEAAADgEAAAAAAAAAAAAAAAYPHy8vLy8/Pz8/Ly8vHx8fBRAAAA8nAAAAAAAAAAAAAAIOHy8vLy8vPz8/Pz8vLy8fHxkQAAAPGxAAAAAAAAAAAAAIDx8vLy8vLy8vLy8vLy8vLy8ZAAAADx4AAAAAAAAAAAAACw8fHy8vLy8vLy8vLy8vLy8vHQAAAA8eAAAAAAAAAAAAAA4PHx8fHx8fHx8fHx8fHx8vLx4QAAAPHxUAAAAAAAAAAAAODx8fHx8fLy8vLx8fHx8fHx8eEgAADx8ZAAAAAAAAAAABDw8fHx8fHx8fHx8fHx8fHx8fHxMAAA8fHAAAAAAAAAAABA8fHx8fHx8fHx8fHx8vHy8vLx8TAAAPHx0AAAAAAAAAAAQPHx8fHx8fHx8fHx8fHy8vLy8fEwAADx8dAAAAAAAAAAAEDx8fHx8fHx8fHx8fHx8vHx8fHhMAAA8PDQAAAAAAAAAAAw8fHx8PDw8PDw8PHw8fHx8fHx4RAAAPDgYAAAAAAAAAAAEODw8PDw8PDw8PDw8PDw8PDwwUAAAAAwAAAAAAAAAAAAAAAQMGBwcICgoKCgoKBwcGAwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" },
} }
local FIGURE = { { "Head", "Head" }, { "Chest", "Chest" }, { "Stomach", "Stomach" }, { "Pelvis", "Pelvis" },
    { "Left Arm", "LeftArm" }, { "Right Arm", "RightArm" }, { "Left Leg", "LeftLeg" }, { "Right Leg", "RightLeg" } }
local TABS = {
    { name = "Aim", subs = {
        { name = "General",
            { title = "Aim", items = {
                { "toggle", "ag_aim", "Enabled", "aim" },
                { "toggle", "ag_usehuman", "Use humanized aim", "humanAim", go = "aim_human" },
                { "combo", "ag_input", "Input", { "Keyboard + mouse", "Controller" }, { "kbm", "controller" }, "inputMode" },
                { "combo", "ag_aimmode", "Activation", { "Hold", "Toggle" }, { "hold", "toggle" }, "aimMode" },
                { "key", "ag_aimkey", "Aim key", "aimKey" },
                { "int", "ag_fov", "FOV", 20, 500, "aimFov" },
                { "toggle", "ag_los", "Visible only", "wallCheck" },
                { "smooth", "ag_smooth", "Smoothing", 1.0, 0.05, "aimSmooth", when = function(c) return c.inputMode ~= "controller" end },
                { "smooth", "ag_padsmooth", "Controller smoothing", 0.4, 0.02, "padSmooth", when = function(c) return c.inputMode == "controller" end },
                { "note", "info", "Run pad_bridge for Matcha so triggers work as the aim key.",
                    when = function(c) return c.inputMode == "controller" end },
            } },
            { title = "Aim visuals", side = "left", items = {
                { "toggle", "ag_showfov", "FOV circle", "showFov", colors = { { "Circle", "fovColor" } } },
                { "toggle", "ag_marker", "Lock marker", "lockMarker", colors = { { "On target", "readyColor" } } },
                { "toggle", "ag_aimpart", "Aim part", "aimPart" },
            } },
            { title = "Target", items = {
                { "figure", "ag_aimbone", "Aim at", "aimBone", FIGURE, art = FIGURE_ART, alias = { hybrid = "Head+Chest" }, levels = true,
                    live = function() return aimState.on and aimState.lock and aimState.best and aimState.best.part end,
                    when = function(c) return c.inputMode ~= "controller" end },
                { "combo", "ag_padbone", "Aim point", { "Body", "Head", "Hybrid" }, { "Chest", "Head", "Head+Chest" }, "padBone",
                    when = function(c) return c.inputMode == "controller" end },
            } },
        },
        { name = "Human",
            { title = "Human aim", items = {
                { "toggle", "ag_human", "Human aim", "humanAim" },
                { "combo", "ag_humanstyle", "Style", { "Subtle", "Natural", "Casual", "Mine", "Custom" },
                    { "subtle", "natural", "casual", "mine", "custom" }, "humanStyle",
                    snap = function()
                        local old = {}
                        for k in pairs(aimState.presets.subtle) do old[k] = cfg[k] end
                        return function() for k, v in pairs(old) do cfg[k] = v end end
                    end },
                { "info", function() return cfg.humanStyle == "mine" and humanInfo() or "" end },
                { "text", "Moves like a hand on a mouse: a short reaction, a curved move that lands a little off, a quick correction, and a slight wobble while holding." },
            } },
            { title = "Styles", items = {
                { "text", "Subtle: fast and tight, barely different from normal aim." },
                { "text", "Natural: average player reaction and accuracy." },
                { "text", "Casual: slower, looser, more correction." },
                { "text", "Mine: your own aim, measured by pHook Aim Profiler." },
                { "text", "Changing Movement or Accuracy in Advanced switches to Custom." },
            } },
        },
        { name = "Advanced",
            { title = "Movement", items = {
                { "range", "ag_hreact", "Reaction", 0, 500, "humanReactMin", "humanReactMax", unit = " ms" },
                { "float", "ag_hspeed", "Move speed", 0.4, 2.5, "humanSpeed" },
                { "float", "ag_hcurve", "Path curve", 0, 2.5, "humanCurve" },
            } },
            { title = "Accuracy", items = {
                { "float", "ag_hmiss", "First move error", 0, 2.5, "humanMiss" },
                { "float", "ag_hover", "Overshoot chance", 0, 1, "humanOver" },
                { "float", "ag_hspot", "Hitbox spread", 0, 1, "humanSpot" },
                { "float", "ag_hdrift", "Hold drift", 0, 1.5, "humanDrift" },
                { "float", "ag_htremor", "Hand tremor (px)", 0, 3, "humanTremor" },
            } },
            { title = "Aim curve", wide = true, fill = true, items = {
                { "curve", "ag_curve", "Curve", "curveX", "curveY", fill = true },
            } },
        },
    } },
    { name = "Visuals", subs = {
        { name = "Players",
            { title = "ESP", side = "left", items = {
                { "toggle", "ag_esp", "Enabled", "enabled", colors = { { "Enemy", "enemyColor" } } },
                { "combo", "ag_box", "Box", { "Corners", "Full", "Off" }, { "corners", "full", "off" }, "boxStyle" },
                { "toggle", "ag_skel", "Skeleton", "skeleton", colors = { { "Skeleton", "skelColor" } } },
                { "combo", "ag_skelstyle", "Skeleton lines", { "Depth", "Thin" }, { "depth", "thin" }, "skelStyle",
                    when = function(c) return c.skeleton end },
                { "chips", "ag_show", "Also show", { { "Box fill", "boxFill" }, { "Head ring", "headCircle" }, { "Distance", "distance" },
                    { "Name", "name" }, { "Status flags", "flags" } } },
            } },
            { title = "Preview", side = "right", items = {
                { "custom", function(card, ui)
                    previewItem = Visuals.preview(vis, ui, card, { name = "Player", weapon = "", flags = { "DOWNED", "CROUCH" } })
                    return previewItem
                end },
                { "button", "ag_layreset", "Reset positions", function() if previewItem then previewItem:set("") end cfg.espLayout = "" end },
            } },
        },
        { name = "Filters",
            { title = "Filters", items = {
                { "toggle", "ag_team", "Show teammates", "teammates", colors = { { "Teammate", "mateColor" } } },
                { "toggle", "ag_dim", "Dim behind cover", "dimHidden", colors = { { "Behind cover", "hiddenColor" } } },
                { "toggle", "ag_fade", "Smooth fades", "fade" },
            } },
            { title = "Range", items = {
                { "int", "ag_maxd", "Max distance", 100, 3000, "maxDistance" },
                { "int", "ag_skeld", "Skeleton distance", 50, 1500, "skelDistance" },
            } },
            { title = "Off-screen", items = {
                { "toggle", "ag_arrows", "Arrows", "offscreen", settings = { { "int", "ag_arrowr", "Ring radius", 80, 500, "arrowRadius" } } },
            } },
        },
        { name = "Crosshair",
            { title = "Crosshair", items = {
                { "toggle", "ag_cross", "Enabled", "cross", colors = { { "Crosshair", "crossColor" }, { "Star", "starColor" }, { "Star inner line", "starInner" } } },
                { "combo", "ag_crossstyle", "Style", { "Star of David", "Cross", "T-shape", "X", "Circle", "Dot" },
                    { "star", "cross", "t", "x", "circle", "dot" }, "crossStyle" },
                { "stepper", "ag_crosssize", "Size", 1, 40, "crossSize", unit = " px" },
                { "stepper", "ag_crossgap", "Gap", 0, 30, "crossGap", unit = " px" },
                { "stepper", "ag_crossthick", "Thickness", 1, 8, "crossThickness", unit = " px" },
                { "toggle", "ag_crossdot", "Centre dot", "crossDot", settings = { { "stepper", "ag_crossdotsize", "Dot size", 1, 10, "crossDotSize", unit = " px" } } },
            } },
            { title = "Look", items = {
                { "toggle", "ag_crossout", "Outline", "crossOutline" },
                { "dial", "ag_crossop", "Opacity", 0.1, 1.0, "crossOpacity", percent = true },
            } },
        },
    } },
    pHookUI.settings({ game = "aegis", cfg = cfg, defaults = DEFAULTS }),
}
local TIPS = {
    inputMode = "Keyboard + mouse uses the normal aim. Controller uses its own aim point and a softer smoothing that blends with the stick (with pad_bridge for Matcha, set Aim key to a trigger).",
    aimMode = "Hold aims while the key is down. Toggle turns aim on with one press and off with the next.",
    aimKey = "The key that activates aim. Click the box, then press a key or mouse button. Esc puts it back to right mouse. Controller triggers work while pad_bridge for Matcha is running.",
    aimFov = "How far from your crosshair, in pixels, a target can be picked.",
    wallCheck = "Only aims at players the game itself sees as uncovered. The game checks this up to about 190 studs: further away nobody counts as visible. Closer than 20 studs always counts as visible.",
    aimSmooth = "0 % snaps onto the target. Higher moves slower and looks more natural.",
    padSmooth = "Smoothing on a controller. Higher is softer; keep it high so it blends with the stick.",
    padBone = "Where the aim goes on a controller. Hybrid picks head or chest at random for each enemy.",
    aimBone = "Click a part to raise its priority: low, medium, max, off. Aim goes for the highest one. With equal ones, each enemy gets one of them at random.",
    lockMarker = "Marks the player the aim is locked onto. Turns green when the crosshair is on the part.",
    aimPart = "Writes the body part the aim is pulling to under the player while it fires. The figure on the Target card lights up the same part.",
    ag_usehuman = "Same as Human aim on the Human page. Turning it on opens that page.",
    humanAim = "Makes the aim move like a person's hand instead of gliding straight onto the target.",
    humanStyle = "A ready-made set of the Advanced values. Pick one, then fine-tune in Advanced.",
    humanReactMin = "The wait before moving. Each lock picks a random time between the two.",
    humanSpeed = "How fast moves are. Far and small targets still take longer than near, big ones.",
    humanCurve = "How much each move arcs instead of going in a straight line.",
    humanMiss = "How far the first move lands from the target before the correction.",
    humanOver = "Chance the first move goes past the target instead of stopping short.",
    humanSpot = "Each lock aims at a slightly different point on the body part, not the exact centre.",
    humanDrift = "Slow wander while holding on a target.",
    humanTremor = "Fast, tiny shake of a real hand, in pixels.",
    curveX = "How hard the aim pulls, from close to your crosshair (left) to the edge of the FOV (right). Up pulls harder. Works with Human aim too. Drag the ball; double-click makes it straight.",
    ag_show = "Extras on every player. Status flags are short tags: downed, crouching, bot.",
    skelStyle = "Depth: bones closer to you are brighter.",
    skelDistance = "Skeletons only draw within this range.",
    offscreen = "Arrows around your crosshair point to enemies off screen.",
    dimHidden = "Enemies the game sees as behind cover switch to the cover colour.",
    fade = "Players fade in instead of popping in, and far ones are fainter.",
    teammates = "Also draws your own team.",
    theme = "Look of everything drawn in the game: boxes, texts and watermark.",
    watermark = "The pHook line with game, time and fps.",
    accent = "Colour used for the menu highlights and the lock marker.",
    cfg_share = "Copies all your settings as a code you can send to someone.",
    cfg_auto = "Loads the selected slot every time the script starts.",
}
local function stopAll()
    running = false
    pcall(function() aimConn:Disconnect() end)
    pcall(function() vis:stop() end)
    if menu then pcall(menu.stop) end
    _G.AegisESP, _G.AegisESP_stop, _G.ChickESP = nil, nil, nil
end
menu = pHookUI.new({ game = "aegis", version = VERSION, owner = OWNER, cfg = cfg,
    tabs = TABS, tips = TIPS, accent = "accent", keyClear = { aimKey = 0x02 },
    about = { "pHook - Aegis " .. VERSION .. ". Made and owned by " .. OWNER .. ".", "Do not reproduce, do not resell.", "Drag any empty spot to move this menu." },
    unload = function() stopAll() end,
    trouble = function() return stats.err or vis.err end,
    session = function()
        local foes, mates = 0, 0
        for _, t in ipairs(targets) do if t.mate then mates = mates + 1 elseif t.enemy then foes = foes + 1 end end
        return { { left = "Enemies alive", right = foes }, { left = "Team alive", right = mates },
            { left = "Mode", right = ffa and "Free for all" or "Teams" } }
    end,
    widgets = { { id = "target", title = "Target", tip = "The enemy closest to your crosshair, inside the aim FOV.", x = 20, y = 90, rows = function()
        local b = aimState.best
        if not b then return { { text = "Nobody in range." } } end
        local names = { LeftArm = "Left arm", RightArm = "Right arm", LeftLeg = "Left leg", RightLeg = "Right leg" }
        local state = b.t.downed and "Downed" or b.t.crouched and "Crouching" or "Standing"
        return { { left = "Player", right = b.t.name }, { left = "Aim at", right = names[b.part] or b.part },
            { left = "Distance", right = math.floor(b.dist + 0.5) .. " studs" }, { left = "State", right = state } }
    end } } })
_G.AegisESP = {
    targets = function() return targets end, teams = function() return teams end, myTeam = function() return myTeamV end,
    ffa = function() return ffa end, stats = function() return stats end, cfg = cfg, visuals = vis, aim = aimState,
    menu = menu,
}
_G.ChickESP = _G.AegisESP
_G.AegisESP_stop = stopAll
print("pHook - AEGIS " .. VERSION)
