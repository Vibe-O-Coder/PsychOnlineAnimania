import flixel.addons.display.FlxBackdrop;
import funkin.audio.FunkinSound;
import funkin.play.stage.ScriptedStage;
import funkin.graphics.shaders.OverlayBlend;
import funkin.Conductor;
import flixel.addons.effects.FlxTrail;
import funkin.play.PauseSubState;
import flixel.group.FlxTypedGroup;
import funkin.play.character.CharacterType;
import funkin.graphics.shaders.DropShadowShader;
import funkin.graphics.shaders.DrowShadowAnimateShader;
import openfl.filters.ShaderFilter;
import funkin.graphics.shaders.AdjustColorShader;
import flixel.addons.display.FlxRuntimeShader;
import funkin.Paths;
import openfl.utils.Assets;

class MainStageAmTake extends ScriptedStage
{
	function new()
	{
		super('mainStageAmTake');
	}

	override function onCreate(e)
	{
		super.onCreate(e);
		PauseSubState.musicSuffix = '-amtake1';
		cameraDance = false;
	}

	var spotlighShits = [];

	var crowd1:FunkinSprite;
	var crowd2:FunkinSprite;
	var crowd3:FunkinSprite;

	var smokes = [];

	var highShader:HighShader;
	var trippyShader:TrippyShader;

	function buildStage()
	{
		spotlighShits = [];
		super.buildStage();

		if (Preferences.shaders)
		{
			bfRim = new DropShadowShader();
			bfRim.setAdjustColor(0, 0, 0, 0);
			bfRim.color = 0xFFB5FBFF;
			bfRim.angle = 90;
			bfRim.distance = 20;
			bfRim.rimAlphaV = .4;

			dadRim = new DropShadowShader();
			dadRim.setAdjustColor(0, 0, 0, 0);
			dadRim.color = 0xFFB5FBFF;
			dadRim.angle = 90;
			dadRim.distance = 20;
			dadRim.rimAlphaV = .4;
		}

		createAllSpotlights();
		setLight(true);
		setSmokeVisible(false);
		smokes = [];
		for (prop in namedProps)
			if (prop.name.indexOf("smoke-") != -1)
				smokes.push(prop);

		getNamedProp("vin1").alpha = 1;
		getNamedProp("vin2").alpha = 0;

		if (!Preferences.lowQuality)
		{
			crowd1 = new FunkinSprite(-1050, 770, Paths.animateAtlas("stages/mainStageAmTake/crowd", "shared"));
			crowd1.anim.addByFrameLabel("y", "crowd1", 1, false);
			crowd1.anim.play("y", true);
			crowd1.scrollFactor.set(1.1, 1.1);
			crowd1.zIndex = 80;
			crowd1.useRenderTexture = true;
			crowd1.applyStageMatrix = true;
			add(crowd1);

			crowd2 = new FunkinSprite(-1100, 750, Paths.animateAtlas("stages/mainStageAmTake/crowd", "shared"));
			crowd2.anims.addByFrameLabel("y", "croud2 bop", 24, false);
			crowd2.anims.addByFrameLabelIndices("dL", "croud2 dance", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14], 24, false);
			crowd2.anims.addByFrameLabelIndices("dR", "croud2 dance", [15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29], 24, false);
			crowd2.anim.play("y", true);
			crowd2.scrollFactor.set(1.2, 1.2);
			crowd2.zIndex = 200;
			crowd2.color = 0xFFAAA9B2;
			namedProps.set("crowdA", crowd2);
			crowd2.useRenderTexture = true;
			crowd2.applyStageMatrix = true;
			add(crowd2);

			crowd3 = new FunkinSprite(-1050, 600, Paths.animateAtlas("stages/mainStageAmTake/crowd", "shared"));
			crowd3.anim.addByFrameLabel("y", "croud3", 24, false);
			crowd3.anim.play("y", true);
			crowd3.scrollFactor.set(1.3, 1.3);
			crowd3.zIndex = 205;
			crowd3.color = 0xFFA29EAF;
			crowd3.useRenderTexture = true;
			crowd3.applyStageMatrix = true;
			add(crowd3);
		}

		refresh();

