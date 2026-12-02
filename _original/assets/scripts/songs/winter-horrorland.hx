import funkin.modding.module.Module;
import funkin.Paths;
import funkin.play.PlayState;
import funkin.play.song.Song;
import funkin.audio.FunkinSound;

class WinterHorrorlandSong extends Song
{
	function new()
	{
		super("winter-horrorland");
		isBoss = true;
	}
	//var sfxSounds:FunkinSound = null;
	function onCountdownStart(event)
	{
		//if (!PlayState.instance.isChartingMode) sfxSounds = FunkinSound.load(Paths.inst("winter-horrorland", "-sfx"));
		super.onCountdownStart(event);
	}
	function onSongStart(event:Dynamic) {
		super.onSongStart(event);
		if (!PlayState.instance.isChartingMode)
		{
			///layState.instance.vocals.add(sfxSounds);
			//sfxSounds.play(true);
		}
	}
}
