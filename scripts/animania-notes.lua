local track
local ending = false
local soloFadeTimer = 'animaniaSoloFade'
local phoneTitle = 'animaniaPhoneTitle'
local phoneBlack = 'animaniaPhoneBlack'
local mallBlack = 'animaniaMallBlack'
local phoneStartX

local animations = {
    ['Animania Parents Miss'] = 'singRIGHTmiss',
    ['Animania Cheer'] = 'cheer',
    ['Animania Erect Up'] = 'erect up'
}

local function fullScreenBlack(tag)
    makeLuaSprite(tag, nil, 0, 0)
    makeGraphic(tag, screenWidth, screenHeight, '000000')
    setObjectCamera(tag, 'other')
    addLuaSprite(tag, true)
end

function onCreate()
    track = string.lower(songName or '')
    if track == 'phone call animania' or track == 'dad battle animania' or track == 'winter horrorland animania' then
        setProperty('skipCountdown', true)
    end
end

function onCreatePost()
    if track == 'phone call animania' then
        fullScreenBlack(phoneBlack)
        setProperty('camHUD.alpha', 0)
        makeAnimatedLuaSprite(phoneTitle, 'stages/phoneCallStreet/intro')
        addAnimationByPrefix(phoneTitle, 'title', 'intro text', 24, true)
        scaleObject(phoneTitle, 0.8, 0.8)
        screenCenter(phoneTitle, 'xy')
        setObjectCamera(phoneTitle, 'other')
        setProperty(phoneTitle .. '.alpha', 0)
        addLuaSprite(phoneTitle, true)
    elseif track == 'dad battle animania' then
        setProperty('boyfriend.idleSuffix', '-angry')
        characterDance('boyfriend')
    end
end

local soloLayers = {}
local function cleanSolo()
    for _, tag in ipairs(soloLayers) do
        removeLuaSprite(tag, true)
    end
    soloLayers = {}
end

