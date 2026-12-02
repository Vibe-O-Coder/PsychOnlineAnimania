local scenery = {
    {tag = "animaniaProp0", image = "stages/phoneCallStreet/sky", x = -1885.85, y = -831.5, sx = 1.2, sy = 1.2, scrollX = 0.1, scrollY = 0.1, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp1", image = "stages/phoneCallStreet/far building", x = 1268.55, y = 348.7, sx = 1, sy = 1, scrollX = 0.6, scrollY = 0.8, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp2", image = "stages/phoneCallStreet/far city", x = 190.3, y = 111.9, sx = 1, sy = 1, scrollX = 0.8, scrollY = 0.9, kind = "static", low = true, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp3", image = "stages/phoneCallStreet/far-wall", x = 1203.45, y = 724.6, sx = 1, sy = 1, scrollX = 0.8, scrollY = 0.9, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp4", image = "stages/phoneCallStreet/house", x = -1552.5, y = -97.6, sx = 1, sy = 1, scrollX = 0.77, scrollY = 0.9, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp5", image = "stages/phoneCallStreet/bg trees", x = -1467.8, y = -32.6, sx = 1, sy = 1, scrollX = 0.8, scrollY = 0.9, kind = "static", low = true, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp6", image = "stages/phoneCallStreet/back", x = -2000, y = 325, sx = 1, sy = 1, scrollX = 0.9, scrollY = 0.95, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp7", image = "stages/phoneCallStreet/pillar", x = 50, y = -125, sx = 1, sy = 1, scrollX = 1, scrollY = 0.75, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp8", image = "stages/phoneCallStreet/road mirror", x = 898.65, y = 335, sx = 1, sy = 1, scrollX = 0.9, scrollY = 0.95, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp9", image = "stages/phoneCallStreet/bushes right", x = 1251.95, y = 450.75, sx = 1, sy = 1, scrollX = 0.7, scrollY = 0.9, kind = "static", low = nil, anims = nil, start = nil, alpha = nil, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp10", image = "stages/phoneCallStreet/light", x = -1695.65, y = -622.85, sx = 1, sy = 1, scrollX = 0, scrollY = 0.5, kind = "static", low = nil, anims = nil, start = nil, alpha = 0.1, angle = nil, antialias = nil, color = nil, blend = nil, dance = nil},
    {tag = "animaniaProp11", image = "stages/phoneCallStreet/light", x = 0, y = 0, sx = 1280, sy = 1, scrollX = 0, scrollY = 0, kind = "static", low = nil, anims = nil, start = nil, alpha = 0.01, angle = nil, antialias = nil, color = nil, blend = "add", dance = nil},
}
local layerOrder = {"animaniaProp0", "animaniaProp1", "animaniaProp2", "animaniaProp3", "animaniaProp4", "animaniaProp5", "animaniaProp6", "animaniaProp7", "boyfriendGroup", "dadGroup", "animaniaProp8", "animaniaProp9", "animaniaProp10", "animaniaProp11"}
local cameraPoints = { [0] = {220, 790}, [1] = {745, 910}, [2] = {745, 910} }
local standingScenery = {
    {tag = 'animaniaStandHouses', image = 'standUP/houses far', x = 450, y = -75, scale = 1.25, scroll = 0.8, low = true},
    {tag = 'animaniaStandHouse', image = 'house', x = -750, y = -75, scale = 0.55, scroll = 0.85},
    {tag = 'animaniaStandTrees', image = 'bg trees', x = -750, y = -50, scale = 0.55, scroll = 0.9},
    {tag = 'animaniaStandWall', image = 'standUP/backwall', x = -800, y = -265, scale = 0.81, scroll = 0.95},
    {tag = 'animaniaStandMirror', image = 'standUP/road_mirror_2', x = 50, y = 95, scale = 0.81, scroll = 0.945},
    {tag = 'animaniaStandBushes', image = 'bushes right', x = 600, y = 175, scale = 1.1, scroll = 1.05},
}
local standing = false
local stageZoom = 0.65
local isPhone = true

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

    for _, prop in ipairs(standingScenery) do
        if not (prop.low and lowQuality) then
            makeLuaSprite(prop.tag, 'stages/phoneCallStreet/' .. prop.image, prop.x, prop.y)
            scaleObject(prop.tag, prop.scale, prop.scale)
            setScrollFactor(prop.tag, prop.scroll, prop.scroll)
            setProperty(prop.tag .. '.visible', false)
            addLuaSprite(prop.tag, false)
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
    addCharacterToList('animania-tadano-stand', 'boyfriend')
    addCharacterToList('animania-komi-stand', 'dad')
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

local function standUp()
    if standing then return end
    standing = true
    for _, prop in ipairs(scenery) do
        if prop.loaded then setProperty(prop.tag .. '.visible', false) end
    end
    for i = #standingScenery, 1, -1 do
        local prop = standingScenery[i]
        if prop.loaded then
            setProperty(prop.tag .. '.visible', true)
            setObjectOrder(prop.tag, 0)
        end
    end
    triggerEvent('Change Character', '0', 'animania-tadano-stand')
    triggerEvent('Change Character', '1', 'animania-komi-stand')
    setProperty('boyfriend.x', -175)
    setProperty('boyfriend.y', 325)
    setProperty('dad.x', 300)
    setProperty('dad.y', 325)
    for _, tag in ipairs({'animaniaStandMirror', 'animaniaStandBushes'}) do
        setObjectOrder(tag, getObjectOrder('dadGroup') + 1)
    end
    cameraPoints = { [0] = {45, 550}, [1] = {500, 550}, [2] = {255, 500} }
    cameraFlash('game', 'FFFFFF', 1.5)
end

function onEvent(name, command, values)
    if name ~= 'Animania Scene' then return end
    local args = {}
    for value in string.gmatch(values .. '|', '(.-)|') do args[#args + 1] = value end

    if command == 'phone stand' then
        standUp()
    elseif command == 'focus' then
        local target = cameraPoints[tonumber(args[1])] or {0, 0}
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
        tweenValue('animaniaAngle', 'camGame', 'angle', tonumber(args[1]) or 0, tonumber(args[2]) or 0, args[3], doTweenAngle)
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
