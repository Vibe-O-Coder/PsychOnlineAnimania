import backend.Difficulty;
import flixel.FlxCamera;
import flixel.sound.FlxSound;
import online.GameClient;
import substates.PauseSubState;

var track = "";
var onlineMatch = false;
var selectedSkin = null;
var dadPreparedVideo = null;
var dadVideo = null;
var dadVideoReady = false;
var dadVideoWarmed = false;
var dadVideoCue = -1.0;
var dadRepriseAt = -1.0;
var dadVideoDuration = 20633.333;
var dadCameraVisible = true;
var dadStageArrows = false;
var dadPlayerLanes = [];
var dadArrowKickX = 0.0;
var dadArrowKickY = 0.0;
var dadRain = null;
var dadRainTime = 0.0;
var dadGlow = null;
var sceneLayerZoom = 0.0;
var dadAmbience = [];
var beastIcon = null;
var beastPose = "basic";
var beastAge = 0.0;
var hard = false;
var sceneMinZoom = 0.0;
var letterboxCamera = null;
var phoneLanes = [];
var soloLaneSection = null;
var soloLaneBases = [];
var soloLaneMotion = 0.0;
var chroma = null;
var high = null;
var trippy = null;
var freshFiltersLoaded = false;
var atmosphere = null;
var atmosphereSprite = null;
var atmosphereTime = 0.0;
var atmosphereSpeed = 1.0;
var chromaTween = null;
var sideSpeed = [1.0, 1.0];
var speedTween = [null, null];
var customSpeed = false;
var freshSfx = null;
var freshBlackout = null;
var freshDadLayer = -1;
var freshSign = null;
var freshPanel = null;
var freshPanelFrame = 0;
var christmasParents = false;
var duelHint = null;
var duelCross = null;
var duelDots = [];
var duelStripes = [];
var lockedHealthStrip = null;
var lockedHealth = 1.0;
var duelKind = "";
var duelTarget = 0.0;
var duelBeat = 0.0;
var lastCue = -1;
var leftTentacle = true;
var lastRemotePose = null;

function cameraShader(name) {
    if (!game.initLuaShader(name)) return null;
    var shader = game.createRuntimeShader(name);
    var filters = game.camGame.filters == null ? [] : game.camGame.filters.copy();
    filters.push(new ShaderFilter(shader));
    game.camGame.setFilters(filters);
    return shader;
}

function playStageAnimation(character, animation) {
    if (character == null || !character.animExists(animation)) return;
    character.playAnim(animation, true);
    character.specialAnim = true;
}

function setStageIdle(character, suffix) {
    character.idleSuffix = suffix;
    character.specialAnim = false;
    character.recalculateDanceIdle();
    character.dance();
}

function fitSceneLayer(sprite) {
    var camera = game.camGame;
    var zoom = Math.max(camera.zoom, 0.01);
    sprite.scale.set(camera.width * 1.12 / (zoom * sprite.frameWidth),
        camera.height * 1.12 / (zoom * sprite.frameHeight));
    sprite.updateHitbox();
    sprite.setPosition((camera.width - sprite.width) / 2, (camera.height - sprite.height) / 2);
}

function makeSceneLayer(color, ?before) {
    var sprite = new FlxSprite().makeGraphic(1, 1, color);
    sprite.scrollFactor.set();
    sprite.cameras = [game.camGame];
    fitSceneLayer(sprite);
    game.insert(game.members.indexOf(before == null ? game.noteGroup : before), sprite);
    return sprite;
}

function setupAtmosphere(shaderName, ?before) {
    if (!game.initLuaShader(shaderName)) return;
    atmosphere = game.createRuntimeShader(shaderName);
    atmosphereSprite = makeSceneLayer(0xFFDEADB9, before);
    atmosphereSprite.alpha = 0.55;
    atmosphereSprite.shader = atmosphere;
}

function setupChristmasLighting() {
    if (track == "eggnog-animania" && game.initLuaShader("animania-eggnog-tint")) {
        var tint = game.createRuntimeShader("animania-eggnog-tint");
        tint.setFloatArray("blendColor", [125 / 255, 110 / 255, 184 / 255, 0.8]);
        tint.setFloat("hue", -35);
        tint.setFloat("brightness", 1);
        tint.setFloat("contrast", 1);
        game.dad.shader = tint;
        game.boyfriend.shader = tint;
        if (game.gf != null) game.gf.shader = tint;
        // Foreground and crowd receiving the same light in the original stage.
        for (index in [17, 18, 19, 20, 21, 22, 23, 25, 26, 27, 28, 30, 31]) {
            var prop = game.getLuaObject("animaniaProp" + index);
            if (prop != null) prop.shader = tint;
        }
        var snowman = game.getLuaObject("animaniaSnowman");
        if (snowman != null) snowman.shader = tint;
    } else if (track == "winter-horrorland-animania" && game.initLuaShader("animania-winter-tint")) {
        var tint = game.createRuntimeShader("animania-winter-tint");
        tint.setFloat("hue", -10);
        tint.setFloat("saturation", -20);
        game.boyfriend.shader = tint;
    }
}

function onCreate() {
    track = Paths.formatToSongPath(PlayState.SONG.song);
    if (!StringTools.endsWith(track, "-animania")) return;

    onlineMatch = GameClient.isConnected();
    if (!onlineMatch) {
        selectedSkin = ClientPrefs.data.currentSkin;
        ClientPrefs.data.currentSkin = null;
    }

    if (ClientPrefs.data.pauseMusic != "None") {
        var suffix = track == "phone-call-animania" ? "phonecall" : switch (track) {
            case "cocoa-animania", "eggnog-animania", "winter-horrorland-animania": "amtake5";
            default: "amtake1";
        };
        PauseSubState.songName = "breakfast-" + suffix + "/breakfast-" + suffix;
    }
}

function restoreSelectedSkin() {
    if (selectedSkin == null) return;
    if (ClientPrefs.data.currentSkin == null) ClientPrefs.data.currentSkin = selectedSkin;
    selectedSkin = null;
}

function restoreOnlineSinger(primary, id, role, bank) {
    if (primary == null || id == null || !StringTools.startsWith(id, "animania-")) return;

    var skins = [];
    for (sid in game.characters.keys()) {
        var singer = game.characters.get(sid);
        if (singer.isPlayer != primary.isPlayer || !singer.isSkin) continue;
        var key = id + "__" + sid;
        if (bank.get(key) == singer) bank.remove(key);
        skins.push(singer);
        // The native character swap keeps the session's singer, lane and icon linked.
        singer.isSkin = false;
    }
    if (skins.length == 0) return;

    if (skins.indexOf(bank.get(id)) >= 0) bank.remove(id);
    game.triggerEvent("Change Character", role, id, 0);
    for (singer in skins) singer.isSkin = true;
}

