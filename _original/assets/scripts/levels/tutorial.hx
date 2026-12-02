import funkin.ui.story.Level;
import funkin.save.Save;
import funkin.util.Constants;

class TutorialLevel extends Level
{
	function new()
	{
		super('tutorial');

	}

	override function isUnlocked():Bool {
		return false;
	}

	override function isForceFreeplayVisible():Bool {
		return true;
	}

	override function getDifficulties():Array<String>
	{
		return Constants.DEFAULT_DIFFICULTY_LIST;
	}


	override function getSongDisplayNames(difficultyId:String):Array<String> {
		return ["Tutorial", " ", "  ", " ", "", "", "Hi!"];
	}
}
