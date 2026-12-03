import objects.Character;

var puddles = [];
var puddleShader = null;
var rays = null;
var raysShader = null;
var glow = null;
var lightTime = 0.0;

function onCreatePost() {
    if (!ClientPrefs.data.shaders || ClientPrefs.data.lowQuality) return;

    if (game.initLuaShader("animania-dadbattle-puddle")) {
        puddleShader = game.createRuntimeShader("animania-dadbattle-puddle");
        var actors = [game.boyfriend, game.dad];
        var floors = [game.stageData.boyfriend[1], game.stageData.opponent[1]];
        for (index in 0...actors.length) {
            var actor = actors[index];
            var mirror = new Character(actor.x, actor.y, actor.curCharacter, actor.isPlayer);
            mirror.active = false;
            mirror.visible = false;
            mirror.cameras = [game.camGame];
            mirror.shader = puddleShader;
            game.insert(game.members.indexOf(game.boyfriendGroup), mirror);
            puddles.push({ source: actor, sprite: mirror, floor: floors[index] });
        }
    }

    glow = game.getLuaObject("animaniaHolyGlow");
    if (glow != null && game.initLuaShader("animania-dadbattle-rays")) {
        raysShader = game.createRuntimeShader("animania-dadbattle-rays");
        rays = new FlxSprite().makeGraphic(1, 1, 0xFFFFFFFF);
        rays.scrollFactor.set();
        rays.cameras = [game.camGame];
        rays.shader = raysShader;
        var additiveMist = game.getLuaObject("animaniaProp2");
        if (additiveMist != null) rays.blend = additiveMist.blend;
        rays.visible = false;
        game.insert(game.members.indexOf(glow), rays);
    }
}

function syncPuddle(puddle, hidden) {
    var actor = puddle.source;
    var mirror = puddle.sprite;
    mirror.visible = !hidden && actor.visible && actor.alpha > 0 && !actor.isAnimationNull();
    if (!mirror.visible) return;

    var pose = actor.getAnimationName();
    if (mirror.getAnimationName() != pose) mirror.playAnim(pose, true);
    if (actor.isAnimateAtlas && mirror.isAnimateAtlas) {
        if (mirror.atlas.anim.curFrame != actor.atlas.anim.curFrame)
            mirror.atlas.anim.curFrame = actor.atlas.anim.curFrame;
    } else if (actor.animation.curAnim != null && mirror.animation.curAnim != null) {
        if (mirror.animation.curAnim.curFrame != actor.animation.curAnim.curFrame)
            mirror.animation.curAnim.curFrame = actor.animation.curAnim.curFrame;
    }

    var compression = 0.75;
    var pivotY = actor.y - actor.offset.y + actor.origin.y;
    mirror.setPosition(actor.x + Math.sin(lightTime * 3) * 2,
        actor.y + (puddle.floor - pivotY) * (1 + compression));
    mirror.scale.set(actor.scale.x, -actor.scale.y * compression);
    mirror.origin.copyFrom(actor.origin);
    mirror.offset.copyFrom(actor.offset);
    mirror.scrollFactor.copyFrom(actor.scrollFactor);
    mirror.angle = -actor.angle;
    mirror.flipX = actor.flipX;
    mirror.flipY = actor.flipY;
    mirror.alpha = actor.alpha * 0.38;
}

function onUpdatePost(elapsed) {
    if (puddles.length == 0 && rays == null) return;
    var hidden = game.inCutscene || game.isDead || !game.camGame.visible;
    if (!hidden) lightTime += elapsed;
    if (puddleShader != null && !hidden) puddleShader.setFloat("iTime", lightTime);
    for (puddle in puddles) syncPuddle(puddle, hidden);

    if (rays == null) return;
    var sinceReprise = (Conductor.songPosition - 284 * Conductor.crochet) / 1000;
    rays.visible = !hidden && sinceReprise >= 2 && sinceReprise < 26.75;
    if (!rays.visible) return;
    var enter = FlxEase.sineInOut(Math.min(1, (sinceReprise - 2) / 3));
    var leave = FlxEase.sineInOut(Math.max(0, (sinceReprise - 20.75) / 6));
    rays.alpha = 0.1 * enter * (1 - leave);
    if (rays.scale.x != glow.width || rays.scale.y != glow.height) {
        rays.scale.set(glow.width, glow.height);
        rays.updateHitbox();
    }
    rays.setPosition(glow.x, glow.y);
    raysShader.setFloatArray("resolution", [FlxG.width * 1.5, FlxG.height]);
    raysShader.setFloat("iTime", lightTime);
}
