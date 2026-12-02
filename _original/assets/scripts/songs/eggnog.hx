import funkin.play.song.Song;
import funkin.play.PlayState;
import funkin.play.PlayStatePlaylist;
import funkin.play.GameOverSubState;
import funkin.audio.FunkinSound;
import funkin.FunkinMemory;
import funkin.Conductor;

class EggnogSong extends Song
{
	public function new()
	{
		super('eggnog');
	}

	var hasPlayedCutscene:Bool = false;
	public override function onSongEnd(event:CountdownScriptEvent):Void {
		super.onSongEnd(event);
		if (!PlayStatePlaylist.isStoryMode) hasPlayedCutscene = true;

		if (!hasPlayedCutscene) {
			//Paths.sound("gameplay/stages/CityMall/parentsPress");
			hasPlayedCutscene = true;
			event.cancel();
			PlayState.instance.disableKeys = true;

			var blacky = new FunkinSprite();
			blacky.makeGraphic(1, 1, FlxColor.BLACK);
			blacky.scale.set(2000, 2000);
			blacky.zoomFactor = 0.1;
			blacky.scrollFactor.set();
			blacky.screenCenter();
			blacky.alpha = 0;
			blacky.zIndex = 999999;
			PlayState.instance.currentStage.add(blacky);
			PlayState.instance.currentStage.refresh();
			
			var parents = PlayState.instance.currentStage.getDad();
			parents.isDead = true;
			PlayState.instance.tweenCameraZoom(1.5, 7.5, false, FlxEase.backOut);
			PlayState.instance.tweenCameraToPosition(-550, -70, 7.25, FlxEase.backOut);

			FlxTimer.wait(1.75, () ->  {
				parents.playAnimation("endCutscene", true, true);
				FunkinSound.playOnce(Paths.sound("gameplay/stages/CityMall/parentsPress"));
				parents.animation.onFrameChange.add((n, f, i) -> if (f == 39) {
					PlayState.instance.camHUD.alpha = 0.001;
					FunkinSound.playOnce(Paths.sound("gameplay/stages/CityMall/lightsOff"));
					blacky.alpha = 1;
					parents.zIndex = 101000100;
					PlayState.instance.currentStage.refresh();
				});
			});

			FlxTimer.wait(6.75, () ->  {
				PlayState.instance.endSong(true);
			});


		} else {
			// Make sure the cutscene can play again next time!
			hasPlayedCutscene = false;
			// DO NOT CANCEL THE EVENT!
		}
	}

}