function restoreOnlineCast() {
    restoreOnlineSinger(game.boyfriend, PlayState.SONG.player1, "0", game.boyfriendMap);
    restoreOnlineSinger(game.dad, PlayState.SONG.player2, "1", game.dadMap);
    var gfId = PlayState.SONG.gfVersion;
    if (game.gf != null && gfId != null && StringTools.startsWith(gfId, "animania-")
        && game.gf.curCharacter != gfId) game.triggerEvent("Change Character", "2", gfId, 0);
}

function noteSinger(tag, bfSide) {
    if (tag != null && StringTools.startsWith(tag, "characters["))
        return game.characters.get(tag.substring(11, tag.length - 1));
    return bfSide ? game.boyfriend : game.dad;
}

function playChartNoteAnimation(tag, bfSide, kind) {
    var actor = noteSinger(tag, bfSide);
    if (actor == null) return;

    if (kind == "Animania Parents Miss") {
        if (actor.idleSuffix != "-angry") setStageIdle(actor, "-angry");
        return;
    }

    var pose = kind == "Animania Erect Up" ? "erect up" : (bfSide ? "hey" : "laugh");
    // The Online engine may also deliver the callback through the remote note message.
    if (onlineMatch && actor != game.self) {
        if (lastRemotePose != null && lastRemotePose.actor == actor && lastRemotePose.animation == pose
            && lastRemotePose.time == Conductor.songPosition) return;
        lastRemotePose = { actor: actor, animation: pose, time: Conductor.songPosition };
    }
    playStageAnimation(actor, pose);
}

function setSceneBounds() {
    // Usable artwork area for each scene, with padding at the parallax edges.
    var rect = switch (PlayState.curStage) {
        case "animania-mainstageamtake": [-860, -335, 2440, 1345];
        case "animania-serviceenterance": [-1520, -1410, 3275, 1650];
        case "animania-phonecallstreet": [-1800, -550, 1750, 1400];
        case "animania-xmascitymallamtake", "animania-xmascitymallamtakedark": [-2380, -1865, 2340, 710];
        case "animania-xmascitymallnastyamtake": [-2400, -1750, 2200, 500];
        default: null;
    };
    if (rect != null) limitSceneView(rect[0], rect[1], rect[2], rect[3]);
}

function limitSceneView(left, top, right, bottom) {
    var width = right - left;
    var height = bottom - top;
    sceneMinZoom = Math.max(game.camGame.width / width, game.camGame.height / height);
    game.camGame.setScrollBoundsRect(left, top, width, height);
}

function placeLetterboxBelowHud() {
    if (letterboxCamera != null) return;
    var top = game.getLuaObject("animaniaBarTop");
    var bottom = game.getLuaObject("animaniaBarBottom");
    if ((top == null || bottom == null) && track != "dad-battle-animania") return;

    letterboxCamera = new FlxCamera(0, 0, FlxG.width, FlxG.height, 1);
    letterboxCamera.bgColor = 0;
    FlxG.cameras.add(letterboxCamera, false);
    var hudDisplayIndex = FlxG.game.getChildIndex(game.camHUD.flashSprite);
    FlxG.game.setChildIndex(letterboxCamera.flashSprite, hudDisplayIndex);
    if (top != null) top.cameras = [letterboxCamera];
    if (bottom != null) bottom.cameras = [letterboxCamera];
}

