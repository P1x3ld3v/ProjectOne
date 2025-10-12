package;
import flixel.FlxState;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class StartState extends FlxState {
    var titleText:FlxText;
    var infoText:FlxText;

    override public function create():Void {
        super.create();

        FlxG.cameras.bgColor = FlxColor.BLACK;

        titleText = new FlxText(0, FlxG.height / 2 - 40, FlxG.width, "TILE QUEST");
        titleText.setFormat(null, 24, FlxColor.WHITE, "center");
        add(titleText);

        infoText = new FlxText(0, FlxG.height / 2 + 10, FlxG.width, "Press SPACE to Start");
        infoText.setFormat(null, 16, FlxColor.GRAY, "center");
        add(infoText);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (FlxG.keys.justPressed.SPACE) {
            FlxG.switchState(new PlayState());
        }
    }
}