local function addSoloStrip(tag, x, y, width, height, angle)
    makeLuaSprite(tag, nil, x, y)
    makeGraphic(tag, math.floor(width), math.floor(height), '000000')
    setProperty(tag .. '.angle', angle or 0)
    setObjectCamera(tag, 'hud')
    addLuaSprite(tag, true)
    soloLayers[#soloLayers + 1] = tag
end

function onEvent(name, command, args)
    if name ~= 'Animania Scene' or command ~= 'solo' then return end

    local suffix = args == '-xmas' and '-xmas' or ''
    cancelTimer(soloFadeTimer)
    cancelTimer('animaniaSoloCleanup')
    cleanSolo()

    local shallow = math.floor(screenHeight / 8)
    addSoloStrip('animaniaSoloTop', 0, -shallow, screenWidth, shallow)
    addSoloStrip('animaniaSoloBottom', 0, screenHeight, screenWidth, shallow)
    doTweenY('animaniaSoloTopIn', 'animaniaSoloTop', -shallow * 0.45, 0.25, 'quadOut')
    doTweenY('animaniaSoloBottomIn', 'animaniaSoloBottom', screenHeight - shallow * 0.55, 0.25, 'quadOut')

    local widths = {0.11, 0.05, 0.018}
    for i, w in ipairs(widths) do
        local tag = 'animaniaSoloStripe' .. i
        local x = screenWidth * (0.035 + 0.17 * (i - 1))
        addSoloStrip(tag, x - 150, -screenHeight * 0.3, screenWidth * w, screenHeight * 1.6, -20)
        setProperty(tag .. '.alpha', 0)
        doTweenX(tag .. 'In', tag, x, 0.35, 'quadOut')
        doTweenAlpha(tag .. 'Show', tag, 0.9, 0.25, 'quadOut')
    end

    local banner = 'animaniaSoloBanner'
    makeAnimatedLuaSprite(banner, 'ui/times/solo_time' .. suffix, -120, 0)
    local prefix = suffix == '-xmas' and 'solo_time_eng' or 'solo_time'
    addAnimationByPrefix(banner, 'show', prefix, 48, false)
    scaleObject(banner, 0.75, 0.75)
    screenCenter(banner, 'y')
    setObjectCamera(banner, 'hud')
    addLuaSprite(banner, true)
    soloLayers[#soloLayers + 1] = banner
    playAnim(banner, 'show', true)
    doTweenX('animaniaSoloBannerIn', banner, -100, 0.5, 'cubeOut')
    playSound('gameplay/solo_time/solotime' .. suffix)
    runTimer(soloFadeTimer, 1.25)
end


function onBeatHit()
    if track ~= 'phone call animania' then return end

    if curBeat == 1 then
        playAnim(phoneTitle, 'title', true)
        doTweenAlpha('animaniaPhoneTitleIn', phoneTitle, 1, 2.5, 'backOut')
    elseif curBeat == 11 then
        doTweenAlpha('animaniaPhoneTitleOut', phoneTitle, 0, 2.5, 'backOut')
    elseif curBeat == 13 then
        doTweenAlpha('animaniaPhoneBlackFade', phoneBlack, 0, 2.5, 'backOut')
        phoneStartX = getProperty('boyfriend.x')
        setProperty('boyfriend.x', phoneStartX + 380)
        doTweenX('animaniaPhoneRunIn', 'boyfriend', phoneStartX + 30, 1.45, 'linear')
        playAnim('boyfriend', 'intro', true)
        setProperty('boyfriend.specialAnim', true)
    elseif curBeat == 16 or curBeat == 19 or curBeat == 23 then
        triggerEvent('Screen Shake', '0.8,0.0005', '0.8,0.001')
    elseif curBeat == 31 then
        doTweenAlpha('animaniaPhoneHud', 'camHUD', 1, 0.35, 'sineOut')
    elseif curBeat == 168 then
        doTweenX('animaniaPhoneMove', 'boyfriend', getProperty('boyfriend.x') + 800, 1.35, 'cubeOut')
        setProperty('boyfriend.idleSuffix', '-alt')
    elseif curBeat == 332 then
        doTweenAlpha('animaniaPhoneHudOut', 'camHUD', 0, 1.75, 'smootherStepIn')
    elseif curBeat == 348 then
        cameraFade('game', '000000', 3, false)
    end
end

function onEndSong()
    if ending or not isStoryMode then return Function_Continue end

    if track == 'fresh animania' and checkFileExists('videos/FRESH_CUTSCENE.mp4') then
        ending = true
        doTweenAlpha('animaniaFreshHud', 'camHUD', 0, 0.8, 'sineOut')
        runTimer('animaniaFreshVideo', 1)
        return Function_Stop
    elseif track == 'eggnog animania' then
        ending = true
        fullScreenBlack(mallBlack)
        setProperty(mallBlack .. '.alpha', 0)
        setProperty('canPause', false)
        triggerEvent('Camera Follow Pos', '-550', '-70')
        doTweenZoom('animaniaMallParentsZoom', 'camGame', 1.5, 7.5, 'backOut')
        runTimer('animaniaMallParents', 1.75)
        runTimer('animaniaMallLights', 3.375)
        runTimer('animaniaMallEnd', 6.75)
        return Function_Stop
    end
    return Function_Continue
end

function onTimerCompleted(tag)
    if tag == soloFadeTimer then
        for _, layer in ipairs(soloLayers) do
            doTweenAlpha(layer .. 'Out', layer, 0, 0.5, 'linear')
        end
        runTimer('animaniaSoloCleanup', 0.5)
    elseif tag == 'animaniaSoloCleanup' then
        cleanSolo()
    elseif tag == 'animaniaFreshVideo' then
        if not startVideo('FRESH_CUTSCENE') then endSong() end
    elseif tag == 'animaniaMallParents' then
        triggerEvent('Play Animation', 'endCutscene', 'dad')
        playSound('gameplay/stages/CityMall/parentsPress')
    elseif tag == 'animaniaMallLights' then
        setProperty('camHUD.alpha', 0)
        setProperty(mallBlack .. '.alpha', 1)
        playSound('gameplay/stages/CityMall/lightsOff')
    elseif tag == 'animaniaMallEnd' then
        setProperty('canPause', true)
        endSong()
    end
end

function onTweenCompleted(tag)
    if tag == 'animaniaPhoneTitleOut' then
        removeLuaSprite(phoneTitle, true)
    elseif tag == 'animaniaPhoneBlackFade' then
        removeLuaSprite(phoneBlack, true)
    elseif tag == 'animaniaPhoneRunIn' then
        doTweenX('animaniaPhoneStop', 'boyfriend', phoneStartX, 0.5, 'cubeOut')
    end
end

local function playSpecial(character, kind, sustain)
    local anim = animations[kind]
    if sustain or not anim then return end
    playAnim(character, anim, true)
    setProperty(character .. '.specialAnim', true)
end

function goodNoteHit(id, direction, kind, sustain)
    playSpecial('boyfriend', kind, sustain)
end

function opponentNoteHit(id, direction, kind, sustain)
    playSpecial('dad', kind, sustain)
end