function onCreatePost() {
    restoreSelectedSkin();
    track = Paths.formatToSongPath(PlayState.SONG.song);
    if (!StringTools.endsWith(track, "-animania")) return;

    if (onlineMatch) restoreOnlineCast();
    createGlobalCallback("animaniaPlayChartNote", playChartNoteAnimation);

    hard = Difficulty.getString(PlayState.storyDifficulty).toLowerCase() == "hard";
    christmasParents = track == "cocoa-animania" || track == "eggnog-animania";
    if (track == "cocoa-animania") {
        var finishSoloPose = function(animation) {
            if (game.dad.getAnimationName() != animation) return;
            if (animation == "cocoaSoloLookLeft") playStageAnimation(game.dad, "cocoaSoloLeft");
            else if (animation == "cocoaSoloLookRight") playStageAnimation(game.dad, "cocoaSolo");
        };
        if (game.dad.isAnimateAtlas) game.dad.onAtlasAnimationComplete = finishSoloPose;
        else game.dad.animation.onFinish.add(finishSoloPose);
    }
    setSceneBounds();
    placeLetterboxBelowHud();
    soloLaneSection = switch (track) {
        case "bopeebo-animania": { start: 96, end: 128, enter: 16000, exit: 1000, playerX: -150, opponentX: 0, opponentY: 25, playerSize: 1.075, opponentSize: 0.9 };
        case "fresh-animania": { start: 116, end: 174, enter: 14550, exit: 2650, playerX: ClientPrefs.data.middleScroll ? 0 : 20 - FlxG.width / 4, opponentX: -100, opponentY: 0, playerSize: 1.1, opponentSize: 0.65 };
        case "cocoa-animania": { start: 146, end: 184, enter: 1750, exit: 4650, playerX: 20 - FlxG.width / 10, opponentX: -40, opponentY: 0, playerSize: 1.05, opponentSize: 0.95 };
        default: null;
    };

    if (track == "dad-battle-animania") {
        dadStageArrows = !onlineMatch && !game.noModchart && PlayState.playsAsBF();
        setStageIdle(game.boyfriend, "-angry");
        prepareDadBattleVideo();
        dadGlow = game.getLuaObject("animaniaHolyGlow");
        var iconFrames = Paths.getSparrowAtlas("icons/animania-beast-animated");
        if (iconFrames != null && game.iconP2 != null && game.dad.curCharacter == "animania-dad-beast") {
            beastIcon = game.iconP2;
            beastIcon.frames = iconFrames;
            beastIcon.animation.addByPrefix("beast", "beast_", 0);
            beastIcon.animation.play("beast");
        }
        for (name in ["rainAmbience", "carAmbience"]) {
            var asset = Paths.sound("gameplay/stages/serviceEnterance/" + name);
            if (asset == null) continue;
            var ambience = new FlxSound().loadEmbedded(asset, true);
            ambience.volume = 0.1;
            FlxG.sound.list.add(ambience);
            dadAmbience.push(ambience);
        }
    }

    if (track == "fresh-animania") {
        var gf = game.gf;
        if (gf != null) {
            var finishDance = function(animation) {
                if (gf.getAnimationName() != animation) return;
                switch (animation) {
                    case "pre-dance": setStageIdle(gf, "-dance");
                    case "end-dance": setStageIdle(gf, "");
                    case "fresh solo": setStageIdle(gf, "-drop");
                }
            };
            if (gf.isAnimateAtlas) gf.onAtlasAnimationComplete = finishDance;
            else gf.animation.onFinish.add(finishDance);
        }
        freshBlackout = makeSceneLayer(0xFFFFFFFF);
        freshBlackout.color = 0xFF000000;
        freshBlackout.alpha = 0;
        freshSign = game.getLuaObject("animaniaFreshSign");
        freshPanel = game.getLuaObject("animaniaFreshPanel");
        var sound = Paths.inst(track, "-sfx");
        if (sound != null) {
            freshSfx = new FlxSound().loadEmbedded(sound);
            freshSfx.pitch = game.playbackRate;
            FlxG.sound.list.add(freshSfx);
        }
    }

    if (track == "phone-call-animania" && PlayState.curStage == "animania-phonecallstreet") {
        game.dad.scrollFactor.set(0.9, 0.95);
        game.addCharacterToList("animania-tadano-stand", 0);
        game.addCharacterToList("animania-komi-stand", 1);
    }

    if (track == "winter-horrorland-animania" && hard) {
        var hintY = FlxG.height * (ClientPrefs.data.downScroll ? 0.46 : 0.29);
        duelCross = makeDuelCue("mechanincs/FIGHTING_UI");
        duelCross.setPosition((FlxG.width - duelCross.width) / 2, hintY);
        for (i in 0...2) {
            duelDots.push(makeDuelCue("mechanincs/beat-dot"));
            duelStripes.push(makeDuelCue("mechanincs/beat-stripe"));
        }
        duelHint = new FlxText(0, 0, FlxG.width, "", 30);
        duelHint.alignment = "center";
        duelHint.y = hintY - 30;
        duelHint.alpha = 0;
        duelHint.cameras = [game.camHUD];
        game.add(duelHint);
        lockedHealthStrip = new FlxSprite().makeGraphic(1, 1, 0xFF362B4D);
        game.healthBar.insert(2, lockedHealthStrip);
        updateLockedHealth();
    }

    if (!ClientPrefs.data.shaders) return;
    setupChristmasLighting();

    if (track == "dad-battle-animania" || track == "winter-horrorland-animania") {
        chroma = cameraShader("chromaticAbberation");
        if (chroma != null) chroma.setFloat("strength", track == "dad-battle-animania" ? 0.1 : 0);
    }
    if (track == "dad-battle-animania") {
        dadRain = cameraShader("animania-stage-rain");
        if (dadRain != null) {
            dadRain.setFloat("uIntensity", 0.1);
            dadRain.setFloatArray("uRainColor", [0.365, 0.82, 0.608]);
        }
    }
    if (track == "phone-call-animania") {
        var glow = cameraShader("bloom");
        if (glow != null) {
            glow.setFloatArray("blurSize", [50, 50]);
            glow.setFloat("quality", 2);
        }
    }
    if (track == "eggnog-animania") {
        setupAtmosphere("animania-fireflies");
        if (atmosphere != null) {
            atmosphereSpeed = 0.25;
            atmosphereSprite.alpha = 0.7;
            atmosphere.setFloat("iFireflyCount", ClientPrefs.data.lowQuality ? 10 : 20);
            atmosphere.setFloat("iFarFireflyCount", ClientPrefs.data.lowQuality ? 8 : 24);
            atmosphere.setFloat("uFireflySize", 0.01);
            atmosphere.setFloat("uGlowRange", 0.2);
        }
    }
    if (track == "winter-horrorland-animania") {
        setupAtmosphere("animania-snow", game.boyfriendGroup);
        if (atmosphere != null) {
            atmosphere.setInt("iLayers", ClientPrefs.data.lowQuality ? 10 : 18);
            atmosphere.setFloat("iDepth", 0.3);
            atmosphere.setFloat("iWidth", 0.2);
            atmosphere.setFloat("iSpeed", 0.6);
        }
    }
}

function changeChroma(strength, duration, easing) {
    if (chroma == null) return;
    if (track == "winter-horrorland-animania") strength = Math.min(0.32, strength * 0.32);
    if (chromaTween != null) chromaTween.cancel();
    if (duration <= 0) {
        chroma.setFloat("strength", strength);
        return;
    }
    chromaTween = FlxTween.num(chroma.getFloat("strength"), strength, duration,
        { ease: easing }, function(value) { chroma.setFloat("strength", value); });
}

function updateFreshEffects(position) {
    var beat = position / Conductor.crochet;
    if (!freshFiltersLoaded && beat >= 112 && beat < 208 && ClientPrefs.data.shaders) {
        freshFiltersLoaded = true;
        high = cameraShader("high");
        trippy = cameraShader("trippy");
    }
    if (high == null || trippy == null) return;

    var time = position / 1000;
    var intro = FlxEase.sineInOut(Math.min(1, Math.max(0, (position - 112 * Conductor.crochet) / 10000)));
    high.setFloat("iTime", time);
    high.setFloat("effectiveness", beat < 144 ? intro * 0.2 : 0);
    trippy.setFloat("iTime", time);
    trippy.setFloat("darkness", beat < 144 ? intro * 0.5 : (beat < 208 ? 0.4 : 0));
    trippy.setFloat("intensity", beat < 144 ? intro * 2 : (beat < 208 ? 0.95 : 0));
}

function updateFreshPanel() {
    if (freshPanel == null || game.gf == null || game.gf.getAnimationName() != "fresh solo") return;
    var frame = game.gf.isAnimateAtlas ? game.gf.atlas.anim.curFrame : game.gf.animation.curAnim.curFrame;
    if (frame >= 1 && freshPanelFrame < 1) {
        freshPanel.visible = true;
        FlxTween.tween(freshPanel, { y: -580 }, 6, { startDelay: 6, ease: FlxEase.cubeOut });
    }
    if (frame >= 333 && freshPanelFrame < 333) {
        game.remove(freshPanel, true);
        game.insert(game.members.indexOf(game.gfGroup) + 1, freshPanel);
    }
    if (frame >= 369 && freshPanelFrame < 369) {
        game.remove(freshPanel, true);
        game.insert(game.members.indexOf(game.gfGroup), freshPanel);
    }
    if (frame >= 389 && freshPanelFrame < 389)
        FlxTween.tween(freshPanel, { y: -1380 }, 4, { ease: FlxEase.cubeIn });
    freshPanelFrame = frame;
}