		if (Preferences.shaders)
		{
			highShader = new HighShader();
			highShader.effectiveness = 0; // 0.25;
			FlxG.camera.addShader(highShader);

			trippyShader = new TrippyShader();
			trippyShader.darkness = 0; // .55;
			trippyShader.intensity = 0; // 5;
			FlxG.camera.addShader(trippyShader);
		}
	}

	function onGameOver(e)
	{
		getBoyfriend().shader = null;
		if (Preferences.shaders)
		{
			FlxG.camera.removeShader(highShader);
			FlxG.camera.removeShader(trippyShader);
		}
	}

	var bfRim;
	var dadRim;

	override function stageFullConstruct():Void
	{
		if (Preferences.shaders)
		{
			getBoyfriend().shader = bfRim;
			bfRim.attachedSprite = getBoyfriend();

			getDad().shader = dadRim;
			dadRim.attachedSprite = getDad();
		}
	}

	function createAllSpotlights()
	{
		for (prop in namedProps)
			if (prop.name.indexOf("stoplight") != -1)
			{
				var uhuh = new SpotlightAccesories("asss", prop);
				spotlighShits.push(uhuh);
				add(uhuh);
			}
	}

	function onUpdate(event)
	{
		super.onUpdate(event);
	
		if (Preferences.shaders)
		{
			if (highShader != null)
				highShader.update(event.elapsed);

			if (trippyShader != null)
				trippyShader.update(event.elapsed * trippyMult);
		}
	
		if (getNamedProp("floorLightsBlendy").alpha > 0)
			getNamedProp("floorLightsBlendy").alpha -= (Conductor.instance.beatLengthMs / 1000) * FlxG.elapsed * 2.2;
		if (getNamedProp("floorLights").alpha > 0)
			getNamedProp("floorLights").alpha -= (Conductor.instance.beatLengthMs / 1000) * FlxG.elapsed * 2.2;

		if (spotlighShits[0].alpha > 0 && !itsSoloTime)
		{
			var alph = spotlighShits[0].alpha;
			alph -= (Conductor.instance.beatLengthMs / 1000) * FlxG.elapsed * 3.3;
			for (s in spotlighShits)
				s.alpha = alph;
		}
		if (PlayState.instance.cameraAngleTween == null)
			FlxG.camera.scrollAngle = FlxMath.lerp(neededAngle, FlxG.camera.scrollAngle, Math.exp(-FlxG.elapsed * 6.125));
	}

	var cameraDance:Bool = false;
	var neededAngle:Float = 0;

	var crowd2Bop:Bool = false;
	var crowd2Right:Bool = false;
	var trippyMult:Float = 1;

	function onBeatHit(event:SongTimeScriptEvent)
	{
		super.onBeatHit(event);

		if ((event.beat > 95 && event.beat < 129 && PlayState.instance.currentSong.id == "bopeebo")
			|| (event.beat > 145 && event.beat < 175 && PlayState.instance.currentSong.id == "fresh"))
			crowd2Bop = true;
		else
			crowd2Bop = false;

		if (allowedColorChange > 0 && event.beat % allowedColorChange == 0)
			setLight();

		neededAngle = (cameraDance) ? ((neededAngle > 0) ? -.5 : .5) : 0;

		if (!Preferences.lowQuality)
		{
			FlxTween.cancelTweensOf(crowd1);
			crowd1.y = 780;
			FlxTween.tween(crowd1, {y: crowd1.y - 10}, .5, {ease: FlxEase.backOut});

			if (crowd2Bop)
				crowd2.anim.play(crowd2Right ? "dL" : "dR", true);
			else
				crowd2.anim.play("y", true);

			crowd3.anim.play("y", true);

			crowd2Right = !crowd2Right;
		}

		if (PlayState.instance.currentSong.id == "fresh")
		{
			if (event.beat == 48)
			{
				itsSoloTime = true;
				projectDad();
				if (Preferences.shaders)
				{
					bfRim.rimAlphaV =0 ;
				}
			}

			if (event.beat == 56)
			{
				itsSoloTime = true;
				setLight();
				if (Preferences.shaders)
				{
					dadRim.rimAlphaV = 0;
				}
				// projectGF();
			}

			if (event.beat == 65)
			{
				itsSoloTime = true;
				// setLight();
				projectGF();
			}

			if (event.beat == 72)
			{
				itsSoloTime = true;
				// setLight();
				putProjectors(0xFF99FFFF, .45, .7);
				if (Preferences.shaders)
				{
					dadRim.rimAlphaV = 0;
				}
			}

			if (event.beat >= 74 && event.beat <= 76)
			{
				itsSoloTime = false;
				putProjectors(0xFF99FFFF, .45, FlxG.random.float(.4, .8));
				if (Preferences.shaders)
				{
					bfRim.rimAlphaV = 0.4;
					FlxTween.tween(bfRim, {rimAlphaV: 0.0}, .35, {ease: FlxEase.circOut});
				}
				// projectGF();
			}

			if (event.beat == 80)
			{
				itsSoloTime = false;
				cameraDance = false;
				for (p in spotlighShits)
					p.targetSpotlight.animation.play('off', true);
			}

			if (event.beat == 110)
				PlayState.instance.canShowCombo = false;

			if (event.beat == 112)
			{
				itsSoloTime = true;
				setLight(false, FlxColor.WHITE);
				for (smoke in smokes)
					smoke.alpha = 1;
			
				if (Preferences.shaders)
				{
					FlxTween.num(highShader.effectiveness, .2, 10, {ease: FlxEase.sineInOut}, i -> highShader.effectiveness = i);
					FlxTween.num(trippyShader.darkness, .5, 10, {ease: FlxEase.sineInOut}, i -> trippyShader.darkness = i);
					FlxTween.num(trippyShader.intensity, 2, 10, {ease: FlxEase.sineInOut}, i -> trippyShader.intensity = i);
				}
				trippyMult = 0.75;
			}

			if (event.beat == 144)
			{
				PlayState.instance.canShowCombo = true;
				itsSoloTime = false;
				allowedColorChange = 1;
				cameraDance = true;
				setLight();
				// setSmokeVisible(true);
				for (smoke in smokes)
					FlxTween.tween(smoke, {alpha: 0}, 6, {ease: FlxEase.smootherStepInOut});

				if (Preferences.shaders)
				{
					FlxTween.num(highShader.effectiveness, 0, .25, {ease: FlxEase.cubeOut}, i -> highShader.effectiveness = i);
					FlxTween.num(trippyShader.darkness, .4, 2, {ease: FlxEase.sineInOut}, i -> trippyShader.darkness = i);
					FlxTween.num(trippyShader.intensity, .95, 2, {ease: FlxEase.sineInOut}, i -> trippyShader.intensity = i);
				}
				trippyMult = 2;
				FlxTween.num(trippyMult, 0.9, .75, {ease: FlxEase.sineInOut}, i -> trippyMult = i);
			}
			if (event.beat == 176)
			{
				itsSoloTime = false;
				allowedColorChange = 2;
				cameraDance = false;
				setLight();
			}

			if (event.beat == 206)
			{
				itsSoloTime = false;
				setLight(true);
			}

			if (event.beat == 208)
			{
				itsSoloTime = true;
				allowedColorChange = 0;
				cameraDance = false;
				setLight(false, FlxColor.WHITE);

				var vin2 = getNamedProp('vin2');
				FlxTween.tween(vin2, {alpha: .5}, 3, {ease: FlxEase.cubeOut});

				if (Preferences.shaders)
				{
					FlxTween.num(trippyShader.darkness, 0, 1, {ease: FlxEase.sineInOut}, i -> trippyShader.darkness = i);
					FlxTween.num(trippyShader.intensity, 0, 1, {ease: FlxEase.sineInOut}, i -> trippyShader.intensity = i);
					FlxTween.num(trippyMult, 0, 1, {ease: FlxEase.sineInOut}, i -> trippyMult = i);
				}
			}
		}
	}

	var lightColors = [FlxColor.WHITE, 0xFF00F9FF, 0xFF2BFF00, 0xFFFF4F00, 0xFFCC00FF, 0xFFFF0064];
	var currentLightsColor = null;
	var allowedColorChange:Int = 0;

	public function setLight(?turnOff:Bool = false, ?forceColor:FlxColor)
	{
		if (turnOff)
		{
			allowedColorChange = 0;
			getNamedProp("floorLightBged").animation.play("off", true);
			getNamedProp("floorLights").alpha = 0.00001;
			getNamedProp("floorLightsBlendy").alpha = 0.00001;

			for (p in spotlighShits)
				p.targetSpotlight.animation.play('off', true);

			if (Preferences.shaders)
			{
				bfRim.rimAlphaV = 0;
				dadRim.rimAlphaV = 0;
			}

			return;
		}

		if (forceColor == null)
		{
			var oldColor = currentLightsColor;
			while (currentLightsColor == oldColor)
				currentLightsColor = lightColors[FlxG.random.int(1, lightColors.length - 1)];
		}
		else
			currentLightsColor = forceColor;

		putProjectors(currentLightsColor);

		if (itsSoloTime)
			return;

		for (p in spotlighShits)
			p.targetSpotlight.animation.play('on', true);

		getNamedProp("floorLightBged").animation.play("on", true);
		getNamedProp("floorLights").alpha = .9;
		getNamedProp("floorLights").color = currentLightsColor;
		getNamedProp("floorLightsBlendy").alpha = .9;
		getNamedProp("floorLightsBlendy").color = currentLightsColor;

		if (Preferences.shaders)
		{
			bfRim.color = currentLightsColor;
			dadRim.color = currentLightsColor;
			bfRim.rimAlphaV = .6;
			dadRim.rimAlphaV = .6;
		}
	}

	var itsSoloTime:Bool = false;

	function putProjectors(currentLightsColor, ?coolAlpha:Float = .45, ?ass:Float = 1)
	{
		if (!itsSoloTime)
		{
			for (spot in spotlighShits)
			{
				spot.alpha = ass;
				spot.color = currentLightsColor;
				spot.targetSpotlight.animation.play('on', true);
				FlxTween.tween(spot.targetSpotlight, {angle: FlxG.random.float(-18, 18)}, FlxG.random.float(0.5, 1.5) * 0.2, {ease: FlxEase.circOut});
			}

			if (Preferences.shaders)
			{
				bfRim.color = currentLightsColor;
				bfRim.rimAlphaV = .8;
				dadRim.color = currentLightsColor;
				dadRim.rimAlphaV = .8;
				FlxTween.tween(bfRim, {rimAlphaV: 0.0}, .4, {ease: FlxEase.circOut});
				FlxTween.tween(dadRim, {rimAlphaV: 0.0}, .4, {ease: FlxEase.circOut});
			}
		}
		else
		{
			if (spotlighShits.length <= 0)
				return;

			for (p in spotlighShits)
				p.targetSpotlight.animation.play('on', true);

			currentLightsColor = FlxColor.WHITE;

			spotlighShits[1].alpha = 0;
			spotlighShits[1].targetSpotlight.angle = 0;

			// spotlighShits[0].targetSpotlight.angle = -35;
			FlxTween.tween(spotlighShits[0].targetSpotlight, {angle: -35}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});
			spotlighShits[0].alpha = coolAlpha;
			spotlighShits[0].color = 0xFF99FFFF;

			// spotlighShits[2].targetSpotlight.angle = 15;
			FlxTween.tween(spotlighShits[2].targetSpotlight, {angle: 15}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});
			spotlighShits[2].alpha = coolAlpha;
			spotlighShits[2].color = 0xFF99FFFF;

			// spotlighShits[3].targetSpotlight.angle = -20;
			FlxTween.tween(spotlighShits[3].targetSpotlight, {angle: -20}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});
			spotlighShits[3].alpha = coolAlpha;
			spotlighShits[3].color = 0xFF99FFFF;

			if (Preferences.shaders)
			{
				bfRim.color = 0xFF99FFFF;
				dadRim.color = 0xFF99FFFF;
				bfRim.rimAlphaV = .6;
			}
		}
	}

	function projectDad()
	{
		for (p in spotlighShits)
			p.targetSpotlight.animation.play('on', true);

		spotlighShits[0].alpha = .45;
		spotlighShits[0].color = 0xFF99FFFF;
		// spotlighShits[0].targetSpotlight.angle = 15;
		FlxTween.tween(spotlighShits[0].targetSpotlight, {angle: 15}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		spotlighShits[1].alpha = .45;
		spotlighShits[1].color = 0xFF99FFFF;
		// spotlighShits[1].targetSpotlight.angle = -20;
		FlxTween.tween(spotlighShits[1].targetSpotlight, {angle: -20}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		spotlighShits[3].alpha = .45;
		spotlighShits[3].color = 0xFF99FFFF;
		// spotlighShits[3].targetSpotlight.angle = 40;
		FlxTween.tween(spotlighShits[3].targetSpotlight, {angle: 40}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		spotlighShits[2].targetSpotlight.animation.play('off', true);
		spotlighShits[2].alpha = 0;

		if (Preferences.shaders)
		{
			//bfRim.color = currentLightsColor;
			dadRim.color = 0xFF99FFFF;
			bfRim.rimAlphaV = 0;
			dadRim.rimAlphaV = .6;
		}
	}

	function projectGF()
	{
		for (p in spotlighShits)
			p.targetSpotlight.animation.play('on', true);

		spotlighShits[0].alpha = .3;
		spotlighShits[0].color = 0xFF99FFFF;
		// spotlighShits[0].targetSpotlight.angle = -25;
		FlxTween.tween(spotlighShits[0].targetSpotlight, {angle: -25}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		spotlighShits[1].alpha = .3;
		// spotlighShits[1].targetSpotlight.angle = -20;
		FlxTween.tween(spotlighShits[1].targetSpotlight, {angle: -20}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		spotlighShits[3].alpha = .3;
		spotlighShits[3].color = 0xFF99FFFF;
		// spotlighShits[3].targetSpotlight.angle = 25;
		FlxTween.tween(spotlighShits[3].targetSpotlight, {angle: 25}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		spotlighShits[2].alpha = .3;
		// spotlighShits[2].targetSpotlight.angle = 15;
		FlxTween.tween(spotlighShits[2].targetSpotlight, {angle: 15}, FlxG.random.float(0.25, .5), {ease: FlxEase.circOut});

		if (Preferences.shaders)
		{
			bfRim.color = 0xFF99FFFF;
			dadRim.color = 0xFF99FFFF;
			bfRim.rimAlphaV = .3;
			dadRim.rimAlphaV = .3;
		}
	}

	function setSmokeVisible(how:Bool)
	{
		for (prop in namedProps)
			if (prop.name.indexOf("smoke-") != -1)
				prop.alpha = how ? 1 : 0.00001;
	}

	public override function destroy():Void
	{
		super.destroy();
	}

	override function onSongEvent(event)
	{
		super.onSongEvent(event);

		var eventData = event.eventData;
		switch (eventData.eventKind)
		{
			case "Blank":
				// updateCurFocus(eventData.value.value1 ?? eventData.value);
				trace(eventData.value.value1);
				if (eventData.value.value1 == "true")
					trace("GAY SEX");
				trace(eventData.value.value2);
				trace(eventData.value.value3);
				trace(eventData.value.value4);
				trace(eventData.value.value5);
		}
	}
}

class SpotlightAccesories extends FunkinSprite
{
	public var targetSpotlight:FunkinSprite = null;

	public var light:FunkinSprite;

	public function new(ass, prop)
	{
		super(prop.x, prop.y);
		scrollFactor.set(prop.scrollFactor.x, prop.scrollFactor.y);
		targetSpotlight = prop;
		trace(targetSpotlight);
		this.zIndex = prop.zIndex + 1;

		frames = Paths.getSparrowAtlas("stages/mainStageAmTake/spotlight", "shared");
		animation.addByPrefix("y", "spotlight ring", 1, true);
		animation.play("y", true);
		blend = BlendMode.MULTYPLY;
		updateHitbox();

		frameOffset.set(-103, -195);
		origin.set(80 / 2, -158 / 2); // TO MAKE THEN LOOK ATTACHED TO MAIN SPR

		light = new FunkinSprite(prop.x, prop.y);
		light.frames = Paths.getSparrowAtlas("stages/mainStageAmTake/spotlight", "shared");
		light.animation.addByPrefix("y", "spotlight ray", 1, true);
		light.blend = BlendMode.ADD;
		light.animation.play("y", true);
		light.scrollFactor.set(prop.scrollFactor.x, prop.scrollFactor.y);
		alpha = light.alpha = 0;
		light.updateHitbox();
		light.frameOffset.set(160, -25);
		light.origin.set(290, 80); // TO MAKE THEN LOOK ATTACHED TO MAIN SPR
	}

	override function update(elapsed)
	{
		super.update(elapsed);
		light.update(elapsed);

		angle = targetSpotlight.angle;
		light.angle = angle;
		light.color = color;
		light.alpha = .9 * alpha;
	}

	override function draw()
	{
		super.draw();
		light.draw();
	}
}
