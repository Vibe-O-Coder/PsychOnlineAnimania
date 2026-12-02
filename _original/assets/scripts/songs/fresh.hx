import funkin.modding.module.Module;
import funkin.Paths;
import funkin.play.PlayState;
import funkin.play.song.Song;
import funkin.audio.FunkinSound;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import funkin.play.cutscene.CutsceneType;
import funkin.play.cutscene.VideoCutscene;
import funkin.play.PlayStatePlaylist;

class FreshSong extends Song
{
	var hasPlayedCutscene:Bool = false;

	function new()
	{
		super("fresh");

		hasPlayedCutscene = false;
	}

	function onCreate(event:ScriptEvent):Void
	{
		super.onCreate(event);

		hasPlayedCutscene = false;
	}

	var sfxSounds:FunkinSound = null;

	function onCountdownStart(event)
	{
		sfxSounds = FunkinSound.load(Paths.inst("fresh", "-sfx"));
		super.onCountdownStart(event);
	}

	function onSongStart(event:Dynamic)
	{
		super.onSongStart(event);
		PlayState.instance.vocals.add(sfxSounds);
		sfxSounds.play(true);
	}

	public override function onSongEnd(event:CountdownScriptEvent):Void
	{
		super.onSongEnd(event); 
		if (!PlayStatePlaylist.isStoryMode)
			hasPlayedCutscene = true;

		if (!hasPlayedCutscene)
		{
			PlayState.instance.isInCutscene = true;
			PlayState.instance.mayPauseGame = false;
			hasPlayedCutscene = true;

			event.cancel();

			startCutscene();
		}
		else
		{
			hasPlayedCutscene = false;
			PlayState.instance.isInCutscene = false;
			PlayState.instance.mayPauseGame = true;
		}
	}

	function startCutscene()
	{
		//PlayState.instance.camHUD.visible = false;
		//PlayState.instance.timeBar.visible = false;
		PlayState.instance.isInCutscene = true;
		PlayState.instance.mayPauseGame = false;
		hasPlayedCutscene = true;

		FlxTween.tween(PlayState.instance.camHUD, {alpha: 0}, 1, {ease: FlxEase.backOut});
		FlxTween.tween(PlayState.instance.timeBar, {alpha: 0}, 1, {ease: FlxEase.backOut});
		PlayState.instance.tweenCameraZoom(0.9, 1.9, true, FlxEase.quadInOut);
		PlayState.instance.tweenCameraToPosition(PlayState.instance.cameraFollowPoint.x + 100, PlayState.instance.cameraFollowPoint.y + 50, 1.9, FlxEase.quadInOut);
		var blackScreen = new FlxSprite(-200, -200).makeGraphic(FlxG.width * 2, FlxG.height * 2, FlxColor.BLACK);
		blackScreen.scrollFactor.set();
		blackScreen.cameras = [PlayState.instance.camUnerHud];
		PlayState.instance.add(blackScreen);
		blackScreen.alpha = 0;
		FlxTween.tween(blackScreen, {alpha: 1}, 1.75, {ease: FlxEase.quadInOut});

		FlxTimer.wait(2, startVideo); //startVideo();
	}

	function startVideo()
	{
		VideoCutscene.play(Paths.videos('FRESH_CUTSCENE'), CutsceneType.ENDING);
		VideoCutscene.vid.alpha = 0;
		FlxTween.tween(VideoCutscene.vid, {alpha: 1}, .35, {ease: FlxEase.cubeOut});
	}
}