function freshLightingBeat(beat) {
    var dad = game.dad;
    var vignette = game.getLuaObject("animaniaProp27");
    switch (beat) {
        case 108:
            freshDadLayer = game.members.indexOf(game.dadGroup);
            game.remove(game.dadGroup, true);
            game.insert(game.members.indexOf(freshBlackout) + 1, game.dadGroup);
            freshBlackout.alpha = 1;
            FlxTween.tween(dad, { alpha: 0 }, 0.8, { startDelay: 1.2, ease: FlxEase.cubeOut });
        case 112:
            FlxTween.cancelTweensOf(dad, ["alpha"]);
            dad.alpha = 1;
            if (freshDadLayer >= 0) {
                game.remove(game.dadGroup, true);
                game.insert(freshDadLayer, game.dadGroup);
                freshDadLayer = -1;
            }
            freshBlackout.alpha = 1;
            FlxTween.tween(freshBlackout, { alpha: 0 }, 7, { ease: FlxEase.smootherStepInOut });
            if (vignette != null) {
                vignette.alpha = 1;
                fadeStageProp("animaniaProp27", 0.8, 12);
            }
            for (i in 22...26) {
                var smoke = game.getLuaObject("animaniaProp" + i);
                if (smoke != null) smoke.alpha = 1;
            }
        case 128:
            if (freshSign != null) FlxTween.tween(freshSign, { y: -350 }, 4, { ease: FlxEase.sineOut });
        case 143:
            if (freshSign != null) FlxTween.tween(freshSign, { y: -1150 }, 7,
                { startDelay: 12, ease: FlxEase.sineIn });
        case 144:
            if (vignette != null) {
                FlxTween.cancelTweensOf(vignette);
                vignette.alpha = 0;
            }
            FlxTween.cancelTweensOf(freshBlackout);
            freshBlackout.color = 0xFFFFFFFF;
            freshBlackout.blend = game.getLuaObject("animaniaProp6").blend;
            freshBlackout.alpha = 1;
            FlxTween.tween(freshBlackout, { alpha: 0 }, 1.2, { ease: FlxEase.sineOut });
            for (i in 22...26) fadeStageProp("animaniaProp" + i, 0, 6);
        case 208:
            fadeStageProp("animaniaProp27", 0.5, 3);
    }
}

function setChristmasNotePose(note) {
    if (note.mustPress || note.gfNote || note.noteType == "No Animation" || note.noteType == "Animania Parents Miss") return;
    var singer = switch (note.noteType) {
        case "Alt Animation": "-alt";
        case "Animania Both": "-both";
        default: "";
    };
    note.animSuffix = singer + (game.dad.idleSuffix == "-angry" ? "-angry" : "");
    // Sustain segments keep the singer's current pose from the head of the note.
    if (note.isSustainNote) note.noAnimation = true;
}

function setFreshNotePose(note) {
    if (note.mustPress || note.gfNote || note.noAnimation) return;
    if (note.animSuffix == "" || note.animSuffix == "-angry") note.animSuffix = game.dad.idleSuffix;
}

function applySpeed(note) {
    if (note == null) return;
    var desired = sideSpeed[note.mustPress ? 0 : 1];
    if (note.multSpeed != desired) note.multSpeed = desired;
}

function changeSpeed(index, value, duration) {
    if (game.songSpeedType == "constant") return;
    customSpeed = true;
    if (speedTween[index] != null) speedTween[index].cancel();
    if (duration <= 0) {
        sideSpeed[index] = value;
        return;
    }
    speedTween[index] = FlxTween.num(sideSpeed[index], value, duration,
        { ease: FlxEase.cubeInOut }, function(current) { sideSpeed[index] = current; });
}

function fadeStageProp(name, alpha, duration) {
    var sprite = game.getLuaObject(name);
    if (sprite != null) FlxTween.tween(sprite, { alpha: alpha }, duration, { ease: FlxEase.sineInOut });
}

function makeDuelCue(image) {
    var sprite = new FlxSprite().loadGraphic(Paths.image(image));
    sprite.scrollFactor.set();
    sprite.cameras = [game.camHUD];
    sprite.visible = false;
    game.add(sprite);
    return sprite;
}

function updateLockedHealth() {
    var healthLimit = 2 - lockedHealth;
    if (game.health > healthLimit) game.health = healthLimit;
    var bar = game.healthBar;
    var width = bar.barWidth * lockedHealth / 2;
    lockedHealthStrip.visible = width > 0;
    if (width <= 0) return;

    if (lockedHealthStrip.scale.x != width || lockedHealthStrip.scale.y != bar.barHeight) {
        lockedHealthStrip.scale.set(width, bar.barHeight);
        lockedHealthStrip.updateHitbox();
    }
    var startX = bar.bg.x + bar.barOffset.x + (bar.leftToRight ? bar.barWidth - width : 0);
    lockedHealthStrip.setPosition(startX, bar.bg.y + bar.barOffset.y);
}

function setDadNotePose(note) {
    if (!note.mustPress || note.gfNote) return;
    if (game.boyfriend.idleSuffix == "-angry") {
        if (note.animSuffix == "" || note.animSuffix == "-alt") note.animSuffix += "-angry";
    } else {
        if (note.animSuffix == "-angry") note.animSuffix = "";
        else if (note.animSuffix == "-alt-angry") note.animSuffix = "-alt";
    }
}

function updateBeastIcon(elapsed) {
    var health = 2 - game.health;
    var next = switch (beastPose) {
        case "basic": health > 1.6 ? "basic-to-win" : (health < 0.6 ? "basic-to-lose" : "basic");
        case "win": health < 1.6 ? "win-to-basic" : "win";
        case "lose": health < 0.4 ? "lose-to-predeath" : (health > 0.6 ? "lose-to-basic" : "lose");
        case "predeath": health > 0.4 ? "predeath-to-lose" : "predeath";
        default: beastPose;
    };
    if (next != beastPose) {
        beastPose = next;
        beastAge = 0;
    }
    var frames = switch (beastPose) {
        case "win": [0, 8, "win"];
        case "win-to-basic": [8, 10, "basic"];
        case "basic-to-lose": [19, 10, "lose"];
        case "lose": [29, 8, "lose"];
        case "lose-to-predeath": [37, 8, "predeath"];
        case "predeath": [45, 12, "predeath"];
        case "predeath-to-lose": [57, 8, "lose"];
        case "lose-to-basic": [65, 10, "basic"];
        case "basic-to-win": [75, 10, "win"];
        default: [18, 1, "basic"];
    };
    beastIcon.animation.curAnim.curFrame = frames[0] + Std.int(beastAge * 24) % frames[1];
    beastAge += elapsed;
    if (beastAge * 24 >= frames[1]) {
        beastPose = frames[2];
        beastAge = 0;
    }
}

function configureDadStrums() {
    if (!dadStageArrows || dadPlayerLanes.length > 0 || game.playerStrums.members.length != 4
        || game.opponentStrums.members.length != 4) return;
    for (i in 0...4) {
        var player = game.playerStrums.members[i];
        dadPlayerLanes.push({ x: player.x, y: player.y, scale: player.scale.x });
        var opponent = game.opponentStrums.members[i];
        opponent.cameras = [game.camGame];
        opponent.scrollFactor.set(1, 1);
        opponent.downScroll = true;
        opponent.forceHide = false;
        opponent.visible = ClientPrefs.data.opponentStrums && !ClientPrefs.data.lowQuality;
        opponent.scale.set(opponent.scale.x * 1.15, opponent.scale.y * 1.15);
        opponent.updateHitbox();
    }
}

