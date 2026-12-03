import flixel.sound.FlxSound;
import online.GameClient;

var introPlayed = false;
var introActor = null;
var introAudio = null;
var introCover = null;
var introTimers = [];
var introTweens = [];
var shadow = null;
var snowman = null;
var snowmanX = 0.0;
var boyfriendVisible = true;
var hudAlpha = 1.0;
var canPause = true;
var endDelayed = false;

function introCue(seconds, action) {
    introTimers.push(new FlxTimer().start(seconds, function(timer) { action(); }));
}

function zoomIntro(zoom, seconds, ease) {
    introTweens.push(FlxTween.num(game.camGame.zoom, zoom, seconds, { ease: ease }, function(value) {
        game.defaultCamZoom = value;
        game.camGame.zoom = value;
    }));
}

function moveIntro(x, y, seconds, ease) {
    introTweens.push(FlxTween.tween(game.camFollow, { x: x, y: y }, seconds, { ease: ease }));
}

function setIntroBars(height) {
    var top = game.getLuaObject("animaniaBarTop");
    var bottom = game.getLuaObject("animaniaBarBottom");
    if (top != null) top.y = height - FlxG.height;
    if (bottom != null) bottom.y = FlxG.height - height;
}

function finishIntro() {
    game.boyfriend.visible = boyfriendVisible;
    game.camHUD.alpha = hudAlpha;
    game.canPause = canPause;
    game.inCutscene = false;
    if (snowman != null) snowman.x = snowmanX;
    if (shadow != null) shadow.alpha = 0.9;
    setIntroBars(0);
    freeIntro();
    game.startCountdown();
}

function freeIntro() {
    for (timer in introTimers) timer.cancel();
    for (tween in introTweens) tween.cancel();
    introTimers = [];
    introTweens = [];
    if (introAudio != null) {
        FlxG.sound.list.remove(introAudio);
        introAudio.destroy();
        introAudio = null;
    }
    if (introActor != null) {
        game.remove(introActor, true);
        introActor.destroy();
        introActor = null;
    }
    if (introCover != null) {
        game.remove(introCover, true);
        introCover.destroy();
        introCover = null;
    }
}

function onStartCountdown() {
    if (introActor != null) return Function_Stop;
    if (introPlayed || game.startedCountdown || GameClient.isConnected()
        || PlayState.startOnTime > 0 || PlayState.deathCounter > 0) return Function_Continue;
    introPlayed = true;

    var sound = Paths.sound("songs/lemon-intro");
    if (sound == null) return Function_Continue;
    try {
        // The first pose's feet match the regular BF's stage anchor.
        introActor = new FlxAnimate(27, -265);
        Paths.loadAnimateAtlas(introActor, "stages/xMassCityMallNasty/intro-cutscene");
        introActor.antialiasing = ClientPrefs.data.antialiasing;
        introActor.anim.addBySymbol("intro", "spritemap", 24, false);
        introAudio = new FlxSound().loadEmbedded(sound);
    } catch (error) {
        freeIntro();
        return Function_Continue;
    }
    FlxG.sound.list.add(introAudio);
    introActor.visible = false;
    game.insert(game.members.indexOf(game.boyfriendGroup) + 1, introActor);
    if (ClientPrefs.data.shaders && game.initLuaShader("animania-winter-tint")) {
        var tint = game.createRuntimeShader("animania-winter-tint");
        tint.setFloat("hue", -10);
        tint.setFloat("saturation", -20);
        introActor.shader = tint;
    }

    introCover = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF000000);
    introCover.scrollFactor.set();
    introCover.cameras = [game.camOther];
    game.add(introCover);
    hudAlpha = game.camHUD.alpha;
    canPause = game.canPause;
    boyfriendVisible = game.boyfriend.visible;
    shadow = game.getLuaObject("animaniaProp20");
    snowman = game.getLuaObject("animaniaSnowman");
    if (snowman != null) {
        snowmanX = snowman.x;
        snowman.x += 350;
    }
    game.camHUD.alpha = 0;
    game.inCutscene = true;
    game.canPause = false;
    game.boyfriend.visible = false;
    game.isCameraOnForcedPos = true;
    game.camFollow.setPosition(350, -100);
    game.camGame.snapToTarget();
    introCue(0.15, function() {
        introActor.visible = true;
        introActor.anim.play("intro", true);
        introAudio.play(true);
        introTweens.push(FlxTween.tween(introCover, { alpha: 0 }, 0.5, { ease: FlxEase.sineOut }));
        game.camGame.zoom = 0.8;
        game.defaultCamZoom = 0.8;
        zoomIntro(0.72, 0.75, FlxEase.cubeOut);
    });
    introCue(0.15 + 33 / 24, function() {
        zoomIntro(0.68, 13 / 24, FlxEase.quadInOut);
        moveIntro(470, -150, 13 / 24, FlxEase.quadInOut);
        setIntroBars(65);
    });
    introCue(0.15 + 90 / 24, function() {
        zoomIntro(0.36, 26 / 24, FlxEase.quadInOut);
        moveIntro(-250, -500, 26 / 24, FlxEase.quadInOut);
        setIntroBars(25);
    });
    introCue(0.15 + 97 / 24, function() {
        game.dad.playAnim("trans", true);
        game.dad.specialAnim = true;
    });
    introCue(0.15 + 114 / 24, function() {
        if (shadow != null) {
            shadow.alpha = 0.5;
            introTweens.push(FlxTween.tween(shadow, { alpha: 0.6 }, 1, { ease: FlxEase.bounceIn }));
        }
        game.camGame.shake(0.0025, 0.6);
    });
    introCue(0.15 + 97 / 24 + 36 / 24, function() {
        game.dad.playAnim("singRIGHT-alt", true);
        game.dad.specialAnim = true;
        zoomIntro(0.44, 0.35, FlxEase.backOut);
    });
    introCue(0.15 + 114 / 24 + 1, function() {
        if (shadow != null) introTweens.push(FlxTween.tween(shadow, { alpha: 0.9 }, 25 / 24, { ease: FlxEase.quadOut }));
    });
    introCue(0.15 + 162 / 24, function() {
        introActor.visible = false;
        game.boyfriend.visible = boyfriendVisible;
    });
    introCue(7.8, finishIntro);
    return Function_Stop;
}

function onEndSong() {
    if (endDelayed || GameClient.isConnected()) return Function_Continue;
    endDelayed = true;
    introCue(1, function() { game.endSong(); });
    return Function_Stop;
}

function onDestroy() {
    freeIntro();
}
