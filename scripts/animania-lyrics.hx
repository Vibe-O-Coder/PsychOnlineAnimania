import haxe.Json;
import flixel.text.FlxTextBorderStyle;
import flixel.text.FlxTextFormat;

var lyrics = [];
var subtitle = null;
var displayedCue = -1;

function onCreatePost() {
    var trackId = Paths.formatToSongPath(PlayState.SONG.song);
    if (trackId != "winter-horrorland-animania" && trackId != "phone-call-animania") return;

    var content = Paths.getTextFromFile("data/" + trackId + "/lyrics.json");
    if (content == null || content.length == 0) return;
    lyrics = Json.parse(content);
    subtitle = new FlxText(FlxG.width * 0.08, 0, FlxG.width * 0.84, "", 26);
    subtitle.alignment = "center";
    subtitle.font = Paths.font("vcr.ttf");
    subtitle.setBorderStyle(FlxTextBorderStyle.OUTLINE, 0xFF1F1428, 2);
    subtitle.alpha = 0.8;
    subtitle.visible = false;
    subtitle.cameras = [game.camHUD];
    game.add(subtitle);
}

function onUpdatePost(elapsed) {
    if (subtitle == null) return;
    if (game.inCutscene || game.startingSong || game.endingSong || game.isDead || FlxG.sound.music == null) {
        subtitle.visible = false;
        return;
    }

    var position = FlxG.sound.music.time;
    var previous = lyrics[displayedCue];
    if (previous != null && position >= previous.start && position < previous.end) {
        subtitle.visible = true;
        return;
    }
    displayedCue = -1;
    for (index in 0...lyrics.length) {
        var cue = lyrics[index];
        if (position < cue.start) break;
        if (position < cue.end) {
            displayedCue = index;
            break;
        }
    }
    subtitle.visible = displayedCue >= 0;
    if (!subtitle.visible) return;
    var line = lyrics[displayedCue];
    subtitle.clearFormats();
    subtitle.text = line.text;
    for (span in line.emphasis) {
        var tint = span[2] == null ? 0xFFFFFF : Std.parseInt("0x" + span[2]);
        var large = span[3] != null && span[3] > 26;
        subtitle.addFormat(new FlxTextFormat(tint, large, false, 0xFF1F1428), span[0], span[1]);
    }
    subtitle.y = FlxG.height - (ClientPrefs.data.downScroll ? 164 : 84) - subtitle.height;
}