function updateDadStrums(elapsed) {
    configureDadStrums();
    if (dadPlayerLanes.length == 0) return;
    var beat = Conductor.songPosition / Conductor.crochet;
    var y = (ClientPrefs.data.downScroll ? FlxG.height - 150 - 600 : 50 - 100);
    var opReveal = Math.min(1, Math.max(0, (beat - 31) / 0.5));
    var kick = Math.max(0, 1 - 12 * elapsed);
    dadArrowKickX *= kick;
    dadArrowKickY *= kick;
    var postVideo = beat >= 284;
    var pulse = postVideo ? Math.max(0, 1 - beat % 2) : 0;
    for (i in 0...4) {
        var opponent = game.opponentStrums.members[i];
        opponent.alpha = opponent.visible ? 0.5 * FlxEase.quadOut(opReveal) : 0;
        opponent.x = -160 + i * opponent.width * 0.94 + dadArrowKickX;
        opponent.y = y - 50 * (1 - FlxEase.circOut(opReveal)) + dadArrowKickY
            + 7.5 * Math.sin(beat + i);

        var player = game.playerStrums.members[i];
        var base = dadPlayerLanes[i];
        var reveal = FlxEase.quadOut(Math.min(1, Math.max(0, beat - 37 - 0.2 * i)));
        if (postVideo) reveal = 1;
        else if (beat >= 223 && beat < 224) reveal = 1 - FlxEase.circOut(beat - 223);
        else if (beat >= 224 && !postVideo) reveal = 0;
        var outro = Math.min(1, Math.max(0, beat - 384));
        player.alpha = reveal * (1 - FlxEase.sineIn(outro));
        player.x = base.x + 50 * (1 - FlxEase.circOut(Math.min(1, Math.max(0, (beat - 37) / 2))));
        player.y = base.y + (beat < 39 ? 50 * (1 - reveal) : 0)
            + (postVideo ? 10.4 * Math.sin(beat * Math.PI + i) : 0)
            + (ClientPrefs.data.downScroll ? 30 : -30) * outro;
        var scale = base.scale * (postVideo ? 0.95 + 0.15 * FlxEase.sineOut(pulse) : 1);
        player.scale.set(scale, scale);
    }
}

function updatePhoneStrums() {
    if (game.noModchart || game.playerStrums.members.length < 4) return;
    var shift = ClientPrefs.data.middleScroll ? 0 : FlxG.width / 2;
    var beat = Conductor.songPosition / Conductor.crochet;
    var entrance = FlxEase.cubeOut(Math.min(1, Math.max(0, (beat - 166 - 2000 / Conductor.crochet) / (1350 / Conductor.crochet))));
    var finalReveal = FlxEase.cubeOut(Math.min(1, Math.max(0, (beat - 232) / (1350 / Conductor.crochet))));
    var outro = FlxEase.smootherStepIn(Math.min(1, Math.max(0, (beat - 332) / 4)));
    if (phoneLanes.length == 0) {
        for (i in 0...4) {
            var player = game.playerStrums.members[i];
            var opponent = game.opponentStrums.members[i];
            FlxTween.cancelTweensOf(player);
            FlxTween.cancelTweensOf(opponent);
            phoneLanes.push({ playerX: player.x, playerY: player.y, opponentX: opponent.x, opponentY: opponent.y });
        }
    }
    for (i in 0...4) {
        var initial = phoneLanes[i];
        var player = game.playerStrums.members[i];
        var opponent = game.opponentStrums.members[i];
        var dy = (ClientPrefs.data.downScroll ? 250 : -250) * outro;
        player.setPosition(initial.playerX - shift, initial.playerY + dy);
        player.alpha = 1 - outro;
        opponent.setPosition(initial.opponentX + shift * (2 - entrance), initial.opponentY + dy);
        if (ClientPrefs.data.opponentStrums) {
            opponent.alpha = (0.5 * entrance + 0.5 * finalReveal) * (1 - outro);
        }
    }
}

function updateSoloLanes() {
    if (game.noModchart || game.playerStrums.members.length < 4) return;
    var beat = Conductor.songPosition / Conductor.crochet;
    var section = soloLaneSection;
    if (beat < section.start && soloLaneBases.length == 0) return;
    if (soloLaneBases.length == 0) {
        for (i in 0...4) {
            var player = game.playerStrums.members[i];
            var opponent = game.opponentStrums.members[i];
            soloLaneBases.push({
                px: player.x, py: player.y, ps: player.scale.x,
                ox: opponent.x, oy: opponent.y, os: opponent.scale.x, oa: opponent.alpha
            });
        }
    }
    var enter = FlxEase.sineInOut(Math.min(1, Math.max(0, (beat - section.start) * Conductor.crochet / section.enter)));
    var leave = FlxEase.cubeOut(Math.min(1, Math.max(0, (beat - section.end) * Conductor.crochet / section.exit)));
    soloLaneMotion = enter * (1 - leave);
    var playerShift = section.playerX;
    if (track == "fresh-animania") {
        var leftEdge = FlxG.width * 0.36;
        playerShift = Math.max(playerShift, Math.min(0, leftEdge - soloLaneBases[0].px));
    }
    for (i in 0...4) {
        var base = soloLaneBases[i];
        var player = game.playerStrums.members[i];
        var opponent = game.opponentStrums.members[i];
        player.x = base.px + playerShift * soloLaneMotion;
        var pulse = track == "bopeebo-animania" ? 0.12 * (1 - beat % 1) : 0;
        var playerScale = base.ps * (1 + (section.playerSize - 1 + pulse) * soloLaneMotion);
        player.scale.set(playerScale, playerScale);
        opponent.setPosition(base.ox + section.opponentX * soloLaneMotion, base.oy + section.opponentY * soloLaneMotion);
        var opponentScale = base.os * (1 + (section.opponentSize - 1) * soloLaneMotion);
        opponent.scale.set(opponentScale, opponentScale);
        opponent.alpha = base.oa * (1 - 0.25 * soloLaneMotion);
    }
}

function placeFreshSoloHud() {
    if (letterboxCamera == null) return;
    for (name in ["Top", "Bottom", "Stripe1", "Stripe2", "Stripe3", "Banner"]) {
        var sprite = game.getLuaObject("animaniaSolo" + name);
        if (sprite != null) sprite.cameras = [letterboxCamera];
    }
    var banner = game.getLuaObject("animaniaSoloBanner");
    var firstLane = game.getPlayerStrums().members[0];
    if (banner != null && firstLane != null) {
        var scale = Math.min(banner.scale.x, Math.max(1, firstLane.x + 76) / banner.frameWidth);
        banner.scale.set(scale, scale);
        banner.updateHitbox();
        banner.y = (FlxG.height - banner.height) / 2;
    }
}

