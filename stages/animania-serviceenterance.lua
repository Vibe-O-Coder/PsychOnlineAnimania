local scenery = {
    {tag = "animaniaProp0", image = "stages/serviceEnterance/skybox", x = -1250, y = -750, sx = 1, sy = 1, scrollX = 0.5, scrollY = 0.5, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp1", image = "stages/serviceEnterance/city far", x = -1700, y = -1300, sx = 1, sy = 1, scrollX = 0.6, scrollY = 0.7, kind = "animate", low = nil, anims = {{id = "doug", prefix = "city far", indices = "", fps = 24, looped = true, dx = nil, dy = nil}}, start = "doug", alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp2", image = "stages/serviceEnterance/bg_mist", x = -1400, y = -50, sx = 1, sy = 1, scrollX = 0.8, scrollY = 0.8, kind = "static", low = nil, anims = nil, start = nil, alpha = 0.4, angle = nil, antialias = nil, color = nil, blend = "add", dance = nil},
    {tag = "animaniaProp3", image = "stages/serviceEnterance/pillar", x = -1320, y = -350, sx = 1, sy = 1, scrollX = 0.9, scrollY = 0.9, kind = "animate", low = true, anims = {{id = "doug", prefix = "pillar", indices = "", fps = 24, looped = false, dx = nil, dy = nil}}, start = "doug", alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp4", image = "stages/serviceEnterance/bg", x = -1595, y = -1580, sx = 1, sy = 1, scrollX = 0.95, scrollY = 0.95, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaHolyGlow", image = "stages/serviceEnterance/holygrad", x = -500, y = -200, sx = 1, sy = 1, scrollX = 0, scrollY = 0, kind = "static", low = nil, anims = nil, start = nil, alpha = 0, angle = nil, antialias = nil, color = nil, blend = "overlay", dance = nil},
    {tag = "animaniaProp6", image = "stages/serviceEnterance/vending_machine_lights", x = 1370, y = -205, sx = 1, sy = 1, scrollX = 0.95, scrollY = 0.95, kind = "static", low = true, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = "add", dance = nil},
    {tag = "animaniaProp7", image = "stages/serviceEnterance/fg boxes", x = 400, y = 520, sx = 1, sy = 1, scrollX = 1.1, scrollY = 1.1, kind = "animate", low = true, anims = {{id = "y", prefix = "fg boxes", indices = "0,1,2,3,4,5,6,7,8", fps = 24, looped = true, dx = nil, dy = nil}}, start = "y", alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp8", image = "stages/serviceEnterance/rain spritemap", x = -1650, y = 270, sx = 1, sy = 1, scrollX = 1.1, scrollY = 1.1, kind = "animate", low = true, anims = {{id = "y", prefix = "rain spritemap", indices = "", fps = 24, looped = true, dx = nil, dy = nil}}, start = "y", alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp9", image = "stages/serviceEnterance/fg_mist", x = -1450, y = 500, sx = 1, sy = 1, scrollX = 1.2, scrollY = 1.2, kind = "static", low = true, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp10", image = "stages/serviceEnterance/bottom_overlay", x = -1500, y = 500, sx = 1, sy = 1.25, scrollX = 1, scrollY = 1, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = "multiply", dance = nil},
    {tag = "animaniaRedOverlay", image = "stages/serviceEnterance/red_stuff", x = -2400, y = -250, sx = 1, sy = 1, scrollX = 1.1, scrollY = 1.1, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp12", image = "stages/serviceEnterance/bg_cars_assets", x = 0, y = 250, sx = 1, sy = 1, scrollX = 0.9, scrollY = 1, kind = "sparrow", low = true, anims = {{id = "car1", prefix = "car1", indices = "", fps = 24, looped = false, dx = 0, dy = 0}, {id = "car2", prefix = "car2", indices = "", fps = 24, looped = false, dx = 0, dy = 0}, {id = "car3", prefix = "car3", indices = "", fps = 24, looped = false, dx = 0, dy = 0}, {id = "car4", prefix = "car4", indices = "", fps = 24, looped = false, dx = 0, dy = 0}}, start = "car1", alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp13", image = "stages/serviceEnterance/bg_cars_assets", x = 0, y = 250, sx = 1, sy = 1, scrollX = 0.9, scrollY = 1, kind = "sparrow", low = true, anims = {{id = "car1", prefix = "car1", indices = "", fps = 24, looped = false, dx = 0, dy = 0}, {id = "car2", prefix = "car2", indices = "", fps = 24, looped = false, dx = 0, dy = 0}, {id = "car3", prefix = "car3", indices = "", fps = 24, looped = false, dx = 0, dy = 0}, {id = "car4", prefix = "car4", indices = "", fps = 24, looped = false, dx = 0, dy = 0}}, start = "car1", alpha = 0.5, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
}
local layerOrder = {"gfGroup", "animaniaProp0", "animaniaProp1", "animaniaProp2", "animaniaProp13", "animaniaProp3", "animaniaProp12", "animaniaProp4", "animaniaProp6", "boyfriendGroup", "animaniaProp8", "dadGroup", "animaniaProp7", "animaniaProp9", "animaniaProp10", "animaniaRedOverlay", "animaniaHolyGlow"}
local cameraPoints = { [0] = {650, 375}, [1] = {350, 350}, [2] = {2570, 572.613}, newgrounds = {700, -750} }
local stageZoom = 0.46
local isPhone = false

local sceneCreated = false
local bopInterval, bopIntensity = 4, 1
local lastZoom = stageZoom

function onCreate()
    for _, prop in ipairs(scenery) do
        if not (prop.low and lowQuality) then
            if prop.kind == 'animate' then
                makeFlxAnimateSprite(prop.tag, prop.x, prop.y, prop.image)
            elseif prop.kind == 'sparrow' then
                makeAnimatedLuaSprite(prop.tag, prop.image, prop.x, prop.y)
            elseif prop.kind == 'square' then
                makeLuaSprite(prop.tag, nil, prop.x, prop.y)
                makeGraphic(prop.tag, 1, 1, prop.image)
            else
                makeLuaSprite(prop.tag, prop.image, prop.x, prop.y)
            end

            for _, anim in ipairs(prop.anims or {}) do
                if prop.kind == 'animate' then
                    if anim.indices == '' then
                        addAnimationBySymbol(prop.tag, anim.id, anim.prefix, anim.fps, anim.looped)
                    else
                        addAnimationBySymbolIndices(prop.tag, anim.id, anim.prefix, anim.indices, anim.fps, anim.looped)
                    end
                elseif anim.indices == '' then
                    addAnimationByPrefix(prop.tag, anim.id, anim.prefix, anim.fps, anim.looped)
                else
                    addAnimationByIndices(prop.tag, anim.id, anim.prefix, anim.indices, anim.fps, anim.looped)
                end
                if anim.dx and anim.dy then addOffset(prop.tag, anim.id, anim.dx, anim.dy) end
            end
            if prop.start then playAnim(prop.tag, prop.start, true) end

            setScrollFactor(prop.tag, prop.scrollX, prop.scrollY)
            if prop.sx ~= 1 or prop.sy ~= 1 then scaleObject(prop.tag, prop.sx, prop.sy, prop.kind ~= 'animate') end
            if prop.alpha then setProperty(prop.tag .. '.alpha', prop.alpha) end
            if prop.angle then setProperty(prop.tag .. '.angle', prop.angle) end
            if prop.color then setProperty(prop.tag .. '.color', getColorFromHex(prop.color)) end
            if prop.antialias == false then setProperty(prop.tag .. '.antialiasing', false) end
            if prop.blend then setBlendMode(prop.tag, prop.blend) end
            prop.loaded = true
        end
    end

    makeLuaSprite('animaniaZoom', nil, stageZoom, 0)
    for _, name in ipairs({'Top', 'Bottom'}) do
        local tag = 'animaniaBar' .. name
        local y = name == 'Top' and -screenHeight or screenHeight
        makeLuaSprite(tag, nil, 0, y)
        makeGraphic(tag, screenWidth, screenHeight, '000000')
        setObjectCamera(tag, 'other')
    end
end

function onCreatePost()
    local available = { boyfriendGroup = true, dadGroup = true, gfGroup = not isPhone }
    for _, prop in ipairs(scenery) do available[prop.tag] = prop.loaded end
    for i = #layerOrder, 1, -1 do
        local layer = layerOrder[i]
        if available[layer] then setObjectOrder(layer, 0) end
    end
    addLuaSprite('animaniaBarTop', true)
    addLuaSprite('animaniaBarBottom', true)
    if isPhone then
        setScrollFactor('dad', 0.9, 0.95)
    end
    sceneCreated = true
end

local easeNames = {
    linear = 'linear', sine = 'sineInOut', quad = 'quadInOut', cube = 'cubeInOut',
    quart = 'quartInOut', quint = 'quintInOut', smoothStep = 'smoothStepInOut',
    smootherStep = 'smootherStepInOut'
}

local function tweenValue(tag, object, property, value, seconds, ease, tween)
    cancelTween(tag)
    if seconds <= 0 or ease == 'instant' then
        setProperty(object .. '.' .. property, value)
    else
        tween(tag, object, value, seconds, easeNames[ease] or ease or 'linear')
    end
end

function onEvent(name, command, values)
    if name ~= 'Animania Scene' then return end
    local args = {}
    for value in string.gmatch(values .. '|', '(.-)|') do args[#args + 1] = value end

    if command == 'focus' then
        local target = cameraPoints[tonumber(args[1]) or args[1]] or {0, 0}
        local x = target[1] + (tonumber(args[2]) or 0)
        local y = target[2] + (tonumber(args[3]) or 0)
        local time = tonumber(args[4]) or 0
        setProperty('isCameraOnForcedPos', true)
        tweenValue('animaniaFocusX', 'camFollow', 'x', x, time, args[5], doTweenX)
        tweenValue('animaniaFocusY', 'camFollow', 'y', y, time, args[5], doTweenY)
    elseif command == 'zoom' then
        local zoom = tonumber(args[1]) or 1
        if args[2] == 'stage' then zoom = stageZoom * zoom end
        tweenValue('animaniaBaseZoom', 'animaniaZoom', 'x', zoom, tonumber(args[3]) or 0, args[4], doTweenX)
    elseif command == 'bop' then
        bopInterval = math.max(1, tonumber(args[1]) or 4)
        bopIntensity = tonumber(args[2]) or 1
    elseif command == 'bars' then
        local top = math.min(screenHeight * 0.4, math.max(0, tonumber(args[1]) or 0))
        local bottom = math.min(screenHeight * 0.4, math.max(0, tonumber(args[2]) or 0))
        tweenValue('animaniaTop', 'animaniaBarTop', 'y', top - screenHeight, tonumber(args[3]) or 0, args[5], doTweenY)
        tweenValue('animaniaBottom', 'animaniaBarBottom', 'y', screenHeight - bottom, tonumber(args[4]) or 0, args[6], doTweenY)
    elseif command == 'angle' then
        if not getProperty('inCutscene') then
            local angle = math.max(-2, math.min(2, tonumber(args[1]) or 0))
            tweenValue('animaniaAngle', 'camGame', 'angle', angle, tonumber(args[2]) or 0, args[3], doTweenAngle)
        end
    elseif command == 'dadbattle video' then
        cancelTween('animaniaAngle')
        setProperty('camGame.angle', 0)
    elseif command == 'sound' then
        playSound(args[1], tonumber(args[2]) or 1)
    elseif command == 'countdown' then
        local clip = args[1] == 'go' and 'Go' or args[1]
        playSound('week5/intro' .. clip .. '-eggnog')
    end
end

function onUpdatePost()
    if not sceneCreated then return end
    local zoom = getProperty('animaniaZoom.x')
    if zoom ~= lastZoom then
        lastZoom = zoom
        setProperty('defaultCamZoom', zoom)
    end
end

function onBeatHit()
    if curBeat % bopInterval == 0 and bopIntensity > 0 then
        triggerEvent('Add Camera Zoom', tostring(0.015 * bopIntensity), tostring(0.03 * bopIntensity))
    end
    for _, prop in ipairs(scenery) do
        if prop.loaded and prop.dance and curBeat % prop.dance == 0 then
            playAnim(prop.tag, prop.start, true)
        end
    end
end
