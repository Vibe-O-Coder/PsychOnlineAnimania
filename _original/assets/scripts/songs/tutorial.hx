import funkin.play.song.Song;
import funkin.play.PlayState;
import funkin.play.GameOverSubState;

class TutorialSong extends Song
{
	public function new()
	{
		super('tutorial');
		freeplayLocked = true;
	}
}
// playerStrumline.onBeatHit();
// opponentStrumline.onBeatHit();