function prepareDadBattleVideo() {
    var priorVideo = game.videoCutscene;
    var priorCutscene = game.inCutscene;
    var priorPause = game.canPause;
    var clip = game.startVideo("animania-dadbattle-silent", true, false, false, false);
    game.videoCutscene = priorVideo;
    game.inCutscene = priorCutscene;
    game.canPause = priorPause;
    if (clip == null) return;
    game.remove(clip, true);
    dadPreparedVideo = clip;
    clip.visible = false;
    clip.cameras = [letterboxCamera];
    clip.videoSprite.bitmap.rate = game.playbackRate;
    clip.videoSprite.bitmap.onFormatSetup.add(function() {
        dadVideoReady = true;
        // Let VLC decode the first frames before parking the video at the opening.
        new FlxTimer().start(0.08, function(timer) {
            if (dadPreparedVideo != clip) return;
            clip.pause();
            dadVideoWarmed = true;
        });
    });
    clip.videoSprite.bitmap.onEncounteredError.add(function(error) {
        if (dadPreparedVideo == clip) {
            dadPreparedVideo = null;
            clip.destroy();
        } else if (dadVideo == clip) closeDadVideo();
    });
}

function finishDadBattleVideo(clip) {
    if (dadVideo != clip) return;
    dadVideo = null;
    if (game.videoCutscene == clip) game.videoCutscene = null;
    game.camGame.visible = dadCameraVisible;
}

function startDadReprise() {
    setStageIdle(game.boyfriend, "");
    for (note in game.notes.members) if (note != null) setDadNotePose(note);
    setStageIdle(game.dad, "-alt");
    fadeStageProp("animaniaRedOverlay", 0, 8);
    fadeStageProp("animaniaHolyGlow", 0.6, 3);
    new FlxTimer().start(20.75, function(timer) {
        fadeStageProp("animaniaHolyGlow", 0, 6);
    });
    changeChroma(0, 8, FlxEase.sineInOut);
}

function closeDadVideo() {
    var clip = dadVideo;
    if (clip == null) return;
    finishDadBattleVideo(clip);
    clip.finishCallback = null;
    clip.destroy();
}

function showDadBattleVideo(time) {
    if (dadVideoCue >= 0) return;
    dadVideoCue = time;
    dadRepriseAt = time + dadVideoDuration;
    var clip = dadPreparedVideo;
    if (clip == null || Conductor.songPosition >= dadRepriseAt) return;
    dadPreparedVideo = null;
    dadVideo = clip;
    dadCameraVisible = game.camGame.visible;
    game.camGame.angle = 0;
    // Video, notes and the reprise follow the music clock independently of decoder callbacks.
    game.videoCutscene = clip;
    game.add(clip);
    clip.finishCallback = function() { finishDadBattleVideo(clip); };
    if (dadVideoWarmed) clip.resume();
}

function updateDadBattleVideo() {
    if (dadRepriseAt < 0) return;
    var position = Conductor.songPosition;
    if (position >= dadRepriseAt) {
        closeDadVideo();
        dadRepriseAt = -1;
        startDadReprise();
    } else if (dadVideo != null && dadVideoReady && !dadVideo.visible) {
        var elapsed = Math.max(0, position - dadVideoCue);
        if (elapsed > 200) dadVideo.videoSprite.bitmap.position = elapsed / dadVideoDuration;
        dadVideo.visible = true;
        game.camGame.visible = false;
    }
}


function hitAutomaticNote(args) {
    var time = Math.max(0, Std.parseFloat(args[0]) + ClientPrefs.data.noteOffset);
    var lane = Std.parseInt(args[1]);
    var player = lane < 4;
    for (note in game.notes.members) {
        if (note == null || note.noteType != "Animania Bope" || note.noteData != lane % 4
            || note.mustPress != player || Math.abs(note.strumTime - time) > 1) continue;

        note.wasGoodHit = true;
        note.blockHit = true;
        note.visible = false;
        break;
    }

    var side = player ? game.playerStrums : game.opponentStrums;
    var receptor = side.members[lane % 4];
    if (receptor != null) {
        receptor.playAnim(args[4] == "1" ? "pressed" : "confirm", true);
        receptor.resetAnim = 0.15;
    }
    if (args[2] == "") return;
    var character = player ? game.boyfriend : game.dad;
    playStageAnimation(character, args[2]);
    if (character != null) character.holdTimer = -Std.parseFloat(args[3]);
}

function beginDuel(kind, beats, time) {
    if (duelHint == null || duelKind != "") return;
    duelKind = kind;
    duelBeat = Conductor.crochet;
    duelTarget = (Math.floor(time / duelBeat) + beats + 1) * duelBeat;
    leftTentacle = FlxG.random.bool(50);
    lastCue = -1;
    FlxTween.cancelTweensOf(duelHint);
    duelHint.alpha = 1;
    duelCross.visible = true;
    if (kind == "dodge") fadeStageProp("animaniaSnowman", 0.4, 0.25);
}

function finishDuel(success, timingMs) {
    var kind = duelKind;
    duelKind = "";
    duelCross.visible = false;
    for (i in 0...2) {
        duelDots[i].visible = false;
        duelStripes[i].visible = false;
    }
    duelHint.text = success ? (kind == "dodge" ? "DODGED!" : "HIT!") : "MISSED";
    FlxTween.cancelTweensOf(duelHint);
    FlxTween.tween(duelHint, { alpha: 0 }, 0.5);
    if (kind == "dodge") {
        var tag = leftTentacle ? "animaniaTentacleLeft" : "animaniaTentacleRight";
        var tentacle = game.getLuaObject(tag);
        if (tentacle != null) {
            tentacle.alpha = 1;
            tentacle.playAnim("attack", true);
            FlxTween.tween(tentacle, { alpha: 0 }, 0.75);
        }
        fadeStageProp("animaniaSnowman", 1, 0.45);
        var lowHealth = game.health <= 0.5;
        var animation = success ? (lowHealth ? "parry" : "dodge1") : (leftTentacle ? "left hit" : "right hit");
        playStageAnimation(game.boyfriend, animation);
        FlxG.sound.play(Paths.sound(success ? (lowHealth ? "mechanics/parry" : "mechanics/dodge") : "mechanics/bfhit"));
        if (success && lowHealth) game.health += 0.45;
        if (!success) {
            game.health -= 0.4;
            game.camGame.shake(0.005, 0.15);
        }
    } else {
        if (success) {
            var rating = Conductor.judgeNote(game.ratingsData, timingMs / game.playbackRate).name;
            var unlock = switch (rating) {
                case "sick": 0.5;
                case "good": 0.335;
                case "bad": 0.05;
                default: 0.15;
            };
            lockedHealth = Math.max(0, lockedHealth - unlock);
            playStageAnimation(game.boyfriend, "attack");
            playStageAnimation(game.dad, "hit");
            FlxG.sound.play(Paths.sound("mechanics/attack"));
            game.health += 0.35;
            game.camGame.shake(0.005, 0.15);
        } else {
            playStageAnimation(game.boyfriend, "singLEFTmiss");
            FlxG.sound.play(Paths.sound("mechanics/failed"));
        }
    }
}

function updateDuel() {
    var remaining = (duelTarget - Conductor.songPosition) / duelBeat;
    var canHit = remaining <= 0.65 && remaining >= -0.5;
    if ((game.cpuControlled && remaining <= 0) || (FlxG.keys.justPressed.SPACE && canHit)) {
        finishDuel(true, game.cpuControlled ? 0 : Math.abs(remaining * duelBeat));
        return;
    }
    if (remaining < -0.5) {
        finishDuel(false, 0);
        return;
    }
    var centerX = FlxG.width / 2;
    var centerY = duelCross.y + duelCross.height / 2;
    var finalBeat = remaining <= 1;
    var distance = 180 * (finalBeat ? Math.max(0, remaining) : remaining - Math.floor(remaining));
    for (i in 0...2) {
        var dot = duelDots[i];
        var stripe = duelStripes[i];
        var x = centerX + (i == 0 ? -distance : distance);
        dot.visible = !finalBeat;
        stripe.visible = finalBeat;
        dot.setPosition(x - dot.width / 2, centerY - dot.height / 2);
        stripe.setPosition(x - stripe.width / 2, centerY - stripe.height / 2);
    }
    var count = Math.ceil(remaining);
    if (count == lastCue) return;
    lastCue = count;
    duelHint.text = (duelKind == "dodge" ? "DODGE" : "ATTACK") + (count > 1 ? "  " + (count - 1) : "  [SPACE]");
    if (count > 0) {
        FlxG.sound.play(Paths.sound("mechanics/cowbell"));
        if (duelKind == "dodge") {
            var tag = leftTentacle ? "animaniaTentacleLeft" : "animaniaTentacleRight";
            var tentacle = game.getLuaObject(tag);
            if (tentacle != null) {
                tentacle.alpha = 1;
                tentacle.playAnim("tick", true);
            }
        }
    }
    if (count == 1 && duelKind == "attack") playStageAnimation(game.boyfriend, "pre attack");
}

function easeByName(name) {
    return switch (name) {
        case "smootherStepInOut": FlxEase.smootherStepInOut;
        case "smootherStepIn": FlxEase.smootherStepIn;
        case "smootherStepOut": FlxEase.smootherStepOut;
        case "sineInOut": FlxEase.sineInOut;
        case "sineOut": FlxEase.sineOut;
        case "cubeOut": FlxEase.cubeOut;
        case "backOut": FlxEase.backOut;
        default: FlxEase.linear;
    };
}

function onEvent(name, command, data, time) {
    if (name == "Play Animation" && data == "dad") {
        if (christmasParents && (command == "singRIGHTmiss" || command == "skibidi")) {
            if (command == "skibidi") setStageIdle(game.dad, "");
            else game.dad.idleSuffix = "-angry";
        } else if (track == "winter-horrorland-animania" && command == "switch") {
            setStageIdle(game.dad, game.dad.idleSuffix == "-alt" ? "" : "-alt");
        } else if (track == "fresh-animania" && (command == "angy" || command == "imok")) {
            setStageIdle(game.dad, command == "angy" ? "-angry" : "");
            for (note in game.notes.members) if (note != null) setFreshNotePose(note);
        }
    }
    if (track == "fresh-animania" && name == "Play Animation" && command == "stop drop dance"
        && data == "girlfriend" && game.gf != null) setStageIdle(game.gf, "");

    if (name != "Animania Scene") return;
    var args = data.split("|");
    switch (command) {
        case "chroma":
            changeChroma(Std.parseFloat(args[0]), Std.parseFloat(args[1]), easeByName(args[2]));
        case "strum speed":
            if (!(onlineMatch && track == "dad-battle-animania"))
                changeSpeed(args[0] == "player" ? 0 : 1, Std.parseFloat(args[1]), Std.parseFloat(args[2]));
        case "dadbattle video":
            showDadBattleVideo(time);
        case "solo":
            if (track == "fresh-animania") placeFreshSoloHud();
            else if (onlineMatch && track == "dad-battle-animania") {
                for (part in ["Top", "Bottom", "Stripe1", "Stripe2", "Stripe3", "Banner"]) {
                    var overlay = game.getLuaObject("animaniaSolo" + part);
                    if (overlay != null) overlay.cameras = [letterboxCamera];
                }
            }
        case "bars":
            placeLetterboxBelowHud();
        case "phone stand":
            limitSceneView(-775, -260, 1200, 1080);
        case "auto note":
            hitAutomaticNote(args);
        case "dodge", "attack":
            beginDuel(command, Std.parseInt(args[0]), time);
    }
}

function onSongStart() {
    if (dadPreparedVideo != null) dadPreparedVideo.play();
    if (freshSfx != null) freshSfx.play();
    for (ambient in dadAmbience) ambient.play(false, FlxG.random.float(0, ambient.length));
}

function onPause() {
    if (freshSfx != null) freshSfx.pause();
    for (ambient in dadAmbience) ambient.pause();
}

function onResume() {
    if (freshSfx != null && !game.startingSong && !game.endingSong) {
        freshSfx.time = FlxG.sound.music.time;
        freshSfx.resume();
    }
    for (ambient in dadAmbience) ambient.resume();
}

function onSpawnNote(note) {
    if (customSpeed) applySpeed(note);
    if (christmasParents) setChristmasNotePose(note);
    if (track == "fresh-animania") setFreshNotePose(note);
    if (track != "dad-battle-animania") return;
    setDadNotePose(note);
    if (!dadStageArrows || note.mustPress) return;
    if (!PlayState.isPlayerNote(note)) {
        // Keep the hit timing and receptor flash without drawing the opponent's incoming notes.
        note.visible = false;
        note.multAlpha = 0;
        note.noteSplashData.disabled = true;
        return;
    }
    note.cameras = [game.camGame];
    note.scrollFactor.set(1, 1);
    note.scale.x *= 1.15;
    if (note.isSustainNote) note.flipY = true;
    else note.scale.y *= 1.15;
    note.updateHitbox();
}

function onUpdate(elapsed) {
    if (christmasParents) {
        for (note in game.notes.members)
            if (note != null && note.alive) setChristmasNotePose(note);
    }
    if (track == "dad-battle-animania") updateDadStrums(elapsed);
    else if (track == "phone-call-animania") updatePhoneStrums();
    else if (soloLaneSection != null) updateSoloLanes();
}

function onUpdatePost(elapsed) {
    if (sceneMinZoom > 0) {
        if (game.camGame.zoom < sceneMinZoom) game.camGame.zoom = sceneMinZoom;
        game.camGame.updateScroll();
    }
    if (track == "dad-battle-animania") updateDadBattleVideo();
    if (game.camGame.zoom != sceneLayerZoom) {
        sceneLayerZoom = game.camGame.zoom;
        if (dadGlow != null) fitSceneLayer(dadGlow);
        if (freshBlackout != null) fitSceneLayer(freshBlackout);
        if (atmosphereSprite != null) fitSceneLayer(atmosphereSprite);
    }
    if (beastIcon != null && beastIcon.animation.curAnim != null) updateBeastIcon(elapsed);
    if (freshSfx != null && game.endingSong && freshSfx.playing) freshSfx.stop();
    if (dadRain != null) {
        var beat = Conductor.songPosition / Conductor.crochet;
        var progress = Math.min(1, Math.max(0, Conductor.songPosition / Math.max(1, game.songLength)));
        dadRainTime += elapsed * (beat >= 284 ? 0.4 : 1);
        dadRain.setFloat("uScale", FlxG.height * game.camGame.zoom / 300);
        dadRain.setFloat("uTime", dadRainTime);
        dadRain.setFloat("uIntensity", 0.1 + 0.2 * progress);
    }
    if (atmosphere != null) {
        atmosphereTime += elapsed * atmosphereSpeed;
        atmosphere.setFloat("iTime", atmosphereTime);
    }
    if (track == "fresh-animania") {
        updateFreshEffects(Conductor.songPosition);
        updateFreshPanel();
    }
    if (duelKind != "") updateDuel();
    if (lockedHealthStrip != null) updateLockedHealth();

    if (!StringTools.endsWith(track, "-animania")) return;
    if (freshSfx != null && freshSfx.playing && FlxG.sound.music.playing && Math.abs(freshSfx.time - FlxG.sound.music.time) > 65)
        freshSfx.time = FlxG.sound.music.time;

    for (note in game.notes.members) {
        if (note == null || !note.alive) continue;
        if (customSpeed) applySpeed(note);
        if (dadStageArrows && note.mustPress
            && (hard || game.boyfriend.idleSuffix == "")) {
            var away = Math.max(0, (note.strumTime - Conductor.songPosition) / Conductor.crochet);
            note.x += Math.min(1, away) * 12 * Math.sin(away * 2.1 + note.noteData * 0.4);
        }
        if (track == "bopeebo-animania" && soloLaneMotion > 0 && note.mustPress) {
            var travel = Math.max(0, (note.strumTime - Conductor.songPosition) / Conductor.crochet);
            note.x += soloLaneMotion * Math.min(1, travel) * 26 * Math.sin(travel * 2.2 + note.noteData * 0.3);
        }
        if (note.noteType == "Animania Solo" && note.mustPress && !note.wasGoodHit
            && !(onlineMatch && track == "dad-battle-animania")) {
            var fade = Math.max(0, 1 - (note.strumTime - Conductor.songPosition) / 500);
            note.alpha *= Math.min(1, Math.max(0, fade * 3 - 0.25));
        }
    }
}

function goodNoteHit(note, character) {
    if (note != null && note.noteType == "Animania Solo" && !note.isSustainNote && note.wasGoodHit
        && PlayState.isPlayerNote(note) && (!onlineMatch || noteSinger(character, true) == game.self)) {
        game.songScore += 800;
        if (onlineMatch) GameClient.send("addScore", 800);
    }
}

function opponentNoteHit(note, character) {
    if (note == null || game.inCutscene) return;
    if (christmasParents && !note.mustPress && note.isSustainNote && !note.gfNote) {
        var singer = noteSinger(character, false);
        var pose = ["singLEFT", "singDOWN", "singUP", "singRIGHT"][note.noteData] + note.animSuffix;
        if (singer != null) {
            var playing = singer.getAnimationName();
            if (playing == pose || playing == pose + "-loop") singer.holdTimer = 0;
        }
    }
    if (onlineMatch) return;
    if (track == "dad-battle-animania" && !ClientPrefs.data.lowQuality) {
        if (game.health > 0.1) {
            var loss = note.isSustainNote ? 0.075 * FlxG.elapsed : 0.0125;
            var multiplier = game.boyfriend.idleSuffix == "-angry" ? Math.max(1, game.health * 0.85) : 1;
            game.health = Math.max(0.1, game.health - loss * multiplier);
        }
        if (!note.isSustainNote) {
            dadArrowKickX = [-25, 0, 0, 35][note.noteData];
            dadArrowKickY = [0, 20, -45, 0][note.noteData];
        }
    } else if (track == "winter-horrorland-animania" && game.health > 0.1) {
        game.health -= note.isSustainNote ? 0.05 * FlxG.elapsed : 0.0075;
    }
}

function onBeatHit() {
    if (freshBlackout != null) freshLightingBeat(game.curBeat);
    if (track == "bopeebo-animania" && game.curBeat == 96) {
        var vignette = game.getLuaObject("animaniaProp27");
        if (vignette != null) {
            vignette.alpha = 0.6;
            fadeStageProp("animaniaProp27", 0, 9);
        }
    }
    if (track == "winter-horrorland-animania" && atmosphere != null) {
        if (game.curBeat == 85) atmosphereSprite.alpha = 0;
        else if (game.curBeat == 86) atmosphere.setFloat("iSpeed", 0.9);
        else if (game.curBeat == 87) {
            atmosphereSprite.color = 0xFFEB6083;
            atmosphere.setFloat("iWidth", 0.65);
            atmosphereSpeed = 5;
            FlxTween.tween(atmosphereSprite, { alpha: 0.7 }, 1.6, { ease: FlxEase.sineInOut });
        } else if (game.curBeat == 216 || game.curBeat == 264) {
            atmosphereSpeed = 0.4;
        } else if (game.curBeat == 240 || game.curBeat == 280) {
            atmosphereSpeed = 3.2;
        }
    }
    if (track == "eggnog-animania") {
        if (game.curBeat == 221) fadeStageProp("animaniaSnowman", 0.4, 0.25);
        else if (game.curBeat == 222) playStageAnimation(game.boyfriend, "snowballed");
        else if (game.curBeat == 226) fadeStageProp("animaniaSnowman", 1, 0.25);
    }
}

function onDestroy() {
    restoreSelectedSkin();
    if (dadVideo != null) dadVideo.finishCallback = null;
    if (dadPreparedVideo != null) {
        dadPreparedVideo.destroy();
        dadPreparedVideo = null;
    }
    if (freshSfx != null) {
        FlxG.sound.list.remove(freshSfx);
        freshSfx.destroy();
    }
    for (ambient in dadAmbience) {
        FlxG.sound.list.remove(ambient);
        ambient.destroy();
    }
    if (letterboxCamera != null && FlxG.cameras.list.indexOf(letterboxCamera) >= 0) {
        FlxG.cameras.remove(letterboxCamera, true);
    }
}
